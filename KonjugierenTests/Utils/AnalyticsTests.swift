// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing

@MainActor
@Suite("Analytics")
struct AnalyticsTests {
  @Test(arguments: zip([1, 2, 3, 5, 6, 9, 10, 40], ["1-2", "1-2", "3-5", "3-5", "6-9", "6-9", "10+", "10+"]))
  func queryLengthBands(length: Int, band: String) {
    #expect(AnalyticsBand.queryLength(length) == band)
  }

  @Test(arguments: zip([0, 1, 2, 10, 11, 3_572], ["0", "1", "2-10", "2-10", "11+", "11+"]))
  func resultCountBands(count: Int, band: String) {
    #expect(AnalyticsBand.resultCount(count) == band)
  }

  @Test(arguments: zip([0, 1, 4, 5, 100], ["1", "2-5", "2-5", "6+", "6+"]))
  func resultPositionBandsCountFromOne(index: Int, band: String) {
    #expect(AnalyticsBand.resultPosition(index) == band)
  }

  @Test func noPositionHasItsOwnBand() {
    #expect(AnalyticsBand.resultPosition(nil) == "none")
  }

  @Test(arguments: zip([0.0, 4.9, 5.0, 14.9, 15.0, 59.9, 60.0, 3_600.0], ["0-5s", "0-5s", "5-15s", "5-15s", "15-60s", "15-60s", "60s+", "60s+"]))
  func dwellBands(seconds: Double, band: String) {
    #expect(AnalyticsBand.dwell(seconds) == band)
  }

  @Test func sectionsRunTopToBottom() {
    #expect(VerbPageSection.allCases.sorted() == [.header, .simple, .compound, .etymology, .example, .related])
  }

  @Test func theAllowListAdmitsWhatItLists() {
    #expect(AnalyticsAllowList.violations(name: .startQuiz, parameters: [
      ParameterKey.collection.rawValue: "modals",
      ParameterKey.level.rawValue: "beginner",
      ParameterKey.source.rawValue: "custom"
    ]).isEmpty)
    #expect(AnalyticsAllowList.violations(name: .completeQuiz, parameters: [ParameterKey.questionCount.rawValue: "20"]).isEmpty)
    #expect(AnalyticsAllowList.violations(name: .viewCollection, parameters: [ParameterKey.collection.rawValue: "ablaut-singen"]).isEmpty)
    #expect(AnalyticsAllowList.violations(name: .viewCollection, parameters: [ParameterKey.collection.rawValue: "ablautGroup"]).isEmpty)
  }

  @Test func theAllowListRefusesAKeyAValueAndAVerb() {
    #expect(AnalyticsAllowList.violations(name: .tapShareVerb, parameters: ["verb": "gehen"]) == ["tapShareVerb may not carry verb"])
    #expect(AnalyticsAllowList.violations(name: .viewMastery, parameters: [ParameterKey.source.rawValue: "tab"]) == ["viewMastery may not carry source"])
    #expect(AnalyticsAllowList.violations(name: .startQuiz, parameters: [ParameterKey.collection.rawValue: "ablaut-bitten"]) == ["startQuiz's collection may not be ablaut-bitten"])
    #expect(AnalyticsAllowList.violations(name: .tapShareCollection, parameters: [ParameterKey.collection.rawValue: "ablaut-bitten"]).count == 1)
    #expect(AnalyticsAllowList.violations(name: .viewCollection, parameters: [ParameterKey.collection.rawValue: "ablaut-bitten"]) == ["viewCollection's collection may not be ablaut-bitten"])
    #expect(AnalyticsAllowList.violations(name: .startQuiz, parameters: [ParameterKey.level.rawValue: "expert"]).count == 1)
    #expect(AnalyticsAllowList.violations(name: .completeQuiz, parameters: [ParameterKey.questionCount.rawValue: "-1"]).count == 1)
    #expect(AnalyticsAllowList.violations(name: .completeQuiz, parameters: [ParameterKey.questionCount.rawValue: "²"]).count == 1)
    #expect(AnalyticsAllowList.violations(name: .quitQuiz, parameters: [ParameterKey.duration.rawValue: "17s"]).count == 1)
  }

  /// Without the recorder, the spy would note a violation and no test would fail.
  @Test func theSpyFailsTheTestThatSendsAViolation() {
    #expect(NSClassFromString(AnalyticsSpy.violationRecorderName) is AnalyticsViolationRecording.Type)
    let spy = AnalyticsSpy()
    withKnownIssue {
      spy.signal(name: .tapShareVerb, parameters: ["verb": "gehen"])
    } matching: { issue in
      issue.comments.contains { $0.rawValue.contains("tapShareVerb may not carry verb") }
    }
    #expect(spy.violations == ["tapShareVerb may not carry verb"])
  }

  @Test func everySearchMatchKindHasAnAnalyticsValue() {
    let values = Set(VerbSearch.MatchKind.allCases.map(\.analyticsValue))
    #expect(values.count == VerbSearch.MatchKind.allCases.count)
    #expect(!values.contains(.none))
    #expect(!values.contains(.guess))
  }
}
