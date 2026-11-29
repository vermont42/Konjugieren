// Copyright © 2026 Josh Adams. All rights reserved.

import SwiftUI

/// The Quiz tab's practice hub: what a session is, how long it takes, the level, Start, what the
/// record has due or missed, the last result, the exercises beside the quiz, and the leaderboard
/// last.
struct QuizHubView: View {
  /// The picker's segment, which `QuizView` keeps, since the hub is rebuilt after every quiz.
  @Binding var tabScope: TabQuizScope
  @Binding var navigationPath: NavigationPath

  @Environment(Quiz.self) private var quiz
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.scenePhase) private var scenePhase
  @Environment(\.horizontalSizeClass) private var sizeClass
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @State private var isShowingQRCode = false
  @State private var shareButtonFrame = CGRect.zero
  @State private var challengeRowFrame = CGRect.zero
  /// The date the hub's rows are computed from. A change of day replaces it, so that a hub left
  /// open across midnight shows today's challenge, due counts, and streak.
  @State private var date = Date.now
  private var settings: Settings { Current.settings }

  var body: some View {
    let model = QuizHubModel(practice: Current.practice, level: level, at: date)
    let customStatus = tabScope == .custom ? CustomQuizStatus(custom: customQuiz, myVerbs: myVerbs, level: level) : nil

    GeometryReader { geometry in
      ScrollView {
        VStack(spacing: isLarge ? Layout.tripleDefaultSpacing * 2 : Layout.doubleDefaultSpacing) {
          scopeHero(customStatus: customStatus)

          VStack(spacing: Layout.doubleDefaultSpacing) {
            Picker(L.Quiz.scope, selection: $tabScope.animation(.snappy)) {
              ForEach(TabQuizScope.allCases, id: \.self) { scope in
                Text(scope.displayName)
                  .tag(scope)
              }
            }
            .pickerStyle(.segmented)
            .controlSize(isLarge ? .large : .regular)
            .accessibilityIdentifier("quiz_scope_picker")

            if let customStatus {
              customQuizSummary(canStart: customStatus.canStart)
            } else {
              sessionFacts
            }

            if tabScope == .myVerbs, !myVerbs.isEmpty {
              myVerbChips
            }

            startButton(customStatus: customStatus)

            if tabScope == .allVerbs, let best = model.levelBest {
              Label(L.PersonalBest.hubLine(best), systemImage: "star.fill")
                .font(isLarge ? .body : .subheadline)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("quiz_level_best")
            }
          }

          practiceSection(model)

          exercisesSection(model)

          if Current.gameCenter.isAuthenticated {
            // A flow, since the two German labels need more than an iPhone's line at large sizes.
            FlowLayout(spacing: Layout.defaultSpacing, centersRows: true) {
              leaderboardButton
              achievementsButton
            }
          }
        }
        .padding(.horizontal, Layout.doubleDefaultSpacing)
        .padding(.vertical, Layout.doubleDefaultSpacing)
        .frame(maxWidth: isLarge ? 680 : 560)
        .frame(maxWidth: .infinity, minHeight: geometry.size.height)
      }
      .scrollBounceBehavior(.basedOnSize)
    }
    // Midnight, and a change of time zone, which moves the day without changing the date.
    .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
      date = .now
    }
    .onChange(of: scenePhase) { _, newPhase in
      if newPhase == .active, !Current.practice.calendar.isDate(date, inSameDayAs: .now) {
        date = .now
      }
    }
  }

  private var myVerbs: [Verb] {
    Current.learnerVerbs.myVerbs
  }

  private var level: QuizLevel {
    settings.quizLevel
  }

  private var customQuiz: CustomQuiz {
    settings.customQuiz
  }

  // An iPad's start screen has room for a bigger composition, and at the iPhone's size it left
  // most of the screen empty.
  private var isLarge: Bool {
    sizeClass == .regular
  }

  private func startButton(customStatus: CustomQuizStatus?) -> some View {
    Button {
      switch tabScope {
      case .allVerbs:
        quiz.start()
      case .custom:
        quiz.start(scope: .custom(customQuiz, myVerbs: myVerbs))
      case .myVerbs:
        quiz.start(scope: .myVerbs(myVerbs))
      }
    } label: {
      Label(L.Quiz.start, systemImage: "play.fill")
        .symbolEffect(.pulse.byLayer, options: reduceMotion ? .nonRepeating : .repeating)
    }
    .funButton()
    // FunButton fixes its own font, so a scale is the way to enlarge it on an iPad.
    .scaleEffect(isLarge ? 1.4 : 1)
    .padding(.vertical, isLarge ? Layout.defaultSpacing : 0)
    .disabled(!canStart(customStatus: customStatus))
    .accessibilityHint(customStatus?.startHint ?? L.Accessibility.quizStartHint)
    .accessibilityIdentifier("quiz_start_button")
  }

  private func canStart(customStatus: CustomQuizStatus?) -> Bool {
    switch tabScope {
    case .allVerbs:
      return true
    case .custom:
      return customStatus?.canStart ?? false
    case .myVerbs:
      return !myVerbs.isEmpty
    }
  }

  /// How many questions, how long they take, and the level, which a tap changes here rather than
  /// in Settings.
  @ViewBuilder
  private var sessionFacts: some View {
    // A third of an iPhone's width truncated Elementary at large text sizes, where shrinking the
    // name to fit would undo the size the learner chose, so there the level takes its own row.
    if isLarge || dynamicTypeSize <= .large {
      HStack(alignment: .top, spacing: Layout.defaultSpacing) {
        questionCountTile
        sessionLengthTile
        levelMenu
      }
      // Equal heights when one label wraps to two lines.
      .fixedSize(horizontal: false, vertical: true)
      .transition(.opacity)
    } else {
      VStack(spacing: Layout.defaultSpacing) {
        HStack(alignment: .top, spacing: Layout.defaultSpacing) {
          questionCountTile
          sessionLengthTile
        }
        .fixedSize(horizontal: false, vertical: true)
        levelMenu
      }
      .transition(.opacity)
    }
  }

  private var questionCountTile: some View {
    QuizFactTile(systemImage: "list.number", value: "\(Quiz.questionCount)", label: L.Quiz.questionsLabel, isLarge: isLarge)
  }

  private var sessionLengthTile: some View {
    QuizFactTile(systemImage: "timer", value: L.Quiz.sessionMinutes, label: L.Quiz.minutesLabel, accessibilityLabel: L.Accessibility.quizSessionLength, isLarge: isLarge)
  }

  private var levelMenu: some View {
    Menu {
      Picker(L.Quiz.levelLabel, selection: Binding(get: { settings.quizLevel }, set: { settings.quizLevel = $0 })) {
        ForEach(QuizLevel.allCases, id: \.self) { quizLevel in
          Label(quizLevel.localizedName, systemImage: quizLevel.systemImage)
            .tag(quizLevel)
        }
      }
    } label: {
      QuizFactTile(systemImage: level.systemImage, value: level.localizedName, label: L.Quiz.levelLabel, showsMenuIndicator: true, isLarge: isLarge)
    }
    .buttonStyle(.plain)
    .accessibilityHint(L.Accessibility.quizLevelMenuHint)
    .accessibilityIdentifier("quiz_level_menu")
    .sensoryFeedback(.selection, trigger: settings.quizLevel)
  }

  /// A modest control below everything else, since the leaderboard is beside the point of
  /// practice, though one tap away.
  private var leaderboardButton: some View {
    Button {
      Current.gameCenter.showLeaderboard(level: level)
      Current.analytics.signal(name: .tapViewLeaderboard, parameters: [ParameterKey.source.rawValue: AnalyticsSource.tab.rawValue])
    } label: {
      Label(L.GameCenter.viewLeaderboard, systemImage: "trophy")
        .font(isLarge ? .body : .subheadline)
    }
    .buttonStyle(.bordered)
    .tint(.customYellow)
    .controlSize(isLarge ? .regular : .small)
    .accessibilityHint(L.Accessibility.leaderboardHint)
    .accessibilityIdentifier("quiz_leaderboard_button")
  }

  private var achievementsButton: some View {
    Button {
      Current.gameCenter.showAchievements()
      Current.analytics.signal(name: .tapViewAchievements, parameters: [ParameterKey.source.rawValue: AnalyticsSource.tab.rawValue])
    } label: {
      Label(L.GameCenter.viewAchievements, systemImage: "rosette")
        .font(isLarge ? .body : .subheadline)
    }
    .buttonStyle(.bordered)
    .tint(.customYellow)
    .controlSize(isLarge ? .regular : .small)
    .accessibilityHint(L.Accessibility.achievementsHint)
    .accessibilityIdentifier("quiz_achievements_button")
  }

  /// A big symbol for the chosen scope, its name, and a line saying what the quiz will ask about.
  private func scopeHero(customStatus: CustomQuizStatus?) -> some View {
    VStack(spacing: Layout.defaultSpacing) {
      Image(systemName: heroSymbol)
        .font(.system(size: isLarge ? 180 : 64, weight: .semibold))
        .foregroundStyle(
          LinearGradient(colors: [.customYellow, .customYellow.opacity(0.6)], startPoint: .top, endPoint: .bottom)
        )
        .contentTransition(.symbolEffect(.replace))
        .symbolEffect(.bounce, value: reduceMotion ? TabQuizScope.allVerbs : tabScope)
        .frame(height: isLarge ? 220 : 76)
        .accessibilityHidden(true)

      Text(heroTitle)
        .font(isLarge ? .largeTitle.bold() : .title.bold())
        .fontDesign(.serif)
        .foregroundStyle(.customForeground)
        .contentTransition(.opacity)

      Text(heroDescription(customStatus: customStatus))
        .font(isLarge ? .title3 : .subheadline)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityIdentifier("quiz_my_verbs_note")
    }
    .accessibilityElement(children: .combine)
  }

  private var heroSymbol: String {
    switch tabScope {
    case .allVerbs:
      return "books.vertical.fill"
    case .custom:
      return "slider.horizontal.3"
    case .myVerbs:
      return myVerbs.isEmpty ? "star" : "star.fill"
    }
  }

  private var heroTitle: String {
    switch tabScope {
    case .allVerbs:
      return L.VerbBrowse.verbCount(Verb.verbs.count)
    case .custom:
      return L.CustomQuiz.title
    case .myVerbs:
      return L.MyVerbs.title
    }
  }

  private func heroDescription(customStatus: CustomQuizStatus?) -> String {
    switch tabScope {
    case .allVerbs:
      return L.Quiz.allVerbsDescription
    case .custom:
      return customStatus?.description ?? L.CustomQuiz.description
    case .myVerbs:
      return myVerbs.isEmpty ? L.Quiz.myVerbsEmpty : L.Quiz.myVerbsCount(myVerbs.count)
    }
  }

  /// What a custom quiz will ask, and the way to change it, one tap from Start.
  private func customQuizSummary(canStart: Bool) -> some View {
    VStack(spacing: Layout.doubleDefaultSpacing) {
      if !customQuiz.isEmpty {
        CustomQuizSummaryCard(custom: customQuiz, level: level, byLevelLabel: L.CustomQuiz.byLevel, isLarge: isLarge)
          .accessibilityIdentifier("custom_quiz_summary")
      }

      HStack(spacing: Layout.defaultSpacing) {
        NavigationLink(value: CustomQuizDestination.editor) {
          Label(customQuiz.isEmpty ? L.CustomQuiz.choose : L.CustomQuiz.change, systemImage: "slider.horizontal.3")
            .font(isLarge ? .title3.bold() : .headline)
            .padding(.horizontal, Layout.defaultSpacing)
            .padding(.vertical, 4)
            .frame(maxHeight: .infinity)
        }
        .buttonStyle(.bordered)
        .tint(.customYellow)
        .accessibilityHint(L.Accessibility.customQuizEditHint)
        .accessibilityIdentifier("custom_quiz_choose_button")

        if canStart {
          practiceSetShareMenu
        }
      }
      // Equal heights, since a Menu's bordered label sits a little taller than a NavigationLink's.
      .fixedSize(horizontal: false, vertical: true)
    }
    .transition(.opacity)
    .fullScreenCover(isPresented: $isShowingQRCode) {
      PracticeSetQRView(practiceSet: sharedPracticeSet)
    }
  }

  /// The custom quiz as a practice set, for a teacher to hand a class.
  private var sharedPracticeSet: PracticeSet {
    PracticeSet(sharing: customQuiz, level: level, learnerVerbs: Current.learnerVerbs)
  }

  private var practiceSetShareMenu: some View {
    Menu {
      Section {
        Button {
          sharedPracticeSet.signalShare(method: PracticeSet.linkMethod)
          ShareSheet.present(
            text: sharedPracticeSet.shareText(lang: settings.conjugationgroupLang, levelFallback: level),
            title: L.PracticeSet.title,
            icon: UIImage(named: settings.appIcon.previewAssetName),
            anchorLabel: L.VerbView.share,
            anchorRect: shareButtonFrame == .zero ? nil : shareButtonFrame
          )
        } label: {
          Label(L.PracticeSet.shareLink, systemImage: "link")
        }
        .accessibilityIdentifier("practice_set_share_link")

        Button {
          sharedPracticeSet.signalShare(method: PracticeSet.qrCodeMethod)
          isShowingQRCode = true
        } label: {
          Label(L.PracticeSet.showQRCode, systemImage: "qrcode")
        }
        .accessibilityIdentifier("practice_set_show_qr_code")
      } header: {
        if let note = PracticeSet.starredVerbsNote(for: customQuiz, starredCount: Current.learnerVerbs.starredVerbs.count) {
          Text(note)
        }
      }
    } label: {
      Label(L.VerbView.share, systemImage: "square.and.arrow.up")
        .font(isLarge ? .title3.bold() : .headline)
        .padding(.horizontal, Layout.defaultSpacing)
        .padding(.vertical, 4)
        .frame(maxHeight: .infinity)
    }
    .buttonStyle(.bordered)
    .tint(.customYellow)
    .onGeometryChange(for: CGRect.self) { proxy in
      proxy.frame(in: .global)
    } action: { frame in
      shareButtonFrame = frame
    }
    .accessibilityHint(L.Accessibility.practiceSetShareHint)
    .accessibilityIdentifier("custom_quiz_share_button")
  }

  /// The daily session with its streak, Review and My Mistakes, each started directly or saying
  /// why there is nothing to ask, Mastery, and the last quiz's results.
  private func practiceSection(_ model: QuizHubModel) -> some View {
    VStack(alignment: .leading, spacing: Layout.defaultSpacing) {
      Text(L.PracticeSession.heading)
        .font(isLarge ? .title3.bold() : .headline)
        .foregroundStyle(.customForeground)
        .accessibilityAddTraits(.isHeader)

      QuizHubRow(
        title: L.DailySession.title,
        detail: model.streak.hubDetail,
        systemImage: model.dailySystemImage,
        identifier: "quiz_daily",
        hint: L.Accessibility.dailySessionStartHint,
        isLarge: isLarge
      ) {
        quiz.start(scope: .daily())
      }

      challengeRow(model)

      ForEach(model.recordRows, id: \.session) { row in
        QuizHubRow(
          title: row.session.title,
          detail: row.detail,
          systemImage: row.session.hubSystemImage,
          identifier: row.session.hubIdentifier,
          hint: row.session.hubHint,
          isLarge: isLarge,
          start: row.canStart ? { quiz.start(scope: .recordSession(row.session)) } : nil
        )
      }

      QuizHubRow(
        title: L.Mastery.title,
        detail: model.masteryDetail,
        systemImage: "circle.grid.3x3.fill",
        identifier: "quiz_mastery",
        hint: L.Accessibility.masteryHubHint,
        isLarge: isLarge,
        trailingSystemImage: "chevron.right.circle.fill"
      ) {
        navigationPath.append(MasteryDestination())
      }

      if let lastResult = model.lastResult {
        LastQuizResultRow(result: lastResult, daysAgo: model.lastResultDaysAgo, isLarge: isLarge)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  /// Today's challenge at the learner's level, which starts it, or, once it is taken, shows its
  /// result and shares it. The tap finds the day again, since the row may have been drawn before
  /// midnight.
  private func challengeRow(_ model: QuizHubModel) -> some View {
    let result = model.challengeResult
    return QuizHubRow(
      title: L.DailyChallenge.title,
      detail: model.challengeDetail,
      accessibilityDetail: result.map { L.DailyChallenge.doneToday($0.spokenSummary) },
      outcomes: result?.outcomes,
      systemImage: result == nil ? "flag.2.crossed" : "flag.2.crossed.fill",
      identifier: result == nil ? "quiz_challenge" : "quiz_challenge_share",
      hint: result == nil ? L.Accessibility.dailyChallengeStartHint : L.Accessibility.dailyChallengeShareHint,
      isLarge: isLarge,
      trailingSystemImage: result == nil ? "play.circle.fill" : "arrowshape.turn.up.right.circle.fill"
    ) {
      let key = DailyChallenge.Key(date: .now, level: level)
      if let result = Current.practice.challengeResult(for: key) {
        result.share(anchorRect: challengeRowFrame)
      } else {
        quiz.start(scope: .challenge(key))
      }
    }
    .onGeometryChange(for: CGRect.self) { proxy in
      proxy.frame(in: .global)
    } action: { frame in
      challengeRowFrame = frame
    }
  }

  /// Ways to practice beside the quiz: Verb Essentials, the ablaut groups' practice, which opens a
  /// list of the groups, Name the Conjugation, Sentences, and the Speed Round.
  private func exercisesSection(_ model: QuizHubModel) -> some View {
    VStack(alignment: .leading, spacing: Layout.defaultSpacing) {
      Text(L.Quiz.exercises)
        .font(isLarge ? .title3.bold() : .headline)
        .foregroundStyle(.customForeground)
        .accessibilityAddTraits(.isHeader)

      QuizHubRow(
        title: L.VerbEssentials.title,
        detail: L.VerbEssentials.description,
        systemImage: "square.3.layers.3d",
        identifier: "quiz_verb_essentials",
        hint: L.Accessibility.verbEssentialsStartHint,
        isLarge: isLarge
      ) {
        quiz.start(scope: .verbEssentials())
      }

      QuizHubRow(
        title: L.AblautPractice.title,
        detail: L.AblautPractice.hubDescription,
        systemImage: "waveform.path",
        identifier: "quiz_ablaut_practice",
        hint: L.Accessibility.ablautPracticeHubHint,
        isLarge: isLarge,
        trailingSystemImage: "chevron.right.circle.fill"
      ) {
        navigationPath.append(AblautPracticeDestination())
      }

      QuizHubRow(
        title: L.Recognition.title,
        detail: L.Recognition.description,
        systemImage: "text.magnifyingglass",
        identifier: "quiz_recognition",
        hint: L.Accessibility.recognitionStartHint,
        isLarge: isLarge
      ) {
        quiz.start(scope: .recognition())
      }

      QuizHubRow(
        title: L.Sentences.title,
        detail: model.sentencesDetail,
        systemImage: "text.insert",
        identifier: "quiz_sentences",
        hint: L.Accessibility.sentencesStartHint,
        isLarge: isLarge,
        start: model.hasSentences ? { quiz.start(scope: .sentences()) } : nil
      )

      QuizHubRow(
        title: L.SpeedRound.title,
        detail: model.speedRoundDetail,
        systemImage: "bolt.fill",
        identifier: "quiz_speed_round",
        hint: L.Accessibility.speedRoundStartHint,
        isLarge: isLarge,
        start: model.opensSpeedRound ? { quiz.start(scope: .speedRound()) } : nil
      )
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private static let chipLimit = 12

  /// The verbs a My Verbs quiz will ask about, so the learner sees the list before starting.
  private var myVerbChips: some View {
    let shown = myVerbs.prefix(Self.chipLimit)
    let hiddenCount = myVerbs.count - shown.count
    return FlowLayout(spacing: Layout.defaultSpacing, centersRows: true) {
      ForEach(Array(shown)) { verb in
        Text(verbatim: verb.infinitiv.inUserRegion)
          .font(isLarge ? .title3 : .subheadline)
          .foregroundStyle(.customYellow)
          .padding(.horizontal, 10)
          .padding(.vertical, 6)
          .background(Color.customYellow.opacity(0.08), in: Capsule())
          .germanPronunciation()
      }
      if hiddenCount > 0 {
        Text(L.Quiz.moreVerbs(hiddenCount))
          .font(.subheadline)
          .foregroundStyle(.secondary)
          .padding(.vertical, 6)
      }
    }
    .frame(maxWidth: .infinity)
    .transition(.opacity.combined(with: .move(edge: .bottom)))
    .accessibilityIdentifier("quiz_my_verbs_chips")
  }
}

// Semantic ordering: the picker's segments, the default first.
/// What the Quiz tab's picker offers. A quiz over one verb starts from that verb's page instead.
enum TabQuizScope: CaseIterable {
  case allVerbs
  case myVerbs
  case custom

  var displayName: String {
    switch self {
    case .allVerbs:
      return L.Quiz.allVerbs
    case .custom:
      return L.CustomQuiz.segment
    case .myVerbs:
      return L.MyVerbs.title
    }
  }
}

private extension View {
  /// The hub's card: a yellow wash, a 16-point corner, and a faint yellow rim, which a fact tile,
  /// a row, and the last result share.
  func hubCard() -> some View {
    modifier(HubCard())
  }
}

private struct HubCard: ViewModifier {
  private let shape = RoundedRectangle(cornerRadius: 16)

  func body(content: Content) -> some View {
    content
      .background(Color.customYellow.opacity(0.06), in: shape)
      .overlay {
        shape
          .strokeBorder(Color.customYellow.opacity(0.25), lineWidth: 1)
      }
      .contentShape(shape)
  }
}

/// One fact about the quiz about to start: a yellow symbol, a value, and what the value is.
private struct QuizFactTile: View {
  let systemImage: String
  let value: String
  let label: String
  var accessibilityLabel: String?
  /// The level's tile is a menu, and its chevron says so.
  var showsMenuIndicator = false
  var isLarge = false

  var body: some View {
    VStack(spacing: 6) {
      Image(systemName: systemImage)
        .font(isLarge ? .system(size: 48) : .title)
        .foregroundStyle(.customYellow)
        .contentTransition(.symbolEffect(.replace))
        .frame(height: isLarge ? 64 : 36)
        .accessibilityHidden(true)
      HStack(spacing: 3) {
        Text(verbatim: value)
          .lineLimit(1)
          .minimumScaleFactor(0.7)
        if showsMenuIndicator {
          Image(systemName: "chevron.up.chevron.down")
            .font(isLarge ? .subheadline.bold() : .caption2.bold())
            .foregroundStyle(.customYellow)
            .accessibilityHidden(true)
        }
      }
      .font(isLarge ? .title2.bold() : .headline)
      .foregroundStyle(.customForeground)
      // Color.secondary, not .secondary, which inside a Menu takes the app's red tint.
      Text(label)
        .font(isLarge ? .subheadline : .caption)
        .foregroundStyle(Color.secondary)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
      Spacer(minLength: 0)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .padding(.vertical, isLarge ? Layout.doubleDefaultSpacing : Layout.defaultSpacing * 1.5)
    .padding(.horizontal, Layout.defaultSpacing)
    .hubCard()
    .accessibilityElement(children: .combine)
    .modifier(OptionalAccessibilityLabel(label: accessibilityLabel))
  }
}

private struct OptionalAccessibilityLabel: ViewModifier {
  let label: String?

  func body(content: Content) -> some View {
    if let label {
      content.accessibilityLabel(label)
    } else {
      content
    }
  }
}

/// The last quiz's results, kept on the device: what was quizzed, at which level, how it went, and
/// when.
private struct LastQuizResultRow: View {
  let result: LastQuizResult
  /// Whole days since the quiz, from `QuizHubModel`.
  let daysAgo: Int?
  var isLarge = false

  var body: some View {
    HStack(spacing: Layout.doubleDefaultSpacing) {
      Image(systemName: "flag.checkered")
        .font(isLarge ? .largeTitle : .title2)
        .foregroundStyle(.customYellow)
        .frame(width: isLarge ? 56 : 36)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 2) {
        Text(L.Quiz.lastQuiz)
          .font(isLarge ? .title3.bold() : .headline)
          .foregroundStyle(.customForeground)
        Text(verbatim: subjectLine)
          .font(isLarge ? .body : .subheadline)
          .foregroundStyle(.customForeground)
          .germanPronunciation(forReal: result.kind == .verbPage)
          .fixedSize(horizontal: false, vertical: true)
        Text(verbatim: resultLine)
          .font((isLarge ? Font.body : .subheadline).monospacedDigit())
          .foregroundStyle(Color.secondary)
          .fixedSize(horizontal: false, vertical: true)
      }

      Spacer(minLength: 0)
    }
    .padding(Layout.doubleDefaultSpacing)
    .frame(maxWidth: .infinity, alignment: .leading)
    .hubCard()
    .accessibilityElement(children: .combine)
    .accessibilityIdentifier("quiz_last_result")
  }

  /// "All Verbs · Elementary · today"
  private var subjectLine: String {
    let relativeDay = daysAgo.map { Self.relativeDayFormatter.localizedString(from: DateComponents(day: -$0)) }
    return [result.title, result.level?.localizedName, relativeDay].compactMap { $0 }.joined(separator: " · ")
  }

  /// "Correct: 8 / 10 · Score: 85", with a second try's count when there was one.
  private var resultLine: String {
    var parts = ["\(L.Quiz.correct) \(result.correctCount) / \(result.questionCount)"]
    if result.secondAttemptCount > 0 {
      parts.append("\(L.Quiz.secondTry) \(result.secondAttemptCount)")
    }
    // A Speed Round counts right answers and scores no points.
    if result.kind != .speedRound {
      parts.append("\(L.Quiz.score) \(result.score)")
    }
    return parts.joined(separator: " · ")
  }

  private static let relativeDayFormatter: RelativeDateTimeFormatter = {
    let formatter = RelativeDateTimeFormatter()
    formatter.dateTimeStyle = .named
    formatter.unitsStyle = .full
    // The app's language, which can differ from the region's.
    formatter.locale = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
    return formatter
  }()
}

/// A row of the Quiz tab's hub: a button that starts a session while it has questions, and
/// otherwise a line saying why it has none.
private struct QuizHubRow: View {
  let title: String
  let detail: String
  /// What VoiceOver reads in the detail's place, such as a sentence for a challenge's dots.
  var accessibilityDetail: String?
  /// A taken challenge's dots, under the detail.
  var outcomes: [DailyChallenge.Outcome]?
  let systemImage: String
  /// Ends in `_button` while the row starts something, and in `_empty` otherwise.
  let identifier: String
  let hint: String
  var isLarge = false
  /// A row that opens a page rather than starting a session shows a chevron.
  var trailingSystemImage = "play.circle.fill"
  /// Nil for a row with nothing to start.
  let start: (() -> Void)?

  var body: some View {
    if let start {
      Button(action: start) {
        content
      }
      .buttonStyle(.plain)
      .accessibilityHint(hint)
      .accessibilityIdentifier("\(identifier)_button")
    } else {
      content
        .accessibilityIdentifier("\(identifier)_empty")
    }
  }

  private var content: some View {
    HStack(spacing: Layout.doubleDefaultSpacing) {
      Image(systemName: systemImage)
        .font(isLarge ? .largeTitle : .title2)
        .foregroundStyle(.customYellow)
        .frame(width: isLarge ? 56 : 36)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 2) {
        Text(title)
          .font(isLarge ? .title3.bold() : .headline)
          .foregroundStyle(.customForeground)
        // Color.secondary, not .secondary, which inside a Button takes the app's red tint.
        Text(detail)
          .font(isLarge ? .body : .subheadline)
          .foregroundStyle(Color.secondary)
          .fixedSize(horizontal: false, vertical: true)
          .accessibilityLabel(accessibilityDetail ?? detail)
        if let outcomes {
          ChallengeDots(outcomes: outcomes, size: isLarge ? 16 : 12)
            .padding(.top, 4)
            .accessibilityHidden(true)
        }
      }

      Spacer(minLength: 0)

      if start != nil {
        Image(systemName: trailingSystemImage)
          .font(isLarge ? .largeTitle : .title)
          .foregroundStyle(.customYellow)
          .accessibilityHidden(true)
      }
    }
    .padding(Layout.doubleDefaultSpacing)
    .frame(maxWidth: .infinity, alignment: .leading)
    .hubCard()
    .accessibilityElement(children: .combine)
  }
}

/// What a record session's row on the hub shows and is called.
private extension QuizRecordSession {
  var hubHint: String {
    switch self {
    case .mistakes:
      return L.Accessibility.mistakesStartHint
    case .review:
      return L.Accessibility.reviewStartHint
    }
  }

  var hubSystemImage: String {
    switch self {
    case .mistakes:
      return "arrow.uturn.backward.circle"
    case .review:
      return "clock.arrow.circlepath"
    }
  }

  var hubIdentifier: String {
    switch self {
    case .mistakes:
      return "quiz_mistakes"
    case .review:
      return "quiz_review"
    }
  }
}
