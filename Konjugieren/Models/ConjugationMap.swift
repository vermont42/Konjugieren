// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

/// Every one-word conjugation of every verb, mapped to the verbs it belongs to, so that search
/// can start from a conjugation: ging finds gehen.
///
/// ConjugationMapTool builds the map at build time and writes it into the app bundle, and the
/// app reads that copy. The tool compiles this file and the conjugation core from the app's own
/// sources, so the two cannot disagree; see docs/feature_architecture.md § Conjugation Map.
///
/// Compound conjugations have no entries, because their parts already do: hat gefunden resolves
/// through gefunden. Entries for haben and werden would otherwise attach to every verb.
nonisolated struct ConjugationMap: Equatable, Sendable {
  nonisolated struct Entry: Hashable, Sendable {
    let infinitiv: String

    /// The separable prefix that a main clause sends to its end, when the conjugation is only
    /// the finite part left behind: halte, from "ich halte mich auf", is aufhalten's with the
    /// particle auf. Nil when the conjugation is the whole verb.
    let particle: String?
  }

  static let resourceName = "ConjugationMap"
  static let resourceExtension = "lzfse"

  /// Keys are lowercase, because the Conjugator marks ablaut in uppercase (sAng), and that
  /// casing is highlighting rather than spelling. Within a key, whole-verb entries come
  /// before finite parts, and each kind is alphabetical.
  let entriesByConjugation: [String: [Entry]]

  /// The keys that hold ß, by their Swiss spelling: weiss to weiß.
  private let sharpSKeysBySwissSpelling: [String: [String]]

  init(entriesByConjugation: [String: [Entry]]) {
    self.entriesByConjugation = entriesByConjugation
    sharpSKeysBySwissSpelling = Dictionary(grouping: entriesByConjugation.keys.filter { $0.contains("ß") }, by: Self.swissSpelling)
      .mapValues { $0.sorted() }
  }

  /// The entries under this spelling alone. Search folds spellings itself, through
  /// `ConjugationIndex`, and tells a folded match from a literal one by the key it came from.
  func entries(for conjugation: String) -> [Entry] {
    entriesByConjugation[conjugation.lowercased()] ?? []
  }

  /// The entries under this spelling and under its other spelling of ß, since the keys keep ß and
  /// a conjugation written for Switzerland does not: weiss is wissen's and weißen's there, as weiß
  /// is in the north. The entries of the spelling given come first.
  func entriesInEitherSpellingOfSharpS(for conjugation: String) -> [Entry] {
    let key = conjugation.lowercased()
    let swissKey = Self.swissSpelling(of: key)
    var entries = entriesByConjugation[key] ?? []
    for otherKey in [swissKey] + (sharpSKeysBySwissSpelling[swissKey] ?? []) where otherKey != key {
      for entry in entriesByConjugation[otherKey] ?? [] where !entries.contains(entry) {
        entries.append(entry)
      }
    }
    return entries
  }

  private static func swissSpelling(of key: String) -> String {
    key.replacingOccurrences(of: "ß", with: Umlaut.sharpSSpelling)
  }

  /// The copy in the app bundle, loaded on first use. Loading takes a moment, so a caller on
  /// the main actor may want to touch it first from a background task. Empty if the file is
  /// missing, which `ConjugationMapTests` would catch.
  static let bundled: ConjugationMap = {
    guard
      let url = Bundle.main.url(forResource: resourceName, withExtension: resourceExtension),
      let data = try? Data(contentsOf: url),
      let map = try? ConjugationMap(compressed: data)
    else {
      return ConjugationMap(entriesByConjugation: [:])
    }
    return map
  }()
}

