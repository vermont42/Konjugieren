// Copyright © 2026 Josh Adams. All rights reserved.

import ActivityKit
import Foundation
import TipKit
import UIKit

@MainActor
@Observable
class Quiz {
  /// The questions of a session's first round, and of each Ten More after it.
  static let questionCount = 10
  static let pointsPerCorrect = 10
  /// A right second attempt, and a right re-ask, earn half.
  static let pointsPerSecondAttempt = pointsPerCorrect / 2
  /// A missed question returns once, after this many others, or before the results if fewer
  /// remain.
  static let reaskGap = 3

  private(set) var isInProgress = false
  var shouldShowResults = false
  private(set) var currentIndex = 0
  /// Whole seconds the clock has run, read from `now` rather than counted in ticks, so that a
  /// tick the run loop delays or drops loses no time. A Speed Round's stops at its minute.
  private(set) var elapsedSeconds = 0
  /// How many rounds the session has begun: 1 at the start, and one more for each Ten More.
  private(set) var roundCount = 0

  /// The correction of a wrong answer, which holds the quiz on its question, with the clock
  /// stopped, until `continueAfterCorrection()`. A right answer advances at once.
  private(set) var correction: QuizCorrection?
  /// True once a choice question is answered, right or wrong: its reason stays on screen, with the
  /// clock stopped, until `continueAfterCorrection()`, since a choice of two can be a lucky guess
  /// and the reason is the lesson (Josh, 2026-11-15).
  private(set) var isHoldingChoice = false

  /// Whether the quiz waits on its question for Continue.
  var isHeld: Bool {
    correction != nil || isHoldingChoice
  }
  /// The conjugation's own spelling of the last answer, when that answer was right but written
  /// another way, such as with a digraph for an umlaut.
  private(set) var lastPreferredSpelling: String?
  /// A Speed Round's last question when it was missed, whose right answer the next question shows,
  /// since the round does not stop for a correction (Josh, 2026-11-15).
  private(set) var speedRoundMiss: QuizItem?
  /// The best a Speed Round had to beat, read as it finished. Nil when there was none.
  private(set) var speedRoundPreviousBest: Int?
  /// Whether the finished Speed Round set a new personal best.
  private(set) var isNewSpeedRoundBest = false
  /// The streak a finished daily session left, which its results show. Nil for any other quiz.
  private(set) var dailyStreakStatus: DailyStreak.Status?
  /// The best at its level that a ranked session's first round had to beat, read as the round
  /// finished. Nil when there was none, or the session is not ranked.
  private(set) var levelPreviousBest: Int?
  /// Whether a ranked session's first round set a new best at its level.
  private(set) var isNewLevelBest = false
  /// A finished challenge's result, which its results show and share. Nil for any other quiz.
  private(set) var challengeResult: DailyChallengeResult?

  /// Whether the results show the level's best: a ranked session's first round only, since Ten
  /// More's results show more than the ten questions the best measures.
  var showsLevelBest: Bool {
    isNewLevelBest || levelPreviousBest != nil
  }

  /// The seconds a Speed Round has left.
  var speedRoundSecondsLeft: Int {
    max(SpeedRound.duration - elapsedSeconds, 0)
  }

  private(set) var questions: [QuizItem] = []
  private(set) var scope = QuizScope.allVerbs

  /// The questions the session's rounds have asked, re-asks not included: 10, then 20 after Ten
  /// More, or 3 on a verb's page. A Review of four due items asks four.
  var questionCount: Int {
    questions.filter { !$0.isReask }.count
  }

  var score: Int {
    questions.reduce(0) { $0 + $1.points }
  }

  /// The most `score` could be, were every question and re-ask right on the first attempt.
  var maximumScore: Int {
    questions.reduce(0) { $0 + $1.maximumPoints }
  }

  /// The score of the first round's questions, re-asks not counted, which is what a ranked
  /// session posts.
  var firstRoundScore: Int {
    questions.filter { !$0.isReask }.prefix(scope.questionCount).reduce(0) { $0 + $1.points }
  }

  /// Right on the first attempt, re-asks not included. A right second attempt is counted apart,
  /// in `secondAttemptCount`.
  var correctCount: Int {
    questions.filter { !$0.isReask && $0.state == .correct }.count
  }

  var secondAttemptCount: Int {
    questions.filter { !$0.isReask && $0.state == .correctOnSecondAttempt }.count
  }

  var reaskCount: Int {
    questions.filter(\.isReask).count
  }

  var reaskCorrectCount: Int {
    questions.filter { $0.isReask && $0.isCorrect == true }.count
  }

  /// Whether the results offer Ten More. A verb page's three questions do not continue, a Review
  /// or My Mistakes session continues only while the record has items it has not asked, and a
  /// quiz drawn from its pool only while the scope has a question the session has not asked.
  var canContinue: Bool {
    guard scope.continues else {
      return false
    }
    if let session = scope.recordSession {
      let asked = asked.itemKeys
      return session.items(from: Current.practice, at: now()).contains { $0.isAskable && !asked.contains($0.key) }
    }
    return !scope.drawsFromPool || scope.asksAnything(level: level, excluding: asked.questionKeys)
  }

