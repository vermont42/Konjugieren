// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
import os

nonisolated private let practiceStoreLogger = KonjugierenLogger.logger(category: "PracticeStore")

/// The app's view of `PracticeRecord`: it maps questions and lookups to items, saves each change
/// to the App Group's defaults, and answers in verbs for the review card.
@Observable
final class PracticeStore {
  private(set) var record: PracticeRecord
  /// The results of the last quiz the learner saw, for the Quiz tab's hub.
  private(set) var lastResult: LastQuizResult?
  /// The most right answers in one Speed Round, kept on the device and sent nowhere.
  private(set) var speedRoundBest: Int?
  /// The days a daily session was finished, kept on the device and sent nowhere but as a band.
  private(set) var dailyStreak = DailyStreak()
  /// The best ranked score at each level, by `QuizLevel.rawValue`: the first ten questions of a
  /// default quiz, what the level's leaderboard takes. Kept on the device and sent nowhere.
  private(set) var levelBests: [String: Int] = [:]
  /// The challenges taken lately, one result a key, kept on the device and sent nowhere. Reset
  /// Practice keeps them, since each is a day's result rather than a record of what is known, and
  /// forgetting one would let its challenge be taken again.
  private(set) var challengeResults: [DailyChallengeResult] = []
  /// When the review card was last dismissed before its conjugations were revealed. The card stays
  /// hidden for the rest of that day, and its items stay due for Review and the daily session
  /// (Josh, 2026-11-27), so the day cannot be kept in their due dates.
  private(set) var cardDismissal: Date?
  private let getterSetter: GetterSetter
  /// The learner's calendar, by which the record's due dates, the streak's days, and the
  /// reminders' days are counted. The app's is `autoupdatingCurrent`, so that a change of time
  /// zone while the app is suspended reaches all three at once.
  let calendar: Calendar

  /// The verb the review card offers, and what to say about it.
  struct CardOffer: Equatable {
    let verb: Verb
    let readingIndex: Int
    let items: [PracticeItem]
    /// Whole days since the item was last looked up or answered.
    let daysSinceActivity: Int?
    /// Whether that was a lookup rather than a quiz answer.
    let wasLookedUp: Bool
  }

  init(getterSetter: GetterSetter, calendar: Calendar = .autoupdatingCurrent) {
    self.getterSetter = getterSetter
    self.calendar = calendar
    record = Self.load(PracticeRecord.storageKey, from: getterSetter, decoding: PracticeRecord.init(json:)) ?? PracticeRecord()
    lastResult = Self.load(LastQuizResult.storageKey, from: getterSetter)
    speedRoundBest = Self.load(Self.speedRoundBestKey, from: getterSetter)
    dailyStreak = Self.load(DailyStreak.storageKey, from: getterSetter) ?? DailyStreak()
    levelBests = Self.load(Self.levelBestsKey, from: getterSetter) ?? [:]
    challengeResults = Self.load(DailyChallengeResult.storageKey, from: getterSetter) ?? []
    cardDismissal = Self.load(Self.cardDismissalKey, from: getterSetter)
  }

  static let speedRoundBestKey = "speedRoundBest"
  static let levelBestsKey = "levelBests"
  static let cardDismissalKey = "reviewCardDismissal"

  /// Where a stored value that does not decode is copied, under its own key with this suffix.
  /// The store's next save would otherwise replace it with an empty one, so a change of format
  /// that a build failed to read would cost the learner the record that a fixed build could read.
  /// Only the latest failure is kept, since it holds everything the learner did before it.
  static func setAsideKey(for key: String) -> String {
    "\(key).undecodable"
  }

  private static func load<Value: Decodable>(_ key: String, from getterSetter: GetterSetter) -> Value? {
    load(key, from: getterSetter) { json in
      json.data(using: .utf8).flatMap { try? JSONDecoder().decode(Value.self, from: $0) }
    }
  }

