// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

final class ReminderSchedulerSpy: ReminderScheduler {
  var grantsAuthorization = true
  private(set) var authorizationRequestCount = 0
  /// Each call's reminders, the last being what is scheduled now.
  private(set) var schedules: [[ScheduledReminder]] = []
  /// The calendar of the last call.
  private(set) var calendar: Calendar?

  var scheduled: [ScheduledReminder] {
    schedules.last ?? []
  }

  func requestAuthorization() async -> Bool {
    authorizationRequestCount += 1
    return grantsAuthorization
  }

  func isAuthorized() async -> Bool {
    grantsAuthorization
  }

  func schedule(_ reminders: [ScheduledReminder], calendar: Calendar) {
    schedules.append(reminders)
    self.calendar = calendar
  }
}
