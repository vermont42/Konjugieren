// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing

/// Only an open from search sends a verb's key conjugations back to the first box (Josh's D7,
/// 2026-11-27). Each open goes through `VerbVisitTracker`, as a verb page's does, with the
/// rescheduling `VerbView` passes it.
@MainActor
@Suite("Lookup routes")
struct LookupRouteTests {
  private static let calendar: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
    return calendar
  }()

  private let practice = PracticeStore(getterSetter: GetterSetterFake(), calendar: Self.calendar)
  private let fahren = Verb.verbs["fahren"]!
  private let präsensItem = PracticeItem.keyConjugation(infinitiv: "fahren", readingIndex: 0, stem: .präsens)
  private let präteritumItem = PracticeItem.keyConjugation(infinitiv: "fahren", readingIndex: 0, stem: .präteritum)
  private let perfektItem = PracticeItem.keyConjugation(infinitiv: "fahren", readingIndex: 0, stem: .perfekt)

  /// Day `day` of 2026-11, at noon UTC.
  private func date(_ day: Int) -> Date {
    Self.calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: 12)) ?? .distantPast
  }

  private func box(_ item: PracticeItem) -> Int? {
    practice.record.entry(for: item)?.schedule.box
  }

  private func answer(_ conjugationgroup: Conjugationgroup, on day: Int, _ answer: PracticeRecord.Answer = .right) {
    practice.recordAnswer(verb: fahren, conjugationgroup: conjugationgroup, readingIndex: 0, answer: answer, at: date(day))
  }

  /// fährt, fuhr, and ist gefahren answered right on days 1, 4, and 11, which leaves each in the
  /// fourth box, due on day 25.
  private func raiseToTheFourthBox() {
    for day in [1, 4, 11] {
      answer(.präsensIndikativ(.thirdSingular), on: day)
      answer(.präteritumIndikativ(.thirdSingular), on: day)
      answer(.perfektIndikativ(.thirdSingular), on: day)
    }
  }

  private func open(from source: AnalyticsSource, on day: Int) {
    let now = date(day)
    let tracker = VerbVisitTracker(
      verb: fahren,
      source: source,
      reschedules: LookupRoute.isSearch(source),
      learnerVerbs: LearnerVerbStore(getterSetter: GetterSetterFake()),
      practice: practice,
      analytics: AnalyticsSpy()
    ) {
      now
    }
    tracker.pageAppeared()
  }

  @Test func onlySearchCountsAsLookingAVerbUp() {
    #expect(AnalyticsSource.allCases.filter(LookupRoute.isSearch) == [.lookup, .search, .searchGuess])
  }

  @Test(arguments: [
    AnalyticsSource.browse,
    .deeplink,
    .family,
    .handoff,
    .infoLink,
    .list,
    .mastery,
    .myVerbs,
    .quizCorrection,
    .recent,
    .related,
    .reviewCard,
    .shortcut,
    .spotlight,
    .widget
  ])
  func anOpenNotFromSearchKeepsTheBox(source: AnalyticsSource) {
    raiseToTheFourthBox()
    #expect(box(präsensItem) == 3)

    open(from: source, on: 20)

    #expect([box(präsensItem), box(präteritumItem), box(perfektItem)] == [3, 3, 3])
    #expect(practice.record.entry(for: präsensItem)?.lastLookedUp == date(20))
    #expect(practice.record.masteryState(of: präteritumItem) == .mastered)
  }

  @Test(arguments: [AnalyticsSource.lookup, .search, .searchGuess])
  func anOpenFromSearchStartsTheVerbOver(source: AnalyticsSource) {
    raiseToTheFourthBox()

    open(from: source, on: 20)

    #expect([box(präsensItem), box(präteritumItem), box(perfektItem)] == [0, 0, 0])
  }

  @Test func anOpenNotFromSearchEntersANewVerbInTheFirstBox() {
    open(from: .widget, on: 1)

    #expect([box(präsensItem), box(präteritumItem), box(perfektItem)] == [0, 0, 0])
    #expect(practice.dueItems(at: date(1)).isEmpty)
    #expect(practice.dueItems(at: date(2)).count == 6, "fahren's two strong readings, three stems each")
  }

  @Test func aCorrectionsLinkLeavesTheStemsNotMissedWhereTheyWere() {
    raiseToTheFourthBox()
    answer(.präteritumIndikativ(.thirdSingular), on: 20, .wrong)

    open(from: .quizCorrection, on: 20)

    #expect([box(präsensItem), box(präteritumItem), box(perfektItem)] == [3, 0, 3])
  }

  @Test func testMeRaisesADueItemOnAVerbJustOpened() {
    answer(.präsensIndikativ(.thirdSingular), on: 1)
    #expect(box(präsensItem) == 1)

    open(from: .myVerbs, on: 4)
    answer(.präsensIndikativ(.thirdSingular), on: 4)

    #expect(box(präsensItem) == 2)
  }
}