  /// What a session's rounds have asked, which Ten More reads, each kind of key in a set of its
  /// own so that a draw cannot mistake one kind for another.
  private struct Asked {
    /// The record's items, which a record session's or Verb Essentials' Ten More skips, and which a
    /// default quiz's Ten More does not ask again as due items. A choice exercises none.
    var itemKeys: Set<String> = []
    /// The sentences of Sentences.
    var sentenceIDs: Set<String> = []
    /// The choice questions of a default quiz.
    var choiceIDs: Set<String> = []
    /// Every question, the choices' included, which a draw from a pool does not draw again.
    var questionKeys: Set<QuizQuestionKey> = []

    static let nothing = Asked()

    init() {}

    init(_ questions: [QuizItem]) {
      for question in questions {
        questionKeys.insert(question.questionKey)
        switch question.prompt {
        case .choice(let choice):
          choiceIDs.insert(choice.question.id)
          continue
        case .sentence(let sentence):
          sentenceIDs.insert(sentence.id)
        case .conjugation, .recognition:
          break
        }
        itemKeys.insert(PracticeItem.exercised(by: question.conjugationgroup, of: question.verb, readingIndex: question.readingIndex).key)
      }
    }
  }

  private var asked: Asked {
    Asked(questions)
  }

  /// Refreshes the clock's display. It keeps no time: `clockStartedAt` and
  /// `timeBeforeClockStarted` do.
  private var timer: Timer?
  /// When the clock last started, or nil while it is stopped.
  private var clockStartedAt: Date?
  /// The time the clock ran before it last started.
  private var timeBeforeClockStarted: TimeInterval = 0
  private(set) var level: QuizLevel = Settings.quizLevelDefault
  private let timerInterval: TimeInterval
  private var randomSource: AnyRandomNumberGenerator
  /// The clock the quiz reads and writes the practice record by, which tests set to other days.
  private let now: () -> Date
  private var liveActivity: LiveActivity<QuizActivityAttributes>?
  /// The one quiz whose Live Activity shows, since a quiz in a sheet can run over the Quiz tab's,
  /// and two activities on the Lock Screen would not say which quiz each one is. A quiz holds the
  /// place whether or not ActivityKit grants it an activity, so that the rule does not depend on
  /// what the system allows. Weak, so that a quiz released while holding it frees it.
  private static weak var liveActivityHolder: Quiz?

  var holdsLiveActivity: Bool {
    Quiz.liveActivityHolder === self
  }
  private var startDate: Date
  /// Names this quiz's entry in `QuizAbandonment`, since a quiz in a sheet can run beside the
  /// Quiz tab's.
  private let abandonmentID = UUID().uuidString

  var currentQuestion: QuizItem? {
    guard isInProgress, currentIndex < questions.count else {
      return nil
    }
    return questions[currentIndex]
  }

  /// True after a slip, while the question waits for its one more attempt.
  var isAwaitingSecondAttempt: Bool {
    currentQuestion?.isAwaitingSecondAttempt ?? false
  }

  var progressText: String {
    "\(currentIndex + 1) / \(questions.count)"
  }

  var elapsedText: String {
    TimeFormatter.formatIntTime(elapsedSeconds)
  }

  /// Nil while the quiz clock is hidden, so that the Live Activity shows no time either.
  var elapsedTimeLiveActivity: String? {
    guard Current.settings.quizClock == .show else {
      return nil
    }
    return TimeFormatter.formatMinutesSeconds(elapsedSeconds)
  }

  /// `timerInterval` is how often the clock's display is refreshed, which is finer than a second
  /// so that a Speed Round ends close to its deadline.
  init(timerInterval: TimeInterval = 0.25, randomSource: any RandomNumberGenerator = SystemRandomNumberGenerator(), now: @escaping () -> Date = Date.init) {
    self.timerInterval = timerInterval
    self.randomSource = AnyRandomNumberGenerator(randomSource)
    self.now = now
    startDate = now()
  }

  /// Starts no challenge already taken, since a challenge is taken once (Josh, 2026-11-15).
  func start(scope: QuizScope = .allVerbs) {
    if let challenge = scope.challenge, Current.practice.challengeResult(for: challenge) != nil {
      return
    }
    self.scope = scope
    level = scope.level ?? Current.settings.quizLevel
    questions = generateQuestions(forTenMore: false)
    guard !questions.isEmpty else {
      return
    }
    resetProgressState()
    roundCount = 1
    startDate = now()
    isInProgress = true
    shouldShowResults = false
    startTimer()
    startLiveActivity()
    recordProgress()
    Current.soundPlayer.play(Sound.randomGun)
    HapticPlayer.playMediumImpact()
    var parameters = [
      ParameterKey.level.rawValue: level.rawValue,
      ParameterKey.source.rawValue: scope.source.rawValue
    ]
    if let collection = scope.collection?.signalValue(for: .startQuiz, source: scope.source) {
      parameters[ParameterKey.collection.rawValue] = collection
    }
    if let custom = scope.custom {
      parameters[ParameterKey.customChoice.rawValue] = custom.choiceParameter
    }
    Current.analytics.signal(name: .startQuiz, parameters: parameters)
    announceQuestion()
  }

