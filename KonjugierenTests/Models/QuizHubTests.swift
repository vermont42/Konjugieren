// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing

@MainActor
@Suite("The practice hub's last result")
struct QuizHubTests {
  private let date = Date(timeIntervalSinceReferenceDate: 816_303_588)

  private var sample: LastQuizResult {
    LastQuizResult(kind: .verbPage, subject: "fahren", level: .elementary, score: 25, correctCount: 2, secondAttemptCount: 1, questionCount: 3, date: date)
  }

  // A stored result must keep decoding after an update, so its form is pinned.
  @Test func storedFormIsPinned() throws {
    let json = #"{"kind":"allVerbs","levelKey":"intermediate","score":75,"correctCount":7,"secondAttemptCount":1,"questionCount":10,"date":816303588}"#
    let result = try JSONDecoder().decode(LastQuizResult.self, from: Data(json.utf8))

    #expect(result == LastQuizResult(kind: .allVerbs, subject: nil, level: .intermediate, score: 75, correctCount: 7, secondAttemptCount: 1, questionCount: 10, date: date))
  }

  @Test func roundTrips() throws {
    let data = try JSONEncoder().encode(sample)
    #expect(try JSONDecoder().decode(LastQuizResult.self, from: data) == sample)
  }

  @Test func anUnknownLevelReadsAsNone() {
    let result = LastQuizResult(kind: .review, subject: nil, level: nil, score: 0, correctCount: 0, secondAttemptCount: 0, questionCount: 1, date: date)
    #expect(result.level == nil)
    #expect(sample.level == .elementary)
  }

  @Test func eachScopeHasItsKind() throws {
    let fahren = try #require(Verb.verbs["fahren"])
    let custom = CustomQuiz(tables: [.präteritumIndikativ])
    let practiceSet = PracticeSet(custom: custom, level: .beginner)

    #expect(LastQuizResult.Kind(scope: .allVerbs) == .allVerbs)
    #expect(LastQuizResult.Kind(scope: .myVerbs([fahren])) == .myVerbs)
    #expect(LastQuizResult.Kind(scope: .verbPage(fahren, readingIndex: 0)) == .verbPage)
    #expect(LastQuizResult.Kind(scope: .collection(.modals)) == .collection)
    #expect(LastQuizResult.Kind(scope: .custom(custom, myVerbs: [])) == .custom)
    #expect(LastQuizResult.Kind(scope: .custom(CustomQuiz(verbSet: .collection(.modals)), myVerbs: [])) == .custom)
    #expect(LastQuizResult.Kind(scope: practiceSet.scope(source: .sharedLink)) == .practiceSet)
    #expect(LastQuizResult.Kind(scope: practiceSet.scope(source: .qrCode)) == .practiceSet)
    #expect(LastQuizResult.Kind(scope: .recordSession(.review)) == .review)
    #expect(LastQuizResult.Kind(scope: .recordSession(.mistakes)) == .mistakes)
  }

  @Test func titlesNameTheVerbOrCollection() {
    let collection = LastQuizResult(kind: .collection, subject: VerbCollection.modals.key, level: .beginner, score: 0, correctCount: 0, secondAttemptCount: 0, questionCount: 10, date: date)

    #expect(sample.title == "fahren")
    #expect(collection.title == VerbCollection.modals.title)
  }

  @Test func theStoreKeepsTheResultAcrossALaunch() {
    let getterSetter = GetterSetterFake()
    PracticeStore(getterSetter: getterSetter).recordResult(sample)

    #expect(PracticeStore(getterSetter: getterSetter).lastResult == sample)
  }

  @Test func resetForgetsTheResult() {
    let getterSetter = GetterSetterFake()
    let practice = PracticeStore(getterSetter: getterSetter)
    practice.recordResult(sample)
    practice.reset()

    #expect(practice.lastResult == nil)
    #expect(PracticeStore(getterSetter: getterSetter).lastResult == nil)
  }
}

/// The hub's rows, computed from the date the model is given rather than the wall clock, so that
/// a hub left open across midnight shows the new day once it is given it.
@MainActor
@Suite("The practice hub's model")
struct QuizHubModelTests {
  private let calendar = Calendar.current

  /// Noon on 2026-11-20 and the days around it, by the calendar the store and the challenge read.
  private func day(_ offset: Int) -> Date {
    let noon = calendar.date(from: DateComponents(year: 2026, month: 11, day: 20, hour: 12)) ?? .distantPast
    return calendar.date(byAdding: .day, value: offset, to: noon) ?? noon
  }

