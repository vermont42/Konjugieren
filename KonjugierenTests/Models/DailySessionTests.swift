// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing
import UserNotifications

/// A fixed calendar, so that a day is the same day on every machine.
private let berlin: Calendar = {
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .gmt
  return calendar
}()

/// Noon, or `hour`, of the `offset`th day after 2 November 2026.
private func day(_ offset: Int, hour: Int = 12) -> Date {
  let start = berlin.date(from: DateComponents(year: 2026, month: 11, day: 2, hour: hour)) ?? .now
  return berlin.date(byAdding: .day, value: offset, to: start) ?? start
}

@MainActor
@Suite("Daily Session")
struct DailySessionTests {
  private func streak(sessionsOn days: [Int]) -> DailyStreak {
    var streak = DailyStreak()
    for offset in days {
      streak.recordSession(at: day(offset), calendar: berlin)
    }
    return streak
  }

  @Test func noSessionIsNoStreak() {
    #expect(DailyStreak().status(at: day(0), calendar: berlin) == .none)
  }

  @Test func aStreakLivesThroughTheNextDayAndCanBeRepairedTheDayAfter() {
    let streak = streak(sessionsOn: [0])

    #expect(streak.status(at: day(0, hour: 23), calendar: berlin) == .active(length: 1, isDoneToday: true))
    #expect(streak.status(at: day(1, hour: 0), calendar: berlin) == .active(length: 1, isDoneToday: false))
    #expect(streak.status(at: day(2), calendar: berlin) == .repairable(length: 1, sessionsToday: 0))
    #expect(streak.status(at: day(3), calendar: berlin) == .none)
  }

  @Test func consecutiveDaysCountOnceEach() {
    let streak = streak(sessionsOn: [0, 1, 1, 2])

    #expect(streak.status(at: day(2), calendar: berlin) == .active(length: 3, isDoneToday: true))
  }

  /// Josh's rule: one missed day is repaired by two sessions the day after, and the missed day
  /// does not count.
  @Test func twoSessionsTheDayAfterAMissedDayRepairTheStreak() {
    var streak = streak(sessionsOn: [0, 1, 2])
    streak.recordSession(at: day(4, hour: 8), calendar: berlin)
    #expect(streak.status(at: day(4), calendar: berlin) == .repairable(length: 3, sessionsToday: 1))

    streak.recordSession(at: day(4, hour: 21), calendar: berlin)
    #expect(streak.status(at: day(4, hour: 22), calendar: berlin) == .active(length: 4, isDoneToday: true))
    #expect(streak.status(at: day(5), calendar: berlin) == .active(length: 4, isDoneToday: false))
  }

  @Test func oneSessionTheDayAfterAMissedDayStartsANewStreak() {
    var streak = streak(sessionsOn: [0, 1, 3])
    #expect(streak.status(at: day(4), calendar: berlin) == .active(length: 1, isDoneToday: false))

    streak.recordSession(at: day(4), calendar: berlin)
    #expect(streak.status(at: day(4), calendar: berlin) == .active(length: 2, isDoneToday: true))
  }

  @Test func twoMissedDaysCannotBeRepaired() {
    let streak = streak(sessionsOn: [0, 3, 3])

    #expect(streak.status(at: day(3), calendar: berlin) == .active(length: 1, isDoneToday: true))
  }

  /// The clocks went back in Berlin on 25 October 2026, a day of 25 hours.
  @Test func aDayOfTwentyFiveHoursIsOneDay() throws {
    let saturday = try #require(berlin.date(from: DateComponents(year: 2026, month: 10, day: 24, hour: 23, minute: 30)))
    let sunday = try #require(berlin.date(from: DateComponents(year: 2026, month: 10, day: 25, hour: 23, minute: 30)))
    var streak = DailyStreak()
    streak.recordSession(at: saturday, calendar: berlin)
    streak.recordSession(at: sunday, calendar: berlin)

    #expect(streak.status(at: sunday, calendar: berlin) == .active(length: 2, isDoneToday: true))
  }

