// Copyright © 2026 Josh Adams. All rights reserved.

import UIKit

/// What VoiceOver says as a quiz moves: each question, a right answer, a second attempt, a choice's
/// reason, a Speed Round's miss and warning, and the results. Each says nothing while VoiceOver is
/// off.
extension Quiz {
  /// A step's later questions are not announced, since the verb is already on screen, and VoiceOver
  /// moves to the next blank, whose label names what it asks. A recognition question speaks its
  /// prompt alone, since the verb and its gloss are what it asks for.
  func announceQuestion() {
    guard UIAccessibility.isVoiceOverRunning, let question = currentQuestion, currentStepRange.lowerBound == currentIndex else {
      return
    }
    var delay = 1.0
    if question.isReask {
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        UIAccessibility.post(notification: .announcement, argument: L.Quiz.askedAgain)
      }
      delay += 1.0
    }
    if let recognition = question.recognition {
      DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
        Current.utterer.utter(recognition.prompt.lowercased())
      }
      return
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
      Current.utterer.utter(question.verb.infinitiv)
      DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
        Current.utterer.utter(question.translation, localeString: UttererLocale.english)
      }
    }
  }

  // A wrong answer is not announced here: QuizView moves VoiceOver to the held correction,
  // which reads the result, both answers, and the letters that differ.
  func announceCorrectAnswer(preferredSpelling: String?) {
    guard UIAccessibility.isVoiceOverRunning else {
      return
    }
    let announcement: String
    if let preferredSpelling {
      announcement = L.Quiz.announceCorrectSpelling(MixedCaseAccessibility.accessibilityLabel(for: preferredSpelling))
    } else {
      announcement = L.Quiz.announceCorrect
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
      UIAccessibility.post(notification: .announcement, argument: announcement)
    }
  }

  // The answer stays in the field for the learner to edit, and VoiceOver's focus with it.
  func announceSecondAttempt(_ prompt: String) {
    guard UIAccessibility.isVoiceOverRunning else {
      return
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
      UIAccessibility.post(notification: .announcement, argument: prompt)
    }
  }

  /// "Correct. In conversation, most verbs take the Perfekt Indikativ." A wrong choice reads the
  /// right sentence before the reason.
  func announceChoice(_ choice: ChoicePrompt, isCorrect: Bool) {
    guard UIAccessibility.isVoiceOverRunning else {
      return
    }
    let reason = choice.question.reasonLine(lang: Current.settings.conjugationgroupLang)
    let announcement = isCorrect
      ? L.Choice.announceRight(reason)
      : L.Choice.announceWrong(right: choice.question.rightSentence.completed.inUserRegion, reason: reason)
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
      UIAccessibility.post(notification: .announcement, argument: announcement)
    }
  }

  func announceSpeedRoundMiss(_ question: QuizItem) {
    guard UIAccessibility.isVoiceOverRunning else {
      return
    }
    let answer = [question.pronoun, MixedCaseAccessibility.accessibilityLabel(for: question.correctAnswer)].compactMap { $0 }.joined(separator: " ")
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
      UIAccessibility.post(notification: .announcement, argument: L.SpeedRound.missed(answer))
    }
  }

  func announceSpeedRoundWarning() {
    guard UIAccessibility.isVoiceOverRunning else {
      return
    }
    UIAccessibility.post(notification: .announcement, argument: L.SpeedRound.announceWarning)
  }

  func announceQuizCompletion() {
    guard UIAccessibility.isVoiceOverRunning else {
      return
    }
    if scope.isSpeedRound {
      var announcement = L.SpeedRound.announceTimeUp(correctCount)
      if isNewSpeedRoundBest {
        announcement += " " + L.SpeedRound.newBest
      } else if let speedRoundPreviousBest {
        announcement += " " + L.SpeedRound.best(speedRoundPreviousBest)
      }
      DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
        UIAccessibility.post(notification: .announcement, argument: announcement)
      }
      return
    }
    var announcement = "\(L.Quiz.results). \(L.Quiz.score) \(score). \(L.Quiz.correct) \(correctCount) / \(questionCount)."
    if secondAttemptCount > 0 {
      announcement += " \(L.Quiz.secondTry) \(secondAttemptCount)."
    }
    if reaskCount > 0 {
      announcement += " \(L.Quiz.askedAgainLabel) \(reaskCorrectCount) / \(reaskCount)."
    }
    if isNewLevelBest {
      announcement += " " + L.PersonalBest.newBest
    } else if let levelPreviousBest {
      announcement += " " + L.PersonalBest.best(levelPreviousBest)
    }
    if let line = dailyStreakStatus?.resultsLine, !line.isEmpty {
      announcement += " \(line)"
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
      UIAccessibility.post(notification: .announcement, argument: announcement)
    }
  }
}
