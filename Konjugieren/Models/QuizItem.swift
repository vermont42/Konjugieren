// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

/// A wrong answer held on screen with the right one until the learner continues.
struct QuizCorrection: Equatable {
  /// False for a re-ask, which does not return again.
  let willBeReasked: Bool
  let difference: AnswerDifference
  /// Why the final answer is wrong, when that is certain.
  let diagnosis: AnswerDiagnosis?
  /// What `ErrorExplainerView` would explain, were it enabled.
  let errorContext: ErrorExplainerContext
  /// A recognition question's final answer and its grade, which the correction shows part by
  /// part. `difference` then marks the typed infinitive against the nearest right one.
  var recognitionAnswer: RecognitionAnswer?
  var recognitionGrade: RecognitionGrade?
}

struct QuizItem: Identifiable {
  enum State {
    case correct
    case correctOnSecondAttempt
    case incorrect
    case unanswered
  }

  /// What the question shows and what its answer is, of which an item has exactly one.
  enum Prompt {
    /// The answer is a choice of one of two sentences.
    case choice(ChoicePrompt)
    /// A conjugation to type beside its pronoun. The questions shown together on one screen, such
    /// as a verb's three key conjugations in Verb Essentials, share a step. Nil for a question
    /// shown alone.
    case conjugation(stepID: UUID?)
    /// Name the Conjugation, whose prompt is `correctAnswer` and whose answer is a verb and a cell
    /// rather than a conjugation.
    case recognition(RecognitionQuestion)
    /// A Sentences question, whose frame is the sentence.
    case sentence(GapSentence)
  }

  let id = UUID()
  let verb: Verb
  let conjugationgroup: Conjugationgroup
  /// The single answer shown to the user, in the variety the region setting selects. This is
  /// what reaches results, `QuizErrorHistory`, and the VoiceOver readout.
  let correctAnswer: String
  /// Every standard spelling of this cell, from `AnswerSpelling.cellSpellings`: each region's,
  /// each clause's, and Duden's other conjugations, in mixed case as the conjugator writes them.
  /// The slip check reads their capitals.
  let standardSpellings: [String]
  /// `standardSpellings`, lowercased. Answers are graded against this set, so no variety is ever
  /// marked wrong.
  let acceptableAnswers: Set<String>
  /// The conjugation in the user's region, in each clause's word order, as the conjugator writes
  /// it. An accepted answer that differs from one of these only in spelling, such as uebernehme,
  /// is shown this spelling beside the checkmark.
  let regionalSpellings: [String]
  /// `acceptableAnswers` with every umlaut also writable as a digraph.
  let acceptedSpellings: Set<String>
  /// Which of the verb's readings this question asks about. The prompt shows this reading's
  /// gloss, so the learner knows whether hängen here means "be suspended" or "suspend
  /// something": the two inflect differently.
  let readingIndex: Int
  let prompt: Prompt
  /// The final answer: the second attempt, if a slip earned one.
  var userAnswer: String?
  var isCorrect: Bool?
  /// A wrong first answer that earned one more attempt, a slip or a diagnosed error, kept for
  /// the results.
  var firstAttempt: String?
  /// Why the first attempt was wrong, when a diagnosis rather than a slip earned the second.
  var firstAttemptDiagnosis: AnswerDiagnosis?
  /// For a recognition question, which parts of the first attempt were wrong.
  var firstAttemptRecognition: RecognitionGrade?
  /// Which of a choice question's sentences the learner chose.
  var chosenOption: Int?
  /// A missed question asked once more, a few questions later. It earns half points.
  let isReask: Bool

  var recognition: RecognitionQuestion? {
    if case .recognition(let recognition) = prompt {
      return recognition
    }
    return nil
  }

  var sentence: GapSentence? {
    if case .sentence(let sentence) = prompt {
      return sentence
    }
    return nil
  }

  var choice: ChoicePrompt? {
    if case .choice(let choice) = prompt {
      return choice
    }
    return nil
  }

