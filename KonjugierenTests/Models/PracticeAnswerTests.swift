// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing

/// What each kind of answer does to the practice record (Josh's D2, D3, and D5, 2026-11-27), all
/// on injected dates far from the run's own, so that no expectation depends on the wall clock.
@MainActor
@Suite("What an answer does to the record")
struct PracticeAnswerTests {
  static let calendar = Calendar.current

  /// Noon on a day in June 2026, so that a few hours either way stay on the same day.
  static func day(_ offset: Int) -> Date {
    let noon = calendar.date(from: DateComponents(year: 2026, month: 6, day: 1, hour: 12)) ?? .distantPast
    return calendar.date(byAdding: .day, value: offset, to: noon) ?? noon
  }

  private let item = PracticeItem.keyConjugation(infinitiv: "fahren", readingIndex: 0, stem: .präsens)

  /// A record whose item sits in the second box, due on day 3, its last answer right.
  private func raisedOnce() -> PracticeRecord {
    var record = PracticeRecord()
    record.recordAnswer(item, answer: .right, at: Self.day(0), calendar: Self.calendar)
    return record
  }

  /// A record whose item was missed on day 0, due on day 1.
  private func missed() -> PracticeRecord {
    var record = PracticeRecord()
    record.recordAnswer(item, answer: .wrong, at: Self.day(0), calendar: Self.calendar)
    return record
  }

  private func box(_ record: PracticeRecord) -> Int? {
    record.entry(for: item)?.schedule.box
  }

  @Test func aRightFirstAnswerRaisesADueItemAndTakesItsMissOff() {
    var record = missed()
    record.recordAnswer(item, answer: .right, at: Self.day(1), calendar: Self.calendar)
    #expect(box(record) == 1)
    #expect(record.missedItems().isEmpty)
  }

  @Test func aWrongAnswerSendsTheItemBackAndOntoTheList() {
    var record = raisedOnce()
    record.recordAnswer(item, answer: .wrong, at: Self.day(3), calendar: Self.calendar)
    #expect(box(record) == 0)
    #expect(record.missedItems() == [item])
  }

  @Test func aSlipsRepairRaisesADueItemAndLeavesItsMiss() {
    var record = missed()
    record.recordAnswer(item, answer: .repairedSlip, at: Self.day(1), calendar: Self.calendar)
    #expect(box(record) == 1)
    #expect(record.missedItems() == [item])
  }

  @Test func aSlipsRepairPutsNothingOnTheList() {
    var record = raisedOnce()
    record.recordAnswer(item, answer: .repairedSlip, at: Self.day(3), calendar: Self.calendar)
    #expect(box(record) == 2)
    #expect(record.missedItems().isEmpty)
  }

  @Test func aDiagnosissRepairCountsAsWrong() {
    var record = raisedOnce()
    record.recordAnswer(item, answer: .repairedDiagnosis, at: Self.day(3), calendar: Self.calendar)
    #expect(box(record) == 0)
    #expect(record.entry(for: item)?.schedule.due == Self.calendar.startOfDay(for: Self.day(4)))
    #expect(record.missedItems() == [item])
  }

  /// A re-ask asked after midnight finds its item due, and still moves nothing.
  @Test func aRightReaskMovesNothingEvenWhenTheItemIsDue() {
    var record = missed()
    record.recordAnswer(item, answer: .rightReask, at: Self.day(0), calendar: Self.calendar)
    #expect(box(record) == 0)
    #expect(record.missedItems() == [item])
    record.recordAnswer(item, answer: .rightReask, at: Self.day(1), calendar: Self.calendar)
    #expect(box(record) == 0)
    #expect(record.missedItems() == [item])
  }

  @Test func aCellThatCannotRaiseStillTakesAMissOff() {
    var record = missed()
    record.recordAnswer(item, answer: .right, at: Self.day(1), canRaise: false, calendar: Self.calendar)
    #expect(box(record) == 0)
    #expect(record.missedItems().isEmpty)
  }

  @Test func aCellThatCannotRaiseStillSendsTheItemBack() {
    var record = raisedOnce()
    record.recordAnswer(item, answer: .wrong, at: Self.day(3), canRaise: false, calendar: Self.calendar)
    #expect(box(record) == 0)
    #expect(record.missedItems() == [item])
  }