  private func freshPractice() -> PracticeStore {
    PracticeStore(getterSetter: GetterSetterFake(), calendar: calendar)
  }

  private func row(_ session: QuizRecordSession, in model: QuizHubModel) throws -> QuizHubModel.RecordRow {
    try #require(model.recordRows.first { $0.session == session })
  }

  @Test func aHubLeftOpenAcrossMidnightShowsTodaysChallenge() {
    let practice = freshPractice()
    let yesterday = DailyChallenge.Key(date: day(-1), level: .beginner)
    practice.recordChallenge(DailyChallengeResult(key: yesterday, outcomes: [.right, .right, .wrong, .right, .right]))

    let before = QuizHubModel(practice: practice, level: .beginner, at: day(-1))
    let after = QuizHubModel(practice: practice, level: .beginner, at: day(0))

    #expect(before.challengeKey == yesterday)
    #expect(before.challengeResult?.key == yesterday)
    #expect(after.challengeKey == DailyChallenge.Key(date: day(0), level: .beginner))
    #expect(after.challengeResult == nil)
    #expect(after.challengeDetail == L.DailyChallenge.description)
  }

  @Test func reviewCountsWhatIsDueAtTheModelsDate() throws {
    let practice = freshPractice()
    let singen = try #require(Verb.verbs["singen"])
    practice.recordAnswer(verb: singen, conjugationgroup: .präteritumIndikativ(.firstSingular), readingIndex: 0, answer: .wrong, at: day(0))

    let today = QuizHubModel(practice: practice, level: .beginner, at: day(0))
    let tomorrow = QuizHubModel(practice: practice, level: .beginner, at: day(1))

    let reviewToday = try row(.review, in: today)
    #expect(reviewToday.askableCount == 0)
    #expect(!reviewToday.canStart)
    #expect(reviewToday.detail == L.PracticeSession.reviewNextDue(1))
    let reviewTomorrow = try row(.review, in: tomorrow)
    #expect(reviewTomorrow.askableCount == 1)
    #expect(reviewTomorrow.canStart)
    #expect(reviewTomorrow.detail == L.PracticeSession.reviewCount(1))
    #expect(try row(.mistakes, in: today).detail == L.PracticeSession.mistakesCount(1))
    #expect(today.recordRows.map(\.session) == [.review, .mistakes])
  }

  @Test func theStreakIsReadAtTheModelsDate() {
    let practice = freshPractice()
    practice.recordDailySession(at: day(0))

    let today = QuizHubModel(practice: practice, level: .beginner, at: day(0))
    let tomorrow = QuizHubModel(practice: practice, level: .beginner, at: day(1))
    let later = QuizHubModel(practice: practice, level: .beginner, at: day(3))

    #expect(today.streak == .active(length: 1, isDoneToday: true))
    #expect(today.dailySystemImage == "flame.fill")
    #expect(tomorrow.streak == .active(length: 1, isDoneToday: false))
    #expect(later.streak == DailyStreak.Status.none)
    #expect(later.dailySystemImage == "calendar")
  }

  @Test func theLastResultsDayIsCountedFromTheModelsDate() {
    let practice = freshPractice()
    practice.recordResult(LastQuizResult(kind: .allVerbs, subject: nil, level: .beginner, score: 80, correctCount: 8, secondAttemptCount: 0, questionCount: 10, date: day(0)))

    #expect(QuizHubModel(practice: practice, level: .beginner, at: day(0)).lastResultDaysAgo == 0)
    #expect(QuizHubModel(practice: practice, level: .beginner, at: day(2)).lastResultDaysAgo == 2)
    // A clock set back does not make the last quiz tomorrow's.
    #expect(QuizHubModel(practice: practice, level: .beginner, at: day(-2)).lastResultDaysAgo == 0)
  }

