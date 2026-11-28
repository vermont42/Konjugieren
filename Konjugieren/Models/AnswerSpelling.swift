// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

/// The spellings of a quiz answer that the quiz accepts beyond the conjugation as the conjugator
/// writes it. Search folds far more loosely (`VerbSearch.fold` reads fahrt as fährt), which is
/// right for finding a verb and wrong for grading one.
enum AnswerSpelling {
  /// Case and runs of whitespace are not part of an answer: "  Kommt   an " is kommt an.
  nonisolated static func normalized(_ answer: String) -> String {
    spaced(answer).lowercased()
  }

  /// An answer in the learner's own capitals, its words one space apart, without the "!" or "."
  /// that a learner copies from the frame: "komm!" is komm.
  nonisolated static func spaced(_ answer: String) -> String {
    var text = Substring(answer)
    while let last = text.last, last.isWhitespace || last == "!" || last == "." {
      text = text.dropLast()
    }
    return text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
  }

  /// Every way to write a conjugation with any of its umlauts as a digraph, the conjugation
  /// itself included: übernähme gives übernähme, uebernähme, übernaehme, and uebernaehme. The
  /// expansion runs from the umlaut to the digraph and never the other way, so a genuine ue, as
  /// in baue, cannot be typed as baü, and a missing umlaut stays wrong. A digraph keeps its
  /// umlaut's case, so the conjugator's capitals still mark the letters ablaut changed: fÄhrt
  /// gives fAEhrt.
  nonisolated static func digraphSpellings(of conjugation: String) -> Set<String> {
    var spellings = [""]
    for character in conjugation {
      if let digraph = Umlaut.digraph(of: character) {
        spellings = spellings.flatMap { [$0 + String(character), $0 + digraph] }
      } else {
        spellings = spellings.map { $0 + String(character) }
      }
    }
    return Set(spellings)
  }

  /// Two accepted spellings with the same key differ only in how they write the umlauts and ß.
  /// For deciding whether to show a learner the conjugation's own spelling, never for grading.
  nonisolated static func orthographicKey(_ text: String) -> String {
    var key = ""
    for character in text.lowercased() {
      if let digraph = Umlaut.digraphs[character] {
        key += digraph
      } else if character == "ß" {
        key += Umlaut.sharpSSpelling
      } else {
        key.append(character)
      }
    }
    return key
  }

  /// One cell of a reading as the quiz accepts it, before digraphs: every region's spelling, in
  /// each of `clauses`' word orders, with Duden's other standard conjugations (komme beside komm,
  /// stünde beside stände). Mixed case, as the conjugator writes it, since the slip check reads
  /// the capitals. Grading, the slip check, and the diagnosis all build on this, so they agree
  /// on what a cell is.
  ///
  /// - Parameters:
  ///   - reading: A reading of the corpus or a hypothetical one, such as a strong reading made
  ///     weak to recognize gehte.
  ///   - auxiliary: The auxiliary each region's compound conjugations take, when not the
  ///     reading's own: hat gegangen, to recognize the wrong one.
  ///   - withVariants: False for the conjugator's cells alone, which search names.
  ///   - omittedRule: A rule of the endings to conjugate without, to recognize arbeitst.
  static func cellSpellings(
    of reading: Reading,
    conjugationgroup: Conjugationgroup,
    clauses: [Clause] = Clause.allCases,
    auxiliary: ((Region) -> Auxiliary)? = nil,
    withVariants: Bool = true,
    omitting omittedRule: Conjugator.EndingRule? = nil
  ) -> [String] {
    var spellings: [String] = []
    for region in Region.allCases {
      for clause in clauses {
        guard let conjugation = try? Conjugator.conjugate(
          reading: reading,
          conjugationgroup: conjugationgroup,
          auxiliary: auxiliary?(region) ?? reading.regionalAuxiliary(in: region),
          clause: clause,
          omitting: omittedRule
        )
        .get()
        .inRegion(region) else {
          continue
        }
        let variants = withVariants ? StandardVariants.variants(of: conjugation, reading: reading, conjugationgroup: conjugationgroup, region: region) : []
        for spelling in [conjugation] + variants where !spellings.contains(spelling) {
          spellings.append(spelling)
        }
      }
    }
    return spellings
  }

  /// The lowercased spellings that grading accepts for conjugations: each as written, and with
  /// any of its umlauts as a digraph.
  nonisolated static func gradedSpellings(of conjugations: some Sequence<String>) -> Set<String> {
    conjugations.reduce(into: Set<String>()) { spellings, conjugation in
      spellings.formUnion(digraphSpellings(of: conjugation.lowercased()))
    }
  }

  /// The pronouns a learner may type before an answer in a given cell: ihr habt ferngeguckt is
  /// the Perfekt for ihr, pronoun and all. The Imperativ takes none, since its wir and Sie
  /// conjugations already contain theirs after the verb (steigen wir nach), and a pronoun in
  /// front of a du or ihr imperative is not German. Every third-person singular pronoun matches
  /// that person, whichever one the settings show.
  nonisolated static func leadingPronouns(for conjugationgroup: Conjugationgroup) -> [String] {
    switch conjugationgroup {
    case .präsenspartizip, .perfektpartizip, .imperativ:
      return []
    case .präsensIndikativ(let personNumber), .präsensKonjunktivI(let personNumber),
      .präteritumIndikativ(let personNumber), .präteritumKonjunktivII(let personNumber),
      .perfektIndikativ(let personNumber), .perfektKonjunktivI(let personNumber),
      .plusquamperfektIndikativ(let personNumber), .plusquamperfektKonjunktivII(let personNumber),
      .futurIndikativ(let personNumber), .futurKonjunktivI(let personNumber), .futurKonjunktivII(let personNumber):
      switch personNumber {
      case .firstSingular:
        return ["ich"]
      case .secondSingular:
        return ["du"]
      case .thirdSingular:
        return ["er", "sie", "es"]
      case .firstPlural:
        return ["wir"]
      case .secondPlural:
        return ["ihr"]
      case .thirdPlural:
        return ["sie"]
      }
    }
  }

  /// A normalized answer, then the same answer without a leading pronoun that matches the cell.
  nonisolated static func candidates(for answer: String, in conjugationgroup: Conjugationgroup) -> [String] {
    let normalized = normalized(answer)
    var candidates = [normalized]
    for pronoun in leadingPronouns(for: conjugationgroup) where normalized.hasPrefix(pronoun + " ") {
      candidates.append(String(normalized.dropFirst(pronoun.count + 1)))
    }
    return candidates
  }
}