  /// Ten More: another round in the same session, offered by the results. The score, the clock,
  /// and the questions so far carry on, and the new questions are a fresh draw, so that every
  /// round has the default quiz's mix of verbs. It asks none of the session's questions while
  /// the scope has others, and fewer than ten when it has fewer left.
  func continueSession() {
    guard shouldShowResults, !isInProgress, canContinue else {
      return
    }
    let more = generateQuestions(forTenMore: true)
    guard !more.isEmpty else {
      return
    }
    questions += more
    roundCount += 1
    levelPreviousBest = nil
    isNewLevelBest = false
    correction = nil
    isHoldingChoice = false
    lastPreferredSpelling = nil
    isInProgress = true
    shouldShowResults = false
    startTimer()
    startLiveActivity()
    recordProgress()
    Current.soundPlayer.play(Sound.randomGun)
    HapticPlayer.playMediumImpact()
    announceQuestion()
  }

  // The first quiz to take the place keeps it, so a quiz in a sheet over a quiz in progress has
  // none.
  private func startLiveActivity() {
    guard scope.showsLiveActivity, Quiz.liveActivityHolder == nil else {
      return
    }
    Quiz.liveActivityHolder = self
    liveActivity = Current.liveActivities.start(
      attributes: QuizActivityAttributes(level: level.localizedName),
      initialState: makeContentState(isFinished: false)
    )
  }

  private func endLiveActivity(isFinished: Bool) {
    if holdsLiveActivity {
      Quiz.liveActivityHolder = nil
    }
    if let liveActivity {
      Current.liveActivities.end(liveActivity, finalState: makeContentState(isFinished: isFinished))
      self.liveActivity = nil
    }
  }

  func submitAnswer(_ answer: String) {
    guard isInProgress, !isHeld, currentIndex < questions.count, questions[currentIndex].takesTypedAnswer else {
      return
    }
    if scope.isSpeedRound {
      submitSpeedRoundAnswer(answer)
      return
    }

    let isCorrect = questions[currentIndex].accepts(answer)
    let isSecondAttempt = questions[currentIndex].isAwaitingSecondAttempt

    // A question gets one more attempt at most, whether a diagnosis or a slip earned it, so a
    // second wrong answer goes to the correction. A diagnosis comes first, since naming the
    // error says more than "almost".
    let diagnosis = isCorrect ? nil : questions[currentIndex].diagnosis(of: answer)
    if !isCorrect, !isSecondAttempt, diagnosis != nil || questions[currentIndex].isSlip(answer) {
      questions[currentIndex].firstAttempt = answer
      questions[currentIndex].firstAttemptDiagnosis = diagnosis
      recordChallengeProgress()
      awaitSecondAttempt(prompt: questions[currentIndex].secondAttemptPrompt)
      return
    }

    questions[currentIndex].userAnswer = answer
    questions[currentIndex].isCorrect = isCorrect
    recordPractice(of: questions[currentIndex])
    recordChallengeProgress()

    if isCorrect {
      acceptAnswer(preferredSpelling: questions[currentIndex].preferredSpelling(of: answer))
    } else {
      let question = questions[currentIndex]
      holdCorrection { willBeReasked in
        QuizCorrection(
          willBeReasked: willBeReasked,
          difference: question.difference(from: answer),
          diagnosis: diagnosis,
          errorContext: question.errorContext(userAnswer: answer)
        )
      }
      QuizErrorHistory.record(
        QuizErrorRecord(
          infinitiv: question.verb.infinitiv,
          conjugationgroupKey: question.conjugationgroup.englishDisplayName,
          familyDescription: question.verb.family.displayName,
          userAnswer: answer,
          correctAnswer: question.correctAnswer,
          timestamp: now()
        ),
        getterSetter: Current.getterSetter
      )
    }
  }

