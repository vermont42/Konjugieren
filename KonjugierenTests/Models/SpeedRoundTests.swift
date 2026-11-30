// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing

@MainActor
@Suite("Speed Round")
struct SpeedRoundTests {
  private let calendar = Calendar.current
  private let now = Date(timeIntervalSince1970: 1_800_000_000)

  private func verb(_ infinitiv: String) throws -> Verb {
    try #require(Verb.verbs[infinitiv])
  }

  /// Right answers on two days, three or more apart, which reach the third box.
  private func master(_ items: [PracticeItem], in record: inout PracticeRecord) {
    for item in items {
      record.recordAnswer(item, answer: .right, at: now, calendar: calendar)
      record.recordAnswer(item, answer: .right, at: now.addingTimeInterval(4 * 86_400), calendar: calendar)
    }
  }

  private func item(of question: QuizDrawnQuestion) -> PracticeItem {
    PracticeItem.exercised(by: question.conjugationgroup, of: question.verb, readingIndex: question.readingIndex)
  }

  private var fiveItems: [PracticeItem] {
    [
      .pattern(of: .präsensIndikativ(.firstSingular)),
      .pattern(of: .präsensIndikativ(.secondSingular)),
      .pattern(of: .perfektIndikativ(.thirdSingular)),
      .keyConjugation(infinitiv: "kommen", readingIndex: 0, stem: .präsens),
      .keyConjugation(infinitiv: "gehen", readingIndex: 0, stem: .perfekt)
    ]
  }

  @Test func onlyTheThirdBoxAndAboveIsMastered() {
    let mastered = PracticeItem.pattern(of: .präsensIndikativ(.firstSingular))
    let learning = PracticeItem.pattern(of: .präsensIndikativ(.secondSingular))
    let missed = PracticeItem.pattern(of: .präsensIndikativ(.thirdSingular))
    var record = PracticeRecord()
    master([mastered], in: &record)
    record.recordAnswer(learning, answer: .right, at: now, calendar: calendar)
    record.recordAnswer(missed, answer: .wrong, at: now, calendar: calendar)
    record.recordLookup([.keyConjugation(infinitiv: "kommen", readingIndex: 0, stem: .präsens)], at: now, reschedules: true, calendar: calendar)

    #expect(SpeedRound.masteredItems(in: record) == [mastered])
  }

  /// The Mastery page and the Speed Round read one test of mastered, so an item the page shows as
  /// mastered is one the round can ask, and no other.
  @Test func theMasteryPageAndTheSpeedRoundAgreeOnMastered() {
    let items = fiveItems
    var record = PracticeRecord()
    master(Array(items.prefix(2)), in: &record)
    record.recordAnswer(items[2], answer: .right, at: now, calendar: calendar)
    record.recordAnswer(items[3], answer: .wrong, at: now, calendar: calendar)

    let mastered = SpeedRound.masteredItems(in: record)
    #expect(Set(mastered) == Set(items.prefix(2)))
    for item in items {
      #expect((record.masteryState(of: item) == .mastered) == mastered.contains(item), "\(item.key)")
    }
  }

  @Test func anItemThatCanNoLongerBeAskedIsNotMastered() {
    var record = PracticeRecord()
    master([.keyConjugation(infinitiv: "notaverb", readingIndex: 0, stem: .präsens), .pattern(tableKey: "notatable", person: nil)], in: &record)

    #expect(SpeedRound.masteredItems(in: record).isEmpty)
  }

  @Test func aRoundAsksOnlyMasteredItems() throws {
    let items = fiveItems
    var rng = SeededRNG(seed: 3)
    let questions = QuizDraw.speedRoundQuestions(for: items, pool: QuizLevel.elementary.pool, verbs: Quiz.defaultVerbs(for: .elementary), count: 30, using: &rng)

    #expect(questions.count == 30)
    #expect(questions.allSatisfy { items.contains(item(of: $0)) })
  }