  /// Only the last two runs are kept, since only the one before the last can still be joined.
  @Test func runsThatCanNoLongerChangeAreDropped() {
    var streak = streak(sessionsOn: [0, 5, 10, 12])
    #expect(streak.sessions.count == 2)
    #expect(streak.status(at: day(12), calendar: berlin) == .repairable(length: 1, sessionsToday: 1))

    streak.recordSession(at: day(12, hour: 20), calendar: berlin)
    #expect(streak.status(at: day(12, hour: 21), calendar: berlin) == .active(length: 2, isDoneToday: true))
  }

  @Test(arguments: [(1, "1"), (2, "2-6"), (6, "2-6"), (7, "7-29"), (29, "7-29"), (30, "30+"), (365, "30+")])
  func theStreakIsSentInBands(length: Int, band: String) {
    #expect(AnalyticsBand.streak(length) == band)
  }

  @Test func theStoreKeepsTheStreakAcrossALaunchAndResetForgetsIt() {
    let getterSetter = GetterSetterFake()
    let practice = PracticeStore(getterSetter: getterSetter, calendar: berlin)
    #expect(practice.recordDailySession(at: day(0)) == .active(length: 1, isDoneToday: true))
    practice.recordDailySession(at: day(1))

    let relaunched = PracticeStore(getterSetter: getterSetter, calendar: berlin)
    #expect(relaunched.streakStatus(at: day(1)) == .active(length: 2, isDoneToday: true))

    relaunched.reset()
    #expect(PracticeStore(getterSetter: getterSetter, calendar: berlin).streakStatus(at: day(1)) == .none)
  }

  private func dueRecord(_ items: [PracticeItem]) -> PracticeRecord {
    var record = PracticeRecord()
    for item in items {
      record.recordAnswer(item, answer: .wrong, at: day(-1), calendar: berlin)
    }
    return record
  }

  private func item(of question: QuizDrawnQuestion) -> PracticeItem {
    PracticeItem.exercised(by: question.conjugationgroup, of: question.verb, readingIndex: question.readingIndex)
  }

  @Test func dueItemsComeFirstAndTheDrawFillsTheRest() {
    let due: [PracticeItem] = [
      .pattern(of: .präsensIndikativ(.firstSingular)),
      .pattern(of: .perfektIndikativ(.thirdSingular)),
      .keyConjugation(infinitiv: "kommen", readingIndex: 0, stem: .präsens)
    ]
    var generator = SeededRNG(seed: 3)
    let level = QuizLevel.elementary
    let questions = QuizDraw.dailyQuestions(for: due, level: level, verbs: Quiz.defaultVerbs(for: level), using: &generator)

    #expect(questions.count == DailySession.questionCount)
    for dueItem in due {
      #expect(questions.contains { item(of: $0) == dueItem })
    }
    let cells = Set(level.pool.flatMap(\.cells))
    #expect(questions.allSatisfy { cells.contains($0.conjugationgroup) })
  }

  @Test func tenDueItemsFillTheSessionMostOverdueFirst() {
    let due = PersonNumber.allCases.map { PracticeItem.pattern(of: .präsensIndikativ($0)) }
      + PersonNumber.allCases.map { PracticeItem.pattern(of: .perfektIndikativ($0)) }
    var generator = SeededRNG(seed: 4)
    let level = QuizLevel.elementary
    let questions = QuizDraw.dailyQuestions(for: due, level: level, verbs: Quiz.defaultVerbs(for: level), using: &generator)

    #expect(questions.count == DailySession.questionCount)
    #expect(Set(questions.map(item(of:))) == Set(due.prefix(DailySession.questionCount)))
  }

  /// A key conjugation the level does not ask, here a Präteritum at Elementary, waits for Review.
  @Test func aDueItemBeyondTheLevelIsLeftOut() {
    let beyond = PracticeItem.keyConjugation(infinitiv: "kommen", readingIndex: 0, stem: .präteritum)
    var generator = SeededRNG(seed: 5)
    let level = QuizLevel.elementary
    let questions = QuizDraw.dailyQuestions(for: [beyond], level: level, verbs: Quiz.defaultVerbs(for: level), using: &generator)

    #expect(questions.count == DailySession.questionCount)
    #expect(!questions.contains { item(of: $0) == beyond })
  }

