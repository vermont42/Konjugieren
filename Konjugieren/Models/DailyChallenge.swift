// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
import UIKit

/// The daily challenge: five questions a day at each level, the same on every device of one
/// content version on the same date, taken from its first answer and shared as a short text
/// (Josh, 2026-11-13, 2026-11-15, and 2026-11-27).
enum DailyChallenge {
  static let questionCount = 5

  /// The version of the draw's own code, which `contentVersion` folds in. Raise it whenever a
  /// change to `QuizDraw`'s mixed draw or to `draw(for:verbs:)` changes what a seed draws, as
  /// `DailyChallengeTests.aDrawOverAMadeUpCorpusIsPinned` will show.
  static let drawVersion = 1

  /// Draws repeat until no verb is asked twice, since five questions are few enough that two on
  /// sein would be a fifth of the challenge each. The limit keeps a corpus that cannot comply from
  /// looping forever.
  static let distinctVerbAttempts = 20

  /// A day's challenge at a level. The day is the learner's own calendar day, as `yyyy-MM-dd`, so
  /// that two learners in different time zones share a challenge by date, not by instant.
  struct Key: Codable, Hashable {
    let day: String
    let levelKey: String

    var level: QuizLevel {
      QuizLevel(rawValue: levelKey) ?? Settings.quizLevelDefault
    }

    init(day: String, level: QuizLevel) {
      self.day = day
      levelKey = level.rawValue
    }

    init(date: Date, level: QuizLevel, timeZone: TimeZone = .current) {
      self.init(day: DailyChallenge.dayString(for: date, timeZone: timeZone), level: level)
    }

    /// The challenge a shared link names, or nil for a day that is not a date.
    init?(dayString: String, level: QuizLevel) {
      guard DailyChallenge.date(fromDayString: dayString) != nil else {
        return nil
      }
      self.init(day: dayString, level: level)
    }

    /// Whether the day has begun somewhere on Earth by `now`. A friend's today can be the learner's
    /// tomorrow across the date line, but a day that has begun nowhere is one no friend has taken,
    /// and opening it would preview tomorrow's challenge and the widget's question with it.
    func hasBegun(at now: Date) -> Bool {
      day <= DailyChallenge.earliestTimeZoneDayFormatter.string(from: now)
    }

    /// The text the seed is made from. Changing it changes every challenge on every device.
    var seedText: String {
      "challenge-\(day)-\(levelKey)"
    }

    /// FNV-1a, which the widget's answer shuffle already relies on for being the same in every
    /// process, unlike Swift's `Hasher`.
    var seed: UInt64 {
      WidgetQuizQuestion.stableSeed(for: seedText)
    }

    /// Noon of the day, which no time-zone change moves to another date.
    var date: Date {
      DailyChallenge.date(fromDayString: day) ?? .now
    }

    /// "November 15, 2026", in the app's language rather than the region's.
    func longDate(locale: Locale = DailyChallenge.appLocale) -> String {
      let formatter = DateFormatter()
      formatter.locale = locale
      formatter.dateStyle = .long
      formatter.timeStyle = .none
      return formatter.string(from: date)
    }
  }

  /// How one question of a challenge went, as the shared text's dots show it, in the colors of the
  /// quiz's progress dots.
  enum Outcome: String, Codable {
    case right
    case secondTry
    case wrong

    init(_ state: QuizItem.State) {
      switch state {
      case .correct:
        self = .right
      case .correctOnSecondAttempt:
        self = .secondTry
      case .incorrect, .unanswered:
        self = .wrong
      }
    }

    var dot: String {
      switch self {
      case .right:
        return "🟡"
      case .secondTry:
        return "🟠"
      case .wrong:
        return "🔴"
      }
    }

    var points: Int {
      switch self {
      case .right:
        return Quiz.pointsPerCorrect
      case .secondTry:
        return Quiz.pointsPerSecondAttempt
      case .wrong:
        return 0
      }
    }
  }

  static let maximumScore = questionCount * Quiz.pointsPerCorrect

  /// The day of `date` in the learner's calendar, as the widget's question IDs write it.
  static func dayString(for date: Date, timeZone: TimeZone = .current) -> String {
    dayFormatter(in: timeZone).string(from: date)
  }

  static func date(fromDayString day: String) -> Date? {
    let formatter = dayFormatter(in: .current)
    guard let start = formatter.date(from: day), formatter.string(from: start) == day else {
      return nil
    }
    return WidgetConstants.gregorianCalendar.date(byAdding: .hour, value: 12, to: start)
  }

  /// Built once and set to the time zone of each call, so that a learner who travels gets the
  /// day where they are, as a formatter built on each call did.
  private static func dayFormatter(in timeZone: TimeZone) -> DateFormatter {
    if localDayFormatter.timeZone != timeZone {
      localDayFormatter.timeZone = timeZone
    }
    return localDayFormatter
  }

  private static let localDayFormatter = makeDayFormatter()

