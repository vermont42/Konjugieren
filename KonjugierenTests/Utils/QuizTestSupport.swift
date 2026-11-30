// Copyright © 2026 Josh Adams. All rights reserved.
//
// What the quiz's suites share, so that each does not set it up by hand (T6 of
// plans/pedagogy_fixes.md, Phase 14):
//
// - `.freshPractice`, a trait that gives each test an empty practice record and error history and
//   puts back the quiz level it found.
// - `QuizDriver`, which answers each kind of question as the app's views do.
// - `Signals`, which reads what the analytics spy has recorded.

import Foundation
@testable import Konjugieren
import Testing

/// Each test runs on an empty practice store and an empty error history, and puts back the quiz
/// level it found. The unit-test world is one for every suite, so without this a test's wrong
/// answers come due in a later test's quiz at the next midnight, a full error history stops a
/// before-and-after count from moving, and a test's level reaches a later test's draw.
///
/// `QuizTests` carries it, and every suite nested in `QuizTests` inherits it. Apply it only to a
/// serialized suite: the setup and the test's body are separate turns on the main actor, and in a
/// suite whose tests run in parallel another test could run between them.
///
/// A test that needs a store of its own, such as one with a calendar or a stored record, still
/// installs it in its body. The trait puts an empty one back afterward.
struct FreshPracticeTrait: SuiteTrait, TestTrait, TestScoping {
  var isRecursive: Bool {
    true
  }

  func provideScope(for test: Test, testCase: Test.Case?, performing function: @concurrent @Sendable () async throws -> Void) async throws {
    let level = await MainActor.run { Self.installFreshPractice() }
    do {
      try await function()
    } catch {
      await MainActor.run { Self.restore(level) }
      throw error
    }
    await MainActor.run { Self.restore(level) }
  }

  @MainActor
  private static func installFreshPractice() -> String {
    Current.practice = PracticeStore(getterSetter: GetterSetterFake())
    QuizErrorHistory.clear(getterSetter: Current.getterSetter)
    return Current.settings.quizLevel.rawValue
  }

  @MainActor
  private static func restore(_ levelKey: String) {
    Current.practice = PracticeStore(getterSetter: GetterSetterFake())
    QuizErrorHistory.clear(getterSetter: Current.getterSetter)
    Current.settings.quizLevel = QuizLevel(rawValue: levelKey) ?? Settings.quizLevelDefault
  }
}

extension Trait where Self == FreshPracticeTrait {
  /// An empty practice record and error history for each test, and the quiz level put back.
  static var freshPractice: Self {
    Self()
  }
}

/// Answers questions as the app's views do: a typed answer for a conjugation or a sentence, a verb
/// and a cell for Name the Conjugation, a tap for a choice, and Continue for whatever holds the
/// card. `Quiz.submitAnswer` refuses a choice and a Name the Conjugation question, as the views
/// never send one there, so a loop that typed into every question would never end.
@MainActor
enum QuizDriver {
  /// A typed answer that no question accepts and that names no error the diagnoses know.
  static let wrongAnswer = "definitelywrong"

  /// Answers the current question, rightly or not, and continues past a held correction or
  /// choice. A wrong typed answer that earns a second attempt is left awaiting it.
  static func answer(_ quiz: Quiz, rightly: Bool = true) throws {
    let question = try #require(quiz.currentQuestion)
    switch question.prompt {
    case .choice(let choice):
      quiz.submitChoice(rightly ? choice.rightIndex : 1 - choice.rightIndex)
    case .recognition(let recognition):
      quiz.submitRecognition(rightly ? rightAnswer(to: recognition) : try wrongAnswer(to: recognition))
    case .conjugation, .sentence:
      quiz.submitAnswer(rightly ? typedAnswer(to: question) : wrongAnswer)
    }
    if quiz.isHeld {
      quiz.continueAfterCorrection()
    }
  }

  /// Answers until the quiz ends.
  static func finish(_ quiz: Quiz, rightly: Bool = true) throws {
    while quiz.isInProgress {
      try answer(quiz, rightly: rightly)
    }
  }

  /// The answer a learner types: for a sentence, its blanks in the frame's order.
  static func typedAnswer(to question: QuizItem) -> String {
    if let sentence = question.sentence {
      return question.answerFrame.answer(filling: sentence.blankAnswers)
    }
    return question.correctAnswer
  }

  static func rightAnswer(to recognition: RecognitionQuestion) -> RecognitionAnswer {
    let cell = recognition.cells.last ?? RecognitionCell(infinitiv: "", readingIndex: 0, conjugationgroup: .perfektpartizip)
    return RecognitionAnswer(infinitiv: cell.infinitiv, table: cell.conjugationgroup.table, personNumber: cell.conjugationgroup.personNumber)
  }

  /// Nothing right: another verb, and a table and a person that no right cell has.
  static func wrongAnswer(to recognition: RecognitionQuestion) throws -> RecognitionAnswer {
    let tables = Set(recognition.cells.map(\.conjugationgroup.table))
    let persons = Set(recognition.cells.compactMap(\.conjugationgroup.personNumber))
    let table = try #require(recognition.tables.first { !tables.contains($0) && !RecognitionQuestion.persons(of: $0).isEmpty })
    let person = RecognitionQuestion.persons(of: table).first { !persons.contains($0) }
    return RecognitionAnswer(infinitiv: wrongAnswer, table: table, personNumber: person)
  }
}

/// What the unit-test world's analytics spy has recorded. The spy is shared by every suite, so a
/// test counts the signals before it acts and reads those after.
@MainActor
enum Signals {
  static var spy: AnalyticsSpy {
    Current.analytics as! AnalyticsSpy
  }

  static var count: Int {
    spy.signalNames.count
  }

  static func since(_ count: Int) -> [(name: AnalyticsName, parameters: [String: String])] {
    Array(zip(spy.signalNames, spy.signalParameters).dropFirst(count)).map { (name: $0.0, parameters: $0.1) }
  }
}
