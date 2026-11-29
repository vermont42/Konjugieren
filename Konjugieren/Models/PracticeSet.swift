// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

/// A custom quiz shared as a link or a QR code, so that a teacher can hand a class one practice
/// set without accounts or a server. Opening one shows the
/// set with Start rather than starting a quiz unasked.
struct PracticeSet: Equatable {
  var custom: CustomQuiz

  /// The sharer's level, carried only while a part of the choice is left to the level, so that
  /// every learner who opens the set is asked the same conjugationgroups and verbs.
  var level: QuizLevel?

  /// Whether the list is the sharer's starred verbs, which the summary says so that the sharer
  /// knows what goes. A link does not carry it, so an opened set's list is a list.
  private(set) var isStarredVerbs = false

  init(custom: CustomQuiz, level: QuizLevel?) {
    self.custom = custom
    self.level = level
  }

  /// The set a learner shares from the Quiz tab. Their My Verbs are their own, so the link
  /// carries the verbs themselves (Josh, 2026-11-14): the starred ones alone, the most recently
  /// starred first, since a teacher who starred this week's verbs does not mean to hand the class
  /// whatever else they looked up (Josh, 2026-11-27).
  init(sharing custom: CustomQuiz, level: QuizLevel, learnerVerbs: LearnerVerbStore) {
    var shared = custom
    if custom.verbSet == .myVerbs {
      shared.verbSet = QuizVerbSet(infinitives: learnerVerbs.starredVerbs.prefix(Self.maximumListCount).map(\.infinitiv))
      isStarredVerbs = shared.verbSet != nil
    }
    self.custom = shared
    self.level = shared.tables.isEmpty || shared.verbSet == nil ? level : nil
  }

  /// A link has no limit but the reader's patience, and a QR code must stay coarse enough to scan
  /// from the back of a classroom (Josh, 2026-11-27).
  static let maximumListCount = 100
  static let maximumQRCodeListCount = 30

  /// The set as its QR code carries it: a list's first `maximumQRCodeListCount` verbs.
  var forQRCode: PracticeSet {
    guard case .list(let infinitives) = custom.verbSet, infinitives.count > Self.maximumQRCodeListCount else {
      return self
    }
    var code = self
    code.custom.verbSet = .list(Array(infinitives.prefix(Self.maximumQRCodeListCount)))
    return code
  }

  /// What the share menu says a shared My Verbs carries, since My Verbs also lists the verbs opened
  /// lately, which do not go. Nil for a custom quiz whose verbs are not My Verbs.
  static func starredVerbsNote(for custom: CustomQuiz, starredCount: Int) -> String? {
    guard custom.verbSet == .myVerbs else {
      return nil
    }
    if starredCount == 0 {
      return L.PracticeSet.sharesNoStarredVerbs
    }
    if starredCount > maximumListCount {
      return L.PracticeSet.sharesLatestStarredVerbs(maximumListCount, of: starredCount)
    }
    return L.PracticeSet.sharesStarredVerbs(starredCount)
  }

  /// How many verbs the list names. Nil for a set whose verbs are a collection, a band, or the
  /// level's.
  var listCount: Int? {
    if case .list(let infinitives) = custom.verbSet {
      return infinitives.count
    }
    return nil
  }

  /// `konjugieren://quiz/set?groups=praeteritum_indikativ&verbs=modals&source=sharedLink`.
  /// Nil for any other link, and for a `quiz/set` link that names no conjugationgroup or verb set
  /// this version knows. A link naming My Verbs would ask the opener's own, which no sharer means,
  /// so that part is dropped.
  init?(url: URL) {
    guard
      url.isDeeplink,
      url.host == URL.quizHost,
      url.hasExpectedNumberOfDeeplinkComponents,
      url.pathComponents[1] == URL.practiceSetTarget,
      let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.percentEncodedQuery,
      var custom = CustomQuiz(rawValue: query)
    else {
      return nil
    }
    if custom.verbSet == .myVerbs {
      custom.verbSet = nil
    }
    guard !custom.isEmpty else {
      return nil
    }
    self.custom = custom
    level = url.deeplinkQueryValue(named: URL.levelQueryName).flatMap(QuizLevel.init(rawValue:))
  }

  /// `source` is `sharedLink` in shared text and `qrCode` in a QR code, so that `startQuiz` can
  /// tell which reached the learner.
  /// A QR code's link is the code's set, so that no caller can draw a code too fine to scan.
  func deeplink(source: AnalyticsSource) -> URL? {
    let carried = source == .qrCode ? forQRCode : self
    return URL.practiceSetDeeplink(custom: carried.custom, level: carried.level, source: source)
  }

  /// What a quiz over this set asks: the custom quiz's rules, at the set's level.
  func scope(source: AnalyticsSource) -> QuizScope {
    QuizScope(
      kind: .practiceSet(custom),
      verbs: custom.verbSet?.verbs(myVerbs: []),
      readingIndex: nil,
      questionCount: Quiz.questionCount,
      source: source,
      title: L.PracticeSet.title,
      collection: custom.verbSet?.collection,
      level: level
    )
  }

  /// The tables on one line and the verbs on the next, for the share text and the QR code's
  /// caption. One line read ambiguously, since a list's title holds a separator of its own.
  func summary(lang: ConjugationgroupLang, levelFallback: QuizLevel) -> String {
    let levelName = (level ?? levelFallback).localizedName
    let tables = custom.tables.isEmpty
      ? "\(L.PracticeSet.byLevel): \(levelName)"
      : custom.orderedTables.map { $0.displayName(lang: lang) }.joined(separator: ", ")
    let verbs = if isStarredVerbs, let listCount {
      "\(L.PracticeSet.starredVerbs) · \(L.VerbCollection.verbCount(listCount))"
    } else {
      custom.verbSet?.title ?? "\(L.PracticeSet.byLevel): \(CustomQuiz.levelVerbsDescription(level ?? levelFallback))"
    }
    return "\(tables)\n\(verbs)"
  }

  /// The summary, a link that opens the set for someone who has the app, and the App Store link
  /// for someone who does not. There is no web domain, so there is no universal link.
  func shareText(lang: ConjugationgroupLang, levelFallback: QuizLevel) -> String {
    L.PracticeSet.shareText(
      summary: summary(lang: lang, levelFallback: levelFallback),
      link: deeplink(source: .sharedLink)?.absoluteString ?? "",
      appStoreLink: URL.appStore.absoluteString
    )
  }

  static let linkMethod = "link"
  static let qrCodeMethod = "qrCode"

  func signalShare(method: String) {
    Current.analytics.signal(name: .tapSharePracticeSet, parameters: [
      ParameterKey.customChoice.rawValue: custom.choiceParameter,
      ParameterKey.method.rawValue: method
    ])
  }
}

/// A practice-set link to show, from `World.handleURL`. A nil set is a `quiz/set` link that names
/// nothing, which shows a sheet saying so rather than doing nothing.
struct PracticeSetRequest: Identifiable {
  let id = UUID()
  let practiceSet: PracticeSet?
  let source: AnalyticsSource
}