  /// An item first met on a cell that cannot raise it enters the first box, due the next day,
  /// as a lookup's item does, rather than sitting due at once.
  @Test func aCellThatCannotRaiseEntersANewItemInTheFirstBox() {
    var record = PracticeRecord()
    record.recordAnswer(item, answer: .right, at: Self.day(0), canRaise: false, calendar: Self.calendar)
    #expect(box(record) == 0)
    #expect(record.entry(for: item)?.schedule.due == Self.calendar.startOfDay(for: Self.day(1)))
    #expect(record.entry(for: item)?.lastAnswerWasRight == true)
  }

  @Test(arguments: [
    // fahren's Präsens changes its vowel for du and er only.
    ("fahren", Conjugationgroup.präsensIndikativ(.thirdSingular), true),
    ("fahren", .präsensIndikativ(.secondSingular), true),
    ("fahren", .präsensIndikativ(.firstSingular), false),
    ("fahren", .präsensIndikativ(.firstPlural), false),
    ("fahren", .präsensIndikativ(.secondPlural), false),
    ("fahren", .imperativ(.secondSingular), false),
    ("fahren", .imperativ(.secondPlural), false),
    ("fahren", .präsensKonjunktivI(.thirdSingular), false),
    ("fahren", .präsenspartizip, false),
    // geben's du Imperativ shows the i that gibt does.
    ("geben", .imperativ(.secondSingular), true),
    ("geben", .imperativ(.secondPlural), false),
    // kommen's Präsens has no stem change, so every cell shows what kommt shows.
    ("kommen", .präsensIndikativ(.firstPlural), true),
    ("kommen", .imperativ(.secondSingular), true),
    // Every Präteritum cell shows the past stem.
    ("fahren", .präteritumIndikativ(.firstPlural), true),
    ("fahren", .präteritumKonjunktivII(.firstSingular), true),
    // The Perfekt's key conjugation shows the auxiliary, which the bare participle leaves out.
    ("bleiben", .perfektpartizip, false),
    ("bleiben", .perfektIndikativ(.thirdSingular), true),
    ("bleiben", .perfektKonjunktivI(.firstPlural), true),
    ("bleiben", .plusquamperfektIndikativ(.secondSingular), true),
    // A weak verb's pattern is any weak verb's cell, so every cell may raise it.
    ("machen", .präsensIndikativ(.firstPlural), true),
    ("machen", .perfektpartizip, true)
  ])
  func aCellRaisesItsItemOnlyWhenItShowsWhatTheKeyConjugationShows(infinitiv: String, cell: Conjugationgroup, canRaise: Bool) throws {
    let verb = try #require(Verb.verbs[infinitiv])
    #expect(PracticeExercise(conjugationgroup: cell, of: verb, readingIndex: 0).canRaise == canRaise)
  }

  private func mastery(after cells: [Conjugationgroup], of infinitiv: String, stem: PracticeItem.Stem) throws -> MasteryState {
    let practice = PracticeStore(getterSetter: GetterSetterFake(), calendar: Self.calendar)
    let verb = try #require(Verb.verbs[infinitiv])
    for (index, cell) in cells.enumerated() {
      practice.recordAnswer(verb: verb, conjugationgroup: cell, readingIndex: 0, answer: .right, at: Self.day(3 * index))
    }
    return practice.record.masteryState(of: .keyConjugation(infinitiv: infinitiv, readingIndex: 0, stem: stem))
  }

  @Test func wirFahrenTwiceDoesNotMasterFährt() throws {
    #expect(try mastery(after: [.präsensIndikativ(.firstPlural), .präsensIndikativ(.firstPlural)], of: "fahren", stem: .präsens) == .learning)
    #expect(try mastery(after: [.präsensIndikativ(.firstPlural), .imperativ(.secondPlural)], of: "fahren", stem: .präsens) == .learning)
    #expect(try mastery(after: [.präsensIndikativ(.thirdSingular), .präsensIndikativ(.thirdSingular)], of: "fahren", stem: .präsens) == .mastered)
  }