  /// Each item is asked once before any is asked again, and none twice running, across a cycle's
  /// end and across batches. Over many seeds, since one seed's shuffles often oblige by chance:
  /// five items in a random order repeat across a cycle's end one time in five, and two items one
  /// time in two.
  @Test(arguments: [2, 5])
  func itemsComeRoundInTurnAndNeverTwiceRunning(itemCount: Int) throws {
    let items = Array(fiveItems.prefix(itemCount))
    let pool = QuizLevel.elementary.pool
    let verbs = Quiz.defaultVerbs(for: .elementary)
    for seed in UInt64(1)...100 {
      var rng = SeededRNG(seed: seed)
      let first = QuizDraw.speedRoundQuestions(for: items, pool: pool, verbs: verbs, count: 10, using: &rng).map(item)
      let last = try #require(first.last)
      let second = QuizDraw.speedRoundQuestions(for: items, pool: pool, verbs: verbs, count: 10, after: last, using: &rng).map(item)

      for batch in [first, second] {
        for start in stride(from: 0, to: batch.count, by: itemCount) {
          #expect(Set(batch[start..<(start + itemCount)]) == Set(items), "seed \(seed)")
        }
      }
      let sequence = first + second
      #expect(zip(sequence, sequence.dropFirst()).allSatisfy { $0 != $1 }, "seed \(seed)")
    }
  }

  @Test func oneItemIsAskedOverAndOver() {
    var rng = SeededRNG(seed: 1)
    let questions = QuizDraw.speedRoundQuestions(for: [.pattern(of: .präsensIndikativ(.firstSingular))], pool: QuizLevel.beginner.pool, verbs: Quiz.defaultVerbs(for: .beginner), count: 4, using: &rng)

    #expect(questions.count == 4)
  }

  @Test func nothingMasteredAsksNothing() {
    var rng = SeededRNG(seed: 1)
    #expect(QuizDraw.speedRoundQuestions(for: [], pool: QuizLevel.beginner.pool, verbs: Quiz.defaultVerbs(for: .beginner), count: 10, using: &rng).isEmpty)
  }

  /// A pattern comes back with a fresh weak verb from the band, so that it is the pattern, not one
  /// verb's conjugation, that is practiced.
  @Test func aPatternAsksWeakVerbsOfTheBand() throws {
    var rng = SeededRNG(seed: 4)
    let band = Quiz.defaultVerbs(for: .beginner)
    let questions = QuizDraw.speedRoundQuestions(for: [.pattern(of: .präteritumIndikativ(.firstSingular))], pool: QuizLevel.beginner.pool, verbs: band, count: 10, using: &rng)
    let bandInfinitives = Set(band.map(\.infinitiv))

    #expect(questions.allSatisfy { $0.conjugationgroup == .präteritumIndikativ(.firstSingular) })
    #expect(questions.allSatisfy { bandInfinitives.contains($0.verb.infinitiv) })
    #expect(questions.allSatisfy { !QuizDraw.isStrong($0.verb.readings[$0.readingIndex]) })
    #expect(Set(questions.map(\.verb.infinitiv)).count > 1)
  }

  /// Mastered fuhr asks any Präteritum cell the level asks of fahren, or er fuhr itself where the
  /// level asks none, as Elementary asks the Präteritum only of sein, haben, and the modals.
  @Test func aKeyConjugationAsksTheCellsOfItsStemThatTheLevelAsks() throws {
    let kommen = try verb("kommen")
    let reading = kommen.primaryReading

    #expect(QuizDraw.speedRoundCells(of: .präteritum, verb: kommen, reading: reading, pool: QuizLevel.elementary.pool) == [.präteritumIndikativ(.thirdSingular)])

    let intermediate = QuizDraw.speedRoundCells(of: .präteritum, verb: kommen, reading: reading, pool: QuizLevel.intermediate.pool)
    #expect(intermediate.contains(.präteritumIndikativ(.secondSingular)))
    #expect(intermediate.contains(.präteritumIndikativ(.firstPlural)))
    #expect(intermediate.allSatisfy { PracticeItem.Stem($0.table) == .präteritum })
    #expect(intermediate.filter { $0 == .präteritumIndikativ(.thirdSingular) }.count == 1)

    let perfekt = QuizDraw.speedRoundCells(of: .perfekt, verb: kommen, reading: reading, pool: QuizLevel.elementary.pool)
    #expect(perfekt.contains(.perfektIndikativ(.firstSingular)))
    #expect(perfekt.contains(.perfektpartizip))
  }

