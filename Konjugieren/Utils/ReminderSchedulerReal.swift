// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
import UserNotifications

/// Schedules the daily reminders as local notifications. Each carries the deeplink that starts a
/// daily session, which `ReminderNotificationDelegate` opens when the reminder is tapped.
final class ReminderSchedulerReal: ReminderScheduler {
  nonisolated static let deeplinkKey = "deeplink"

  private let center: any ReminderNotificationCenter
  /// The latest reschedule. Each waits for the one before, since the notification center's calls
  /// await, and two reschedules left to interleave could add an older plan's reminders after a
  /// newer one removed them: the reminder turned on and quickly off would still remind.
  private var scheduling: Task<Void, Never>?

  init(center: any ReminderNotificationCenter = SystemNotificationCenter()) {
    self.center = center
  }

  func requestAuthorization() async -> Bool {
    (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
  }

  func isAuthorized() async -> Bool {
    let settings = await UNUserNotificationCenter.current().notificationSettings()
    switch settings.authorizationStatus {
    case .authorized, .ephemeral, .provisional:
      return true
    case .denied, .notDetermined:
      return false
    @unknown default:
      return false
    }
  }

  func schedule(_ reminders: [ScheduledReminder], calendar: Calendar) {
    let requests = reminders.map { reminder in
      let content = UNMutableNotificationContent()
      content.title = reminder.title
      content.body = reminder.body
      content.sound = .default
      content.userInfo = [Self.deeplinkKey: URL.dailySessionDeeplink(source: .reminder)?.absoluteString ?? ""]
      let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.date)
      return UNNotificationRequest(
        identifier: reminder.identifier,
        content: content,
        trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
      )
    }
    // A superseded reschedule stops between calls. Whatever it added before stopping, this one
    // removes, since it starts only once that one has returned.
    let previous = scheduling
    previous?.cancel()
    let center = center
    scheduling = Task {
      await previous?.value
      guard !Task.isCancelled else {
        return
      }
      let pending = await center.pendingRequestIdentifiers()
        .filter { $0.hasPrefix(DailyReminderPlan.identifierPrefix) }
      center.removePendingRequests(withIdentifiers: pending)
      for request in requests {
        guard !Task.isCancelled else {
          return
        }
        try? await center.add(request)
      }
    }
  }

  /// Returns once every reschedule asked for so far has reached the notification center.
  func finishScheduling() async {
    await scheduling?.value
  }
}

/// The calls the scheduler makes of the notification center, so that a test can choose when each
/// one completes.
protocol ReminderNotificationCenter {
  func pendingRequestIdentifiers() async -> [String]
  func removePendingRequests(withIdentifiers identifiers: [String])
  func add(_ request: UNNotificationRequest) async throws
}

struct SystemNotificationCenter: ReminderNotificationCenter {
  func pendingRequestIdentifiers() async -> [String] {
    await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier)
  }

  func removePendingRequests(withIdentifiers identifiers: [String]) {
    UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
  }

  func add(_ request: UNNotificationRequest) async throws {
    try await UNUserNotificationCenter.current().add(request)
  }
}

/// Opens a tapped reminder's deeplink. A reminder due while the app is open shows nothing, since
/// the hub already offers the session.
final class ReminderNotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
  static let shared = ReminderNotificationDelegate()

  nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
    guard let link = response.notification.request.content.userInfo[ReminderSchedulerReal.deeplinkKey] as? String,
          let url = URL(string: link) else {
      return
    }
    await MainActor.run {
      Current.handleURL(url)
    }
  }

  nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
    []
  }
}