  /// A Name the Conjugation answer. An answer with any part right
  /// earns one more try at half points, its line saying which parts to check; otherwise it goes to
  /// the correction, which lists every right answer. Recognizing fuhr is not evidence of producing
  /// it, so the answer moves neither the practice record nor `QuizErrorHistory`, whose misses the
  /// Tutor reads as production errors (Josh, 2026-11-15).
  func submitRecognition(_ answer: RecognitionAnswer) {
    guard isInProgress, !isHeld, currentIndex < questions.count, let recognition = questions[currentIndex].recognition else {
      return
    }
    let grade = recognition.grade(answer)
    let summary = answer.summary(lang: Current.settings.conjugationgroupLang)

    if grade.earnsSecondAttempt, !questions[currentIndex].isAwaitingSecondAttempt {
      questions[currentIndex].firstAttempt = summary
      questions[currentIndex].firstAttemptRecognition = grade
      awaitSecondAttempt(prompt: questions[currentIndex].secondAttemptPrompt)
      return
    }

    questions[currentIndex].userAnswer = summary
    questions[currentIndex].isCorrect = grade.isCorrect
    if grade.isCorrect {
      acceptAnswer(preferredSpelling: recognition.preferredSpelling(of: answer.infinitiv))
    } else {
      let question = questions[currentIndex]
      holdCorrection { willBeReasked in
        QuizCorrection(
          willBeReasked: willBeReasked,
          difference: AnswerDifference.between(given: AnswerSpelling.normalized(answer.infinitiv), expected: recognition.nearestInfinitive(to: answer.infinitiv)),
          diagnosis: nil,
          errorContext: question.errorContext(userAnswer: summary),
          recognitionAnswer: answer,
          recognitionGrade: grade
        )
      }
    }
  }

  /// A choice question's answer, which holds the card with its
  /// reason whether right or wrong. A choice of two is not given a second attempt or a re-ask,
  /// since the learner would then know the answer. Choosing a sentence is not evidence of
  /// producing its conjugation, so the choice moves neither the practice record nor
  /// `QuizErrorHistory`, as with Name the Conjugation.
  func submitChoice(_ index: Int) {
    guard isInProgress, !isHeld, currentIndex < questions.count, let choice = questions[currentIndex].choice, choice.options.indices.contains(index) else {
      return
    }
    let isCorrect = index == choice.rightIndex
    questions[currentIndex].chosenOption = index
    questions[currentIndex].userAnswer = choice.options[index].answer
    questions[currentIndex].isCorrect = isCorrect
    lastPreferredSpelling = nil
    stopTimer()
    isHoldingChoice = true
    if isCorrect {
      Current.soundPlayer.play(.chime)
      HapticPlayer.playSuccess()
    } else {
      Current.soundPlayer.play(.buzz)
      HapticPlayer.playError()
    }
    announceChoice(choice, isCorrect: isCorrect)
  }

  /// A Speed Round's answer, which never holds the round: no second attempt, no correction, no
  /// re-ask, and nothing recorded. A miss's right answer rides on the next question.
  private func submitSpeedRoundAnswer(_ answer: String) {
    let isCorrect = questions[currentIndex].accepts(answer)
    questions[currentIndex].userAnswer = answer
    questions[currentIndex].isCorrect = isCorrect
    if isCorrect {
      speedRoundMiss = nil
      acceptAnswer(preferredSpelling: questions[currentIndex].preferredSpelling(of: answer))
    } else {
      let question = questions[currentIndex]
      speedRoundMiss = question
      lastPreferredSpelling = nil
      Current.soundPlayer.play(.buzz)
      HapticPlayer.playError()
      announceSpeedRoundMiss(question)
      advance()
    }
  }

  private func awaitSecondAttempt(prompt: String) {
    lastPreferredSpelling = nil
    Current.soundPlayer.play(.pop)
    HapticPlayer.playImpact(.light)
    announceSecondAttempt(prompt)
  }

  private func acceptAnswer(preferredSpelling: String?) {
    lastPreferredSpelling = preferredSpelling
    Current.soundPlayer.play(.chime)
    HapticPlayer.playSuccess()
    announceCorrectAnswer(preferredSpelling: preferredSpelling)
    advance()
  }

  /// Stops the clock on a wrong final answer, schedules its re-ask, and holds its correction.
  private func holdCorrection(_ makeCorrection: (_ willBeReasked: Bool) -> QuizCorrection) {
    let question = questions[currentIndex]
    lastPreferredSpelling = nil
    stopTimer()
    // A re-ask is not asked a third time, whatever its answer, so that one stubborn question
    // cannot fill a ten-question round, as Josh decided.
    let willBeReasked = !question.isReask && scope.reasks
    if willBeReasked {
      let placement = Self.reaskPlacement(of: currentIndex, in: questions)
      questions.insert(question.reasked(stepID: placement.stepID), at: placement.position)
    }
    correction = makeCorrection(willBeReasked)
    Current.soundPlayer.play(.buzz)
    HapticPlayer.playError()
  }

  /// Each final answer goes into the practice record as it is given, so that a quiz quit after
  /// six questions has still practiced six. How the answer was reached decides what it records
  /// (`QuizItem.practiceAnswer`): a slip's right repair may raise the item, since one letter
  /// stood between the learner and the conjugation, but a diagnosis's repair counts as wrong,
  /// since the learner was told what kind of error it was.
  private func recordPractice(of question: QuizItem) {
    guard let answer = question.practiceAnswer else {
      return
    }
    Current.practice.recordAnswer(
      verb: question.verb,
      conjugationgroup: question.conjugationgroup,
      readingIndex: question.readingIndex,
      answer: answer,
      at: now()
    )
  }

