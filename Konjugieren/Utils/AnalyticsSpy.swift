// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

/// The test target's recorder, which reports a violation as an issue in the running test. The app
/// target cannot import Testing, so the spy finds the recorder by name at run time.
@objc protocol AnalyticsViolationRecording {
  static func record(_ violation: String)
}

class AnalyticsSpy: Analytics {
  static let violationRecorderName = "KonjugierenAnalyticsViolationRecorder"

  private(set) var signalNames: [AnalyticsName] = []
  private(set) var signalParameters: [[String: String]] = []
  private(set) var violations: [String] = []

  func initialize(appID: String) {}

  func signal(name: AnalyticsName, parameters: [String: String]) {
    signalNames.append(name)
    signalParameters.append(parameters)
    let newViolations = AnalyticsAllowList.violations(name: name, parameters: parameters)
    violations += newViolations
    let recorder = NSClassFromString(Self.violationRecorderName) as? AnalyticsViolationRecording.Type
    for violation in newViolations {
      recorder?.record(violation)
    }
  }
}