  @Test func theScopeIsNeitherRankedNorContinued() {
    let scope = QuizScope.daily()

    #expect(scope.isDaily)
    #expect(!scope.isRanked)
    #expect(!scope.continues)
    #expect(!scope.mixesDueItems)
    #expect(scope.asksByLevel)
    #expect(scope.sendsQuestionCounts)
    #expect(scope.source == .daily)
    #expect(QuizScope.daily(source: .reminder).source == .reminder)
    #expect(LastQuizResult.Kind(scope: scope) == .daily)
  }

  @Test func remindersComeEachDayAtTheChosenTime() {
    let reminders = DailyReminderPlan.reminders(record: PracticeRecord(), streak: DailyStreak(), level: .elementary, minutes: 18 * 60 + 15, now: day(0, hour: 9), calendar: berlin)

    #expect(reminders.count == DailyReminderPlan.dayCount)
    let first = reminders[0]
    #expect(berlin.dateComponents([.day, .hour, .minute], from: first.date) == DateComponents(day: 2, hour: 18, minute: 15))
    #expect(first.identifier == "dailyReminder.2026-11-02")
    #expect(first.title == L.DailyReminder.title)
    #expect(first.body == L.DailyReminder.body)
    #expect(Set(reminders.map(\.identifier)).count == reminders.count)
  }

  @Test func todaysReminderIsLeftOutOnceItsTimeHasPassed() throws {
    let reminders = DailyReminderPlan.reminders(record: PracticeRecord(), streak: DailyStreak(), level: .elementary, minutes: 8 * 60, now: day(0, hour: 9), calendar: berlin)

    #expect(reminders.count == DailyReminderPlan.dayCount - 1)
    #expect(berlin.component(.day, from: try #require(reminders.first).date) == 3)
  }

  /// Today's session done, today's reminder goes. The days after say what the streak needs.
  @Test func aDoneDayGetsNoReminderAndARepairableDaySaysSo() {
    let reminders = DailyReminderPlan.reminders(record: PracticeRecord(), streak: streak(sessionsOn: [0]), level: .elementary, minutes: 18 * 60, now: day(0, hour: 9), calendar: berlin)

    #expect(reminders.count == DailyReminderPlan.dayCount - 1)
    #expect(reminders.map(\.identifier).first == "dailyReminder.2026-11-03")
    #expect(reminders[0].body == L.DailyReminder.body)
    #expect(reminders[1].body == L.DailySession.repairTwo(1))
    #expect(reminders[2].body == L.DailyReminder.body)
  }

  @Test func aReminderCountsWhatWillBeDueThatDay() {
    var record = dueRecord([.pattern(of: .präsensIndikativ(.firstSingular)), .pattern(of: .präsensIndikativ(.secondSingular))])
    // Right on day 0, due three days later.
    record.recordAnswer(.pattern(of: .perfektIndikativ(.firstSingular)), answer: .right, at: day(0), calendar: berlin)
    let reminders = DailyReminderPlan.reminders(record: record, streak: DailyStreak(), level: .elementary, minutes: 18 * 60, now: day(0, hour: 9), calendar: berlin)

    #expect(reminders[0].body == L.DailyReminder.bodyDue(2))
    #expect(reminders[3].body == L.DailyReminder.bodyDue(3))
  }

