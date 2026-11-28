// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing

@Suite(.serialized)
@MainActor
struct AnswerSlipTests {
  init() {
    Current.settings.region = .north
    Current.settings.quizLevel = .elementary
  }

  private func item(_ infinitiv: String, _ conjugationgroup: Conjugationgroup, readingIndex: Int = 0) throws -> QuizItem {
    let verb = try #require(Verb.verbs[infinitiv])
    return Quiz().makeQuizItem(verb: verb, conjugationgroup: conjugationgroup, readingIndex: readingIndex)
  }

  @Test(arguments: [
    ("fahrt", "fährt", true),
    ("komst", "kommst", true),
    ("gehne sie", "gehen sie", true),
    ("ubernahme", "übernähme", true),
    ("weis", "weiß", true),
    ("geb", "gib", false),
    ("fährt", "fährt", false),
    ("fahrst", "fährt", false),
    ("kommen", "kommst", false),
    // The conjugator's capitals are the letters ablaut changed, and a wrong one is the lesson,
    // not a typo. A wrong letter beside them is still a slip.
    ("sung", "sAng", false),
    ("sanf", "sAng", true),
    ("snag", "sAng", false),
    ("kame", "kÄme", false),
    ("geschreiben", "geschrIEben", false),
    ("verstandx", "verstAND", true),
    ("bin aufgestandn", "BIN aufgestANDen", true)
  ])
  func slipBetweenSpellings(answer: String, target: String, isSlip: Bool) {
    #expect(AnswerSlip.isSlip(answer, of: target) == isSlip)
  }

  @Test(arguments: [
    ("kommen", Conjugationgroup.präsensIndikativ(.secondSingular), "komst"),
    ("kommen", .präsensIndikativ(.secondSingular), "du komst"),
    ("singen", .präteritumIndikativ(.firstSingular), "sanf"),
    ("übernehmen", .präsensIndikativ(.firstSingular), "ubernehme"),
    ("aufstehen", .perfektIndikativ(.firstSingular), "bin aufgestandn"),
    ("umstoßen", .imperativ(.thirdPlural), "stosen Sie um")
  ])
  func aSlipEarnsAnotherAttempt(infinitiv: String, conjugationgroup: Conjugationgroup, answer: String) throws {
    #expect(try item(infinitiv, conjugationgroup).isSlip(answer))
  }

  // Each is near the right answer and wrong for a reason other than typing: another person,
  // another conjugationgroup, too short to call a slip, or not wrong at all.
  @Test(arguments: [
    ("kommen", Conjugationgroup.präsensIndikativ(.secondSingular), "kommt"),
    // A missing umlaut, yet also ihr fahrt, so it counts as another person rather than a slip,
    // and the diagnosis names it so.
    ("fahren", .präsensIndikativ(.thirdSingular), "fahrt"),
    ("müssen", .präteritumKonjunktivII(.secondSingular), "musstest"),
    ("singen", .präteritumIndikativ(.firstSingular), "sing"),
    ("geben", .imperativ(.secondSingular), "geb"),
    ("fahren", .präsensIndikativ(.thirdSingular), "fährt"),
    ("übernehmen", .präsensIndikativ(.firstSingular), "uebernehme"),
    ("kommen", .präsensIndikativ(.secondSingular), "definitelywrong"),
    // A wrong stem vowel, or a missing umlaut on one, is the conjugation's lesson. fahrst is
    // also the weak conjugation, which the diagnosis names. The ß of weiß is part of the stem
    // the conjugator marks.
    ("singen", .präteritumIndikativ(.firstSingular), "sung"),
    ("singen", .perfektpartizip, "gesangen"),
    ("helfen", .perfektpartizip, "gehelfen"),
    ("finden", .perfektpartizip, "gefinden"),
    ("trinken", .präteritumIndikativ(.firstSingular), "trunk"),
    ("sprechen", .präteritumIndikativ(.firstSingular), "sproch"),
    ("nehmen", .präteritumIndikativ(.firstSingular), "nohm"),
    ("schreiben", .perfektpartizip, "geschreiben"),
    ("bleiben", .perfektpartizip, "gebleiben"),
    ("kommen", .präteritumKonjunktivII(.firstSingular), "kame"),
    ("fahren", .präsensIndikativ(.secondSingular), "fahrst"),
    ("wissen", .präsensIndikativ(.firstSingular), "weis"),
    // Another cell as grading spells it: with a digraph, or as Duden's other conjugation of it
    // (stünden beside ständen, kämt beside kämet).
    ("fahren", .präsensIndikativ(.secondSingular), "faehrt"),
    ("laufen", .präsensIndikativ(.secondSingular), "laeuft"),
    ("stehen", .präteritumKonjunktivII(.firstSingular), "stünden"),
    ("kommen", .präteritumKonjunktivII(.secondSingular), "kämt"),
    // The minimum is counted on näh, not on its digraph spelling naeh.
    ("nähen", .imperativ(.secondSingular), "neh"),
    // One letter from right, but a rule of the endings, which a diagnosis names.
    ("arbeiten", .präsensIndikativ(.secondSingular), "arbeitst"),
    ("reisen", .präsensIndikativ(.secondSingular), "reisst")
  ])
  func notASlip(infinitiv: String, conjugationgroup: Conjugationgroup, answer: String) throws {
    #expect(try !item(infinitiv, conjugationgroup).isSlip(answer))
  }