  // Kiribati's Line Islands, UTC+14, begin each day first.
  private static let earliestTimeZoneDayFormatter: DateFormatter = {
    let formatter = makeDayFormatter()
    formatter.timeZone = TimeZone(secondsFromGMT: 14 * 3_600)
    return formatter
  }()

  private static func makeDayFormatter() -> DateFormatter {
    let formatter = DateFormatter()
    formatter.calendar = WidgetConstants.gregorianCalendar
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter
  }

  private static var cache: [Key: [QuizDrawnQuestion]] = [:]

  /// The challenge's five questions: the default quiz's balanced draw from the level's pool and
  /// band, seeded by the key alone, so that nothing on the device (the practice record, My Verbs,
  /// the settings) enters it. The corpus is sorted first, as `Quiz.defaultVerbs` does, since a
  /// dictionary's order changes from launch to launch. `QuizDraw` samples with `SeededRNG`'s
  /// stable sampling rather than the standard library's, so a toolchain cannot move the draw, and
  /// `DailyChallengeTests` pins the generator, the sampling, and a draw over a made-up corpus. A
  /// verb import still changes the bands, so two devices agree within one `contentVersion`.
  static func questions(for key: Key) -> [QuizDrawnQuestion] {
    if let cached = cache[key] {
      return cached
    }
    let drawn = draw(for: key)
    cache[key] = drawn
    return drawn
  }

  /// `questions(for:)` without the cache, which the widget's ten days and the hub would otherwise
  /// draw again at every launch. A test passes its own pool and verbs, so that a pinned draw
  /// changes only with the draw's code.
  static func draw(for key: Key, pool: [QuizPoolEntry]? = nil, verbs: [Verb]? = nil) -> [QuizDrawnQuestion] {
    let pool = pool ?? key.level.pool
    let verbs = verbs ?? Quiz.defaultVerbs(for: key.level)
    var generator = SeededRNG(seed: key.seed)
    var drawn: [QuizDrawnQuestion] = []
    for _ in 0..<distinctVerbAttempts {
      drawn = QuizDraw.questions(pool: pool, verbs: verbs, readingIndex: nil, count: questionCount, distinctCells: false, mixesVerbs: true, using: &generator)
      if Set(drawn.map(\.verb.infinitiv)).count == drawn.count {
        break
      }
    }
    return drawn
  }

  private static var contentVersions: [QuizLevel: String] = [:]

  /// What a shared link carries, so that a link from an app whose challenge at the level differs
  /// can say so: eight hex digits of FNV-1a over everything the draw reads, the level's pool and
  /// its band's verbs in order, with `drawVersion`. A verb import that changes the band changes
  /// it, and one that leaves the band alone does not. Derived rather than kept by hand, since a
  /// number someone must remember to raise would be forgotten at an import.
  static func contentVersion(for level: QuizLevel) -> String {
    if let cached = contentVersions[level] {
      return cached
    }
    let version = contentVersion(pool: level.pool, verbs: Quiz.defaultVerbs(for: level))
    contentVersions[level] = version
    return version
  }

  static func contentVersion(pool: [QuizPoolEntry], verbs: [Verb]) -> String {
    var text = "draw \(drawVersion)\n"
    for entry in pool {
      text += "\(entry.table.articleKey) \(entry.verbs) \(entry.weight) \(entry.cells.map { String(describing: $0) }.joined(separator: ","))\n"
    }
    for verb in verbs {
      text += "\(verb.infinitiv) \(QuizDraw.isCore(verb)) \(verb.isIn(QuizDraw.frequentDerivativeBand))"
      for reading in verb.readings {
        text += " \(reading.family) \(QuizDraw.isDerivative(reading)) \(reading.defect.map { String(describing: $0) } ?? "-")"
      }
      text += "\n"
    }
    return String(WidgetQuizQuestion.stableSeed(for: text) & 0xFFFF_FFFF, radix: 16).leftPadded(to: 8)
  }
}

private extension String {
  func leftPadded(to length: Int) -> String {
    String(repeating: "0", count: max(0, length - count)) + self
  }
}

/// A challenge's result, kept on the device from its first answer and sent nowhere, so that the
/// hub can show the day's result and share it, and so that a challenge is taken once.
struct DailyChallengeResult: Codable, Equatable {
  static let storageKey = "dailyChallengeResults"
  /// A month of challenges at every level. The oldest day goes first, and no link opens a day that
  /// has begun nowhere, so no number of links can push today's out.
  static let keptCount = 120

  let key: DailyChallenge.Key
  let outcomes: [DailyChallenge.Outcome]

  var score: Int {
    outcomes.reduce(0) { $0 + $1.points }
  }

  var dots: String {
    outcomes.map(\.dot).joined()
  }

  /// "35 / 50", which the hub shows above the dots drawn as views.
  var pointsLine: String {
    "\(score) / \(DailyChallenge.maximumScore)"
  }

