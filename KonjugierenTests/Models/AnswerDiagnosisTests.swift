// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing

@Suite(.serialized)
@MainActor
struct AnswerDiagnosisTests {
  init() {
    Current.settings.region = .north
    Current.settings.quizLevel = .elementary
    Current.settings.conjugationgroupLang = .german
    Current.settings.thirdPersonPronounGender = .er
  }

  private func item(_ infinitiv: String, _ conjugationgroup: Conjugationgroup, readingIndex: Int = 0) throws -> QuizItem {
    let verb = try #require(Verb.verbs[infinitiv])
    return Quiz().makeQuizItem(verb: verb, conjugationgroup: conjugationgroup, readingIndex: readingIndex)
  }

  @Test(arguments: [
    ("hängen", Conjugationgroup.präteritumIndikativ(.firstSingular), 0, "hängte", AnswerDiagnosis.otherReading(infinitiv: "hängen", translation: "hang, suspend something")),
    ("hängen", .präteritumIndikativ(.firstSingular), 1, "hing", .otherReading(infinitiv: "hängen", translation: "hang, be suspended")),
    ("aufstehen", .imperativ(.secondSingular), 0, "aufsteh", .prefixAtEnd(prefix: "auf")),
    ("aufstehen", .imperativ(.secondPlural), 0, "aufsteht", .prefixAtEnd(prefix: "auf")),
    ("aufstehen", .perfektpartizip, 0, "gestanden auf", .participleIsOneWord(prefix: "auf")),
    ("aufstehen", .perfektIndikativ(.firstSingular), 0, "bin auf gestanden", .participleIsOneWord(prefix: "auf")),
    ("gehen", .perfektIndikativ(.firstSingular), 0, "gegangen", .missingAuxiliary(.perfektIndikativ(.firstSingular))),
    ("gehen", .futurIndikativ(.thirdSingular), 0, "gehen", .missingAuxiliary(.futurIndikativ(.thirdSingular))),
    ("gehen", .perfektIndikativ(.thirdSingular), 0, "hat gegangen", .wrongAuxiliary(infinitiv: "gehen", expected: .sein, given: .haben)),
    ("gehen", .perfektIndikativ(.thirdSingular), 0, "er hat gegangen", .wrongAuxiliary(infinitiv: "gehen", expected: .sein, given: .haben)),
    ("machen", .plusquamperfektIndikativ(.firstSingular), 0, "war gemacht", .wrongAuxiliary(infinitiv: "machen", expected: .haben, given: .sein)),
    ("machen", .perfektpartizip, 0, "macht", .missingGe),
    ("aufstehen", .perfektpartizip, 0, "aufstanden", .missingGe),
    ("gehen", .perfektIndikativ(.firstSingular), 0, "bin gangen", .missingGe),
    ("verstehen", .perfektpartizip, 0, "geverstanden", .geOnInseparable(prefix: "ver")),
    ("studieren", .perfektpartizip, 0, "gestudiert", .geOnIeren),
    ("studieren", .perfektIndikativ(.firstSingular), 0, "habe gestudiert", .geOnIeren),
    ("aufstehen", .perfektpartizip, 0, "geaufstanden", .geBeforeSeparablePrefix(prefix: "auf")),
    ("gehen", .präteritumIndikativ(.firstSingular), 0, "gehte", .weakConjugation(infinitiv: "gehen", isMixed: false)),
    ("singen", .perfektpartizip, 0, "gesingt", .weakConjugation(infinitiv: "singen", isMixed: false)),
    ("aufstehen", .präteritumIndikativ(.firstSingular), 0, "stehte auf", .weakConjugation(infinitiv: "aufstehen", isMixed: false)),
    ("fahren", .präsensIndikativ(.secondSingular), 0, "fahrst", .weakConjugation(infinitiv: "fahren", isMixed: false)),
    ("denken", .präteritumIndikativ(.firstSingular), 0, "denkte", .weakConjugation(infinitiv: "denken", isMixed: true)),
    ("können", .präsensIndikativ(.secondSingular), 0, "könnst", .weakConjugation(infinitiv: "können", isMixed: true)),
    // A weak conjugation that is also a cell of the verb is named as that cell, which is
    // certain: könnte for konnte is the Konjunktiv II, and fahrt for er fährt is ihr's.
    ("können", .präteritumIndikativ(.firstSingular), 0, "könnte", .otherConjugationgroup(.präteritumKonjunktivII(.firstSingular), persons: [])),
    ("müssen", .präteritumIndikativ(.firstSingular), 0, "müsste", .otherConjugationgroup(.präteritumKonjunktivII(.firstSingular), persons: [])),
    ("dürfen", .präteritumIndikativ(.thirdSingular), 0, "dürfte", .otherConjugationgroup(.präteritumKonjunktivII(.thirdSingular), persons: [])),
    ("kennen", .präteritumIndikativ(.firstSingular), 0, "kennte", .otherConjugationgroup(.präteritumKonjunktivII(.firstSingular), persons: [])),
    ("sollen", .präsensIndikativ(.firstSingular), 0, "solle", .otherConjugationgroup(.präsensKonjunktivI(.firstSingular), persons: [])),
    ("fahren", .präsensIndikativ(.thirdSingular), 0, "fahrt", .otherPerson([.secondPlural], isImperativ: false)),
    // Only the participle's ending is strong, so no line says the stem changes.
    ("hauen", .perfektpartizip, 0, "gehaut", .participleEndsInEn(infinitiv: "hauen")),
    ("hauen", .perfektIndikativ(.thirdSingular), 0, "hat gehaut", .participleEndsInEn(infinitiv: "hauen")),
    ("backen", .perfektpartizip, 0, "gebackt", .participleEndsInEn(infinitiv: "backen")),
    // Another conjugationgroup that holds the answer in the asked person is the nearer one.
    ("fahren", .präteritumKonjunktivII(.thirdSingular), 0, "fahre", .otherConjugationgroup(.präsensKonjunktivI(.thirdSingular), persons: [])),
    // The ending rules.
    ("arbeiten", .präsensIndikativ(.secondSingular), 0, "arbeitst", .epentheticE(infinitiv: "arbeiten")),
    ("arbeiten", .präsensIndikativ(.thirdSingular), 0, "arbeitt", .epentheticE(infinitiv: "arbeiten")),
    ("arbeiten", .präteritumIndikativ(.firstSingular), 0, "arbeitte", .epentheticE(infinitiv: "arbeiten")),
    ("arbeiten", .perfektIndikativ(.firstSingular), 0, "habe gearbeitt", .epentheticE(infinitiv: "arbeiten")),
    ("arbeiten", .imperativ(.secondSingular), 0, "arbeit", .epentheticE(infinitiv: "arbeiten")),
    ("atmen", .präsensIndikativ(.thirdSingular), 0, "atmt", .epentheticE(infinitiv: "atmen")),
    ("finden", .präteritumIndikativ(.secondPlural), 0, "fandt", .epentheticE(infinitiv: "finden")),
    ("reisen", .präsensIndikativ(.secondSingular), 0, "reisst", .sibilantSecondSingular(infinitiv: "reisen")),
    ("reisen", .präsensIndikativ(.secondSingular), 0, "du reisst", .sibilantSecondSingular(infinitiv: "reisen")),
    ("heißen", .präsensIndikativ(.secondSingular), 0, "heißst", .sibilantSecondSingular(infinitiv: "heißen")),
    ("tanzen", .präsensIndikativ(.secondSingular), 0, "tanzst", .sibilantSecondSingular(infinitiv: "tanzen")),
    ("kommen", .präsensIndikativ(.secondSingular), 0, "kommt", .otherPerson([.thirdSingular, .secondPlural], isImperativ: false)),
    ("gehen", .imperativ(.secondSingular), 0, "geht", .otherPerson([.secondPlural], isImperativ: true)),
    ("gehen", .perfektIndikativ(.firstSingular), 0, "ging", .otherConjugationgroup(.präteritumIndikativ(.firstSingular), persons: [])),
    ("gehen", .präsensIndikativ(.secondSingular), 0, "ging", .otherConjugationgroup(.präteritumIndikativ(.firstSingular), persons: [.firstSingular, .thirdSingular])),
    ("machen", .präteritumIndikativ(.firstSingular), 0, "gemacht", .otherConjugationgroup(.perfektpartizip, persons: [])),
    // Duden's other conjugations of a cell name it as the conjugator's do.
    ("stehen", .präteritumKonjunktivII(.firstSingular), 0, "stünden", .otherPerson([.firstPlural, .thirdPlural], isImperativ: false)),
    ("kommen", .präteritumKonjunktivII(.secondSingular), 0, "kämt", .otherPerson([.secondPlural], isImperativ: false))
  ])
  func aDiagnosableErrorIsNamed(infinitiv: String, conjugationgroup: Conjugationgroup, readingIndex: Int, answer: String, expected: AnswerDiagnosis) throws {
    #expect(try item(infinitiv, conjugationgroup, readingIndex: readingIndex).diagnosis(of: answer) == expected)
  }