  /// A challenge is taken from its first answer, a first attempt that earns a second included,
  /// since the learner has seen how it went. Its result is kept at every answer, with the
  /// questions not yet answered counted wrong, so that a quit, or a launch after the app was left
  /// during it, finds it taken (Josh, 2026-11-27).
  private func recordChallengeProgress() {
    guard let challenge = scope.challenge else {
      return
    }
    Current.practice.recordChallenge(DailyChallengeResult(key: challenge, questions: questions))
  }

  /// Leaves a held correction for the next question, or for the results after the last.
  func continueAfterCorrection() {
    guard isInProgress, isHeld else {
      return
    }
    correction = nil
    isHoldingChoice = false
    advance()
    if isInProgress {
      startTimer()
    }
  }

  private func advance() {
    currentIndex += 1
    // A Speed Round draws its next batch as it reaches the last question of this one.
    if scope.isSpeedRound, currentIndex >= questions.count - 1 {
      questions += generateQuestions(forTenMore: false)
    }

    if let liveActivity {
      Current.liveActivities.update(liveActivity, state: makeContentState(isFinished: false))
    }

    if currentIndex >= questions.count {
      if scope.isSpeedRound {
        finishSpeedRound()
      } else {
        finishQuiz()
      }
    } else {
      recordProgress()
      announceQuestion()
    }
  }

  /// The question reached, re-asks not counted, which `quitQuiz` and `abandonQuiz` send. A re-ask
  /// is inserted only after a wrong answer, so a position that counted re-asks would tell how many
  /// answers were wrong, and no signal carries accuracy.
  private var questionReached: Int {
    questions.prefix(currentIndex + 1).filter { !$0.isReask }.count
  }

  func quit() {
    let questionNumber = questionReached
    let signals = signalsThisRound
    let duration = now().timeIntervalSince(startDate)
    stopTimer()
    QuizAbandonment.clear(id: abandonmentID, getterSetter: Current.getterSetter)
    isInProgress = false
    endLiveActivity(isFinished: false)
    resetProgressState()
    questions = []
    Current.soundPlayer.play(Sound.randomSadTrombone)
    var parameters = [
      ParameterKey.duration.rawValue: AnalyticsBand.quizDuration(duration),
      ParameterKey.level.rawValue: level.rawValue,
      ParameterKey.source.rawValue: scope.source.rawValue
    ]
    if scope.sendsQuestionCounts {
      parameters[ParameterKey.questionNumber.rawValue] = "\(questionNumber)"
    }
    if signals {
      Current.analytics.signal(name: .quitQuiz, parameters: parameters)
    }
    // The answers given before quitting are in the record already, and so is a challenge's result.
    Current.reportAchievements()
  }

  private var signalsThisRound: Bool {
    roundCount == 1 || scope.signalsLaterRounds
  }

  /// Where the quiz has reached, for the next launch to report should the app be left during it.
  private func recordProgress() {
    guard signalsThisRound else {
      return
    }
    QuizAbandonment.record(
      QuizAbandonment.Entry(level: level.rawValue, source: scope.source.rawValue, questionNumber: scope.sendsQuestionCounts ? questionReached : nil),
      id: abandonmentID,
      getterSetter: Current.getterSetter
    )
  }

  private func resetProgressState() {
    currentIndex = 0
    roundCount = 0
    elapsedSeconds = 0
    clockStartedAt = nil
    timeBeforeClockStarted = 0
    correction = nil
    isHoldingChoice = false
    lastPreferredSpelling = nil
    speedRoundMiss = nil
    speedRoundPreviousBest = nil
    isNewSpeedRoundBest = false
    dailyStreakStatus = nil
    levelPreviousBest = nil
    isNewLevelBest = false
    challengeResult = nil
  }

