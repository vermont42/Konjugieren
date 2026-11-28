// Copyright © 2026 Josh Adams. All rights reserved.

/// Where a wrong answer differs from the right one, letter by letter: the letters of the
/// learner's answer that are wrong or extra, and the letters of the right answer that were
/// missing or wrong. A missing letter has nothing in the learner's answer to mark, so it is
/// marked only in the right answer.
nonisolated struct AnswerDifference: Equatable {
  /// The learner's answer, spaced as one word or two, in the learner's own capitalization.
  let given: String
  /// One flag per `Character` of `given`.
  let givenMarks: [Bool]
  /// The right answer, mixed case, so that its red letters can still be drawn.
  let expected: String
  /// One flag per `Character` of `expected`.
  let expectedMarks: [Bool]

  /// The letters of the right answer that the learner must change or add, in order, lowercased.
  var expectedMarkedLetters: [String] {
    zip(Array(expected), expectedMarks).compactMap { character, isMarked in
      isMarked && !character.isWhitespace ? character.lowercased() : nil
    }
  }

  /// Aligns the two answers and marks every letter that the cheapest alignment does not match.
  /// Case is ignored, so a red letter of `expected` (written in capitals) matches its lowercase.
  /// Insertions, deletions, substitutions, and swaps of two adjacent letters each cost one, as in
  /// `VerbSearch.editDistance`, and a swap marks both letters on both sides. A spelling that
  /// grading accepts costs nothing and marks nothing: ae in the learner's answer where the right
  /// answer has ä, ss where it has ß, and ß where it has Switzerland's ss.
  static func between(given: String, expected: String) -> AnswerDifference {
    let lhs = Array(given).map(folded)
    let rhs = Array(expected).map(folded)
    let cost = costs(lhs, rhs)
    var givenMarks = [Bool](repeating: false, count: lhs.count)
    var expectedMarks = [Bool](repeating: false, count: rhs.count)

    // Walks back from the end, preferring a match, then a substitution, then a swap, so that a
    // letter is marked only when no alignment of the same cost would leave it unmarked there.
    var i = lhs.count
    var j = rhs.count
    while i > 0 || j > 0 {
      if i > 0, j > 0, lhs[i - 1] == rhs[j - 1], cost[i][j] == cost[i - 1][j - 1] {
        i -= 1
        j -= 1
      } else if spellsWithDigraph(lhs, rhs, i, j), cost[i][j] == cost[i - 2][j - 1] {
        i -= 2
        j -= 1
      } else if spellsWithSharpS(lhs, rhs, i, j), cost[i][j] == cost[i - 1][j - 2] {
        i -= 1
        j -= 2
      } else if i > 0, j > 0, cost[i][j] == cost[i - 1][j - 1] + 1 {
        givenMarks[i - 1] = true
        expectedMarks[j - 1] = true
        i -= 1
        j -= 1
      } else if isSwap(lhs, rhs, i, j), cost[i][j] == cost[i - 2][j - 2] + 1 {
        givenMarks[i - 2] = true
        givenMarks[i - 1] = true
        expectedMarks[j - 2] = true
        expectedMarks[j - 1] = true
        i -= 2
        j -= 2
      } else if i > 0, cost[i][j] == cost[i - 1][j] + 1 {
        givenMarks[i - 1] = true
        i -= 1
      } else {
        expectedMarks[j - 1] = true
        j -= 1
      }
    }

    return AnswerDifference(given: given, givenMarks: givenMarks, expected: expected, expectedMarks: expectedMarks)
  }

  /// What the cheapest alignment of `between(given:expected:)` costs.
  static func distance(given: String, expected: String) -> Int {
    let lhs = Array(given).map(folded)
    let rhs = Array(expected).map(folded)
    return costs(lhs, rhs)[lhs.count][rhs.count]
  }

  private static func costs(_ lhs: [Character], _ rhs: [Character]) -> [[Int]] {
    var cost = [[Int]](repeating: [Int](repeating: 0, count: rhs.count + 1), count: lhs.count + 1)
    for i in 0...lhs.count {
      cost[i][0] = i
    }
    for j in 0...rhs.count {
      cost[0][j] = j
    }
    if !lhs.isEmpty, !rhs.isEmpty {
      for i in 1...lhs.count {
        for j in 1...rhs.count {
          let substitution = lhs[i - 1] == rhs[j - 1] ? 0 : 1
          cost[i][j] = min(cost[i - 1][j] + 1, cost[i][j - 1] + 1, cost[i - 1][j - 1] + substitution)
          if isSwap(lhs, rhs, i, j) {
            cost[i][j] = min(cost[i][j], cost[i - 2][j - 2] + 1)
          }
          if spellsWithDigraph(lhs, rhs, i, j) {
            cost[i][j] = min(cost[i][j], cost[i - 2][j - 1])
          }
          if spellsWithSharpS(lhs, rhs, i, j) {
            cost[i][j] = min(cost[i][j], cost[i - 1][j - 2])
          }
        }
      }
    }
    return cost
  }

  /// The given answer's two letters before `i` write the expected answer's letter before `j`.
  private static func spellsWithDigraph(_ lhs: [Character], _ rhs: [Character], _ i: Int, _ j: Int) -> Bool {
    guard i > 1, j > 0 else {
      return false
    }
    let pair = String([lhs[i - 2], lhs[i - 1]])
    return Umlaut.digraphs[rhs[j - 1]] == pair || (rhs[j - 1] == "ß" && pair == Umlaut.sharpSSpelling)
  }

  /// The given answer's ß before `i` writes the expected answer's ss before `j`.
  private static func spellsWithSharpS(_ lhs: [Character], _ rhs: [Character], _ i: Int, _ j: Int) -> Bool {
    i > 0 && j > 1 && lhs[i - 1] == "ß" && String([rhs[j - 2], rhs[j - 1]]) == Umlaut.sharpSSpelling
  }

  private static func isSwap(_ lhs: [Character], _ rhs: [Character], _ i: Int, _ j: Int) -> Bool {
    i > 1 && j > 1 && lhs[i - 1] == rhs[j - 2] && lhs[i - 2] == rhs[j - 1] && lhs[i - 1] != lhs[i - 2]
  }

  /// One character for one character, so that the marks line up with the text as written. Every
  /// German capital lowercases to a single letter, the capital ẞ included.
  private static func folded(_ character: Character) -> Character {
    character.lowercased().first ?? character
  }
}

extension QuizItem {
  /// How a wrong answer differs from the nearest way to write this cell right, for the held
  /// correction. The nearest of the user's region's spellings is chosen, so that a learner who
  /// typed ankomt is shown ankommt rather than kommt an, with the canonical answer winning a tie.
  /// A leading pronoun of the asked person is dropped, as grading drops it.
  func difference(from answer: String) -> AnswerDifference {
    let spaced = AnswerSpelling.spaced(answer)
    let normalized = AnswerSpelling.normalized(answer)
    let givenOptions = AnswerSpelling.candidates(for: answer, in: conjugationgroup).map { candidate in
      String(spaced.dropFirst(normalized.count - candidate.count))
    }
    var targets = [correctAnswer]
    for spelling in regionalSpellings where !targets.contains(spelling) {
      targets.append(spelling)
    }

    var best: (distance: Int, given: String, expected: String)?
    for given in givenOptions {
      for expected in targets {
        let distance = AnswerDifference.distance(given: given, expected: expected)
        if best.map({ distance < $0.distance }) ?? true {
          best = (distance, given, expected)
        }
      }
    }
    return AnswerDifference.between(given: best?.given ?? spaced, expected: best?.expected ?? correctAnswer)
  }
}