  /// A learner who writes digraphs has another person named as one who writes umlauts does.
  @Test(arguments: [
    ("fahren", Conjugationgroup.präsensIndikativ(.secondSingular), "faehrt", "fährt"),
    ("laufen", .präsensIndikativ(.secondSingular), "laeuft", "läuft")
  ])
  func aDigraphSpellingGetsTheSameDiagnosis(infinitiv: String, conjugationgroup: Conjugationgroup, digraphs: String, umlauts: String) throws {
    let item = try item(infinitiv, conjugationgroup)
    let diagnosis = try #require(item.diagnosis(of: umlauts))
    #expect(item.diagnosis(of: digraphs) == diagnosis)
  }

  // Right answers, a regional auxiliary that is right in Austria and Switzerland, a slip with
  // nothing certain to say about it, and nonsense.
  @Test(arguments: [
    ("gehen", Conjugationgroup.perfektIndikativ(.firstSingular), "bin gegangen"),
    ("gehen", .perfektIndikativ(.firstSingular), "ich bin gegangen"),
    ("stehen", .perfektIndikativ(.firstSingular), "bin gestanden"),
    ("kommen", .präsensIndikativ(.secondSingular), "komst"),
    ("aufstehen", .präsensIndikativ(.firstSingular), "aufstehe"),
    // Duden's other conjugations, which no ending rule describes: fandst beside fandest, and
    // find beside finde for a strong verb.
    ("finden", .präteritumIndikativ(.secondSingular), "fandst"),
    ("finden", .imperativ(.secondSingular), "find"),
    // Duden's weak conjugations, accepted, so no longer "a weak verb's conjugation".
    ("weben", .präteritumIndikativ(.firstSingular), "webte"),
    ("saugen", .präteritumIndikativ(.firstSingular), "saugte"),
    ("glimmen", .präteritumIndikativ(.thirdSingular), "glimmte"),
    ("kommen", .präsensIndikativ(.secondSingular), "definitelywrong"),
    ("kommen", .präsensIndikativ(.secondSingular), "")
  ])
  func anUndiagnosableAnswerGetsNoLine(infinitiv: String, conjugationgroup: Conjugationgroup, answer: String) throws {
    #expect(try item(infinitiv, conjugationgroup).diagnosis(of: answer) == nil)
  }

