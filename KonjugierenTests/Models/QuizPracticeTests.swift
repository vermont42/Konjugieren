// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing

// Nested in QuizTests so that its .serialized trait keeps these from racing it over Current.
extension QuizTests {
  @MainActor
  @Suite("Practice record")
  struct PracticeTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private var tenDaysAgo: Date {
      now.addingTimeInterval(-10 * 86_400)
    }

    /// A quiz on the test's clock, which the due items are counted against.
    private func makeQuiz(seed: UInt64) -> Quiz {
      let now = now
      return Quiz(timerInterval: 0.001, randomSource: SeededRNG(seed: seed), now: { now })
    }

    /// A strong verb with one reading in the Elementary band, so that its key conjugations are
    /// unambiguous.
    private func strongBandVerb(excluding excluded: Set<String> = []) throws -> Verb {
      try #require(Quiz.defaultVerbs(for: .elementary).first { verb in
        verb.readings.count == 1 && QuizDraw.isStrong(verb.primaryReading) && !QuizDraw.isCore(verb) && !excluded.contains(verb.infinitiv)
      })
    }

    private func item(of question: QuizItem) -> PracticeItem {
      .exercised(by: question.conjugationgroup, of: question.verb, readingIndex: question.readingIndex)
    }

    @Test func answersAreRecordedAsGivenAndKeptOnQuit() throws {
      let practice = Current.practice
      Current.settings.quizLevel = .elementary
      let quiz = makeQuiz(seed: 11)
      quiz.start()
      let first = try #require(quiz.currentQuestion)
      quiz.submitAnswer(first.correctAnswer)
      let second = try #require(quiz.currentQuestion)
      quiz.submitAnswer("definitelywrong")
      quiz.continueAfterCorrection()

      quiz.quit()

      #expect(practice.record.entry(for: item(of: first))?.lastAnswered != nil)
      #expect(practice.record.entry(for: item(of: second))?.lastAnswerWasRight == false)
      #expect(practice.record.entries.count <= 2)
    }

    @Test func everyScopeWritesToTheRecord() throws {
      let practice = Current.practice
      let machen = try #require(Verb.verbs["machen"])
      let quiz = makeQuiz(seed: 3)
      quiz.start(scope: .verbPage(machen, readingIndex: 0))
      let question = try #require(quiz.currentQuestion)

      quiz.submitAnswer(question.correctAnswer)

      #expect(practice.record.entry(for: item(of: question))?.lastAnswerWasRight == true)
      quiz.quit()
    }

    @Test func dueItemsAreLimitedToTheLevelAndTheBandInTheRecordsOrder() throws {
      let verb = try strongBandVerb()
      let rare = try #require(Verb.verbs.values.sorted { $0.infinitiv < $1.infinitiv }.first { verb in
        verb.readings.count == 1 && QuizDraw.isStrong(verb.primaryReading) && !verb.isIn(.top1000)
      })
      let items: [PracticeItem] = [
        .keyConjugation(infinitiv: verb.infinitiv, readingIndex: 0, stem: .präteritum),
        .keyConjugation(infinitiv: rare.infinitiv, readingIndex: 0, stem: .präsens),
        .pattern(tableKey: "futur_indikativ", person: "fs"),
        .keyConjugation(infinitiv: verb.infinitiv, readingIndex: 0, stem: .präsens),
        .pattern(tableKey: "praesens_indikativ", person: "fs"),
        .pattern(tableKey: "perfekt_indikativ", person: "ts"),
        .pattern(tableKey: "imperativ", person: "sp")
      ]
      var generator = SeededRNG(seed: 5)

      let questions = QuizDraw.dueQuestions(for: items, level: .elementary, verbs: Quiz.defaultVerbs(for: .elementary), using: &generator)

      // Elementary asks the Präteritum only of sein, haben, and the modals, and no Futur; the rare
      // verb is beyond its band.
      #expect(questions.map(\.conjugationgroup) == [.präsensIndikativ(.thirdSingular), .präsensIndikativ(.firstSingular), .perfektIndikativ(.thirdSingular)])
      #expect(questions[0].verb == verb)
      #expect(questions.dropFirst().allSatisfy { question in
        question.verb.reading(at: question.readingIndex).map { !QuizDraw.isStrong($0) } == true
      })
      #expect(questions.map { PracticeItem.exercised(by: $0.conjugationgroup, of: $0.verb, readingIndex: $0.readingIndex) } == [items[3], items[4], items[5]])
    }

    // Due items join from Ten More on, so that the first round is the level's own mix (Josh,
    // 2026-11-27). `RoundMixTests` checks the first round over many seeds.
    @Test func aDefaultSessionMixesInDueItemsFromTenMore() throws {
      let practice = Current.practice
      let verb = try strongBandVerb()
      practice.recordAnswer(verb: verb, conjugationgroup: .präsensIndikativ(.secondSingular), readingIndex: 0, answer: .wrong, at: tenDaysAgo)
      Current.settings.quizLevel = .elementary

      for seed in UInt64(1)...5 {
        let quiz = makeQuiz(seed: seed)
        quiz.start()
        #expect(quiz.questions.count == Quiz.questionCount)
        let askedTheVerb = quiz.questions.contains { $0.verb == verb }
        try QuizDriver.finish(quiz)
        let start = quiz.questions.count
        quiz.continueSession()
        // A first round that asked the verb's Präsens has exercised the item, which Ten More then
        // leaves alone.
        #expect(askedTheVerb || quiz.questions.dropFirst(start).contains { $0.verb == verb && $0.conjugationgroup == .präsensIndikativ(.thirdSingular) }, "seed \(seed)")
        quiz.quit()
      }
    }

    /// Six items due, of the two rarest strong verbs at Advanced, so that a round's own draw asks
    /// them by chance almost never. The first round asks none, and each Ten More asks three.
    @Test func tenMoreTakesAtMostThreeDueItems() throws {
      let verbs = Verb.verbs.values
        .filter { $0.readings.count == 1 && QuizDraw.isStrong($0.primaryReading) && !QuizDraw.isDerivative($0.primaryReading) }
        .sorted { $0.frequency > $1.frequency }
        .prefix(2)
      let cells: [Conjugationgroup] = [.präsensIndikativ(.thirdSingular), .präteritumIndikativ(.thirdSingular), .perfektIndikativ(.thirdSingular)]
      Current.settings.quizLevel = .advanced

      for seed in UInt64(1)...5 {
        // Each seed's own record, since a session answers its due items and they stop being due.
        let practice = PracticeStore(getterSetter: GetterSetterFake())
        Current.practice = practice
        for verb in verbs {
          for cell in cells {
            practice.recordAnswer(verb: verb, conjugationgroup: cell, readingIndex: 0, answer: .wrong, at: tenDaysAgo)
          }
        }
        let due = Set(practice.dueItems(at: now))
        try #require(due.count == verbs.count * cells.count)
        let quiz = makeQuiz(seed: seed)
        quiz.start()
        #expect(!quiz.questions.contains { due.contains(item(of: $0)) }, "seed \(seed)")
        for round in 1...2 {
          try QuizDriver.finish(quiz)
          let start = quiz.questions.count
          quiz.continueSession()
          let asked = quiz.questions.dropFirst(start).map(item(of:))
          #expect(asked.filter(due.contains).count == QuizDraw.dueItemLimit, "seed \(seed), round \(round + 1)")
        }
        quiz.quit()
      }
    }

    @Test func aScopedQuizMixesInNothing() throws {
      let practice = Current.practice
      let verb = try strongBandVerb()
      practice.recordAnswer(verb: verb, conjugationgroup: .präsensIndikativ(.secondSingular), readingIndex: 0, answer: .wrong, at: tenDaysAgo)
      let machen = try #require(Verb.verbs["machen"])

      for scope in [QuizScope.myVerbs([machen]), .verbPage(machen, readingIndex: 0)] {
        let quiz = makeQuiz(seed: 2)
        quiz.start(scope: scope)
        #expect(quiz.questions.allSatisfy { $0.verb == machen })
        quiz.quit()
      }
      #expect(!QuizScope.myVerbs([machen]).mixesDueItems)
      #expect(QuizScope.allVerbs.mixesDueItems)
    }
  }
}
