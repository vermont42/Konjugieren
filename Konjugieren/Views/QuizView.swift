// Copyright © 2026 Josh Adams. All rights reserved.

import SwiftUI
import TipKit

struct QuizView: View {
  /// Nil for the Quiz tab. A scope makes this a sheet that starts that quiz as it appears and
  /// closes when the quiz ends.
  var sheetScope: QuizScope?

  @Environment(Quiz.self) var quiz
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.scenePhase) private var scenePhase
  @Environment(\.dismiss) private var dismiss
  /// The hub's picker segment, kept here, since the hub is rebuilt after every quiz.
  @State private var tabScope = TabQuizScope.allVerbs
  @State private var answerBlanks: [String] = []
  @State private var recognitionTable: ConjugationTable?
  @State private var recognitionPerson: PersonNumber?
  @FocusState private var focusedBlank: Int?
  @AccessibilityFocusState private var accessibilityFocusedBlank: Int?
  @AccessibilityFocusState private var correctionHasAccessibilityFocus: Bool
  @AccessibilityFocusState private var choiceReasonHasAccessibilityFocus: Bool
  /// Pages opened from a held correction, pushed over the quiz, which waits beneath them.
  @State private var navigationPath = NavigationPath()
  private var settings: Settings { Current.settings }
  @State private var shakeOffset: CGFloat = 0
  @State private var showCorrectCheck = false
  @State private var showIncorrectFlash = false
  @State private var wrongAnswerCount = 0
  @State private var rightAnswerCount = 0
  /// A challenge from a link that is shown rather than started: taken already, or from another
  /// content version.
  @State private var challengeLink: DailyChallengeLink?

  var body: some View {
    @Bindable var quiz = quiz

    NavigationStack(path: $navigationPath) {
      ZStack {
        Color.customBackground
          .ignoresSafeArea()

        VStack {
          if quiz.isInProgress, let question = quiz.currentQuestion {
            ScrollViewReader { proxy in
              ScrollView {
                quizContent(question: question)
              }
              .onChange(of: quiz.correction != nil) { _, isHeld in
                guard isHeld else {
                  return
                }
                correctionHasAccessibilityFocus = true
                refocusAnswer(after: .milliseconds(50))
                withAnimation(reduceMotion ? nil : .default) {
                  proxy.scrollTo(QuizCorrectionView.continueButtonID, anchor: .bottom)
                }
              }
              // A choice's reason and Continue appear below its sentences, out of sight on a small
              // screen.
              .onChange(of: quiz.isHoldingChoice) { _, isHeld in
                guard isHeld else {
                  return
                }
                choiceReasonHasAccessibilityFocus = true
                withAnimation(reduceMotion ? nil : .default) {
                  proxy.scrollTo(QuizCorrectionView.continueButtonID, anchor: .bottom)
                }
              }
              // Return resigned the field, and the learner edits the first attempt in it. A
              // recognition card's chips push its field low, so the line is scrolled into sight.
              .onChange(of: quiz.isAwaitingSecondAttempt) { _, isAwaiting in
                guard isAwaiting else {
                  return
                }
                accessibilityFocusedBlank = 0
                refocusAnswer(after: .milliseconds(50))
                withAnimation(reduceMotion ? nil : .default) {
                  proxy.scrollTo(Self.secondAttemptLineID, anchor: .bottom)
                }
              }
            }
          } else if !quiz.shouldShowResults, sheetScope == nil {
            QuizHubView(tabScope: $tabScope, navigationPath: $navigationPath)
          }
        }
      }
      .toolbar {
        if quiz.isInProgress {
          ToolbarItem(placement: .cancellationAction) {
            Button(L.Quiz.quit) {
              quiz.quit()
              if sheetScope != nil {
                dismiss()
              }
            }
            .accessibilityHint(L.Accessibility.quizQuitHint)
          }
        }
      }
      .sensoryFeedback(.success, trigger: rightAnswerCount)
      .sensoryFeedback(.error, trigger: wrongAnswerCount)
      .onAppear {
        TryQuizTip().invalidate(reason: .actionPerformed)
        guard let sheetScope else {
          Current.analytics.signal(name: .viewQuizView)
          startRequestedDailySession()
          startRequestedChallenge()
          return
        }
        if !quiz.isInProgress, !quiz.shouldShowResults {
          quiz.start(scope: sheetScope)
          focusedBlank = 0
        }
      }
      .navigationTitle(sheetScope?.title ?? tabSessionTitle ?? L.Navigation.quiz)
      .navigationBarTitleDisplayMode(sheetScope == nil ? .automatic : .inline)
      .navigationDestination(for: VerbDestination.self) { destination in
        VerbView(verb: destination.verb, source: destination.source, marks: destination.marks)
      }
      .navigationDestination(for: RelatedVerbListDestination.self) { destination in
        RelatedVerbListView(destination: destination)
      }
      .navigationDestination(for: BrowseableFamily.self) { family in
        FamilyDetailView(family: family) { verb in navigationPath.append(VerbDestination(verb: verb, source: .family)) }
      }
      .navigationDestination(for: VerbCollectionRequest.self) { request in
        FamilyDetailView(family: .ablaut, collectionRequest: request) { verb in navigationPath.append(VerbDestination(verb: verb, source: .family)) }
      }
      .navigationDestination(for: AblautPracticeDestination.self) { _ in
        AblautPracticeListView()
      }
      .navigationDestination(for: MasteryDestination.self) { _ in
        MasteryView()
      }
      .navigationDestination(for: CustomQuizDestination.self) { destination in
        switch destination {
        case .ablautGroups:
          CustomQuizAblautGroupList()
        case .editor:
          CustomQuizEditor()
        }
      }
    }
    .environment(\.verbPagePush, VerbPagePush { navigationPath.append($0) })
    // Only while a question waits. The hub pushes the ablaut groups with no quiz running, and
    // their practice must start from there.
    .environment(\.isBeneathQuiz, quiz.isInProgress)
    .accessibilityAction(.magicTap) {
      if quiz.isHeld {
        quiz.continueAfterCorrection()
      }
    }
    // Ten More closes the results onto the quiz, which is in progress again, so a sheet stays.
    .sheet(isPresented: $quiz.shouldShowResults, onDismiss: {
      if sheetScope != nil, !quiz.isInProgress {
        dismiss()
      }
      // Another Speed Round, started from the results, runs its clock from the start, so the
      // field takes the keyboard as soon as the sheet has gone.
      if quiz.isInProgress {
        focusedBlank = 0
      }
    }) {
      ResultsView(quiz: quiz)
    }
    // A session started from the hub takes the keyboard at once, as a sheet's does, which a Speed
    // Round's running clock needs most.
    .onChange(of: quiz.isInProgress) { _, isInProgress in
      guard isInProgress, sheetScope == nil, quiz.roundCount == 1 else {
        return
      }
      Task { @MainActor in
        try? await Task.sleep(for: .milliseconds(100))
        focusedBlank = 0
      }
    }
    .onChange(of: Current.dailySessionRequest) {
      startRequestedDailySession()
    }
    .onChange(of: Current.challengeRequest) {
      startRequestedChallenge()
    }
    .sheet(item: $challengeLink) { link in
      DailyChallengeLinkView(link: link) {
        quiz.start(scope: .challenge(link.key, source: link.source))
      }
    }
    .onChange(of: quiz.currentIndex) {
      answerBlanks = []
      recognitionTable = nil
      recognitionPerson = nil
      focusedBlank = 0
      accessibilityFocusedBlank = 0
    }
    // A choice question has no field, so the next question's field must take the keyboard anew
    // once it is on screen.
    .onChange(of: quiz.currentQuestion?.choice != nil) { _, isChoice in
      guard !isChoice, quiz.isInProgress else {
        return
      }
      Task { @MainActor in
        try? await Task.sleep(for: .milliseconds(100))
        focusedBlank = 0
      }
    }
    // Ten More leaves currentIndex where the results found it, at the first new question, and the
    // field returns only once the results sheet has gone.
    .onChange(of: quiz.roundCount) { _, roundCount in
      guard roundCount > 1 else {
        return
      }
      answerBlanks = []
      recognitionTable = nil
      recognitionPerson = nil
      Task { @MainActor in
        try? await Task.sleep(for: .milliseconds(450))
        focusedBlank = 0
        accessibilityFocusedBlank = 0
      }
    }
    // Back from a page opened from the correction, the keyboard returns, so Return continues.
    .onChange(of: navigationPath.isEmpty) { _, isEmpty in
      if isEmpty, quiz.correction != nil {
        refocusAnswer(after: .milliseconds(450))
      }
    }
    .onChange(of: scenePhase) { _, newPhase in
      switch newPhase {
      case .active:
        quiz.resumeTimer()
      case .inactive, .background:
        quiz.pauseTimer()
      @unknown default:
        break
      }
    }
  }

  // A Verb Essentials verb shows its three rows, with the answer field in the current one. The
  // rows before and after the field are separate children around it, so that the field keeps its
  // place in the hierarchy, and the keyboard its focus, as it moves down the rows.
  @ViewBuilder
  private func quizContent(question: QuizItem) -> some View {
    let essentialsRows = quiz.essentialsRows
    let currentRowIndex = essentialsRows?.firstIndex { row in
      if case .current = row.content {
        return true
      }
      return false
    }
    let currentRow = currentRowIndex.flatMap { essentialsRows?[$0] }
    VStack(spacing: Layout.doubleDefaultSpacing) {
      VStack(alignment: .leading, spacing: Layout.defaultSpacing) {
        if let miss = quiz.speedRoundMiss {
          SpeedRoundMissLine(question: miss)
        }

        if question.isReask {
          Label(L.Quiz.askedAgain, systemImage: "arrow.counterclockwise")
            .font(.subheadline.bold())
            .foregroundStyle(.customYellow)
            .accessibilityIdentifier("quiz_asked_again")
        }

        // Only a debug build asks a sentence or a choice Josh has not yet approved.
        if question.sentence?.reviewed == false || question.choice?.question.reviewed == false {
          Label(L.Sentences.draft, systemImage: "pencil.and.list.clipboard")
            .font(.caption.bold())
            .foregroundStyle(.secondary)
            .accessibilityIdentifier("quiz_sentence_draft")
        }

        if let recognition = question.recognition {
          // The verb and its gloss are what a recognition question asks for, so neither is shown.
          RecognitionPromptView(prompt: recognition.prompt)
        } else if let setting = question.choice?.question.choiceSetting {
          // The setting decides the choice, so it takes the verb's place, with its gloss.
          Text(verbatim: setting.german)
            .font(.title.bold())
            .foregroundStyle(.customForeground)
            .fixedSize(horizontal: false, vertical: true)
            .germanPronunciation()
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("choice_setting")

          Text(verbatim: setting.english)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .englishPronunciation()
        } else {
          Text(verbatim: question.verb.infinitiv.inUserRegion)
            .font(.title.bold())
            .foregroundStyle(.customForeground)
            .germanPronunciation()
            .speakOnTap(question.verb.infinitiv.inUserRegion)

          Text(verbatim: question.translation)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .englishPronunciation()
        }

        if essentialsRows == nil, question.recognition == nil, question.choice == nil {
          labeledRow(L.Quiz.conjugationgroup) {
            Text(verbatim: question.displayName(lang: settings.conjugationgroupLang))
              .foregroundStyle(.customForeground)
              .fixedSize(horizontal: false, vertical: true)
              .germanPronunciation(forReal: settings.conjugationgroupLang == .german)
          }
        }

        if quiz.scope.isSpeedRound {
          speedRoundStatus
        } else {
          HStack {
            Text(label: L.Quiz.score, value: "\(quiz.score)")
              .font(.caption.monospacedDigit())
            Spacer()
            if settings.quizClock == .show {
              Text(label: L.Quiz.elapsed, value: quiz.elapsedText)
                .font(.caption.monospacedDigit())
            }
          }
        }

        if let essentialsRows, let currentRowIndex {
          ForEach(essentialsRows.prefix(currentRowIndex)) { row in
            VerbEssentialsRowView(row: row, frame: question.answerFrame, lang: settings.conjugationgroupLang)
          }
        }

        if showCorrectCheck {
          HStack {
            Spacer()
            Image(systemName: "checkmark.circle.fill")
              .font(.title)
              .foregroundStyle(.green)
              .transition(.scale.combined(with: .opacity))
            Spacer()
          }
        }

        if let spelling = quiz.lastPreferredSpelling {
          HStack(spacing: 6) {
            Image(systemName: "checkmark.circle")
              .foregroundStyle(.green)
            Text(mixedCaseString: spelling)
              .germanPronunciation()
          }
          .font(.subheadline)
          .accessibilityElement(children: .ignore)
          .accessibilityLabel(L.Quiz.announceCorrectSpelling(MixedCaseAccessibility.accessibilityLabel(for: spelling)))
          .accessibilityIdentifier("quiz_preferred_spelling")
        }

        if let currentRow {
          VerbEssentialsRowLabel(conjugationgroup: currentRow.conjugationgroup, lang: settings.conjugationgroupLang)
            .accessibilityHidden(true)
        }

        // The choices come before the field, so that they stay in sight above the keyboard and
        // Return can check the answer once the infinitive is typed.
        if let recognition = question.recognition {
          RecognitionChoicesView(
            recognition: recognition,
            table: $recognitionTable,
            personNumber: $recognitionPerson,
            lang: settings.conjugationgroupLang,
            isLocked: quiz.correction != nil
          )

          Text(L.Recognition.infinitiveHeading)
            .font(.subheadline.bold())
            .foregroundStyle(.customYellow)
            .padding(.top, 4)
            .accessibilityHidden(true)
        }

        if let choice = question.choice {
          ChoiceQuestionView(
            choice: choice,
            chosenOption: quiz.isHoldingChoice ? question.chosenOption : nil,
            lang: settings.conjugationgroupLang,
            reasonIsFocused: $choiceReasonHasAccessibilityFocus,
            onChoose: choose,
            onContinue: { quiz.continueAfterCorrection() }
          )
          .offset(x: shakeOffset)
        } else {
          AnswerFrameView(
            frame: question.answerFrame,
            blanks: $answerBlanks,
            focusedBlank: $focusedBlank,
            accessibilityFocusedBlank: $accessibilityFocusedBlank,
            identifier: "quiz_answer_field",
            returnAlwaysSubmits: quiz.correction != nil,
            spokenPrefix: question.recognition == nil ? currentRow?.conjugationgroup.displayName(lang: settings.conjugationgroupLang) : L.Recognition.infinitiveHeading,
            placeholder: question.recognition == nil ? nil : L.Recognition.infinitiveHeading,
            hint: question.recognition == nil ? nil : L.Accessibility.recognitionFieldHint
          ) {
            if quiz.correction != nil {
              quiz.continueAfterCorrection()
            } else {
              submit(question)
            }
          }
          .offset(x: shakeOffset)
        }

        if let sentence = question.sentence {
          Text(verbatim: sentence.english)
            .font(.subheadline)
            .italic()
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .englishPronunciation()
            .accessibilityIdentifier("quiz_sentence_english")
        }

        // Animated here alone, so that the next question still replaces this one at once.
        VStack {
          if quiz.isAwaitingSecondAttempt {
            Label(question.secondAttemptPrompt, systemImage: "hand.raised.fill")
              .font(.headline)
              .fixedSize(horizontal: false, vertical: true)
              .foregroundStyle(QuizItem.State.correctOnSecondAttempt.dotColor)
              .transition(.opacity.combined(with: .scale(scale: 0.9)))
              .accessibilityIdentifier("quiz_almost")
              .id(Self.secondAttemptLineID)
          }
        }
        .animation(reduceMotion ? nil : .default, value: quiz.isAwaitingSecondAttempt)

        if question.recognition != nil, quiz.correction == nil {
          Button {
            submit(question)
          } label: {
            Label(L.Recognition.check, systemImage: "checkmark")
              .frame(maxWidth: 400)
          }
          .funButton()
          .frame(maxWidth: .infinity)
          .disabled(recognitionAnswer(for: question) == nil)
          .accessibilityHint(L.Accessibility.recognitionCheckHint)
          .accessibilityIdentifier("recognition_check_button")
        }

        if let correction = quiz.correction {
          QuizCorrectionView(
            question: question,
            correction: correction,
            showsVerbLink: quiz.scope.showsVerbLink,
            accessibilityIsFocused: $correctionHasAccessibilityFocus,
            onOpen: { navigationPath.append($0) },
            onContinue: { quiz.continueAfterCorrection() }
          )
          .transition(.opacity)

          // TODO: 1.0-disabled surface. FM hallucinates fake grammar rules
          // (e.g., singen Präteritum → "-en changes to -t"). See "Currently
          // disabled in 1.0" in docs/cloud_llm_tier.md. Restore when
          // HybridLanguageModelService ships.
          // if Current.languageModelService.isAvailable {
          //   ErrorExplainerView(context: correction.errorContext)
          //     .id(correction.errorContext)
          // }
        }

        if let essentialsRows, let currentRowIndex {
          ForEach(essentialsRows.dropFirst(currentRowIndex + 1)) { row in
            VerbEssentialsRowView(row: row, frame: question.answerFrame, lang: settings.conjugationgroupLang)
          }
        }
      }
      .konjCard()
      .overlay(
        RoundedRectangle(cornerRadius: 12)
          .strokeBorder(showIncorrectFlash && !reduceMotion ? Color.customRed.opacity(0.5) : Color.clear, lineWidth: 2)
      )
      .padding(.horizontal, Layout.doubleDefaultSpacing)
      .padding(.top, Layout.doubleDefaultSpacing)

      // A Speed Round's questions are drawn as it goes, so it has no row of what is to come.
      if !quiz.scope.isSpeedRound {
        progressDots
      }
    }
  }

  /// The right answers so far and the time left, which shows whatever the clock setting, since this
  /// is the one place the clock counts. The last seconds turn red.
  private var speedRoundStatus: some View {
    HStack {
      Text(label: L.Quiz.correct, value: "\(quiz.correctCount)")
        .accessibilityIdentifier("speed_round_correct")
      Spacer()
      Text(label: L.SpeedRound.timeLeft, value: TimeFormatter.formatMinutesSeconds(quiz.speedRoundSecondsLeft))
        .foregroundStyle(quiz.speedRoundSecondsLeft <= SpeedRound.warningSecondsLeft ? Color.customRed : Color.customForeground)
        .contentTransition(.numericText(countsDown: true))
        .accessibilityIdentifier("speed_round_time_left")
    }
    .font(.headline.monospacedDigit())
  }

  private var progressDots: some View {
    // Wraps, since Ten More and re-asks can take the row past thirty dots, wider than an iPhone.
    FlowLayout(spacing: 4, centersRows: true) {
      ForEach(Array(quiz.questions.enumerated()), id: \.element.id) { index, item in
        // A re-ask's dot is a diamond, so the row shows which questions return.
        Image(systemName: item.isReask ? "diamond.fill" : "circle.fill")
          .font(.system(size: 8))
          .frame(width: 8, height: 8)
          .foregroundStyle(item.state.dotColor)
          .scaleEffect(index == quiz.currentIndex ? 1.4 : 1.0)
          .symbolEffect(
            .pulse.byLayer,
            options: reduceMotion ? .nonRepeating : .repeating,
            isActive: index == quiz.currentIndex
          )
          .animation(.spring(duration: 0.3), value: item.isCorrect)
      }
    }
    .padding(.horizontal, Layout.doubleDefaultSpacing)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(L.Accessibility.quizDotRow(
      current: quiz.currentIndex + 1,
      total: quiz.questions.count,
      correct: quiz.questions.filter { $0.state == .correct }.count,
      secondTry: quiz.questions.filter { $0.state == .correctOnSecondAttempt }.count,
      incorrect: quiz.questions.filter { $0.state == .incorrect }.count,
      remaining: quiz.questions.count - quiz.currentIndex - 1
    ))
  }

  private static let secondAttemptLineID = "quiz_second_attempt_line"

  /// Gives the answer field the keyboard while a correction is held, so that Return continues,
  /// and after a slip, so that the learner can edit the first attempt. Return resigns the field,
  /// and a push takes the keyboard away, yet the focus state can still read 0 afterward, so it
  /// is cleared and set again once the field is back on screen.
  private func refocusAnswer(after delay: Duration) {
    focusedBlank = nil
    Task { @MainActor in
      try? await Task.sleep(for: delay)
      if navigationPath.isEmpty, quiz.correction != nil || quiz.isAwaitingSecondAttempt {
        focusedBlank = 0
      }
    }
  }

  /// The recognition answer the card holds, or nil until the infinitive, the conjugationgroup,
  /// and, unless it is a participle, the person are all given.
  private func recognitionAnswer(for question: QuizItem) -> RecognitionAnswer? {
    let infinitiv = question.answerFrame.answer(filling: answerBlanks)
    guard question.recognition != nil, !infinitiv.isEmpty, let recognitionTable else {
      return nil
    }
    let answer = RecognitionAnswer(infinitiv: infinitiv, table: recognitionTable, personNumber: recognitionPerson)
    return answer.conjugationgroup == nil ? nil : answer
  }

  private func submit(_ question: QuizItem) {
    let index = quiz.currentIndex
    if question.recognition != nil {
      guard let answer = recognitionAnswer(for: question) else {
        // Return with a choice missing: the field keeps the keyboard, and VoiceOver says what is
        // missing.
        UIAccessibility.post(notification: .announcement, argument: L.Recognition.incomplete)
        Task { @MainActor in
          try? await Task.sleep(for: .milliseconds(50))
          focusedBlank = 0
        }
        return
      }
      quiz.submitRecognition(answer)
    } else {
      quiz.submitAnswer(question.answerFrame.answer(filling: answerBlanks))
    }
    guard index < quiz.questions.count else {
      return
    }
    switch quiz.questions[index].state {
    case .unanswered:
      // A slip, which waits for one more attempt. Its cue is the "almost" line, not a shake.
      break
    case .correct, .correctOnSecondAttempt:
      rightAnswerCount += 1
      if !reduceMotion {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
          showCorrectCheck = true
        }
        Task { @MainActor in
          try? await Task.sleep(for: .seconds(0.6))
          withAnimation { showCorrectCheck = false }
        }
      }
    case .incorrect:
      flashIncorrect()
      if !reduceMotion {
        withAnimation(.spring(response: 0.08, dampingFraction: 0.3)) {
          shakeOffset = 10
        }
        Task { @MainActor in
          try? await Task.sleep(for: .milliseconds(80))
          withAnimation(.spring(response: 0.08, dampingFraction: 0.3)) {
            shakeOffset = -8
          }
          try? await Task.sleep(for: .milliseconds(80))
          withAnimation(.spring(response: 0.08, dampingFraction: 0.3)) {
            shakeOffset = 5
          }
          try? await Task.sleep(for: .milliseconds(80))
          withAnimation(.spring(response: 0.1, dampingFraction: 0.5)) {
            shakeOffset = 0
          }
        }
      }
    }
  }

  private func flashIncorrect() {
    wrongAnswerCount += 1
    showIncorrectFlash = true
    Task { @MainActor in
      try? await Task.sleep(for: .seconds(0.6))
      withAnimation { showIncorrectFlash = false }
    }
  }

  private func choose(_ index: Int) {
    let questionIndex = quiz.currentIndex
    quiz.submitChoice(index)
    guard questionIndex < quiz.questions.count else {
      return
    }
    switch quiz.questions[questionIndex].isCorrect {
    case true:
      rightAnswerCount += 1
    case false:
      flashIncorrect()
    case nil:
      break
    }
  }

  /// The reminder's daily session, unless a quiz is under way or showing its results, which the
  /// learner returns to instead.
  private func startRequestedDailySession() {
    guard sheetScope == nil, let request = Current.dailySessionRequest else {
      return
    }
    Current.dailySessionRequest = nil
    guard !quiz.isInProgress, !quiz.shouldShowResults else {
      return
    }
    navigationPath = NavigationPath()
    quiz.start(scope: .daily(source: request.source))
  }

  /// A shared link's or the quiz widget's challenge, unless a quiz is under way or showing its
  /// results. A link to a challenge taken already shows its result, and one from another content
  /// version says so before Start. The widget's request for a taken challenge leaves the hub
  /// showing today's result.
  private func startRequestedChallenge() {
    guard sheetScope == nil, let request = Current.challengeRequest else {
      return
    }
    Current.challengeRequest = nil
    guard !quiz.isInProgress, !quiz.shouldShowResults else {
      return
    }
    navigationPath = NavigationPath()
    switch request.action(level: level, practice: Current.practice) {
    case .none:
      break
    case .show(let link):
      challengeLink = link
    case .start(let key):
      quiz.start(scope: .challenge(key, source: request.source))
    }
  }

  /// A Review, My Mistakes, or Verb Essentials session names itself in the tab's bar, since its
  /// questions look like any quiz's.
  private var tabSessionTitle: String? {
    guard sheetScope == nil, quiz.isInProgress || quiz.shouldShowResults else {
      return nil
    }
    return quiz.scope.sessionTitle
  }

  private var level: QuizLevel {
    settings.quizLevel
  }

  @ViewBuilder
  // The value moves below the label rather than wrapping beside it, since at large text sizes
  // "Conjugationgroup:" leaves "Präsens Indikativ" a column one word wide.
  private func labeledRow<Value: View>(_ label: String, @ViewBuilder value: () -> Value) -> some View {
    ViewThatFits(in: .horizontal) {
      HStack(alignment: .firstTextBaseline, spacing: 0) {
        Text(label + " ")
          .foregroundStyle(.customYellow)
        value()
      }
      .fixedSize(horizontal: true, vertical: false)

      VStack(alignment: .leading, spacing: 2) {
        Text(label)
          .foregroundStyle(.customYellow)
        value()
      }
    }
  }
}