  @Test func gebliebenTwiceDoesNotMasterIstGeblieben() throws {
    #expect(try mastery(after: [.perfektpartizip, .perfektpartizip], of: "bleiben", stem: .perfekt) == .learning)
    #expect(try mastery(after: [.perfektIndikativ(.thirdSingular), .perfektIndikativ(.thirdSingular)], of: "bleiben", stem: .perfekt) == .mastered)
  }

  @Test func aWrongWirFahrenSendsFährtBack() throws {
    let practice = PracticeStore(getterSetter: GetterSetterFake(), calendar: Self.calendar)
    let fahren = try #require(Verb.verbs["fahren"])
    let fährt = PracticeItem.keyConjugation(infinitiv: "fahren", readingIndex: 0, stem: .präsens)
    practice.recordAnswer(verb: fahren, conjugationgroup: .präsensIndikativ(.thirdSingular), readingIndex: 0, answer: .right, at: Self.day(0))
    practice.recordAnswer(verb: fahren, conjugationgroup: .präsensIndikativ(.thirdSingular), readingIndex: 0, answer: .right, at: Self.day(3))
    #expect(practice.record.masteryState(of: fährt) == .mastered)

    practice.recordAnswer(verb: fahren, conjugationgroup: .präsensIndikativ(.firstPlural), readingIndex: 0, answer: .wrong, at: Self.day(4))

    #expect(practice.record.entry(for: fährt)?.schedule.box == 0)
    #expect(practice.missedItems() == [fährt])
  }
}

// Nested in QuizTests so that its .serialized trait keeps these from racing it over Current.
extension QuizTests {
  @MainActor
  @Suite("Answers in the record")
  struct AnswerRecordTests {
    private static func day(_ offset: Int) -> Date {
      PracticeAnswerTests.day(offset)
    }

    /// A fresh record for the test, on the calendar the dates are built with. Each test puts back
    /// an empty one with `defer`.
    private func freshPractice() -> PracticeStore {
      let practice = PracticeStore(getterSetter: GetterSetterFake(), calendar: PracticeAnswerTests.calendar)
      Current.practice = practice
      return practice
    }

    private func restore() {
      Current.practice = PracticeStore(getterSetter: GetterSetterFake())
    }

