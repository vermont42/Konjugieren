// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

/// A wrong answer near enough to a right one to earn one more attempt: a typing slip, not a
/// grammatical error.
enum AnswerSlip {
  /// In a shorter answer, one letter off is too large a share of it to call a slip: gib for geb
  /// is a different vowel, not a typo. Counted on the conjugation as written, never on a digraph
  /// spelling, which would make näh, at four letters as naeh, long enough.
  nonisolated static let minimumLetterCount = 4

  /// Whether a normalized answer is one slip from a conjugation, which is in mixed case as the
  /// conjugator writes it, or from a digraph spelling of it: one insertion, deletion,
  /// substitution, or swap, or only missing umlauts and ß, however many (ubernahme for
  /// übernähme).
  ///
  /// No edit may touch the conjugator's capitals, which are the letters ablaut changed. For a
  /// strong verb the vowel is the lesson, so sung for sAng and kame for kÄme are errors of the
  /// conjugation, while sanf for sAng is a typo. An insertion touches them only when it falls
  /// between two of them.
  nonisolated static func isSlip(_ answer: String, of conjugation: String) -> Bool {
    let spellings = AnswerSpelling.digraphSpellings(of: conjugation)
    guard
      conjugation.filter({ !$0.isWhitespace }).count >= minimumLetterCount,
      !spellings.contains(where: { $0.lowercased() == answer })
    else {
      return false
    }
    let typed = Array(answer)
    return spellsWithoutDots(typed[...], Array(conjugation)[...]) || spellings.contains { isOneEdit(typed, from: Array($0)) }
  }

  /// Whether the answer is the conjugation with any umlaut or ß that ablaut did not make written
  /// without its dots or as ss, and any umlaut written as a digraph.
  nonisolated private static func spellsWithoutDots(_ answer: ArraySlice<Character>, _ conjugation: ArraySlice<Character>) -> Bool {
    guard let letter = conjugation.first else {
      return answer.isEmpty
    }
    let lowered = letter.lowercased().first ?? letter
    var options = [String(lowered)]
    if let digraph = Umlaut.digraphs[lowered] {
      options.append(digraph)
    }
    if lowered == "ß" {
      options.append(Umlaut.sharpSSpelling)
    }
    if !letter.isUppercase, let bare = Umlaut.bareVowels[lowered] {
      options.append(String(bare))
    }
    return options.contains { option in
      answer.starts(with: option) && spellsWithoutDots(answer.dropFirst(option.count), conjugation.dropFirst())
    }
  }

  /// Whether some alignment of the answer with the spelling costs one edit, as
  /// `VerbSearch.editDistance` counts them, without touching the spelling's capitals.
  nonisolated private static func isOneEdit(_ answer: [Character], from spelling: [Character]) -> Bool {
    let lowered = spelling.map { $0.lowercased().first ?? $0 }
    let isMarked = spelling.map(\.isUppercase)
    switch answer.count - spelling.count {
    case 0:
      let differences = answer.indices.filter { answer[$0] != lowered[$0] }
      if differences.count == 1 {
        return !isMarked[differences[0]]
      }
      guard differences.count == 2, differences[1] == differences[0] + 1 else {
        return false
      }
      let first = differences[0]
      let isSwap = answer[first] == lowered[first + 1] && answer[first + 1] == lowered[first]
      return isSwap && !isMarked[first] && !isMarked[first + 1]
    case 1:
      // The extra letter at `index` sits between the spelling's letters index - 1 and index.
      return answer.indices.contains { index in
        var shorter = answer
        shorter.remove(at: index)
        let isBetweenMarks = index > 0 && index < spelling.count && isMarked[index - 1] && isMarked[index]
        return shorter == lowered && !isBetweenMarks
      }
    case -1:
      return spelling.indices.contains { index in
        var shorter = lowered
        shorter.remove(at: index)
        return shorter == answer && !isMarked[index]
      }
    default:
      return false
    }
  }
}

extension QuizItem {
  /// Whether a wrong answer is a slip that earns a second attempt. An answer that is itself
  /// another cell of the verb, as grading would spell it, is never one, however near: kommt for
  /// kommst is the wrong person, faehrt for fährst is too, and musstest for müsstest is the
  /// wrong mood. Nor is an answer that a diagnosis names, such as arbeitst for arbeitest, which
  /// is one letter from right because the rule it breaks is one letter.
  func isSlip(_ answer: String) -> Bool {
    guard !accepts(answer), diagnosis(of: answer) == nil else {
      return false
    }
    let candidates = AnswerSpelling.candidates(for: answer, in: conjugationgroup)
    let isNear = candidates.contains { candidate in
      standardSpellings.contains { AnswerSlip.isSlip(candidate, of: $0) }
    }
    guard isNear else {
      return false
    }
    return candidates.allSatisfy { verb.conjugations(matching: $0, spelling: .graded).isEmpty }
  }
}