  /// Whether the answer is typed. A choice is a tap and Name the Conjugation a verb and a cell,
  /// each with its own submit, so a typed answer to either is refused rather than graded against
  /// a conjugation the screen never asked for.
  var takesTypedAnswer: Bool {
    switch prompt {
    case .choice, .recognition:
      return false
    case .conjugation, .sentence:
      return true
    }
  }

  var stepID: UUID? {
    if case .conjugation(let stepID) = prompt {
      return stepID
    }
    return nil
  }

  var isAwaitingSecondAttempt: Bool {
    firstAttempt != nil && isCorrect == nil
  }

  /// What the quiz says while the question waits for its second attempt: the diagnosis with
  /// "Try once more.", or, after a slip, "Almost! Try once more."
  var secondAttemptPrompt: String {
    if let firstAttemptRecognition {
      return firstAttemptRecognition.line + " " + L.Quiz.tryOnceMore
    }
    guard let firstAttemptDiagnosis else {
      return L.Quiz.almost
    }
    return firstAttemptDiagnosis.line + " " + L.Quiz.tryOnceMore
  }

  /// The gloss to show with the prompt. Always the asked reading's, which for a
  /// single-reading verb is exactly the verb's translation.
  var translation: String {
    (verb.reading(at: readingIndex) ?? verb.primaryReading).translation
  }

  init(
    verb: Verb,
    conjugationgroup: Conjugationgroup,
    correctAnswer: String,
    standardSpellings: [String]? = nil,
    regionalSpellings: [String]? = nil,
    readingIndex: Int = 0,
    isReask: Bool = false,
    prompt: Prompt = .conjugation(stepID: nil)
  ) {
    self.isReask = isReask
    self.prompt = prompt
    self.verb = verb
    self.conjugationgroup = conjugationgroup
    self.correctAnswer = correctAnswer
    self.readingIndex = readingIndex
    // The canonical answer is always acceptable, so a caller that knows of no other variety
    // still grades correctly.
    let standardSpellings = standardSpellings ?? [correctAnswer]
    self.standardSpellings = standardSpellings
    acceptableAnswers = Set(standardSpellings.map { $0.lowercased() })
    self.regionalSpellings = regionalSpellings ?? [correctAnswer]
    acceptedSpellings = AnswerSpelling.gradedSpellings(of: standardSpellings)
  }

  var questionKey: QuizQuestionKey {
    QuizQuestionKey(infinitiv: verb.infinitiv, conjugationgroup: conjugationgroup, readingIndex: readingIndex)
  }

  /// Whether an answer as typed is right. Case is ignored, and so is spacing, which matters
  /// because a separable verb's answer has two words: "kommt  an" is still kommt an. A
  /// leading pronoun of the asked person is ignored too, and an umlaut may be written as a
  /// digraph: "ich uebernehme" is übernehme.
  func accepts(_ answer: String) -> Bool {
    acceptedCandidate(of: answer) != nil
  }

  /// The user's region's spelling of an accepted answer that was written differently, such as
  /// übernehme for uebernehme or stoßen Sie um for stossen sie um, for the quiz to show quietly.
  /// Nil for a wrong answer, and for one already spelled as the conjugation is. A spelling of
  /// another region that differs in more than orthography, such as Austria's ist gestanden, is
  /// a right answer in its own right and gets no correction.
  func preferredSpelling(of answer: String) -> String? {
    guard let candidate = acceptedCandidate(of: answer) else {
      return nil
    }
    let key = AnswerSpelling.orthographicKey(candidate)
    let regionalSpelling = regionalSpellings.first { spelling in
      spelling.lowercased() != candidate && AnswerSpelling.orthographicKey(spelling) == key
    }
    // A digraph spelling of a variant, such as stuende for stünde, has no regional spelling
    // with the same letters, so it is shown the variant it spells.
    return regionalSpelling ?? acceptableAnswers.sorted().first { answer in
      answer != candidate && AnswerSpelling.digraphSpellings(of: answer).contains(candidate)
    }
  }

  private func acceptedCandidate(of answer: String) -> String? {
    AnswerSpelling.candidates(for: answer, in: conjugationgroup).first { acceptedSpellings.contains($0) }
  }