  /// The record after a Beginner looks up four strong verbs: fifteen key conjugations due, of which
  /// a Beginner's session asks the five Präsens ones.
  private func lookedUpRecord() throws -> PracticeRecord {
    var record = PracticeRecord()
    for infinitiv in ["bleiben", "fahren", "geben", "nehmen"] {
      let items = PracticeItem.keyConjugations(of: try #require(Verb.verbs[infinitiv]))
      record.recordLookup(items, at: day(-1), reschedules: true, calendar: berlin)
    }
    #expect(record.dueItems(at: day(0)).count == 15)
    return record
  }

  @Test func aReminderCountsOnlyWhatTheLevelsSessionAsks() throws {
    let reminders = DailyReminderPlan.reminders(record: try lookedUpRecord(), streak: DailyStreak(), level: .beginner, minutes: 18 * 60, now: day(0, hour: 9), calendar: berlin)

    #expect(reminders[0].body == L.DailyReminder.bodyDue(5))
  }

  @Test func aRemindersCountStopsAtTheSessionsLength() throws {
    let reminders = DailyReminderPlan.reminders(record: try lookedUpRecord(), streak: DailyStreak(), level: .advanced, minutes: 18 * 60, now: day(0, hour: 9), calendar: berlin)

    #expect(reminders[0].body == L.DailyReminder.bodyDue(DailySession.questionCount))
  }

  /// What the reminder counts is what the session asks: every item `askedItems` names, a daily
  /// session's draw asks, and no other.
  @Test(arguments: QuizLevel.allCases)
  func askedItemsAreTheItemsASessionAsks(level: QuizLevel) throws {
    var items = try lookedUpRecord().dueItems(at: day(0))
    items += [.pattern(of: .präsensIndikativ(.firstSingular)), .pattern(of: .präteritumIndikativ(.thirdPlural)), .pattern(of: .futurKonjunktivII(.secondPlural))]
    let verbs = Quiz.defaultVerbs(for: level)
    var generator = SeededRNG(seed: 4)
    let asked = QuizDraw.recordQuestions(for: items, level: level, verbs: verbs, limit: .max, using: &generator).map(\.item)

    #expect(QuizDraw.askedItems(of: items, level: level, verbs: verbs) == asked)
  }

  /// A session begun at 23:58 and finished at 00:02 counts for the day it began, so the day
  /// before's streak goes on rather than awaiting a repair.
  @Test func aSessionAcrossMidnightCountsForTheDayItBegan() throws {
    let practice = PracticeStore(getterSetter: GetterSetterFake(), calendar: berlin)
    Current.practice = practice
    defer { Current.practice = PracticeStore(getterSetter: GetterSetterFake()) }
    practice.recordDailySession(at: day(-1))
    Current.settings.quizLevel = .elementary
    let clock = QuizTestClock()
    clock.now = day(0, hour: 23).addingTimeInterval(58 * 60)
    let quiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 8), now: clock.read)
    quiz.start(scope: .daily())
    clock.advance(4 * 60)
    while quiz.isInProgress {
      quiz.submitAnswer(try #require(quiz.currentQuestion).correctAnswer)
    }

    #expect(practice.streakStatus(at: day(0, hour: 23)) == .active(length: 2, isDoneToday: true))
    #expect(practice.streakStatus(at: clock.now) == .active(length: 2, isDoneToday: false))
    #expect(quiz.dailyStreakStatus == .active(length: 2, isDoneToday: false))
  }

  /// The reminders' days are the store's, and so is the calendar their times are set in.
  @Test func rescheduledRemindersUseTheStoresCalendar() throws {
    var kiritimati = Calendar(identifier: .gregorian)
    kiritimati.timeZone = try #require(TimeZone(identifier: "Pacific/Kiritimati"))
    Current.practice = PracticeStore(getterSetter: GetterSetterFake(), calendar: kiritimati)
    defer {
      Current.practice = PracticeStore(getterSetter: GetterSetterFake())
      Current.settings.dailyReminder = .off
    }
    let spy = Current.reminderScheduler as! ReminderSchedulerSpy
    Current.settings.dailyReminder = .on
    // Noon of 2 November in Berlin is one in the morning of 3 November on Kiritimati.
    Current.rescheduleReminders(now: day(0))

    #expect(spy.scheduled.first?.identifier == "dailyReminder.2026-11-03")
    #expect(spy.calendar?.timeZone == kiritimati.timeZone)
  }
}

/// A notification center whose first `add` waits until the test releases it, so that a
/// reschedule can be caught halfway.
@MainActor
private final class NotificationCenterFake: ReminderNotificationCenter {
  private(set) var pending: [String] = []
  private(set) var isHoldingAdd = false
  private var addCount = 0
  private var held: CheckedContinuation<Void, Never>?

  func pendingRequestIdentifiers() async -> [String] {
    pending
  }

  func removePendingRequests(withIdentifiers identifiers: [String]) {
    pending.removeAll { identifiers.contains($0) }
  }

  func add(_ request: UNNotificationRequest) async throws {
    addCount += 1
    if addCount == 1 {
      isHoldingAdd = true
      await withCheckedContinuation { held = $0 }
      isHoldingAdd = false
    }
    pending.removeAll { $0 == request.identifier }
    pending.append(request.identifier)
  }

  func release() {
    held?.resume()
    held = nil
  }
}