  @Test func theSpeedRoundOpensAtFiveMasteredItems() throws {
    let practice = freshPractice()
    let machen = try #require(Verb.verbs["machen"])
    let cells: [Conjugationgroup] = [
      .präsensIndikativ(.firstSingular),
      .präsensIndikativ(.secondSingular),
      .präsensIndikativ(.thirdSingular),
      .präsensIndikativ(.firstPlural),
      .präsensIndikativ(.secondPlural)
    ]
    func master(_ cell: Conjugationgroup) {
      practice.recordAnswer(verb: machen, conjugationgroup: cell, readingIndex: 0, answer: .right, at: day(0))
      practice.recordAnswer(verb: machen, conjugationgroup: cell, readingIndex: 0, answer: .right, at: day(4))
    }
    cells.dropLast().forEach(master)

    let locked = QuizHubModel(practice: practice, level: .advanced, at: day(4))
    #expect(locked.speedRoundMasteredCount == SpeedRound.minimumMasteredCount - 1)
    #expect(!locked.opensSpeedRound)
    #expect(locked.speedRoundDetail == L.SpeedRound.locked(needed: SpeedRound.minimumMasteredCount, mastered: SpeedRound.minimumMasteredCount - 1))

    master(cells[cells.count - 1])
    let open = QuizHubModel(practice: practice, level: .advanced, at: day(4))
    #expect(open.opensSpeedRound)
    #expect(open.speedRoundDetail == L.SpeedRound.description)
    let mastery = Mastery(level: .advanced, record: practice.record)
    #expect(open.masteryDetail == L.Mastery.hubSummary(mastery.masteredPatternCount, mastery.patternCount, mastery.masteredVerbCount, mastery.verbCount))
    #expect(mastery.masteredPatternCount > 0)
  }
}

// Nested in QuizTests so that its .serialized trait keeps these from racing it over Current.
extension QuizTests {
  @MainActor
  @Suite("The last result, kept by quizzes")
  struct LastResultTests {
    /// A fresh store for the test, since the unit-test world's is shared. Each test puts back an
    /// empty one with `defer`.
    private func freshPractice() -> PracticeStore {
      let practice = PracticeStore(getterSetter: GetterSetterFake())
      Current.practice = practice
      return practice
    }

    private func started(_ scope: QuizScope = .allVerbs, level: QuizLevel = .intermediate) -> Quiz {
      Current.settings.quizLevel = level
      let quiz = Quiz(timerInterval: 0.001, randomSource: SeededRNG(seed: 11))
      quiz.start(scope: scope)
      return quiz
    }

    /// Answers the first question wrongly and the rest rightly, re-ask included.
    private func finishMissingFirst(_ quiz: Quiz) throws {
      var isFirst = true
      while quiz.isInProgress {
        let question = try #require(quiz.currentQuestion)
        quiz.submitAnswer(isFirst ? "definitelywrong" : question.correctAnswer)
        isFirst = false
        if quiz.correction != nil {
          quiz.continueAfterCorrection()
        }
      }
    }

    @Test func aFinishedQuizKeepsItsResult() throws {
      let practice = freshPractice()
      defer { Current.practice = PracticeStore(getterSetter: GetterSetterFake()) }
      let quiz = started()
      try finishMissingFirst(quiz)

      let result = try #require(practice.lastResult)
      #expect(result.kind == .allVerbs)
      #expect(result.level == .intermediate)
      #expect(result.correctCount == Quiz.questionCount - 1)
      #expect(result.questionCount == Quiz.questionCount)
      #expect(result.score == quiz.score)
      #expect(Date.now.timeIntervalSince(result.date) < 60)
    }

    @Test func tenMoreReplacesItWithTheSessionSoFar() throws {
      let practice = freshPractice()
      defer { Current.practice = PracticeStore(getterSetter: GetterSetterFake()) }
      let quiz = started()
      try finishMissingFirst(quiz)
      quiz.continueSession()
      try finishMissingFirst(quiz)

      let result = try #require(practice.lastResult)
      #expect(result.questionCount == 2 * Quiz.questionCount)
      #expect(result.correctCount == 2 * Quiz.questionCount - 2)
      #expect(result.score == quiz.score)
    }

    @Test func aQuitQuizKeepsNothing() throws {
      let practice = freshPractice()
      defer { Current.practice = PracticeStore(getterSetter: GetterSetterFake()) }
      let quiz = started()
      let question = try #require(quiz.currentQuestion)
      quiz.submitAnswer(question.correctAnswer)
      quiz.quit()

      #expect(practice.lastResult == nil)
    }

    @Test func aRecordSessionKeepsNoLevel() throws {
      let practice = freshPractice()
      defer { Current.practice = PracticeStore(getterSetter: GetterSetterFake()) }
      let verb = try #require(Verb.verbs["singen"])
      practice.recordAnswer(verb: verb, conjugationgroup: .präteritumIndikativ(.firstSingular), readingIndex: 0, answer: .wrong, at: .now)
      let quiz = started(.recordSession(.mistakes))
      try finishMissingFirst(quiz)

      let result = try #require(practice.lastResult)
      #expect(result.kind == .mistakes)
      #expect(result.level == nil)
    }

