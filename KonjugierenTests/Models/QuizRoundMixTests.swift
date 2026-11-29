// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing

// Nested in QuizTests so that its .serialized trait keeps these from racing it over Current.
extension QuizTests {
  /// What a round promises, checked over several seeds, since a single seed can pass by luck: a
  /// round asks no question twice, Ten More asks none of the session's earlier ones while others
  /// remain, the default round's mix counts its choice, due items join from Ten More on, and a
  /// custom quiz relaxes a level's restriction only for a conjugationgroup the learner chose.
  @MainActor
  @Suite("A round's mix and its distinct questions")
  struct RoundMixTests {
    // Twelve seeds, not forty: every quiz started here costs a draw over the band, and every one
    // finished recomputes Mastery for the achievements, and Josh asked on 2026-11-28 that the
    // suite's run not grow much. `QuizVerbMixTests` keeps forty seeds of the bare draw.
    private static let seeds = Array(UInt64(1)...12)

    /// Each level's first rounds from `Quiz.start`, drawn once for the suite, since a round at
    /// Advanced takes tens of milliseconds in a debug build.
    private static let firstRounds = drawFirstRounds()

    private static func drawFirstRounds() -> [QuizLevel: [[QuizItem]]] {
      var rounds: [QuizLevel: [[QuizItem]]] = [:]
      for level in QuizLevel.allCases {
        for seed in seeds {
          let quiz = startedQuiz(.allVerbs, level: level, seed: seed)
          rounds[level, default: []].append(quiz.questions)
          quiz.quit()
        }
      }
      return rounds
    }

    /// With `freshRecord`, the default, the quiz starts over an empty practice record, so that no
    /// item another suite left due joins a Ten More round.
    private static func startedQuiz(_ scope: QuizScope, level: QuizLevel, seed: UInt64, now: Date = .now, freshRecord: Bool = true) -> Quiz {
      if freshRecord {
        Current.practice = PracticeStore(getterSetter: GetterSetterFake())
      }
      Current.settings.quizLevel = level
      let quiz = Quiz(timerInterval: 0.001, randomSource: SeededRNG(seed: seed), now: { now })
      quiz.start(scope: scope)
      return quiz
    }

    private static func finishRight(_ quiz: Quiz) {
      while quiz.isInProgress, let question = quiz.currentQuestion {
        quiz.submitAnswer(question.correctAnswer)
      }
    }

    private func reading(_ question: QuizItem) -> Reading {
      question.verb.reading(at: question.readingIndex) ?? question.verb.primaryReading
    }

    private func keys(_ questions: some Sequence<QuizItem>) -> [QuizQuestionKey] {
      questions.filter { !$0.isReask }.map(\.questionKey)
    }

    /// Every question a scope holds at a level, written out from the pool rather than asked of
    /// the draw: each admitted reading of each verb, in each cell of a kind that admits it.
    private func everyQuestion(of scope: QuizScope, level: QuizLevel) -> Set<QuizQuestionKey> {
      var all: Set<QuizQuestionKey> = []
      for verb in scope.verbs ?? [] {
        for (index, reading) in verb.readings.enumerated() where scope.admits(reading, region: .north) {
          for entry in scope.pool(level: level) where entry.verbs.admits(verb, reading: reading) {
            for cell in entry.cells where reading.has(cell) {
              all.insert(QuizQuestionKey(infinitiv: verb.infinitiv, conjugationgroup: cell, readingIndex: index))
            }
          }
        }
      }
      return all
    }

    // T1: the five strong questions are of the round, the choice's verb counted, at every level.
    @Test(arguments: QuizLevel.allCases)
    func aFirstRoundIsItsLevelsMixWithTheChoiceCounted(level: QuizLevel) {
      let band = Set(Quiz.defaultVerbs(for: level).map(\.infinitiv))
      let rounds = Self.firstRounds[level] ?? []
      #expect(rounds.count == Self.seeds.count)
      for (seed, round) in zip(Self.seeds, rounds) {
        #expect(round.count == Quiz.questionCount, "seed \(seed)")
        #expect(round.allSatisfy { band.contains($0.verb.infinitiv) }, "seed \(seed)")
        #expect(round.filter { $0.choice != nil }.count == (level == .beginner ? 0 : 1), "seed \(seed)")
        #expect(round.filter { QuizDraw.isStrong(reading($0)) }.count == Quiz.questionCount / 2, "seed \(seed)")
        #expect(round.filter { QuizDraw.isCore($0.verb) }.count >= QuizDraw.minimumCoreQuestions, "seed \(seed)")
        #expect(round.contains { QuizDraw.isDerivative(reading($0)) }, "seed \(seed)")
        if level == .intermediate || level == .advanced {
          let rare = round.filter { QuizDraw.isRareDerivative($0.verb, reading: reading($0)) }.count
          #expect(QuizDraw.rareDerivativeRange.contains(rare), "seed \(seed)")
        }
      }
    }