// The bundled file is this text, compressed with LZFSE to about a ninth of its size: on
// 2026-11-26, 1.6 MB became 177 KB.
nonisolated extension ConjugationMap {
  enum LoadError: Error {
    case notUTF8
  }

  /// One line per conjugation, in sorted order: the conjugation, then a tab before each entry.
  /// An entry is an infinitive, followed by a space and the particle when it has one.
  ///
  ///     fängt	fangen	anfangen an
  var text: String {
    entriesByConjugation.keys
      .sorted()
      .map { conjugation in
        let entries = entriesByConjugation[conjugation] ?? []
        let fields = entries.map { entry in
          entry.particle.map { "\(entry.infinitiv) \($0)" } ?? entry.infinitiv
        }
        return ([conjugation] + fields).joined(separator: "\t")
      }
      .joined(separator: "\n")
  }

  init(text: String) {
    var entriesByConjugation: [String: [Entry]] = [:]
    for line in text.split(separator: "\n") {
      let fields = line.split(separator: "\t")
      guard let conjugation = fields.first else {
        continue
      }
      entriesByConjugation[String(conjugation)] = fields.dropFirst().map { field in
        let parts = field.split(separator: " ", maxSplits: 1)
        return Entry(infinitiv: String(parts[0]), particle: parts.count > 1 ? String(parts[1]) : nil)
      }
    }
    self.init(entriesByConjugation: entriesByConjugation)
  }

  func compressed() throws -> Data {
    try (Data(text.utf8) as NSData).compressed(using: .lzfse) as Data
  }

  init(compressed data: Data) throws {
    let decompressed = try (data as NSData).decompressed(using: .lzfse) as Data
    guard let text = String(bytes: decompressed, encoding: .utf8) else {
      throw LoadError.notUTF8
    }
    self.init(text: text)
  }
}

extension ConjugationMap {
  /// Builds the map from `Verb.verbs` and `AblautGroup.ablautGroups`, which must be loaded.
  ///
  /// Every reading counts, because readings differ in family and so in conjugations: hängen is
  /// both hing and hängte.
  @MainActor static func build() -> ConjugationMap {
    var builder = Builder()
    for infinitiv in Verb.verbs.keys.sorted() {
      guard let verb = Verb.verbs[infinitiv] else {
        continue
      }
      for readingIndex in verb.readings.indices {
        builder.addConjugations(of: verb, readingIndex: readingIndex)
      }
    }
    return builder.finished()
  }

  private struct Builder {
    private var entriesByConjugation: [String: [Entry]] = [:]
    private var seen: Set<String> = []

    @MainActor mutating func addConjugations(of verb: Verb, readingIndex: Int) {
      guard let reading = verb.reading(at: readingIndex) else {
        return
      }
      let infinitiv = verb.infinitiv
      let run = reading.prefixes.separableRun
      let particle = run.isEmpty ? nil : run

      add(reading.infinitiv, infinitiv: infinitiv, particle: nil)

      if let zuInfinitive = reading.zuInfinitive {
        add(zuInfinitive, infinitiv: infinitiv, particle: nil)
      }

      for group in [Conjugationgroup.perfektpartizip, .präsenspartizip] {
        if let conjugation = conjugate(infinitiv, group, readingIndex, .subordinate) {
          add(conjugation, infinitiv: infinitiv, particle: nil)
        }
      }

      for personNumber in PersonNumber.allCases {
        for group in Conjugationgroup.oneWordFinites(for: personNumber) {
          if let joined = conjugate(infinitiv, group, readingIndex, .subordinate) {
            add(joined, infinitiv: infinitiv, particle: nil)
          }
          if
            particle != nil,
            let main = conjugate(infinitiv, group, readingIndex, .main),
            let finitePart = main.split(separator: " ").first {
            add(finitePart, infinitiv: infinitiv, particle: particle)
          }
        }
      }

      // The Imperativ is split already (fang an) and may carry a pronoun (fangen wir an), so
      // only its first word is the verb.
      for personNumber in PersonNumber.imperativPersonNumbers {
        if
          let imperativ = conjugate(infinitiv, .imperativ(personNumber), readingIndex, .main),
          let head = imperativ.split(separator: " ").first {
          add(head, infinitiv: infinitiv, particle: particle)
        }
      }
    }

    @MainActor private func conjugate(_ infinitiv: String, _ group: Conjugationgroup, _ readingIndex: Int, _ clause: Clause) -> String? {
      try? Conjugator.conjugate(infinitiv: infinitiv, conjugationgroup: group, readingIndex: readingIndex, clause: clause).get()
    }

    private mutating func add(_ conjugation: some StringProtocol, infinitiv: String, particle: String?) {
      let key = conjugation.lowercased()
      let particle = particle?.lowercased()
      guard !key.isEmpty, seen.insert("\(key)|\(infinitiv)|\(particle ?? "")").inserted else {
        return
      }
      entriesByConjugation[key, default: []].append(Entry(infinitiv: infinitiv, particle: particle))
    }

    func finished() -> ConjugationMap {
      ConjugationMap(entriesByConjugation: entriesByConjugation.mapValues { entries in
        entries.sorted { lhs, rhs in
          (lhs.particle == nil) == (rhs.particle == nil) ? lhs.infinitiv < rhs.infinitiv : lhs.particle == nil
        }
      })
    }
  }
}