    @Test func aVerbPageQuizNamesItsVerb() throws {
      let practice = freshPractice()
      defer { Current.practice = PracticeStore(getterSetter: GetterSetterFake()) }
      let verb = try #require(Verb.verbs["fahren"])
      let quiz = started(.verbPage(verb, readingIndex: 0))
      try finishMissingFirst(quiz)

      let result = try #require(practice.lastResult)
      #expect(result.kind == .verbPage)
      #expect(result.subject == "fahren")
      #expect(result.questionCount == QuizScope.verbPageQuestionCount)
    }
  }
}

// Nested in QuizTests, whose .serialized trait keeps these from racing it over Current.
extension QuizTests {
  @MainActor
  @Suite("Reset Practice")
  struct ResetPracticeTests {
    /// Fresh stores for the test, put back by `restore` with `defer`, since the unit-test world's
    /// are shared.
    private func freshWorld() -> (practice: PracticeStore, learnerVerbs: LearnerVerbStore, restore: () -> Void) {
      let (oldPractice, oldLearnerVerbs) = (Current.practice, Current.learnerVerbs)
      let practice = PracticeStore(getterSetter: GetterSetterFake())
      let learnerVerbs = LearnerVerbStore(getterSetter: GetterSetterFake())
      Current.practice = practice
      Current.learnerVerbs = learnerVerbs
      QuizErrorHistory.clear(getterSetter: Current.getterSetter)
      return (practice, learnerVerbs, {
        Current.practice = oldPractice
        Current.learnerVerbs = oldLearnerVerbs
        QuizErrorHistory.clear(getterSetter: Current.getterSetter)
      })
    }

    @Test func aLearnerWhoHasOnlyOpenedWeakVerbsCanReset() throws {
      let world = freshWorld()
      defer { world.restore() }
      let machen = try #require(Verb.verbs["machen"])
      #expect(!Current.hasPracticeToReset)

      world.learnerVerbs.recordOpen(machen)
      world.practice.recordLookup(machen, reschedules: true, at: .now)
      #expect(world.practice.isEmpty)
      #expect(Current.hasPracticeToReset)

      Current.resetPractice()
      #expect(!world.learnerVerbs.hasOpened(machen))
      #expect(world.learnerVerbs.recentVerbs.map(\.infinitiv) == ["machen"])
      #expect(!Current.hasPracticeToReset)
    }

    @Test func theErrorHistoryAloneOffersAReset() {
      let world = freshWorld()
      defer { world.restore() }
      QuizErrorHistory.record(QuizErrorRecord(infinitiv: "singen", conjugationgroupKey: "präteritumIndikativ", familyDescription: "", userAnswer: "singte", correctAnswer: "sang", timestamp: .now), getterSetter: Current.getterSetter)
      #expect(Current.hasPracticeToReset)

      Current.resetPractice()
      #expect(QuizErrorHistory.load(getterSetter: Current.getterSetter).isEmpty)
      #expect(!Current.hasPracticeToReset)
    }

    /// Each thing the store's reset forgets offers a reset on its own, and the challenges' results,
    /// which it keeps, do not.
    @Test func eachThingResetForgetsOffersAReset() throws {
      let singen = try #require(Verb.verbs["singen"])
      let keep: [(String, (PracticeStore) -> Void)] = [
        ("record", { $0.recordAnswer(verb: singen, conjugationgroup: .präteritumIndikativ(.firstSingular), readingIndex: 0, answer: .right, at: .now) }),
        ("last result", { $0.recordResult(LastQuizResult(kind: .allVerbs, subject: nil, level: .beginner, score: 10, correctCount: 1, secondAttemptCount: 0, questionCount: 10, date: .now)) }),
        ("Speed Round best", { $0.recordSpeedRound(7) }),
        ("streak", { $0.recordDailySession() }),
        ("level best", { $0.recordRankedScore(50, level: .beginner) }),
        ("card dismissal", { $0.dismissCard() })
      ]
      for (name, write) in keep {
        let practice = PracticeStore(getterSetter: GetterSetterFake())
        write(practice)
        #expect(practice.hasAnythingToReset, "\(name)")
        practice.reset()
        #expect(!practice.hasAnythingToReset, "\(name)")
      }

      let practice = PracticeStore(getterSetter: GetterSetterFake())
      practice.recordChallenge(DailyChallengeResult(key: DailyChallenge.Key(date: .now, level: .beginner), outcomes: [.right]))
      #expect(!practice.hasAnythingToReset)
    }
  }
}
