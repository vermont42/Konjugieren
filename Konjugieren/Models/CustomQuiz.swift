// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

/// A quiz the learner puts together on the Quiz tab: conjugationgroups, a verb set, or
/// both. A part left unchosen is the learner's level's, so a choice of verbs alone asks the level's
/// conjugationgroups, and a choice of conjugationgroups alone asks the level's verbs, mixed as the
/// default quiz's are. Josh decided on 2026-11-13 that any conjugationgroup may be chosen, above
/// the learner's level or not.
struct CustomQuiz: Equatable {
  /// Empty asks the level's conjugationgroups.
  var tables: Set<ConjugationTable> = []
  /// Nil asks the level's verbs.
  var verbSet: QuizVerbSet?

  var isEmpty: Bool {
    tables.isEmpty && verbSet == nil
  }

  /// The chosen tables in the verb page's order.
  var orderedTables: [ConjugationTable] {
    ConjugationTable.allCases.filter(tables.contains)
  }

  /// What the quiz asks. A table's kind is Advanced's, the fullest, so that the Präteritum is
  /// asked of every verb and the Imperativ of wir too, and it is marked chosen. With no tables the
  /// level's own kinds are asked, restrictions and all: singen's group at Elementary asks no
  /// Präteritum, which Elementary keeps to sein, haben, and the modals.
  func pool(level: QuizLevel) -> [QuizPoolEntry] {
    guard !tables.isEmpty else {
      return level.pool
    }
    return QuizLevel.advanced.pool.filter { tables.contains($0.table) }.map { $0.chosen() }
  }

  /// What `startQuiz` says the learner chose, without saying what.
  var choiceParameter: String {
    switch (tables.isEmpty, verbSet == nil) {
    case (false, false):
      return "both"
    case (false, true):
      return "conjugationgroups"
    case (true, _):
      return "verbs"
    }
  }

  private static let tablesKey = "groups"
  private static let verbsKey = "verbs"
  private static let infinitivesKey = "infinitives"
}

/// Stored as `groups=praesens_indikativ,imperativ&verbs=modals`. The keys are permanent, since a
/// learner's choice is kept between launches and a practice set shares it as a link. A
/// list of verbs, which a shared My Verbs becomes, travels as `infinitives=gehen,kommen` in place
/// of `verbs`, because an infinitive can equal a set's key (`sein`). A key that no longer names
/// anything is dropped rather than failing the whole choice.
extension CustomQuiz: RawRepresentable {
  init?(rawValue: String) {
    // Setting percentEncodedQuery traps on a character that is not percent-encoded, which a value
    // edited by hand can hold. Parsed as a URL's query, such a character is encoded instead.
    let items = URLComponents(string: "?" + rawValue)?.queryItems ?? []
    let tableKeys = items.first { $0.name == Self.tablesKey }?.value?.split(separator: ",").map(String.init) ?? []
    tables = Set(tableKeys.compactMap { key in ConjugationTable.allCases.first { $0.articleKey == key } })
    if let key = items.first(where: { $0.name == Self.verbsKey })?.value {
      verbSet = QuizVerbSet(key: key)
    } else if let list = items.first(where: { $0.name == Self.infinitivesKey })?.value {
      verbSet = QuizVerbSet(infinitives: list.split(separator: ",").map(String.init))
    }
  }

  var rawValue: String {
    var items: [URLQueryItem] = []
    if !tables.isEmpty {
      items.append(URLQueryItem(name: Self.tablesKey, value: orderedTables.map(\.articleKey).joined(separator: ",")))
    }
    if case .list(let infinitives) = verbSet {
      items.append(URLQueryItem(name: Self.infinitivesKey, value: infinitives.joined(separator: ",")))
    } else if let verbSet {
      items.append(URLQueryItem(name: Self.verbsKey, value: verbSet.key))
    }
    var components = URLComponents()
    components.queryItems = items
    return components.percentEncodedQuery ?? ""
  }
}

/// The verbs a custom quiz may ask about.
enum QuizVerbSet: Hashable {
  case all
  case band(FrequencyBand)
  case collection(VerbCollection)
  /// Infinitives, in the sharer's order: My Verbs as a practice set carries them.
  case list([String])
  case myVerbs

  /// The bands and the corpus are chosen for their size, not their verbs, so they are mixed as the
  /// default quiz's are; a collection and My Verbs are lists, and are not.
  var mixesVerbs: Bool {
    switch self {
    case .all, .band:
      return true
    case .collection, .list, .myVerbs:
      return false
    }
  }