  @Test func theScopeIsNeitherRankedNorContinuedAndSendsNoCounts() {
    let scope = QuizScope.speedRound()

    #expect(scope.isSpeedRound)
    #expect(!scope.isRanked)
    #expect(!scope.continues)
    #expect(!scope.mixesDueItems)
    #expect(!scope.mixesChoiceQuestions)
    #expect(!scope.sendsQuestionCounts)
    #expect(scope.source == .speedRound)
    #expect(LastQuizResult.Kind(scope: scope) == .speedRound)
  }

  @Test func theBestIsKeptAcrossALaunchAndForgottenByReset() {
    let getterSetter = GetterSetterFake()
    let practice = PracticeStore(getterSetter: getterSetter)
    #expect(practice.speedRoundBest == nil)

    #expect(!practice.recordSpeedRound(0))
    #expect(practice.speedRoundBest == nil)
    #expect(practice.recordSpeedRound(12))
    #expect(!practice.recordSpeedRound(12))
    #expect(!practice.recordSpeedRound(9))
    #expect(PracticeStore(getterSetter: getterSetter).speedRoundBest == 12)

    practice.reset()
    #expect(practice.speedRoundBest == nil)
    #expect(PracticeStore(getterSetter: getterSetter).speedRoundBest == nil)
  }
}

extension QuizTests {
  @MainActor
  @Suite("A Speed Round in a quiz")
  struct SpeedRoundQuizTests {
    private let calendar = Calendar.current

    /// A store whose record has these items mastered. The unit-test world's store is shared, so
    /// each test puts back an empty one with `defer`.
    @discardableResult
    private func practice(mastering items: [PracticeItem]) throws -> PracticeStore {
      var record = PracticeRecord()
      let start = Date(timeIntervalSince1970: 1_800_000_000)
      for item in items {
        record.recordAnswer(item, answer: .right, at: start, calendar: calendar)
        record.recordAnswer(item, answer: .right, at: start.addingTimeInterval(4 * 86_400), calendar: calendar)
      }
      let getterSetter = GetterSetterFake()
      getterSetter.set(key: PracticeRecord.storageKey, value: try #require(record.json))
      let practice = PracticeStore(getterSetter: getterSetter)
      Current.practice = practice
      return practice
    }

    private var items: [PracticeItem] {
      [
        .pattern(of: .präsensIndikativ(.firstSingular)),
        .pattern(of: .präsensIndikativ(.thirdSingular)),
        .pattern(of: .perfektIndikativ(.firstSingular)),
        .keyConjugation(infinitiv: "kommen", readingIndex: 0, stem: .präsens),
        .keyConjugation(infinitiv: "geben", readingIndex: 0, stem: .perfekt)
      ]
    }

    private let clock = QuizTestClock()

    /// The quiz reads `clock`, which the tests move, and they read it with `clockTicked()`, so the
    /// real timer is set never to fire.
    private func started(seed: UInt64 = 21) -> Quiz {
      Current.settings.quizLevel = .elementary
      let quiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: seed), now: clock.read)
      quiz.start(scope: .speedRound())
      return quiz
    }

    /// `seconds` pass, read by one tick.
    private func tick(_ quiz: Quiz, seconds: Int) {
      clock.advance(TimeInterval(seconds))
      quiz.clockTicked()
    }

    /// The quiz draws its next batch on reaching the last question of this one, and the new batch
    /// must not open with the item on screen. Two items repeat across a batch's start one time in
    /// two without that rule, so twenty seeds leave chance no room.
    @Test func noItemIsAskedTwiceRunningAcrossABatch() throws {
      try practice(mastering: Array(items.prefix(2)))
      for seed in UInt64(1)...20 {
        let quiz = started(seed: seed)
        while quiz.isInProgress, quiz.questions.count <= SpeedRound.batchSize {
          try QuizDriver.answer(quiz)
        }
        try QuizDriver.answer(quiz)
        let asked = quiz.questions.map { PracticeItem.exercised(by: $0.conjugationgroup, of: $0.verb, readingIndex: $0.readingIndex) }
        #expect(asked.count == 2 * SpeedRound.batchSize, "seed \(seed)")
        #expect(zip(asked, asked.dropFirst()).allSatisfy { $0 != $1 }, "seed \(seed)")
        quiz.quit()
      }
    }