@MainActor
@Suite("Reminder Scheduler")
struct ReminderSchedulerTests {
  /// The reminder turned on and at once off: the first plan's reschedule is caught adding its
  /// reminders while the second's, which schedules none, is asked for. Only the second's may stand.
  @Test func twoPlansInQuickSuccessionLeaveOnlyTheSeconds() async {
    let center = NotificationCenterFake()
    let scheduler = ReminderSchedulerReal(center: center)
    let first = DailyReminderPlan.reminders(record: PracticeRecord(), streak: DailyStreak(), level: .elementary, minutes: 18 * 60, now: day(0, hour: 9), calendar: berlin)
    scheduler.schedule(first, calendar: berlin)
    while !center.isHoldingAdd {
      await Task.yield()
    }

    scheduler.schedule([], calendar: berlin)
    for _ in 0..<50 {
      await Task.yield()
    }
    center.release()
    await scheduler.finishScheduling()
    // The released add, were it not waited for, would land now.
    for _ in 0..<50 {
      await Task.yield()
    }

    #expect(center.pending.isEmpty)
  }

  @Test func aLaterPlanReplacesAnEarlierOne() async {
    let center = NotificationCenterFake()
    let scheduler = ReminderSchedulerReal(center: center)
    let first = DailyReminderPlan.reminders(record: PracticeRecord(), streak: DailyStreak(), level: .elementary, minutes: 18 * 60, now: day(0, hour: 9), calendar: berlin)
    let second = DailyReminderPlan.reminders(record: PracticeRecord(), streak: DailyStreak(), level: .elementary, minutes: 18 * 60, now: day(3, hour: 9), calendar: berlin)
    scheduler.schedule(first, calendar: berlin)
    while !center.isHoldingAdd {
      await Task.yield()
    }

    scheduler.schedule(second, calendar: berlin)
    for _ in 0..<50 {
      await Task.yield()
    }
    center.release()
    await scheduler.finishScheduling()
    // The released add, were it not waited for, would land now.
    for _ in 0..<50 {
      await Task.yield()
    }

    #expect(center.pending == second.map(\.identifier))
  }
}

extension QuizTests {
  @MainActor
  @Suite("Daily Session in a Quiz")
  struct DailySessionQuizTests {
    @discardableResult
    private func freshPractice() -> PracticeStore {
      let practice = PracticeStore(getterSetter: GetterSetterFake(), calendar: berlin)
      Current.practice = practice
      return practice
    }

    private func restore() {
      Current.practice = PracticeStore(getterSetter: GetterSetterFake())
      Current.settings.dailyReminder = .off
    }

    /// A daily session started on `date` and answered right throughout.
    @discardableResult
    private func finishDailySession(on date: Date, source: AnalyticsSource = .daily) throws -> Quiz {
      Current.settings.quizLevel = .elementary
      let quiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 8), now: { date })
      quiz.start(scope: .daily(source: source))
      while quiz.isInProgress {
        quiz.submitAnswer(try #require(quiz.currentQuestion).correctAnswer)
      }
      return quiz
    }

    @Test func aDailySessionAsksTenQuestionsAtTheLevelDueItemsIncluded() throws {
      let practice = Current.practice
      defer { restore() }
      let due = PracticeItem.pattern(of: .perfektIndikativ(.secondPlural))
      practice.recordAnswer(verb: try #require(Verb.verbs["machen"]), conjugationgroup: .perfektIndikativ(.secondPlural), readingIndex: 0, answer: .wrong, at: day(-1))
      Current.settings.quizLevel = .elementary
      let quiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 2), now: { day(0) })
      quiz.start(scope: .daily())

