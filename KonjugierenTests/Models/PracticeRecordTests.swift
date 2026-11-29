// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing

@MainActor
struct PracticeRecordTests {
  private static let calendar: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
    return calendar
  }()

  private var calendar: Calendar { Self.calendar }

  /// Day `day` of 2026-11, at `hour` UTC.
  private func date(_ day: Int, hour: Int = 12) -> Date {
    calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour)) ?? .distantPast
  }

  private func startOf(_ day: Int) -> Date {
    date(day, hour: 0)
  }

  private let präsensDu = PracticeItem.pattern(tableKey: "praesens_indikativ", person: "ss")
  private let perfektpartizip = PracticeItem.pattern(tableKey: "perfektpartizip", person: nil)

  private func keys(_ infinitiv: String, readingIndex: Int = 0) -> [PracticeItem] {
    PracticeItem.Stem.allCases.map { .keyConjugation(infinitiv: infinitiv, readingIndex: readingIndex, stem: $0) }
  }

  private func store(_ getterSetter: GetterSetter = GetterSetterFake()) -> PracticeStore {
    PracticeStore(getterSetter: getterSetter, calendar: calendar)
  }

  @Test func anAnswerClimbsWhenDueAndStartsOverWhenWrong() {
    var record = PracticeRecord()

    record.recordAnswer(präsensDu, answer: .right, at: date(1), calendar: calendar)
    #expect(record.entry(for: präsensDu)?.schedule == ReviewSchedule(box: 1, due: startOf(4)))

    record.recordAnswer(präsensDu, answer: .right, at: date(2), calendar: calendar)
    #expect(record.entry(for: präsensDu)?.schedule == ReviewSchedule(box: 1, due: startOf(4)))

    record.recordAnswer(präsensDu, answer: .right, at: date(4), calendar: calendar)
    #expect(record.entry(for: präsensDu)?.schedule == ReviewSchedule(box: 2, due: startOf(11)))

    record.recordAnswer(präsensDu, answer: .wrong, at: date(5), calendar: calendar)
    #expect(record.entry(for: präsensDu)?.schedule == ReviewSchedule(box: 0, due: startOf(6)))
    #expect(record.entry(for: präsensDu)?.lastAnswerWasRight == false)
    #expect(record.entry(for: präsensDu)?.lastAnswered == date(5))
  }

  @Test func dueItemsComeLongestOverdueFirst() {
    var record = PracticeRecord()
    record.recordAnswer(präsensDu, answer: .wrong, at: date(3), calendar: calendar)
    record.recordAnswer(perfektpartizip, answer: .wrong, at: date(1), calendar: calendar)
    record.recordLookup(keys("singen"), at: date(2), reschedules: true, calendar: calendar)
    record.recordAnswer(.pattern(tableKey: "imperativ", person: "sp"), answer: .right, at: date(9), calendar: calendar)

    #expect(record.dueItems(at: date(9)) == [perfektpartizip] + keys("singen").sorted { $0.key < $1.key } + [präsensDu])
    #expect(record.dueItems(at: date(1)).isEmpty)
  }

  @Test func aLookupSendsKeyConjugationsBackToTheFirstBox() {
    var record = PracticeRecord()
    let präteritum = PracticeItem.keyConjugation(infinitiv: "singen", readingIndex: 0, stem: .präteritum)
    record.recordAnswer(präteritum, answer: .right, at: date(1), calendar: calendar)
    record.recordAnswer(präteritum, answer: .right, at: date(4), calendar: calendar)

    record.recordLookup(keys("singen"), at: date(6), reschedules: true, calendar: calendar)

    for item in keys("singen") {
      #expect(record.entry(for: item)?.schedule == ReviewSchedule(box: 0, due: startOf(7)))
      #expect(record.entry(for: item)?.lastLookedUp == date(6))
    }
  }

  @Test func aLookupNotFromSearchKeepsTheSchedule() {
    var record = PracticeRecord()
    record.recordLookup(keys("singen"), at: date(1), reschedules: true, calendar: calendar)
    record.recordReview(keys("singen"), at: date(2), calendar: calendar)
    let reviewed = record.entry(for: keys("singen")[0])?.schedule

    record.recordLookup(keys("singen"), at: date(2), reschedules: false, calendar: calendar)

    #expect(reviewed == ReviewSchedule(box: 1, due: startOf(5)))
    #expect(record.entry(for: keys("singen")[0])?.schedule == reviewed)
  }

  @Test func aRevealRaisesOnlyDueItemsAndNoHigherThanTheSecondBox() {
    var record = PracticeRecord()
    let präsens = keys("singen")[0]
    let präteritum = keys("singen")[1]
    let perfekt = keys("singen")[2]
    record.recordAnswer(präsens, answer: .wrong, at: date(1), calendar: calendar)
    record.recordAnswer(präteritum, answer: .right, at: date(1), calendar: calendar)
    record.recordAnswer(perfekt, answer: .right, at: date(1), calendar: calendar)
    record.recordAnswer(perfekt, answer: .right, at: date(4), calendar: calendar)
    record.recordAnswer(perfekt, answer: .right, at: date(11), calendar: calendar)
    #expect(record.entry(for: perfekt)?.schedule == ReviewSchedule(box: 3, due: startOf(25)))

    record.recordReview([präsens, präteritum, perfekt], at: date(2), calendar: calendar)
    #expect(record.entry(for: präsens)?.schedule == ReviewSchedule(box: 1, due: startOf(5)))
    #expect(record.entry(for: präteritum)?.schedule == ReviewSchedule(box: 1, due: startOf(4)))
    #expect(record.entry(for: perfekt)?.schedule == ReviewSchedule(box: 3, due: startOf(25)))

    record.recordReview([präsens, präteritum, perfekt], at: date(26), calendar: calendar)
    #expect(record.entry(for: präsens)?.schedule == ReviewSchedule(box: 1, due: startOf(29)))
    #expect(record.entry(for: präteritum)?.schedule == ReviewSchedule(box: 1, due: startOf(29)))
    #expect(record.entry(for: perfekt)?.schedule == ReviewSchedule(box: 3, due: date(26, hour: 0).addingTimeInterval(14 * 86_400)))
  }

  @Test func theRecordSurvivesTheJSONRoundTrip() throws {
    var record = PracticeRecord()
    record.recordAnswer(präsensDu, answer: .wrong, at: date(1), calendar: calendar)
    record.recordLookup(keys("singen"), at: date(2), reschedules: true, calendar: calendar)

    let json = try #require(record.json)
    #expect(PracticeRecord(json: json) == record)
  }

  @Test(arguments: [(10, 23, 0), (11, 0, 1), (13, 7, 3)])
  func daysBetweenCountsCalendarDays(day: Int, hour: Int, expected: Int) {
    #expect(PracticeRecord.daysBetween(date(10, hour: 22), and: date(day, hour: hour), calendar: calendar) == expected)
  }

  @Test func everyAnswerUpdatesItsItemAndSurvivesARelaunch() throws {
    let getterSetter = GetterSetterFake()
    let practice = store(getterSetter)
    let machen = try #require(Verb.verbs["machen"])
    practice.recordAnswer(verb: machen, conjugationgroup: .präteritumIndikativ(.secondSingular), readingIndex: 0, answer: .wrong, at: date(1))

    let relaunched = store(getterSetter)
    let entry = relaunched.record.entry(for: .pattern(tableKey: "praeteritum_indikativ", person: "ss"))
    #expect(entry?.schedule == ReviewSchedule(box: 0, due: startOf(2)))
    #expect(entry?.lastAnswerWasRight == false)
  }

  @Test func aLookupOfAWeakVerbSchedulesNothing() throws {
    let practice = store()
    practice.recordLookup(try #require(Verb.verbs["machen"]), reschedules: false, at: date(1))

    #expect(practice.isEmpty)
  }

  @Test func theCardOffersTheStrongVerbLongestOverdueAndSaysHowItGotThere() throws {
    let practice = store()
    let singen = try #require(Verb.verbs["singen"])
    let machen = try #require(Verb.verbs["machen"])
    practice.recordAnswer(verb: machen, conjugationgroup: .präsensIndikativ(.firstSingular), readingIndex: 0, answer: .wrong, at: date(1))
    practice.recordLookup(singen, reschedules: true, at: date(2))

    let offer = try #require(practice.cardOffer(at: date(5)))
    #expect(offer.verb == singen)
    #expect(offer.items == keys("singen").sorted { $0.key < $1.key })
    #expect(offer.daysSinceActivity == 3)
    #expect(offer.wasLookedUp)

    practice.recordAnswer(verb: singen, conjugationgroup: .perfektIndikativ(.firstSingular), readingIndex: 0, answer: .wrong, at: date(6))
    let practiced = try #require(practice.cardOffer(at: date(8)))
    #expect(practiced.daysSinceActivity == 2)
    #expect(!practiced.wasLookedUp)
  }

  @Test func revealingTheCardRaisesItsVerbAndDismissingItHidesTheCardForTheDay() throws {
    let getterSetter = GetterSetterFake()
    let practice = store(getterSetter)
    let singen = try #require(Verb.verbs["singen"])
    let sinken = try #require(Verb.verbs["sinken"])
    practice.recordLookup(singen, reschedules: true, at: date(1))
    practice.recordLookup(sinken, reschedules: true, at: date(2))

    practice.recordReview(try #require(practice.cardOffer(at: date(3))), at: date(3))
    #expect(practice.cardOffer(at: date(3))?.verb == sinken)

    let dueBefore = practice.dueItems(at: date(3))
    practice.dismissCard(at: date(3))
    #expect(practice.cardOffer(at: date(3)) == nil)
    #expect(practice.cardOffer(at: date(3, hour: 23)) == nil)
    #expect(store(getterSetter).cardOffer(at: date(3, hour: 23)) == nil)
    #expect(practice.dueItems(at: date(3)) == dueBefore)
    let returned = try #require(practice.cardOffer(at: date(4, hour: 0)))
    #expect(returned.verb == sinken)

    practice.recordReview(returned, at: date(4))
    #expect(practice.cardOffer(at: date(5)) == nil)
    #expect(practice.cardOffer(at: date(6))?.verb == singen)
  }

  @Test func aWeakPatternIsDueButNeverOnTheCard() throws {
    let practice = store()
    practice.recordAnswer(verb: try #require(Verb.verbs["machen"]), conjugationgroup: .perfektpartizip, readingIndex: 0, answer: .wrong, at: date(1))

    #expect(practice.dueItems(at: date(5)) == [perfektpartizip])
    #expect(practice.cardOffer(at: date(5)) == nil)
  }

  // A stored value that a later build cannot read must not be lost when the next answer saves an
  // empty one over it, so its bytes are copied to a second key first.
  // The keys are written out, since they are part of the stored format too.
  @Test(arguments: ["practiceRecord", "lastQuizResult", "speedRoundBest", "dailyStreak", "levelBests", "dailyChallengeResults", "reviewCardDismissal"])
  func aValueThatFailsToDecodeIsSetAsideBeforeAnythingSavesOverIt(key: String) throws {
    let malformed = #"{"aFieldNoBuildWrote": true}"#
    let getterSetter = GetterSetterFake(dictionary: [key: malformed])
    let practice = store(getterSetter)
    #expect(getterSetter.get(key: "\(key).undecodable") == malformed)

    practice.recordAnswer(verb: try #require(Verb.verbs["singen"]), conjugationgroup: .präteritumIndikativ(.firstSingular), readingIndex: 0, answer: .right, at: date(1))
    practice.recordResult(LastQuizResult(kind: .allVerbs, subject: nil, level: .beginner, score: 10, correctCount: 1, secondAttemptCount: 0, questionCount: 1, date: date(1)))
    practice.recordSpeedRound(3)
    practice.recordRankedScore(10, level: .beginner)
    practice.dismissCard(at: date(1))
    #expect(getterSetter.get(key: "\(key).undecodable") == malformed)
    #expect(store(getterSetter).record == practice.record)
  }

  @Test func aValueThatDecodesIsNotSetAside() throws {
    let getterSetter = GetterSetterFake()
    store(getterSetter).recordAnswer(verb: try #require(Verb.verbs["singen"]), conjugationgroup: .perfektpartizip, readingIndex: 0, answer: .wrong, at: date(1))
    _ = store(getterSetter)
    #expect(!getterSetter.dictionary.keys.contains { $0.hasSuffix(".undecodable") })
  }

  // Today's stored format, pinned. A change that stops a field decoding, such as a new field that
  // is not optional, fails here rather than emptying a learner's record.
  @Test func todaysStoredFormatDecodes() throws {
    let getterSetter = GetterSetterFake(dictionary: Self.pinnedFormat)
    let practice = store(getterSetter)

    var record = PracticeRecord()
    record.recordAnswer(präsensDu, answer: .wrong, at: date(1), calendar: calendar)
    record.recordLookup([.keyConjugation(infinitiv: "singen", readingIndex: 0, stem: .präteritum)], at: date(2), reschedules: true, calendar: calendar)
    #expect(practice.record == record)

    var streak = DailyStreak()
    streak.recordSession(at: date(3), calendar: calendar)
    #expect(practice.dailyStreak == streak)
    #expect(practice.levelBest(at: .beginner) == 40)
    #expect(practice.lastResult == LastQuizResult(kind: .daily, subject: nil, level: .beginner, score: 30, correctCount: 3, secondAttemptCount: 0, questionCount: 5, date: date(4)))
    #expect(practice.challengeResults == [DailyChallengeResult(key: DailyChallenge.Key(day: "2026-11-04", level: .elementary), outcomes: [.right, .secondTry, .wrong])])
    #expect(!getterSetter.dictionary.keys.contains { $0.hasSuffix(".undecodable") })
  }

  /// Written by the store on 2026-11-29. Dates are seconds since 2001-01-01 UTC, JSONEncoder's
  /// default: 815227200 is 2026-11-01 at noon.
  private static let pinnedFormat: [String: String] = [
    "practiceRecord": #"{"entries":{"key:singen:0:praeteritum":{"lastLookedUp":815313600,"schedule":{"box":0,"due":815356800}},"pattern:praesens_indikativ:ss":{"lastAnswerWasRight":false,"lastAnswered":815227200,"schedule":{"box":0,"due":815270400}}}}"#,
    "dailyStreak": #"{"sessions":{"2026-11-03":1}}"#,
    "levelBests": #"{"beginner":40}"#,
    "lastQuizResult": #"{"correctCount":3,"date":815486400,"kind":"daily","levelKey":"beginner","questionCount":5,"score":30,"secondAttemptCount":0}"#,
    "dailyChallengeResults": #"[{"key":{"day":"2026-11-04","levelKey":"elementary"},"outcomes":["right","secondTry","wrong"]}]"#
  ]

  // Reset Practice keeps the challenge results, so it keeps a copy of them set aside too.
  @Test func aResetForgetsWhatWasSetAsideExceptTheChallengeResults() {
    let keys = ["practiceRecord", "lastQuizResult", "speedRoundBest", "dailyStreak", "levelBests", "dailyChallengeResults", "reviewCardDismissal"]
    let getterSetter = GetterSetterFake(dictionary: Dictionary(uniqueKeysWithValues: keys.map { ($0, "[") }))
    store(getterSetter).reset()
    #expect(getterSetter.dictionary.keys.filter { $0.hasSuffix(".undecodable") } == ["dailyChallengeResults.undecodable"])
  }

  @Test func aResetIsKept() throws {
    let getterSetter = GetterSetterFake()
    let practice = store(getterSetter)
    practice.recordLookup(try #require(Verb.verbs["singen"]), reschedules: false, at: date(4))
    #expect(!practice.isEmpty)

    practice.reset()

    #expect(practice.isEmpty)
    #expect(store(getterSetter).isEmpty)
  }
}