    @Test func nothingMasteredStartsNothing() throws {
      try practice(mastering: [])
      let quiz = started()

      #expect(!quiz.isInProgress)
    }

    @Test func aRightAnswerCountsAndAMissMovesOnAtOnce() throws {
      try practice(mastering: items)
      let quiz = started()
      let first = try #require(quiz.currentQuestion)

      quiz.submitAnswer(first.correctAnswer)
      #expect(quiz.correctCount == 1)
      #expect(quiz.currentIndex == 1)
      #expect(quiz.speedRoundMiss == nil)

      let second = try #require(quiz.currentQuestion)
      quiz.submitAnswer("definitelywrong")
      #expect(quiz.correction == nil)
      #expect(!quiz.isHeld)
      #expect(!quiz.isAwaitingSecondAttempt)
      #expect(quiz.currentIndex == 2)
      #expect(quiz.speedRoundMiss?.id == second.id)
      #expect(quiz.reaskCount == 0)

      quiz.submitAnswer(try #require(quiz.currentQuestion).correctAnswer)
      #expect(quiz.speedRoundMiss == nil)
      #expect(quiz.correctCount == 2)
      quiz.quit()
    }

    /// A slip is no second attempt in a Speed Round: it is a miss.
    @Test func aSlipIsAMiss() throws {
      try practice(mastering: items)
      let quiz = started()
      let question = try #require(quiz.currentQuestion)
      quiz.submitAnswer(String(question.correctAnswer.dropLast()))

      #expect(quiz.questions[0].isCorrect == false)
      #expect(quiz.currentIndex == 1)
      quiz.quit()
    }

    @Test func theRecordAndTheErrorHistoryAreUntouched() throws {
      let practice = try practice(mastering: items)
      let before = practice.record
      let errorsBefore = QuizErrorHistory.load(getterSetter: Current.getterSetter).count
      let quiz = started()
      for index in 0..<6 {
        let question = try #require(quiz.currentQuestion)
        quiz.submitAnswer(index.isMultiple(of: 2) ? question.correctAnswer : "definitelywrong")
      }
      quiz.quit()

      #expect(practice.record == before)
      #expect(QuizErrorHistory.load(getterSetter: Current.getterSetter).count == errorsBefore)
    }

    @Test func everyQuestionIsAMasteredItem() throws {
      try practice(mastering: items)
      let quiz = started()
      for _ in 0..<25 {
        quiz.submitAnswer(try #require(quiz.currentQuestion).correctAnswer)
      }

      #expect(quiz.isInProgress)
      #expect(quiz.questions.count > 25)
      #expect(quiz.questions.allSatisfy { question in
        items.contains(PracticeItem.exercised(by: question.conjugationgroup, of: question.verb, readingIndex: question.readingIndex))
      })
      quiz.quit()
    }