/// A Speed Round's missed question, shown above the next one, since the round does not stop for a
/// correction: "fahren · er fuhr".
private struct SpeedRoundMissLine: View {
  let question: QuizItem

  var body: some View {
    let answer = [question.pronoun, question.correctAnswer].compactMap { $0 }.joined(separator: " ")
    HStack(spacing: 6) {
      Image(systemName: "xmark.circle.fill")
        .foregroundStyle(.customRed)
      Text(verbatim: question.verb.infinitiv.inUserRegion + " ·")
        .foregroundStyle(Color.secondary)
      Text(mixedCaseString: answer)
        .foregroundStyle(.customForeground)
    }
    .font(.subheadline)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(L.SpeedRound.missed(MixedCaseAccessibility.accessibilityLabel(for: answer)))
    .accessibilityIdentifier("speed_round_miss")
  }
}

/// A quiz in a sheet, such as "Test me on this verb" or a collection's quiz, so the learner
/// closes it onto the page it was started from. A quiz in the Quiz tab is a separate quiz and
/// carries on. While a question waits, the sheet closes only through Quit, so every quiz started
/// here ends with `quitQuiz` or `completeQuiz`.
struct QuizSheet: View {
  let scope: QuizScope
  @State private var quiz = Quiz()

  var body: some View {
    QuizView(sheetScope: scope)
      .environment(quiz)
      .interactiveDismissDisabled(quiz.isInProgress)
  }
}

extension QuizItem.State {
  var dotColor: Color {
    switch self {
    case .correct:
      return .customYellow
    case .correctOnSecondAttempt:
      return .orange
    case .incorrect:
      return .customRed
    case .unanswered:
      return .gray.opacity(0.4)
    }
  }
}

#Preview {
  QuizView()
    .environment(Quiz())
}