  /// The collection, for `startQuiz` to name as a collection's quiz does, and to choose the
  /// readings a question may ask.
  var collection: VerbCollection? {
    switch self {
    case .collection(let collection):
      return collection
    case .all, .band, .list, .myVerbs:
      return nil
    }
  }

  var key: String {
    switch self {
    case .all:
      return "all"
    case .band(let band):
      return "top\(band.verbCount)"
    case .collection(let collection):
      return collection.key
    case .list:
      return Self.listKey
    case .myVerbs:
      return "myVerbs"
    }
  }

  /// What `key` says of a list, whose verbs travel apart from it. It reads back as nothing.
  static let listKey = "list"

  /// Unknown infinitives and repeats are dropped, and a list left empty is no list.
  init?(infinitives: [String]) {
    var seen = Set<String>()
    let known = infinitives.filter { Verb.verbs[$0] != nil && seen.insert($0).inserted }
    guard !known.isEmpty else {
      return nil
    }
    self = .list(known)
  }

  /// The top-100 collection and the top-100 band hold the same verbs, and both keys are `top100`,
  /// so the key reads back as the band.
  init?(key: String) {
    if let band = FrequencyBand.allCases.first(where: { "top\($0.verbCount)" == key }) {
      self = .band(band)
      return
    }
    switch key {
    case "all":
      self = .all
    case "myVerbs":
      self = .myVerbs
    default:
      guard let collection = VerbCollection(key: key) else {
        return nil
      }
      self = .collection(collection)
    }
  }

  /// Sorted by infinitive, as the default quiz's are, so that a seeded draw is the same in every
  /// process.
  func verbs(myVerbs: [Verb]) -> [Verb] {
    switch self {
    case .all:
      return Verb.verbs.values.sorted { $0.infinitiv < $1.infinitiv }
    case .band(let band):
      return Verb.verbs(in: band).sorted { $0.infinitiv < $1.infinitiv }
    case .collection(let collection):
      return collection.verbs()
    case .list(let infinitives):
      return infinitives.compactMap { Verb.verbs[$0] }
    case .myVerbs:
      return myVerbs
    }
  }

  var title: String {
    switch self {
    case .all:
      return L.VerbBrowse.verbCount(Verb.verbs.count)
    case .band(let band):
      return L.CustomQuiz.band(band.verbCount.formatted())
    case .collection(let collection):
      return collection.title
    case .list(let infinitives):
      return "\(L.CustomQuiz.verbList) · \(L.VerbCollection.verbCount(infinitives.count))"
    case .myVerbs:
      return L.MyVerbs.title
    }
  }
}

extension QuizScope {
  /// Whether a quiz drawn from its pool, as a custom quiz and a practice set are, has a question
  /// to ask beyond those `asked`. One of only cells its verbs lack, such as the modals' Imperativ,
  /// has none, and the screen with its Start says why. A session whose rounds have asked every
  /// question its scope holds has none left, and its results offer no Ten More.
  func asksAnything(level: QuizLevel, excluding asked: Set<QuizQuestionKey> = []) -> Bool {
    QuizDraw.asksAnything(
      pool: pool(level: level),
      verbs: verbs ?? Quiz.defaultVerbs(for: level),
      readingIndex: readingIndex,
      distinctCells: !continues,
      excluding: asked,
      admitsReading: { admits($0) }
    )
  }

  /// How many questions a first round asks: ten, or fewer for a scope that holds fewer, since a
  /// round asks no question twice. A one-verb ablaut group at Beginner holds nine.
  func firstRoundLength(level: QuizLevel) -> Int {
    QuizDraw.questionCount(pool: pool(level: level), verbs: verbs ?? Quiz.defaultVerbs(for: level), readingIndex: readingIndex, limit: questionCount, admitsReading: { admits($0) })
  }

  /// A custom quiz from the Quiz tab: ten questions, then Ten More, never ranked.
  static func custom(_ custom: CustomQuiz, myVerbs: [Verb]) -> QuizScope {
    QuizScope(
      kind: .custom(custom),
      verbs: custom.verbSet?.verbs(myVerbs: myVerbs),
      readingIndex: nil,
      questionCount: Quiz.questionCount,
      source: .custom,
      collection: custom.verbSet?.collection
    )
  }
}