  /// A quiz on verstehen, every cell of which has at least four letters, so that any question's
  /// answer with one letter added is a slip.
  private func startedQuiz() throws -> Quiz {
    let quiz = Quiz(timerInterval: 0.001)
    quiz.start(scope: .verbPage(try #require(Verb.verbs["verstehen"]), readingIndex: 0))
    return quiz
  }

  private func slip(of question: QuizItem) -> String {
    question.correctAnswer.lowercased() + "x"
  }

  @Test func aSlipWaitsOnItsQuestion() throws {
    let quiz = try startedQuiz()
    let answer = slip(of: quiz.questions[0])
    quiz.submitAnswer(answer)

    #expect(quiz.isAwaitingSecondAttempt)
    #expect(quiz.currentIndex == 0)
    #expect(quiz.correction == nil)
    #expect(quiz.score == 0)
    #expect(quiz.questions[0].firstAttempt == answer)
    #expect(quiz.questions[0].state == .unanswered)
    quiz.quit()
  }

  @Test func aRightSecondAttemptEarnsHalfPoints() throws {
    let quiz = try startedQuiz()
    quiz.submitAnswer(slip(of: quiz.questions[0]))
    quiz.submitAnswer(quiz.questions[0].correctAnswer)

    #expect(quiz.score == Quiz.pointsPerSecondAttempt)
    #expect(Quiz.pointsPerSecondAttempt * 2 == Quiz.pointsPerCorrect)
    #expect(quiz.correctCount == 0)
    #expect(quiz.secondAttemptCount == 1)
    #expect(quiz.questions[0].state == .correctOnSecondAttempt)
    #expect(quiz.currentIndex == 1)
    #expect(!quiz.isAwaitingSecondAttempt)
    quiz.quit()
  }

  @Test func aSecondSlipGoesToTheCorrection() throws {
    let quiz = try startedQuiz()
    let first = slip(of: quiz.questions[0])
    let second = quiz.questions[0].correctAnswer.lowercased() + "y"
    quiz.submitAnswer(first)
    quiz.submitAnswer(second)

    #expect(quiz.correction?.difference.given == second)
    #expect(quiz.questions[0].state == .incorrect)
    #expect(quiz.questions[0].userAnswer == second)
    #expect(quiz.questions[0].firstAttempt == first)
    #expect(!quiz.isAwaitingSecondAttempt)
    #expect(quiz.currentIndex == 0)

    quiz.continueAfterCorrection()
    #expect(quiz.currentIndex == 1)
    #expect(quiz.score == 0)
    quiz.quit()
  }

  @Test func aRealErrorGetsNoSecondAttempt() throws {
    let quiz = try startedQuiz()
    quiz.submitAnswer("definitelywrong")

    #expect(quiz.correction != nil)
    #expect(quiz.questions[0].firstAttempt == nil)
    quiz.quit()
  }

  @Test func aSecondAttemptIsCountedApartInTheResults() throws {
    let quiz = try startedQuiz()
    quiz.submitAnswer(quiz.questions[0].correctAnswer)
    quiz.submitAnswer(slip(of: quiz.questions[1]))
    quiz.submitAnswer(quiz.questions[1].correctAnswer)
    quiz.submitAnswer(quiz.questions[2].correctAnswer)

    #expect(quiz.shouldShowResults)
    #expect(quiz.correctCount == 2)
    #expect(quiz.secondAttemptCount == 1)
    #expect(quiz.finalScore == 2 * Quiz.pointsPerCorrect + Quiz.pointsPerSecondAttempt)
  }

  @Test func quittingClearsTheSecondAttemptCount() throws {
    let quiz = try startedQuiz()
    quiz.submitAnswer(slip(of: quiz.questions[0]))
    quiz.submitAnswer(quiz.questions[0].correctAnswer)
    quiz.quit()

    #expect(quiz.secondAttemptCount == 0)
    #expect(!quiz.isAwaitingSecondAttempt)
  }
}