  @Test func theLinesNameTheError() {
    #expect(AnswerDiagnosis.wrongAuxiliary(infinitiv: "gehen", expected: .sein, given: .haben).line == "With gehen, the auxiliary is sein, not haben.")
    #expect(AnswerDiagnosis.prefixAtEnd(prefix: "auf").line == "In the Imperativ, auf goes at the end.")
    #expect(AnswerDiagnosis.missingAuxiliary(.perfektIndikativ(.firstSingular)).line == "The Perfekt Indikativ needs an auxiliary as well.")
    #expect(AnswerDiagnosis.otherPerson([.thirdSingular, .secondPlural], isImperativ: false).line == "That is the conjugation for er and ihr.")
    #expect(AnswerDiagnosis.otherPerson([.thirdPlural], isImperativ: true).line == "That is the conjugation for Sie.")
    #expect(AnswerDiagnosis.otherConjugationgroup(.präteritumIndikativ(.firstSingular), persons: []).line == "That conjugation belongs to the Präteritum Indikativ.")
    #expect(AnswerDiagnosis.weakConjugation(infinitiv: "singen", isMixed: false).line == "That is a weak verb’s conjugation, and singen is strong.")
    #expect(AnswerDiagnosis.participleEndsInEn(infinitiv: "hauen").line == "With hauen, the participle ends in -en.")
    #expect(AnswerDiagnosis.epentheticE(infinitiv: "arbeiten").line == "With arbeiten, the ending begins with an e.")
    #expect(AnswerDiagnosis.sibilantSecondSingular(infinitiv: "reisen").line == "With reisen, du adds only -t, since the stem already ends in an s sound.")
  }

  /// An ending rule's error is one letter from right, and is a diagnosis that asks for a
  /// repair, never "Almost!".
  @Test(arguments: [
    ("arbeiten", Conjugationgroup.präsensIndikativ(.secondSingular), "arbeitst"),
    ("reisen", .präsensIndikativ(.secondSingular), "reisst")
  ])
  func anEndingRuleIsADiagnosisNotASlip(infinitiv: String, conjugationgroup: Conjugationgroup, answer: String) throws {
    let item = try item(infinitiv, conjugationgroup)
    #expect(item.diagnosis(of: answer) != nil)
    #expect(!item.isSlip(answer))
  }