  private static func load<Value>(_ key: String, from getterSetter: GetterSetter, decoding decode: (String) -> Value?) -> Value? {
    guard let json = getterSetter.get(key: key) else {
      return nil
    }
    if let value = decode(json) {
      return value
    }
    let setAsideKey = setAsideKey(for: key)
    getterSetter.set(key: setAsideKey, value: json)
    practiceStoreLogger.error("The stored \(key, privacy: .public) did not decode. Its \(json.utf8.count) bytes were copied to \(setAsideKey, privacy: .public).")
    return nil
  }

  var isEmpty: Bool {
    record.isEmpty
  }

  func recordAnswer(verb: Verb, conjugationgroup: Conjugationgroup, readingIndex: Int, answer: PracticeRecord.Answer, at date: Date) {
    let exercise = PracticeExercise(conjugationgroup: conjugationgroup, of: verb, readingIndex: readingIndex)
    record.recordAnswer(exercise.item, answer: answer, at: date, canRaise: exercise.canRaise, calendar: calendar)
    save()
  }

  /// A verb page was opened. With `reschedules`, for an open from search (`LookupRoute`), the
  /// verb's key conjugations go back to the first box; otherwise only new ones enter it.
  func recordLookup(_ verb: Verb, reschedules: Bool, at date: Date) {
    let items = PracticeItem.keyConjugations(of: verb)
    guard !items.isEmpty else {
      return
    }
    record.recordLookup(items, at: date, reschedules: reschedules, calendar: calendar)
    save()
  }

  /// The items due at `date`, the longest overdue first.
  func dueItems(at date: Date = .now) -> [PracticeItem] {
    record.dueItems(at: date)
  }

  /// The items whose last answer was wrong, the most recently missed first.
  func missedItems() -> [PracticeItem] {
    record.missedItems()
  }

  /// Whole days until Review next has an item to ask: 1 for tomorrow. Nil when nothing is
  /// scheduled.
  func daysUntilNextDue(at date: Date = .now) -> Int? {
    record.nextDue(after: date).flatMap { PracticeRecord.daysBetween(date, and: $0, calendar: calendar) }
  }

  /// The strong or mixed verb whose key conjugation is longest overdue, with every due key
  /// conjugation of that reading, since the card shows all three. None on a day the card was
  /// dismissed unrevealed.
  func cardOffer(at date: Date = .now) -> CardOffer? {
    if let cardDismissal, calendar.isDate(cardDismissal, inSameDayAs: date) {
      return nil
    }
    let due = record.dueItems(at: date)
    guard let first = due.first(where: { $0.verb != nil }),
          case let .keyConjugation(infinitiv, readingIndex, _) = first,
          let verb = first.verb else {
      return nil
    }
    let items = due.filter { item in
      if case let .keyConjugation(otherInfinitiv, otherReading, _) = item {
        return otherInfinitiv == infinitiv && otherReading == readingIndex
      }
      return false
    }
    let entries = PracticeItem.Stem.allCases.compactMap { stem in
      record.entry(for: .keyConjugation(infinitiv: infinitiv, readingIndex: readingIndex, stem: stem))
    }
    let latest = entries.max { ($0.lastActivity ?? .distantPast) < ($1.lastActivity ?? .distantPast) }
    return CardOffer(
      verb: verb,
      readingIndex: readingIndex,
      items: items,
      daysSinceActivity: latest?.lastActivity.flatMap { PracticeRecord.daysBetween($0, and: date, calendar: calendar) },
      wasLookedUp: latest?.wasLastLookedUp ?? true
    )
  }

  func recordReview(_ offer: CardOffer, at date: Date = .now) {
    record.recordReview(offer.items, at: date, calendar: calendar)
    save()
  }

  /// The card was dismissed before its conjugations were revealed. That is no review, so its
  /// items keep their schedules, and the card hides until tomorrow.
  func dismissCard(at date: Date = .now) {
    cardDismissal = date
    getterSetter.setCodable(key: Self.cardDismissalKey, value: date)
  }

  func recordResult(_ result: LastQuizResult) {
    lastResult = result
    getterSetter.setCodable(key: LastQuizResult.storageKey, value: result)
  }