  /// A round's questions. `forTenMore` draws a round after the first, which skips what the
  /// session has asked. Each mode draws its own way, so a new mode must say how.
  private func generateQuestions(forTenMore: Bool) -> [QuizItem] {
    #if DEBUG
    if let fixture = fixtureQuestions() {
      return fixture
    }
    #endif
    let asked = forTenMore ? asked : .nothing
    let verbs = scope.verbs ?? Self.defaultVerbs(for: level)
    switch scope.kind {
    case .challenge(let key):
      return DailyChallenge.questions(for: key).map(makeQuizItem)
    case .speedRound:
      // The batch before ends with the round's current question, which the next must not repeat.
      let previous = isInProgress ? questions.last.map { PracticeItem.exercised(by: $0.conjugationgroup, of: $0.verb, readingIndex: $0.readingIndex) } : nil
      return QuizDraw.speedRoundQuestions(
        for: SpeedRound.masteredItems(in: Current.practice.record),
        pool: level.pool,
        verbs: verbs,
        count: SpeedRound.batchSize,
        after: previous,
        using: &randomSource
      )
      .map(makeQuizItem)
    case .ablautPractice(let session):
      return QuizDraw.ablautPracticeSteps(for: session, record: Current.practice.record, excluded: asked.itemKeys, using: &randomSource)
        .flatMap(makeStep)
    case .verbEssentials:
      return QuizDraw.verbEssentialsSteps(verbs: verbs, count: QuizScope.verbEssentialsVerbCount, excluded: asked.itemKeys, using: &randomSource)
        .flatMap(makeStep)
    case .recordSession(let session):
      return QuizDraw.sessionQuestions(
        for: session.items(from: Current.practice, at: now()),
        verbs: verbs,
        excluded: asked.itemKeys,
        limit: scope.questionCount,
        using: &randomSource
      )
      .map(makeQuizItem)
    case .daily:
      return QuizDraw.dailyQuestions(for: Current.practice.dueItems(at: now()), level: level, verbs: verbs, count: scope.questionCount, using: &randomSource)
        .map(makeQuizItem)
    case .sentences:
      return QuizDraw.sentences(from: GapSentences.askable(at: level), count: scope.questionCount, excluded: asked.sentenceIDs, using: &randomSource)
        .compactMap(makeSentenceItem)
    case .recognition:
      // The default quiz's draw from the level's pool and band, so that the prompts are the
      // conjugations the learner is asked to produce at the level.
      let pool = scope.pool(level: level)
      let tables = RecognitionQuestion.tables(for: pool)
      return QuizDraw.questions(
        pool: pool,
        verbs: verbs,
        readingIndex: nil,
        count: scope.questionCount,
        distinctCells: false,
        mixesVerbs: true,
        excluding: asked.questionKeys,
        using: &randomSource
      )
      .map { question in
        makeRecognitionItem(verb: question.verb, conjugationgroup: question.conjugationgroup, readingIndex: question.readingIndex, tables: tables)
      }
    case .allVerbs:
      // Due items join from Ten More on, so that the first round, the ranked one, is the level's
      // own mix (Josh, 2026-11-27). An item this session has asked is not asked again as due.
      let due = forTenMore
        ? QuizDraw.dueQuestions(for: Current.practice.dueItems(at: now()).filter { !asked.itemKeys.contains($0.key) }, level: level, verbs: verbs, using: &randomSource)
        : []
      // One question of each default round asks a choice from Elementary up (Josh, 2026-11-15),
      // and the round's mix counts it.
      let choice = QuizDraw.choice(from: ChoiceQuestions.askable(at: level), excluded: asked.choiceIDs, using: &randomSource)
      return QuizDraw.defaultRound(pool: scope.pool(level: level), verbs: verbs, count: scope.questionCount, due: due, choice: choice, excluding: asked.questionKeys, using: &randomSource)
        .compactMap { question in
          switch question {
          case .choice(let choice):
            return makeChoiceItem(choice)
          case .drawn(let question):
            return makeQuizItem(question)
          }
        }
    case .collection, .custom, .myVerbs, .practiceSet, .verbPage:
      return QuizDraw.questions(
        pool: scope.pool(level: level),
        verbs: verbs,
        readingIndex: scope.readingIndex,
        count: scope.questionCount,
        distinctCells: scope.asksDistinctCells,
        mixesVerbs: scope.mixesVerbs,
        excluding: asked.questionKeys,
        admitsReading: { scope.admits($0) },
        using: &randomSource
      )
      .map(makeQuizItem)
    }
  }

  /// The verbs of the level's band. Sorted so that a seeded random source draws the same quiz in
  /// every process, since a dictionary's order changes from launch to launch.
  static func defaultVerbs(for level: QuizLevel) -> [Verb] {
    let verbs = level.band.map { Verb.verbs(in: $0) } ?? Array(Verb.verbs.values)
    return verbs.sorted { $0.infinitiv < $1.infinitiv }
  }

  /// Questions shown together, sharing one step.
  func makeStep(_ step: [QuizDrawnQuestion]) -> [QuizItem] {
    let stepID = UUID()
    return step.map { question in
      makeQuizItem(verb: question.verb, conjugationgroup: question.conjugationgroup, readingIndex: question.readingIndex, prompt: .conjugation(stepID: stepID))
    }
  }

  private func makeQuizItem(_ question: QuizDrawnQuestion) -> QuizItem {
    makeQuizItem(verb: question.verb, conjugationgroup: question.conjugationgroup, readingIndex: question.readingIndex)
  }