  /// The question asked again, unanswered, as a new item, since the dots tell items apart by id. A
  /// conjugation's re-ask may join a step of its own.
  func reasked(stepID: UUID? = nil) -> QuizItem {
    let prompt: Prompt
    switch self.prompt {
    case .conjugation:
      prompt = .conjugation(stepID: stepID)
    case .choice, .recognition, .sentence:
      prompt = self.prompt
    }
    return QuizItem(
      verb: verb,
      conjugationgroup: conjugationgroup,
      correctAnswer: correctAnswer,
      standardSpellings: standardSpellings,
      regionalSpellings: regionalSpellings,
      readingIndex: readingIndex,
      isReask: true,
      prompt: prompt
    )
  }

  func errorContext(userAnswer: String) -> ErrorExplainerContext {
    ErrorExplainerContext(
      infinitiv: verb.infinitiv,
      translation: translation,
      familyDescription: verb.family.displayName,
      conjugationgroupGerman: conjugationgroup.germanDisplayName,
      conjugationgroupEnglish: conjugationgroup.englishDisplayName,
      userAnswer: userAnswer,
      correctAnswer: correctAnswer
    )
  }

  var maximumPoints: Int {
    isReask ? Quiz.pointsPerSecondAttempt : Quiz.pointsPerCorrect
  }

  /// A right re-ask earns half points, as a right second attempt does, on whichever attempt.
  var points: Int {
    switch state {
    case .correct:
      return maximumPoints
    case .correctOnSecondAttempt:
      return Quiz.pointsPerSecondAttempt
    case .incorrect, .unanswered:
      return 0
    }
  }

  /// What the final answer tells the practice record. Nil until answered. A re-ask's second
  /// attempt counts as the re-ask.
  var practiceAnswer: PracticeRecord.Answer? {
    guard let isCorrect else {
      return nil
    }
    guard isCorrect else {
      return .wrong
    }
    if isReask {
      return .rightReask
    }
    if firstAttempt == nil {
      return .right
    }
    return firstAttemptDiagnosis == nil ? .repairedSlip : .repairedDiagnosis
  }

  var state: State {
    guard let isCorrect else {
      return .unanswered
    }
    guard isCorrect else {
      return .incorrect
    }
    return firstAttempt == nil ? .correct : .correctOnSecondAttempt
  }

  var pronoun: String? {
    conjugationgroup.quizPronoun
  }

  /// The shape of the answer around the field, built when shown so that it follows the
  /// third-person pronoun setting.
  var answerFrame: AnswerFrame {
    switch prompt {
    case .recognition:
      // The one blank takes the infinitive.
      return AnswerFrame(segments: [.blank])
    case .sentence(let sentence):
      return sentence.frame
    case .choice, .conjugation:
      let reading = verb.reading(at: readingIndex) ?? verb.primaryReading
      return AnswerFrame.quizFrame(
        for: conjugationgroup,
        isSeparable: !reading.prefixes.separableRun.isEmpty,
        thirdSingularPronoun: Current.settings.thirdPersonPronounGender.pronoun
      )
    }
  }

  func displayName(lang: ConjugationgroupLang) -> String {
    conjugationgroup.displayName(lang: lang)
  }
}

extension Conjugationgroup {
  /// The pronoun a question shows beside the cell, as the quiz and the quiz widget ask it. Nil
  /// for a participle.
  var quizPronoun: String? {
    switch self {
    case .präsenspartizip, .perfektpartizip:
      return nil
    case .präsensIndikativ(let pn), .präsensKonjunktivI(let pn),
         .präteritumIndikativ(let pn), .präteritumKonjunktivII(let pn),
         .perfektIndikativ(let pn), .perfektKonjunktivI(let pn),
         .plusquamperfektIndikativ(let pn), .plusquamperfektKonjunktivII(let pn),
         .futurIndikativ(let pn), .futurKonjunktivI(let pn), .futurKonjunktivII(let pn):
      return pn.pronounWithSieDisambiguation
    case .imperativ(let pn):
      return pn.imperativPronoun
    }
  }
}
