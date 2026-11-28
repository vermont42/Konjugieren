// Copyright © 2026 Josh Adams. All rights reserved.

/// A cell of a verb's conjugation tables whose conjugation equals a given text. Search names a
/// result with these (ging: Präteritum Indikativ, ich and er, of gehen), and the quiz can use
/// them to tell a learner which other cell an answer belongs to.
struct ConjugationMatch: Hashable {
  let readingIndex: Int
  let conjugationgroup: Conjugationgroup

  /// True when the text is only the finite part that a main clause leaves once it sends the
  /// separable prefix to the end: halte, from "ich halte mich auf", matches aufhalten this way.
  /// Only a separable reading has one, as in the conjugation map, whose entries for such a
  /// part carry the particle.
  let isFinitePart: Bool
}

extension Verb {
  /// How `conjugations(matching:)` compares a text with a cell.
  enum CellSpelling {
    /// As the conjugator writes the cell, for search, which names cells of the verb page's own
    /// tables.
    case conjugator

    /// In every spelling the quiz accepts for it, digraphs and Duden's other standard
    /// conjugations included, so that the quiz names faehrt as er's, as it names fährt.
    case graded
  }

  /// Every cell of every reading whose conjugation equals `text`, in the order the verb page
  /// shows them. A text matches any region's spelling in either clause's word order, case and
  /// spacing ignored, so "stand auf" and "aufstand" both match aufstehen's Präteritum, and "ist
  /// gestanden" matches stehen as Austria and Switzerland write it. The infinitive is not a cell
  /// and never matches. `spelling` says whether the quiz's lenient spellings count too; a leading
  /// pronoun never does, since `QuizItem` strips it before asking.
  func conjugations(matching text: String, spelling: CellSpelling = .conjugator) -> [ConjugationMatch] {
    let wanted = AnswerSpelling.normalized(text)
    guard !wanted.isEmpty else {
      return []
    }
    var matches: [ConjugationMatch] = []
    for (readingIndex, reading) in readings.enumerated() {
      let isSeparable = !reading.prefixes.separableRun.isEmpty
      for conjugationgroup in Conjugationgroup.allCells {
        let conjugations = AnswerSpelling.cellSpellings(of: reading, conjugationgroup: conjugationgroup, withVariants: spelling == .graded)
        let spellings: Set<String>
        switch spelling {
        case .conjugator:
          spellings = Set(conjugations.map { $0.lowercased() })
        case .graded:
          spellings = AnswerSpelling.gradedSpellings(of: conjugations)
        }
        if spellings.contains(wanted) {
          matches.append(ConjugationMatch(readingIndex: readingIndex, conjugationgroup: conjugationgroup, isFinitePart: false))
        } else if isSeparable, conjugationgroup.leavesFinitePart, spellings.contains(where: { $0.hasPrefix(wanted + " ") }) {
          matches.append(ConjugationMatch(readingIndex: readingIndex, conjugationgroup: conjugationgroup, isFinitePart: true))
        }
      }
    }
    return matches
  }
}

extension Verb {
  /// Which of a text's matching cells a caller wants.
  enum CellPreference {
    case finitePart
    case whole

    /// Whole conjugations, and failing those, finite parts, so that hielt marks aufhalten's
    /// "ich hielt auf".
    case wholeThenFinitePart
  }

  /// The cells that `text` fills in the first reading that has any of the kind `preference`
  /// wants, in page order. Nil when it fills none.
  func cells(filledBy text: String, preferring preference: CellPreference) -> (readingIndex: Int, conjugationgroups: [Conjugationgroup])? {
    let matches = conjugations(matching: text)
    let wholeMatches = matches.filter { !$0.isFinitePart }
    let chosen: [ConjugationMatch]
    switch preference {
    case .finitePart:
      chosen = matches.filter(\.isFinitePart)
    case .whole:
      chosen = wholeMatches
    case .wholeThenFinitePart:
      chosen = wholeMatches.isEmpty ? matches : wholeMatches
    }
    guard let first = chosen.first else {
      return nil
    }
    return (first.readingIndex, chosen.filter { $0.readingIndex == first.readingIndex }.map(\.conjugationgroup))
  }
}