      #expect(quiz.questions.count == DailySession.questionCount)
      let cells = Set(QuizLevel.elementary.pool.flatMap(\.cells))
      #expect(quiz.questions.allSatisfy { cells.contains($0.conjugationgroup) && $0.choice == nil })
      #expect(quiz.questions.contains { PracticeItem.exercised(by: $0.conjugationgroup, of: $0.verb, readingIndex: $0.readingIndex) == due })
      quiz.quit()
    }

    @Test func finishingExtendsTheStreakAndSendsItsBand() throws {
      let practice = Current.practice
      defer { restore() }
      let spy = Current.analytics as! AnalyticsSpy
      let gameCenter = Current.gameCenter as! GameCenterSpy
      let initialScores = gameCenter.submissions.count
      let quiz = try finishDailySession(on: day(0))

      #expect(quiz.shouldShowResults)
      #expect(quiz.dailyStreakStatus == .active(length: 1, isDoneToday: true))
      #expect(practice.streakStatus(at: day(0)) == .active(length: 1, isDoneToday: true))
      #expect(!quiz.canContinue)
      #expect(gameCenter.submissions.count == initialScores)
      #expect(practice.lastResult?.kind == .daily)
      let completion = try #require(Array(zip(spy.signalNames, spy.signalParameters)).last { $0.0 == .completeQuiz }?.1)
      #expect(completion[ParameterKey.streak.rawValue] == "1")
      #expect(completion[ParameterKey.source.rawValue] == "daily")
      #expect(completion[ParameterKey.questionCount.rawValue] == "10")
    }

    @Test func aQuitSessionDoesNotCount() throws {
      let practice = Current.practice
      defer { restore() }
      let quiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 8), now: { day(0) })
      quiz.start(scope: .daily())
      quiz.submitAnswer(try #require(quiz.currentQuestion).correctAnswer)
      quiz.quit()

      #expect(practice.streakStatus(at: day(0)) == .none)
      #expect(quiz.dailyStreakStatus == nil)
    }

    /// Two days, a missed day, then two sessions: the results offer the second, which repairs.
    @Test func aStreakIsRepairedAcrossDays() throws {
      let practice = Current.practice
      defer { restore() }
      try finishDailySession(on: day(0))
      try finishDailySession(on: day(1))
      #expect(practice.streakStatus(at: day(3)) == .repairable(length: 2, sessionsToday: 0))

      let first = try finishDailySession(on: day(3, hour: 9))
      #expect(first.dailyStreakStatus == .repairable(length: 2, sessionsToday: 1))
      #expect(first.dailyStreakStatus?.awaitsRepairSession == true)
      #expect(first.dailyStreakStatus?.resultsLine == L.DailySession.repairOne(2))

      let second = try finishDailySession(on: day(3, hour: 10))
      #expect(second.dailyStreakStatus == .active(length: 3, isDoneToday: true))
      #expect(second.dailyStreakStatus?.awaitsRepairSession == false)
      #expect(practice.streakStatus(at: day(4)) == .active(length: 3, isDoneToday: false))
    }

    /// A morning in Berlin, before the reminder's time, so that today's reminder is scheduled
    /// until the session is finished and gone after. On the real clock, an evening run would find
    /// it gone because its time had passed, whether or not finishing removed it.
    @Test func finishingReschedulesTheReminderWhileItIsOn() throws {
      freshPractice()
      defer { restore() }
      let reminders = Current.reminderScheduler as! ReminderSchedulerSpy
      let minutes = Current.settings.dailyReminderMinutes
      defer { Current.settings.dailyReminderMinutes = minutes }
      Current.settings.dailyReminderMinutes = 18 * 60
      Current.settings.dailyReminder = .on
      let morning = day(0, hour: 9)
      let today = DailyReminderPlan.identifierPrefix + DailyStreak.dayKey(morning, calendar: berlin)
      let tomorrow = DailyReminderPlan.identifierPrefix + DailyStreak.dayKey(day(1), calendar: berlin)
      Current.rescheduleReminders(now: morning)
      #expect(reminders.scheduled.contains { $0.identifier == today })
      let before = reminders.schedules.count

      try finishDailySession(on: morning)

      #expect(reminders.schedules.count == before + 1)
      #expect(!reminders.scheduled.contains { $0.identifier == today })
      #expect(reminders.scheduled.contains { $0.identifier == tomorrow })

      Current.settings.dailyReminder = .off
      Current.rescheduleReminders(now: morning)
      #expect(reminders.scheduled.isEmpty)
    }

    @Test func theReminderNamesItselfAsTheSource() throws {
      defer { restore() }
      let spy = Current.analytics as! AnalyticsSpy
      try finishDailySession(on: day(0), source: .reminder)

      let start = try #require(Array(zip(spy.signalNames, spy.signalParameters)).last { $0.0 == .startQuiz }?.1)
      #expect(start[ParameterKey.source.rawValue] == "reminder")
    }
  }
}