    private func started(_ scope: QuizScope, on date: Date) -> Quiz {
      Current.settings.quizLevel = .elementary
      let quiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 3), now: { date })
      quiz.start(scope: scope)
      return quiz
    }

    /// Answers every remaining question right at the first attempt, the re-asks included.
    private func finishRight(_ quiz: Quiz) throws {
      while quiz.isInProgress {
        quiz.submitAnswer(try #require(quiz.currentQuestion).correctAnswer)
      }
    }

    private func miss(_ quiz: Quiz) {
      quiz.submitAnswer("definitelywrong")
      quiz.continueAfterCorrection()
    }

    private func item(of question: QuizItem) -> PracticeItem {
      PracticeItem.exercised(by: question.conjugationgroup, of: question.verb, readingIndex: question.readingIndex)
    }

    /// Four strong verbs' Präteritum key conjugations, answered right on day -5 and due on day 0,
    /// so that none is on My Mistakes when the Review begins.
    private func dueKeyConjugations(_ practice: PracticeStore) -> [Verb] {
      let verbs = QuizRecordSessionTests.strongVerbs(4)
      for verb in verbs {
        practice.recordAnswer(verb: verb, conjugationgroup: .präteritumIndikativ(.thirdSingular), readingIndex: 0, answer: .right, at: Self.day(-5))
      }
      return verbs
    }

    /// The first question's re-ask comes three questions later. The last question's comes next,
    /// one tap after the correction showed the answer.
    @Test(arguments: [0, 3])
    func aRightReaskLeavesTheMissUntilALaterRightAnswer(missedIndex: Int) throws {
      let practice = Current.practice
      defer { restore() }
      _ = dueKeyConjugations(practice)
      let review = started(.recordSession(.review), on: Self.day(0))
      #expect(review.questions.count == 4)
      let missedItem = item(of: review.questions[missedIndex])

      while review.isInProgress {
        let question = try #require(review.currentQuestion)
        if review.currentIndex == missedIndex {
          miss(review)
        } else {
          review.submitAnswer(question.correctAnswer)
        }
      }

      #expect(review.questions.count == 5)
      #expect(review.questions.last { $0.isReask }?.isCorrect == true)
      #expect(practice.missedItems() == [missedItem])
      #expect(practice.record.entry(for: missedItem)?.schedule.box == 0)

      let mistakes = started(.recordSession(.mistakes), on: Self.day(1))
      #expect(mistakes.questions.map(item(of:)) == [missedItem])
      try finishRight(mistakes)

      #expect(practice.missedItems().isEmpty)
    }

    @Test func aRepairedDiagnosisStartsTheItemOverAndPutsItOnTheList() throws {
      let practice = Current.practice
      defer { restore() }
      let gehen = try #require(Verb.verbs["gehen"])
      let ging = PracticeItem.keyConjugation(infinitiv: "gehen", readingIndex: 0, stem: .präteritum)
      practice.recordAnswer(verb: gehen, conjugationgroup: .präteritumIndikativ(.thirdSingular), readingIndex: 0, answer: .right, at: Self.day(-5))
      #expect(practice.record.entry(for: ging)?.schedule.box == 1)

      let quiz = started(.recordSession(.review), on: Self.day(0))
      #expect(quiz.questions.map(item(of:)) == [ging])
      quiz.submitAnswer("gehte")
      #expect(quiz.isAwaitingSecondAttempt)
      #expect(quiz.currentQuestion?.firstAttemptDiagnosis != nil)
      quiz.submitAnswer("ging")

      #expect(quiz.questions[0].state == .correctOnSecondAttempt)
      #expect(quiz.score == Quiz.pointsPerSecondAttempt)
      #expect(practice.record.entry(for: ging)?.schedule.box == 0)
      #expect(practice.missedItems() == [ging])
    }

    /// bliep for blIEb changes a letter the conjugator does not mark.
    @Test func aRepairedSlipRaisesADueItemAndLeavesItsMiss() throws {
      let practice = Current.practice
      defer { restore() }
      let bleiben = try #require(Verb.verbs["bleiben"])
      let blieb = PracticeItem.keyConjugation(infinitiv: "bleiben", readingIndex: 0, stem: .präteritum)
      practice.recordAnswer(verb: bleiben, conjugationgroup: .präteritumIndikativ(.thirdSingular), readingIndex: 0, answer: .wrong, at: Self.day(-2))

      let quiz = started(.recordSession(.review), on: Self.day(0))
      let question = try #require(quiz.currentQuestion)
      #expect(item(of: question) == blieb)
      let slip = "bliep"
      try #require(question.isSlip(slip))
      quiz.submitAnswer(slip)
      #expect(quiz.isAwaitingSecondAttempt)
      #expect(quiz.currentQuestion?.firstAttemptDiagnosis == nil)
      quiz.submitAnswer("blieb")

      #expect(quiz.questions[0].state == .correctOnSecondAttempt)
      #expect(practice.record.entry(for: blieb)?.schedule.box == 1)
      #expect(practice.missedItems() == [blieb])
    }

    /// The quiz's clock, not the wall clock, dates the miss.
    @Test func aMissOnDayZeroIsDueInDayOnesDailySession() throws {
      let practice = Current.practice
      defer { restore() }
      let machen = try #require(Verb.verbs["machen"])
      let pattern = PracticeItem.pattern(of: .perfektIndikativ(.secondPlural))
      practice.recordAnswer(verb: machen, conjugationgroup: .perfektIndikativ(.secondPlural), readingIndex: 0, answer: .right, at: Self.day(-5))

      let review = started(.recordSession(.review), on: Self.day(0))
      #expect(review.questions.map(item(of:)) == [pattern])
      miss(review)
      review.quit()

      #expect(practice.record.entry(for: pattern)?.lastAnswered == Self.day(0))
      #expect(practice.dueItems(at: Self.day(1)) == [pattern])
      let daily = started(.daily(), on: Self.day(1))
      #expect(daily.questions.contains { item(of: $0) == pattern })
      daily.quit()
    }
  }
}