    /// The minute ends the round, drops the question left unanswered, and keeps a new best.
    @Test func sixtySecondsEndTheRoundAndKeepTheBest() throws {
      let practice = try practice(mastering: items)
      let quiz = started()
      for index in 0..<4 {
        let question = try #require(quiz.currentQuestion)
        quiz.submitAnswer(index == 1 ? "definitelywrong" : question.correctAnswer)
      }
      tick(quiz, seconds: SpeedRound.duration - 1)
      #expect(quiz.isInProgress)
      #expect(quiz.speedRoundSecondsLeft == 1)

      tick(quiz, seconds: 1)
      #expect(!quiz.isInProgress)
      #expect(quiz.shouldShowResults)
      #expect(quiz.questions.count == 4)
      #expect(quiz.correctCount == 3)
      #expect(quiz.questionCount == 4)
      #expect(quiz.isNewSpeedRoundBest)
      #expect(quiz.speedRoundPreviousBest == nil)
      #expect(practice.speedRoundBest == 3)
      #expect(!quiz.canContinue)

      let result = try #require(practice.lastResult)
      #expect(result.kind == .speedRound)
      #expect(result.correctCount == 3)
      #expect(result.title == L.SpeedRound.title)

      quiz.start(scope: .speedRound())
      quiz.submitAnswer(try #require(quiz.currentQuestion).correctAnswer)
      tick(quiz, seconds: SpeedRound.duration)
      #expect(!quiz.isNewSpeedRoundBest)
      #expect(quiz.speedRoundPreviousBest == 3)
      #expect(practice.speedRoundBest == 3)
    }

    @Test func aRoundPostsNoScoreAndSendsNoCounts() throws {
      try practice(mastering: items)
      let spy = Current.analytics as! AnalyticsSpy
      let gameCenter = Current.gameCenter as! GameCenterSpy
      let initialSignals = spy.signalNames.count
      let initialScores = gameCenter.submissions.count

      let quiz = started()
      quiz.submitAnswer(try #require(quiz.currentQuestion).correctAnswer)
      tick(quiz, seconds: SpeedRound.duration)
      let quitter = started()
      quitter.submitAnswer("definitelywrong")
      quitter.quit()

      let signals = Array(zip(spy.signalNames, spy.signalParameters).dropFirst(initialSignals))
      let start = try #require(signals.first { $0.0 == .startQuiz }?.1)
      let complete = try #require(signals.first { $0.0 == .completeQuiz }?.1)
      let quit = try #require(signals.first { $0.0 == .quitQuiz }?.1)
      #expect(start[ParameterKey.source.rawValue] == AnalyticsSource.speedRound.rawValue)
      #expect(complete[ParameterKey.questionCount.rawValue] == nil)
      #expect(quit[ParameterKey.questionNumber.rawValue] == nil)
      #expect(gameCenter.submissions.count == initialScores)
    }

    /// The round's minute is time on the clock: ticks without time end nothing, and one tick
    /// after the deadline, however late, ends it there.
    @Test func theRoundEndsAtItsDeadlineWhateverTheTicks() throws {
      try practice(mastering: items)
      let quiz = started()
      for _ in 0..<(SpeedRound.duration * 3) {
        quiz.clockTicked()
      }
      #expect(quiz.isInProgress)
      #expect(quiz.speedRoundSecondsLeft == SpeedRound.duration)

      quiz.submitAnswer(try #require(quiz.currentQuestion).correctAnswer)
      clock.advance(TimeInterval(SpeedRound.duration) - 0.5)
      quiz.clockTicked()
      #expect(quiz.isInProgress)
      #expect(quiz.speedRoundSecondsLeft == 1)

      clock.advance(95)
      quiz.clockTicked()
      #expect(!quiz.isInProgress)
      #expect(quiz.questions.count == 1)
      #expect(quiz.elapsedSeconds == SpeedRound.duration)
    }

    /// Leaving the app pauses every quiz's clock but a Speed Round's, whose minute is a minute
    /// (Josh, 2026-11-27). A round whose deadline passed while the app was away ends on return,
    /// the question on screen dropped.
    @Test func pausingStopsADefaultQuizButNotASpeedRound() throws {
      try practice(mastering: items)
      let quiz = started()
      quiz.submitAnswer(try #require(quiz.currentQuestion).correctAnswer)
      tick(quiz, seconds: 20)
      quiz.pauseTimer()
      clock.advance(30)
      quiz.resumeTimer()
      #expect(quiz.speedRoundSecondsLeft == 10)
      #expect(quiz.isInProgress)

      quiz.pauseTimer()
      clock.advance(15)
      #expect(quiz.isInProgress)
      quiz.resumeTimer()
      #expect(!quiz.isInProgress)
      #expect(quiz.shouldShowResults)
      #expect(quiz.questions.count == 1)
      #expect(quiz.correctCount == 1)

      let defaultQuiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 21), now: clock.read)
      defaultQuiz.start()
      tick(defaultQuiz, seconds: 20)
      defaultQuiz.pauseTimer()
      clock.advance(30)
      defaultQuiz.resumeTimer()
      tick(defaultQuiz, seconds: 5)
      #expect(defaultQuiz.elapsedSeconds == 25)
      #expect(defaultQuiz.isInProgress)
      defaultQuiz.quit()
    }
  }
}