  /// What VoiceOver reads for the dots, which it would otherwise read as five colored circles.
  var spokenSummary: String {
    let right = outcomes.filter { $0 == .right }.count
    let secondTry = outcomes.filter { $0 == .secondTry }.count
    return L.DailyChallenge.spokenResult(right: right, secondTry: secondTry, count: outcomes.count, score: score, maximum: DailyChallenge.maximumScore)
  }

  /// The challenge's five questions as first asked, a slip's second attempt included. A question
  /// not yet answered counts as wrong, so that a challenge quit or left part way is taken with
  /// the rest wrong (Josh, 2026-11-27).
  init(key: DailyChallenge.Key, questions: [QuizItem]) {
    self.key = key
    outcomes = questions.filter { !$0.isReask }.prefix(DailyChallenge.questionCount).map { DailyChallenge.Outcome($0.state) }
  }

  init(key: DailyChallenge.Key, outcomes: [DailyChallenge.Outcome]) {
    self.key = key
    self.outcomes = outcomes
  }

  /// The text the results and the hub share, as Josh approved it on 2026-11-15: the date, the
  /// level, the dots, the points, a link that opens the same challenge, and the App Store. The
  /// link carries the level's `contentVersion`.
  func shareText(locale: Locale = DailyChallenge.appLocale) -> String {
    L.DailyChallenge.shareText(
      date: key.longDate(locale: locale),
      level: key.level.localizedName,
      dots: dots,
      score: score,
      maximum: DailyChallenge.maximumScore,
      link: URL.challengeDeeplink(key, source: .challengeLink, version: DailyChallenge.contentVersion(for: key.level))?.absoluteString ?? "",
      appStoreLink: URL.appStore.absoluteString
    )
  }
}

extension DailyChallengeResult {
  /// The share sheet with `shareText()`, and `tapShareChallenge`, which names the level and never
  /// the result, since no signal carries accuracy.
  func share(anchorRect: CGRect?) {
    signalShare()
    ShareSheet.present(
      text: shareText(),
      title: L.DailyChallenge.title,
      icon: UIImage(named: Current.settings.appIcon.previewAssetName),
      anchorLabel: L.DailyChallenge.share,
      anchorRect: anchorRect == .zero ? nil : anchorRect
    )
  }
}

extension DailyChallengeResult {
  func signalShare() {
    Current.analytics.signal(name: .tapShareChallenge, parameters: [ParameterKey.level.rawValue: key.levelKey])
  }
}

extension DailyChallenge {
  /// The app's language, which can differ from the region's, for the shared date.
  static var appLocale: Locale {
    Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
  }
}

extension QuizScope {
  /// A day's challenge, at the key's level whatever the learner's, since a challenge opened from
  /// a friend's link must ask the friend's questions. Never ranked, never continued, and never
  /// re-asked, so that the results show what the shared text says.
  static func challenge(_ key: DailyChallenge.Key, source: AnalyticsSource = .challenge) -> QuizScope {
    QuizScope(kind: .challenge(key), source: source)
  }
}

/// A challenge a link named that the Quiz tab shows rather than starts: one taken already, whose
/// result it shows, or one from another content version, whose note comes before Start.
struct DailyChallengeLink: Identifiable, Equatable {
  let key: DailyChallenge.Key
  let source: AnalyticsSource
  let isFromAnotherVersion: Bool

  var id: DailyChallenge.Key {
    key
  }
}

extension DailyChallengeRequest {
  /// What the Quiz tab does with the request: shows a link that names a taken challenge or comes
  /// from another version, starts one it can, and otherwise leaves the hub as it is. A request
  /// without a key, the widget's, never shows a link, since the hub shows today's result.
  enum Action: Equatable {
    case none
    case show(DailyChallengeLink)
    case start(DailyChallenge.Key)
  }

  func action(level: QuizLevel, practice: PracticeStore, now: Date = .now) -> Action {
    let key = key ?? DailyChallenge.Key(date: now, level: level)
    let isTaken = practice.challengeResult(for: key) != nil
    if self.key != nil, isTaken || isFromAnotherVersion {
      return .show(DailyChallengeLink(key: key, source: source, isFromAnotherVersion: isFromAnotherVersion))
    }
    return isTaken ? .none : .start(key)
  }
}

/// A request, from a shared link or the quiz widget, that the Quiz tab start a challenge.
struct DailyChallengeRequest: Equatable {
  let id = UUID()
  /// Nil asks for today's at the learner's level.
  let key: DailyChallenge.Key?
  let source: AnalyticsSource
  /// The `contentVersion` of the app that made the link. Nil for the widget, and for a link made
  /// without one.
  var version: String?

  /// Whether the link comes from an app whose challenge at its level may ask other questions.
  var isFromAnotherVersion: Bool {
    guard let key, let version else {
      return false
    }
    return version != DailyChallenge.contentVersion(for: key.level)
  }
}
