// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

extension World {
  /// Reset Practice: forgets the practice record and what the practice store keeps beside it, the
  /// wrong answers kept for the Tutor, which are practice too (Josh, 2026-11-14), and which verbs
  /// were ever opened, which collections count as progress (Josh, 2026-11-25). Starred and recent
  /// verbs stay, and so do the challenges' results. The reminders are scheduled anew, since what
  /// is due has gone.
  func resetPractice() {
    practice.reset()
    learnerVerbs.forgetFirstOpens()
    QuizErrorHistory.clear(getterSetter: getterSetter)
    rescheduleReminders()
  }

  /// Whether `resetPractice()` would forget anything, which Settings asks before offering it. A
  /// learner who has only opened weak verbs has no record, and has collection progress to forget.
  var hasPracticeToReset: Bool {
    practice.hasAnythingToReset || learnerVerbs.hasFirstOpens || !QuizErrorHistory.load(getterSetter: getterSetter).isEmpty
  }
}