  @Test func theLinesFollowTheConjugationgroupLanguage() {
    Current.settings.conjugationgroupLang = .english
    defer {
      Current.settings.conjugationgroupLang = .german
    }
    #expect(AnswerDiagnosis.otherConjugationgroup(.präteritumIndikativ(.firstSingular), persons: []).line == "That conjugation belongs to the Past Indicative.")
  }

  /// A quiz on verstehen, whose questions are drawn at random from its cells.
  private func startedQuiz() throws -> Quiz {
    let quiz = Quiz(timerInterval: 0.001)
    quiz.start(scope: .verbPage(try #require(Verb.verbs["verstehen"]), readingIndex: 0))
    return quiz
  }

  /// Another cell's conjugation that the question does not accept and can diagnose.
  private func diagnosableAnswer(for question: QuizItem) throws -> String {
    let answer = Conjugationgroup.allCells.lazy
      .compactMap { conjugationgroup in
        try? Conjugator.conjugate(infinitiv: question.verb.infinitiv, conjugationgroup: conjugationgroup, clause: .main).get().lowercased()
      }
      .first { !question.accepts($0) && question.diagnosis(of: $0) != nil }
    return try #require(answer)
  }

  @Test func aDiagnosedErrorWaitsOnItsQuestion() throws {
    let quiz = try startedQuiz()
    let question = quiz.questions[0]
    let answer = try diagnosableAnswer(for: question)
    quiz.submitAnswer(answer)

    let diagnosis = try #require(question.diagnosis(of: answer))
    #expect(quiz.isAwaitingSecondAttempt)
    #expect(quiz.correction == nil)
    #expect(quiz.currentIndex == 0)
    #expect(quiz.questions[0].firstAttempt == answer)
    #expect(quiz.questions[0].firstAttemptDiagnosis == diagnosis)
    #expect(quiz.questions[0].secondAttemptPrompt == diagnosis.line + " Try once more.")
    quiz.quit()
  }

  @Test func aRightRepairEarnsHalfPoints() throws {
    let quiz = try startedQuiz()
    quiz.submitAnswer(try diagnosableAnswer(for: quiz.questions[0]))
    quiz.submitAnswer(quiz.questions[0].correctAnswer)

    #expect(quiz.score == Quiz.pointsPerSecondAttempt)
    #expect(quiz.secondAttemptCount == 1)
    #expect(quiz.questions[0].state == .correctOnSecondAttempt)
    #expect(quiz.currentIndex == 1)
    quiz.quit()
  }

  @Test func aWrongRepairShowsTheCorrectionWithItsOwnDiagnosis() throws {
    let quiz = try startedQuiz()
    let question = quiz.questions[0]
    let first = try diagnosableAnswer(for: question)
    let second = question.correctAnswer.lowercased() + "x"
    quiz.submitAnswer(first)
    quiz.submitAnswer(second)

    #expect(quiz.correction?.difference.given == second)
    #expect(quiz.correction?.diagnosis == question.diagnosis(of: second))
    #expect(quiz.questions[0].state == .incorrect)
    #expect(!quiz.isAwaitingSecondAttempt)
    quiz.quit()
  }

  /// One more attempt at most, whatever earned it: a slip after a diagnosis is not given a third.
  @Test func aSlipAfterADiagnosisGoesToTheCorrection() throws {
    let quiz = try startedQuiz()
    let question = quiz.questions[0]
    quiz.submitAnswer(try diagnosableAnswer(for: question))
    let slip = question.correctAnswer.lowercased() + "x"
    #expect(question.isSlip(slip))
    quiz.submitAnswer(slip)

    #expect(quiz.correction != nil)
    #expect(quiz.questions[0].state == .incorrect)
    quiz.quit()
  }

  @Test func aDiagnosedErrorOnTheLastAttemptIsShownInTheCorrection() throws {
    let quiz = try startedQuiz()
    let question = quiz.questions[0]
    let answer = try diagnosableAnswer(for: question)
    quiz.submitAnswer(answer)
    quiz.submitAnswer(answer)

    #expect(quiz.correction?.diagnosis == question.diagnosis(of: answer))
    #expect(quiz.correction?.diagnosis != nil)
    quiz.quit()
  }

  @Test func aSlipSaysAlmostRatherThanADiagnosis() throws {
    let quiz = try startedQuiz()
    quiz.submitAnswer(quiz.questions[0].correctAnswer.lowercased() + "x")

    #expect(quiz.isAwaitingSecondAttempt)
    #expect(quiz.questions[0].firstAttemptDiagnosis == nil)
    #expect(quiz.questions[0].secondAttemptPrompt == L.Quiz.almost)
    quiz.quit()
  }
}