  /// - Parameter clauses: The word orders a right answer may take. A sentence's blanks take its
  ///   own clause's alone.
  func makeQuizItem(
    verb: Verb,
    conjugationgroup: Conjugationgroup,
    readingIndex: Int,
    clauses: [Clause] = Clause.allCases,
    prompt: QuizItem.Prompt = .conjugation(stepID: nil)
  ) -> QuizItem {
    // A question asks about exactly one reading, and the prompt shows that reading's gloss,
    // so a two-reading verb has one right answer rather than two. Without this, hängen in
    // the Präteritum would accept hing and hängte indistinguishably and teach neither. The
    // reading is the draw's, so that a seeded draw chooses it.

    // The region setting governs presentation and never marks a learner wrong: a user who
    // types a correct conjugation from another standard variety has answered correctly.
    // Only the canonical answer, shown in results and error history, follows the setting.
    // The same holds for word order: the prompt gives no sentence, so a separable verb's
    // subordinate-clause conjugation (ankommt) is as right as the main-clause one shown
    // (kommt an).
    //
    // Duden's other standard conjugations of a cell, such as komme beside komm and stünde
    // beside stände, are right answers too, though the verb page shows only the conjugator's.
    let reading = verb.reading(at: readingIndex) ?? verb.primaryReading
    let standardSpellings = AnswerSpelling.cellSpellings(of: reading, conjugationgroup: conjugationgroup, clauses: clauses)
    let regionalSpellings = clauses.map { clause in
      RegionalConjugator.conjugateUnsafely(
        infinitiv: verb.infinitiv,
        conjugationgroup: conjugationgroup,
        readingIndex: readingIndex,
        clause: clause
      )
    }
    // A sentence after weil shows anfängt, not fängt an, as the answer it wanted.
    let correctAnswer = RegionalConjugator.conjugateUnsafely(
      infinitiv: verb.infinitiv,
      conjugationgroup: conjugationgroup,
      readingIndex: readingIndex,
      clause: clauses.first ?? .main
    )
    return QuizItem(
      verb: verb,
      conjugationgroup: conjugationgroup,
      correctAnswer: correctAnswer,
      standardSpellings: standardSpellings,
      regionalSpellings: regionalSpellings,
      readingIndex: readingIndex,
      prompt: prompt
    )
  }

  /// A choice question: the item's verb and the right sentence's cell, whose conjugation, in that
  /// sentence's word order, the results show as the answer. Nil for an item this version cannot
  /// read.
  func makeChoiceItem(_ choice: ChoicePrompt) -> QuizItem? {
    guard let question = choice.question.rightQuestion else {
      return nil
    }
    return makeQuizItem(verb: question.verb, conjugationgroup: question.conjugationgroup, readingIndex: question.readingIndex, clauses: [choice.question.rightSentence.clause], prompt: .choice(choice))
  }

  /// A Sentences question: the sentence's verb and cell, graded in the sentence's own word order.
  /// Nil for a sentence whose verb or cell this version cannot read.
  func makeSentenceItem(_ sentence: GapSentence) -> QuizItem? {
    guard let verb = Verb.verbs[sentence.verb], verb.reading(at: sentence.readingIndex) != nil, let conjugationgroup = sentence.conjugationgroup else {
      return nil
    }
    return makeQuizItem(verb: verb, conjugationgroup: conjugationgroup, readingIndex: sentence.readingIndex, clauses: [sentence.clause], prompt: .sentence(sentence))
  }

  func makeRecognitionItem(verb: Verb, conjugationgroup: Conjugationgroup, readingIndex: Int, tables: [ConjugationTable]) -> QuizItem {
    let recognition = RecognitionQuestion(verb: verb, conjugationgroup: conjugationgroup, readingIndex: readingIndex, tables: tables)
    return QuizItem(
      verb: verb,
      conjugationgroup: conjugationgroup,
      correctAnswer: recognition.prompt,
      readingIndex: readingIndex,
      prompt: .recognition(recognition)
    )
  }

  /// Starts the clock, unless it runs already, and the refresh of its display. The timer is added
  /// in the common run-loop modes, since in the default mode it does not fire while a scroll view
  /// is dragged, and the question sits in one.
  private func startTimer() {
    if clockStartedAt == nil {
      clockStartedAt = now()
    }
    guard timer == nil else {
      return
    }
    let timer = Timer(timeInterval: timerInterval, repeats: true) { [weak self] _ in
      MainActor.assumeIsolated {
        self?.clockTicked()
      }
    }
    RunLoop.main.add(timer, forMode: .common)
    self.timer = timer
  }

  /// The time the clock has run: each stretch from a start to a stop, and the one running now.
  private var clockTime: TimeInterval {
    timeBeforeClockStarted + (clockStartedAt.map { now().timeIntervalSince($0) } ?? 0)
  }

  /// `clockTime` in whole seconds, a Speed Round's held to its minute.
  private var clockSeconds: Int {
    let seconds = max(Int(clockTime), 0)
    return scope.isSpeedRound ? min(seconds, SpeedRound.duration) : seconds
  }

  /// Reads the clock: refreshes the seconds shown, and ends a Speed Round whose minute is up.
  /// Called by the timer, on return to the app, and by tests. However many calls there are, the
  /// time is what `now` says.
  func clockTicked() {
    guard isInProgress else {
      return
    }
    let seconds = clockSeconds
    guard seconds != elapsedSeconds else {
      return
    }
    let wasBeforeWarning = speedRoundSecondsLeft > SpeedRound.warningSecondsLeft
    elapsedSeconds = seconds
    updateLiveActivityTime()
    guard scope.isSpeedRound else {
      return
    }
    if speedRoundSecondsLeft == 0 {
      finishSpeedRound()
    } else if wasBeforeWarning, speedRoundSecondsLeft <= SpeedRound.warningSecondsLeft {
      announceSpeedRoundWarning()
    }
  }