  /// A finished Speed Round's right answers, kept when they beat the best. Returns whether they did.
  /// A round with none right sets no best.
  @discardableResult
  func recordSpeedRound(_ correctCount: Int) -> Bool {
    guard correctCount > (speedRoundBest ?? 0) else {
      return false
    }
    speedRoundBest = correctCount
    getterSetter.setCodable(key: Self.speedRoundBestKey, value: correctCount)
    return true
  }

  func levelBest(at level: QuizLevel) -> Int? {
    levelBests[level.rawValue]
  }

  /// A ranked session's score at its level, kept when it beats the level's best. Returns whether
  /// it did. A score of nothing sets no best.
  @discardableResult
  func recordRankedScore(_ score: Int, level: QuizLevel) -> Bool {
    guard score > (levelBest(at: level) ?? 0) else {
      return false
    }
    levelBests[level.rawValue] = score
    getterSetter.setCodable(key: Self.levelBestsKey, value: levelBests)
    return true
  }

  func challengeResult(for key: DailyChallenge.Key) -> DailyChallengeResult? {
    challengeResults.last { $0.key == key }
  }

  /// A challenge's result as it stands, kept from its first answer, so that a challenge quit or
  /// left part way is taken (Josh, 2026-11-27). It replaces the result its key holds, which only
  /// the challenge in progress can have written, since `Quiz.start` starts no challenge already
  /// taken. Past `DailyChallengeResult.keptCount`, the results of the oldest days go first, so
  /// that links to challenges of other days cannot push out today's.
  func recordChallenge(_ result: DailyChallengeResult) {
    var results = challengeResults.filter { $0.key != result.key }
    results.append(result)
    while results.count > DailyChallengeResult.keptCount, let oldest = results.indices.min(by: { results[$0].key.day < results[$1].key.day }) {
      results.remove(at: oldest)
    }
    challengeResults = results
    getterSetter.setCodable(key: DailyChallengeResult.storageKey, value: challengeResults)
  }

  /// A daily session was finished at `date`. It counts for the day it was begun, `start`, which is
  /// `date` when not given. Returns the streak it leaves at `date`.
  @discardableResult
  func recordDailySession(begunAt start: Date? = nil, at date: Date = .now) -> DailyStreak.Status {
    dailyStreak.recordSession(at: start ?? date, calendar: calendar)
    getterSetter.setCodable(key: DailyStreak.storageKey, value: dailyStreak)
    return dailyStreak.status(at: date, calendar: calendar)
  }

  func streakStatus(at date: Date = .now) -> DailyStreak.Status {
    dailyStreak.status(at: date, calendar: calendar)
  }

  /// Whether `reset()` would forget anything: each thing it clears, and nothing it keeps.
  var hasAnythingToReset: Bool {
    !record.isEmpty || lastResult != nil || speedRoundBest != nil || !dailyStreak.isEmpty || !levelBests.isEmpty || cardDismissal != nil
  }

  /// Settings' Reset Practice, which forgets the last result, the Speed Round's best, the daily
  /// streak, each level's best, and the card's dismissal too.
  func reset() {
    record.reset()
    save()
    lastResult = nil
    getterSetter.remove(key: LastQuizResult.storageKey)
    speedRoundBest = nil
    getterSetter.remove(key: Self.speedRoundBestKey)
    dailyStreak = DailyStreak()
    getterSetter.remove(key: DailyStreak.storageKey)
    levelBests = [:]
    getterSetter.remove(key: Self.levelBestsKey)
    cardDismissal = nil
    getterSetter.remove(key: Self.cardDismissalKey)
    for key in [PracticeRecord.storageKey, LastQuizResult.storageKey, Self.speedRoundBestKey, DailyStreak.storageKey, Self.levelBestsKey, Self.cardDismissalKey] {
      getterSetter.remove(key: Self.setAsideKey(for: key))
    }
  }

  private func save() {
    if let json = record.json {
      getterSetter.set(key: PracticeRecord.storageKey, value: json)
    }
  }
}