    // The choice's verb is weak in some rounds, which is what the old draw of nine got wrong.
    @Test func someChoiceAsksAWeakVerb() {
      let choices = QuizLevel.allCases.flatMap { Self.firstRounds[$0] ?? [] }.flatMap { $0.filter { $0.choice != nil } }
      #expect(choices.contains { !QuizDraw.isStrong(reading($0)) })
      #expect(choices.contains { QuizDraw.isStrong(reading($0)) })
    }

    @Test(arguments: QuizLevel.allCases)
    func aFirstRoundAsksNoQuestionTwice(level: QuizLevel) {
      for (seed, round) in zip(Self.seeds, Self.firstRounds[level] ?? []) {
        #expect(Set(keys(round)).count == round.count, "seed \(seed)")
      }
    }

    /// Scopes beyond the default quiz, built on the main actor, where Swift Testing's arguments
    /// are not.
    private func scope(_ index: Int) throws -> QuizScope {
      let gehen = try #require(Verb.verbs["gehen"])
      let myVerbs = try ["gehen", "machen", "sein"].map { try #require(Verb.verbs[$0]) }
      return [
        QuizScope.collection(.modals),
        .myVerbs(myVerbs),
        .custom(CustomQuiz(tables: [.perfektIndikativ]), myVerbs: []),
        .custom(CustomQuiz(verbSet: .collection(.ablautGroup("singen"))), myVerbs: []),
        .verbPage(gehen, readingIndex: 0),
        .recognition(),
        .daily()
      ][index]
    }

    @Test(arguments: 0..<7)
    func noRoundOfAnyScopeAsksAQuestionTwice(scopeIndex: Int) throws {
      let scope = try scope(scopeIndex)
      for seed in Self.seeds {
        let quiz = Self.startedQuiz(scope, level: .elementary, seed: seed)
        let round = keys(quiz.questions)
        #expect(!round.isEmpty)
        #expect(Set(round).count == round.count, "scope \(scopeIndex), seed \(seed)")
        quiz.quit()
      }
    }

    // D9 (a): a scope with fewer than ten questions gets a shorter round, and no Ten More.
    @Test func aOneVerbGroupAtBeginnerAsksItsNineAndOffersNoTenMore() throws {
      let collection = VerbCollection.ablautGroup("bitten")
      try #require(collection.verbs().count == 1)
      let scope = QuizScope.collection(collection)
      #expect(everyQuestion(of: scope, level: .beginner).count == 9)
      // The collection's Quiz button tells VoiceOver the round's length.
      #expect(scope.firstRoundLength(level: .beginner) == 9)
      let spy = Current.analytics as! AnalyticsSpy
      for seed in Self.seeds.prefix(4) {
        let quiz = Self.startedQuiz(scope, level: .beginner, seed: seed)
        #expect(quiz.questions.count == 9, "seed \(seed)")
        #expect(Set(keys(quiz.questions)) == everyQuestion(of: scope, level: .beginner), "seed \(seed)")
        let before = spy.signalNames.count
        Self.finishRight(quiz)
        #expect(quiz.shouldShowResults)
        #expect(!quiz.canContinue, "seed \(seed)")
        quiz.continueSession()
        #expect(quiz.roundCount == 1)
        // A short round's count says how small the scope is, not how the learner did.
        let complete = zip(spy.signalNames, spy.signalParameters).dropFirst(before).first { $0.0 == .completeQuiz }?.1
        #expect(complete?[ParameterKey.questionCount.rawValue] == "9")
      }
    }

    // D9, its second part: Ten More asks none of the session's questions while others remain.
    @Test func tenMoreOverTheModalsAsksNoneOfTheSessionsQuestionsUntilNoneRemain() {
      let scope = QuizScope.collection(.modals)
      let every = everyQuestion(of: scope, level: .beginner)
      #expect(every.count > Quiz.questionCount * 2)
      #expect(scope.firstRoundLength(level: .beginner) == Quiz.questionCount)
      for seed in Self.seeds.prefix(3) {
        let quiz = Self.startedQuiz(scope, level: .beginner, seed: seed)
        var asked: Set<QuizQuestionKey> = []
        var roundLengths: [Int] = []
        var start = 0
        while true {
          let round = keys(quiz.questions.dropFirst(start))
          #expect(Set(round).count == round.count, "seed \(seed)")
          #expect(asked.isDisjoint(with: round), "seed \(seed), round \(roundLengths.count + 1)")
          asked.formUnion(round)
          roundLengths.append(round.count)
          Self.finishRight(quiz)
          guard quiz.canContinue, roundLengths.count < 10 else {
            break
          }
          start = quiz.questions.count
          quiz.continueSession()
        }
        #expect(asked == every, "seed \(seed)")
        #expect(roundLengths.dropLast().allSatisfy { $0 == Quiz.questionCount }, "seed \(seed): \(roundLengths)")
        #expect((1...Quiz.questionCount).contains(roundLengths.last ?? 0), "seed \(seed)")
        #expect(!quiz.canContinue)
      }
    }

    // L10: a custom quiz of verbs alone asks the level's kinds with their restrictions.
    @Test func singensGroupAsACustomQuizAtElementaryAsksNoPräteritum() {
      let scope = QuizScope.custom(CustomQuiz(verbSet: .collection(.ablautGroup("singen"))), myVerbs: [])
      for seed in Self.seeds {
        let quiz = Self.startedQuiz(scope, level: .elementary, seed: seed)
        #expect(quiz.questions.count == Quiz.questionCount)
        #expect(!quiz.questions.contains { $0.conjugationgroup.table == .präteritumIndikativ }, "seed \(seed)")
        quiz.quit()
      }
    }

    // L10: a chosen kind is still relaxed when the learner's verbs fit none of its restriction.
    @Test func aChosenPräteritumKonjunktivIIOverWeakVerbsStillAsksMachte() {
      let scope = QuizScope.custom(CustomQuiz(tables: [.präteritumKonjunktivII], verbSet: .list(["machen"])), myVerbs: [])
      #expect(scope.firstRoundLength(level: .elementary) == ConjugationTable.präteritumKonjunktivII.cells.count)
      for seed in Self.seeds {
        let quiz = Self.startedQuiz(scope, level: .elementary, seed: seed)
        #expect(quiz.questions.count == ConjugationTable.präteritumKonjunktivII.cells.count, "seed \(seed)")
        #expect(quiz.questions.allSatisfy { $0.verb.infinitiv == "machen" && $0.conjugationgroup.table == .präteritumKonjunktivII })
        #expect(quiz.questions.contains { $0.correctAnswer.lowercased() == "machte" })
        quiz.quit()
      }
    }

    /// Strong verbs with one reading in the Elementary band, none core, each with its Präsens key
    /// conjugation missed a day apart, so that the record's order is fixed.
    private func recordWithDueItems(now: Date) throws -> (PracticeStore, [QuizDrawnQuestion]) {
      let practice = PracticeStore(getterSetter: GetterSetterFake())
      Current.practice = practice
      let strong = Quiz.defaultVerbs(for: .elementary).filter { verb in
        verb.readings.count == 1 && QuizDraw.isStrong(verb.primaryReading) && !QuizDraw.isCore(verb)
      }
      let verbs = Array(strong.prefix(5))
      try #require(verbs.count == 5)
      for (offset, verb) in verbs.enumerated() {
        practice.recordAnswer(verb: verb, conjugationgroup: .präsensIndikativ(.secondSingular), readingIndex: 0, answer: .wrong, at: now.addingTimeInterval(Double(-20 + offset) * 86_400))
      }
      try #require(practice.dueItems(at: now).count == 5)
      return (practice, verbs.map { QuizDrawnQuestion(verb: $0, conjugationgroup: .präsensIndikativ(.thirdSingular), readingIndex: 0) })
    }

    // D10 (b): the first round, the ranked one, is the level's own mix whatever is due.
    @Test func aFirstRoundWithItemsDueAsksNoneOfThem() throws {
      let now = Date(timeIntervalSinceReferenceDate: 815_000_000)
      defer { Current.practice = PracticeStore(getterSetter: GetterSetterFake()) }
      for seed in Self.seeds.prefix(6) {
        Current.practice = PracticeStore(getterSetter: GetterSetterFake())
        let withNothingDue = Self.startedQuiz(.allVerbs, level: .elementary, seed: seed, now: now)
        let expected = keys(withNothingDue.questions)
        withNothingDue.quit()
        _ = try recordWithDueItems(now: now)
        let withItemsDue = Self.startedQuiz(.allVerbs, level: .elementary, seed: seed, now: now, freshRecord: false)
        #expect(keys(withItemsDue.questions) == expected, "seed \(seed)")
        withItemsDue.quit()
      }
    }

    // D10 (b): Ten More asks up to three, most overdue first, and none the session has asked.
    @Test func tenMoreAsksUpToThreeDueItems() throws {
      let now = Date(timeIntervalSinceReferenceDate: 815_000_000)
      defer { Current.practice = PracticeStore(getterSetter: GetterSetterFake()) }
      for seed in Self.seeds.prefix(6) {
        let (practice, dueQuestions) = try recordWithDueItems(now: now)
        let quiz = Self.startedQuiz(.allVerbs, level: .elementary, seed: seed, now: now, freshRecord: false)
        let firstRound = quiz.questions.filter { !$0.isReask }
        let exercisedInFirstRound = Set(firstRound.map { PracticeItem.exercised(by: $0.conjugationgroup, of: $0.verb, readingIndex: $0.readingIndex).key })
        Self.finishRight(quiz)
        let start = quiz.questions.count
        let stillDue = practice.dueItems(at: now).map(\.key)
        quiz.continueSession()
        let secondRound = Set(keys(quiz.questions.dropFirst(start)))
        let unasked = dueQuestions.filter { question in
          let key = PracticeItem.exercised(by: question.conjugationgroup, of: question.verb, readingIndex: 0).key
          return stillDue.contains(key) && !exercisedInFirstRound.contains(key)
        }
        let expected = unasked.prefix(QuizDraw.dueItemLimit)
        #expect(expected.count == QuizDraw.dueItemLimit, "seed \(seed)")
        #expect(expected.allSatisfy { secondRound.contains($0.key) }, "seed \(seed)")
        #expect(secondRound.count == Quiz.questionCount)
        quiz.quit()
      }
    }

    // D10 (a): Ten More's round is mixed as a whole too.
    @Test func eachRoundOfTenMoreIsMixedLikeTheFirst() {
      for seed in Self.seeds {
        let quiz = Self.startedQuiz(.allVerbs, level: .elementary, seed: seed)
        Self.finishRight(quiz)
        let start = quiz.questions.count
        quiz.continueSession()
        let secondRound = quiz.questions.dropFirst(start)
        #expect(secondRound.count == Quiz.questionCount, "seed \(seed)")
        #expect(secondRound.filter { QuizDraw.isStrong(reading($0)) }.count == Quiz.questionCount / 2, "seed \(seed)")
        #expect(secondRound.filter { QuizDraw.isCore($0.verb) }.count >= QuizDraw.minimumCoreQuestions, "seed \(seed)")
        quiz.quit()
      }
    }

    // S5: one function answers what a level asks, and the three that asked it apart agree with it.
    @Test(arguments: QuizLevel.allCases)
    func oneFunctionSaysWhatALevelAsks(level: QuizLevel) throws {
      let sein = try #require(Verb.verbs["sein"])
      let singen = try #require(Verb.verbs["singen"])
      let präteritum = Conjugationgroup.präteritumIndikativ(.thirdSingular)
      #expect(level.asks(präteritum, of: sein, reading: sein.primaryReading, withinBand: true) == (level != .beginner))
      #expect(level.asks(präteritum, of: singen, reading: singen.primaryReading, withinBand: false) == (level == .intermediate || level == .advanced))
      #expect(Mastery.stems(askedAt: level, of: singen, readingIndex: 0).contains(.präteritum) == level.asks(präteritum, of: singen, reading: singen.primaryReading, withinBand: false))
      let rare = try #require(Verb.verbs.values.sorted { $0.infinitiv < $1.infinitiv }.first { !$0.isIn(.top1000) && $0.readings.count == 1 })
      let präsens = Conjugationgroup.präsensIndikativ(.thirdSingular)
      #expect(level.asks(präsens, of: rare, reading: rare.primaryReading, withinBand: true) == (level == .advanced))
      #expect(level.asks(präsens, of: rare, reading: rare.primaryReading, withinBand: false))
    }
  }
}