  /// Time is up. The question on screen, unanswered, and the rest of the batch are dropped, so the
  /// results list what was answered, and the right answers are measured against the best.
  private func finishSpeedRound() {
    questions = Array(questions.prefix(currentIndex))
    speedRoundMiss = nil
    speedRoundPreviousBest = Current.practice.speedRoundBest
    isNewSpeedRoundBest = Current.practice.recordSpeedRound(correctCount)
    finishQuiz()
  }

  private func updateLiveActivityTime() {
    guard let liveActivity, Current.settings.quizClock == .show else {
      return
    }
    Current.liveActivities.update(liveActivity, state: makeContentState(isFinished: false))
  }

  private func makeContentState(isFinished: Bool) -> QuizActivityAttributes.ContentState {
    QuizActivityAttributes.ContentState(
      currentQuestion: min(currentIndex + 1, questions.count),
      totalQuestions: questions.count,
      score: score,
      correctCount: correctCount,
      elapsedTime: elapsedTimeLiveActivity,
      isFinished: isFinished
    )
  }

  /// Stops the clock, keeping the time it ran, and the refresh of its display.
  private func stopTimer() {
    if clockStartedAt != nil {
      timeBeforeClockStarted = clockTime
      clockStartedAt = nil
      elapsedSeconds = clockSeconds
    }
    timer?.invalidate()
    timer = nil
  }

  /// The app has left the foreground. A Speed Round's minute runs on, and only its display stops,
  /// since leaving the app to look an answer up would otherwise cost nothing (Josh, 2026-11-27).
  /// Every other quiz's clock stops.
  func pauseTimer() {
    guard isInProgress else {
      return
    }
    if scope.isSpeedRound {
      timer?.invalidate()
      timer = nil
    } else {
      stopTimer()
    }
  }

  /// The app is back. A Speed Round whose minute ran out while it was away ends now, the question
  /// on screen dropped as at any time-up. A held question's clock stays stopped until Continue.
  func resumeTimer() {
    guard isInProgress else {
      return
    }
    if scope.isSpeedRound {
      clockTicked()
      guard isInProgress else {
        return
      }
    } else if isHeld {
      return
    }
    startTimer()
  }

  private func finishQuiz() {
    stopTimer()
    QuizAbandonment.clear(id: abandonmentID, getterSetter: Current.getterSetter)
    isInProgress = false
    shouldShowResults = true
    endLiveActivity(isFinished: true)
    Current.soundPlayer.play(Sound.randomApplause, shouldDebounce: false)
    HapticPlayer.playSuccess()
    var parameters = [
      ParameterKey.level.rawValue: level.rawValue,
      ParameterKey.source.rawValue: scope.source.rawValue
    ]
    if scope.sendsQuestionCounts {
      parameters[ParameterKey.questionCount.rawValue] = "\(questionCount)"
    }
    if scope.isDaily {
      // A session counts for the day it began, so that one begun before midnight keeps that day's
      // streak.
      let status = Current.practice.recordDailySession(begunAt: startDate, at: now())
      dailyStreakStatus = status
      parameters[ParameterKey.streak.rawValue] = AnalyticsBand.streak(status.length)
      Current.rescheduleReminders(now: now())
    }
    if signalsThisRound {
      Current.analytics.signal(name: .completeQuiz, parameters: parameters)
    }
    if let challenge = scope.challenge {
      let result = DailyChallengeResult(key: challenge, questions: questions)
      Current.practice.recordChallenge(result)
      challengeResult = result
    }
    Current.practice.recordResult(LastQuizResult(quiz: self, date: now()))
    let isFirstRound = roundCount == 1
    if isFirstRound, scope.isRanked {
      levelPreviousBest = Current.practice.levelBest(at: level)
      isNewLevelBest = Current.practice.recordRankedScore(firstRoundScore, level: level)
    }
    announceQuizCompletion()
    // The tip suggests another level, which a session drawn from the record does not ask by, and
    // whose pool Verb Essentials does not ask, an ablaut group's included.
    if isFirstRound, scope.continues, scope.recordSession == nil, !scope.isVerbEssentials {
      ChangeLevelTip.quizCompleted.sendDonation()
    }

    // Only the first round ranks, and without its re-asks, so that every ranked score has the
    // same ceiling, 100, on its level's leaderboard (Josh, 2026-11-13). Ten More's points are the
    // learner's alone.
    if isFirstRound, scope.isRanked {
      Current.gameCenter.submitScore(firstRoundScore, level: level)
    }
    Current.reportAchievements()
    Current.reviewPrompter.promptableActionHappened()
  }

  @MainActor
  deinit {
    timer?.invalidate()
    // A Live Activity outlives the quiz that started it unless ended, and would stay on the Lock
    // Screen beside the next quiz's, since a released quiz no longer holds the place.
    if let liveActivity {
      Current.liveActivities.end(liveActivity, finalState: makeContentState(isFinished: false))
    }
  }
}
