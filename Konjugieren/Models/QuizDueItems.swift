// Copyright © 2026 Josh Adams. All rights reserved.

/// How a default session mixes in items the practice record says are due, so that a learner who
/// never opens Review still relearns (Josh, 2026-11-13). They join from Ten More on, never the
/// first round, so that every ranked round is its level's own mix (Josh, 2026-11-27). The daily
/// session asks them in its one round.
extension QuizDraw {
  /// At most this many of a round's questions come from the record.
  static let dueItemLimit = 3

  /// A question for each due item that the level asks and the band holds, in the record's order,
  /// most overdue first, and at most `limit`. A key conjugation asks its own cell of its verb. A
  /// pattern asks its cell of a weak verb from `verbs`. An item the level does not ask, such as a
  /// Präteritum looked up by a Beginner, or a looked-up verb beyond the band, waits for Review,
  /// so that the default quiz stays within its level.
  static func dueQuestions(
    for items: [PracticeItem],
    level: QuizLevel,
    verbs: [Verb],
    limit: Int = dueItemLimit, // swiftlint:disable:this function_default_parameter_at_end
    using generator: inout some RandomNumberGenerator
  ) -> [QuizDrawnQuestion] {
    recordQuestions(for: items, level: level, verbs: verbs, limit: limit, using: &generator).map(\.question)
  }

  /// A question for each item that can be asked, in the items' order, and at most `limit`. With a
  /// `level`, as for the default quiz, an item must be one the level asks, and a key conjugation's
  /// verb must be in its band. Without one, as for Review, any item is asked whose verb is still in
  /// the corpus. A pattern always asks its cell of a weak verb from `verbs`. An item is skipped
  /// whose cell its verb lacks, and a pattern never asks a weak verb that lacks its cell.
  static func recordQuestions(
    for items: [PracticeItem],
    level: QuizLevel?,
    verbs: [Verb],
    limit: Int,
    using generator: inout some RandomNumberGenerator
  ) -> [(item: PracticeItem, question: QuizDrawnQuestion)] {
    var asker = RecordItemAsker(level: level, verbs: verbs)
    var drawn: [(item: PracticeItem, question: QuizDrawnQuestion)] = []
    for item in items where drawn.count < limit {
      guard let cell = item.conjugationgroup else {
        continue
      }
      switch item {
      case let .keyConjugation(_, readingIndex, _):
        guard let verb = asker.keyConjugationVerb(item) else {
          continue
        }
        drawn.append((item, QuizDrawnQuestion(verb: verb, conjugationgroup: cell, readingIndex: readingIndex)))
      case .pattern:
        guard let match = asker.weakVerbs(for: cell).randomElement(using: &generator),
              let readingIndex = match.readingIndices.randomElement(using: &generator) else {
          continue
        }
        drawn.append((item, QuizDrawnQuestion(verb: match.verb, conjugationgroup: cell, readingIndex: readingIndex)))
      }
    }
    return drawn
  }

  /// The items of `items` that `recordQuestions` would ask at `level` from `verbs`, in order. Which
  /// items it asks does not depend on its generator, which only picks a pattern's verb, so this
  /// needs none, and it stops at a pattern's first fitting verb.
  static func askedItems(of items: [PracticeItem], level: QuizLevel, verbs: [Verb]) -> [PracticeItem] {
    var asker = RecordItemAsker(level: level, verbs: verbs)
    return items.filter { item in
      guard let cell = item.conjugationgroup else {
        return false
      }
      switch item {
      case .keyConjugation:
        return asker.keyConjugationVerb(item) != nil
      case .pattern:
        return asker.hasWeakVerb(for: cell)
      }
    }
  }

  /// Answers, for the record's items, what `recordQuestions` and `askedItems` would ask, finding
  /// the weak verbs among `verbs` once.
  private struct RecordItemAsker {
    let level: QuizLevel?
    let verbs: [Verb]
    private var weakReadings: [(verb: Verb, readingIndices: [Int])]?

    init(level: QuizLevel?, verbs: [Verb]) {
      self.level = level
      self.verbs = verbs
    }

    private func admits(_ cell: Conjugationgroup, _ verb: Verb, _ reading: Reading, withinBand: Bool) -> Bool {
      level.map { $0.asks(cell, of: verb, reading: reading, withinBand: withinBand) } ?? reading.has(cell)
    }

    /// A key conjugation's verb, when the item can be asked of it.
    func keyConjugationVerb(_ item: PracticeItem) -> Verb? {
      guard case let .keyConjugation(_, readingIndex, _) = item,
            let cell = item.conjugationgroup,
            let verb = item.verb,
            let reading = verb.reading(at: readingIndex),
            admits(cell, verb, reading, withinBand: true) else {
        return nil
      }
      return verb
    }

    /// The weak verbs from `verbs` that a pattern's cell can be asked of, each with its readings
    /// that can carry it.
    mutating func weakVerbs(for cell: Conjugationgroup) -> [(verb: Verb, readingIndices: [Int])] {
      candidates().compactMap { candidate in
        let indices = candidate.readingIndices.filter { fits(cell, candidate.verb, readingIndex: $0) }
        return indices.isEmpty ? nil : (candidate.verb, indices)
      }
    }

    mutating func hasWeakVerb(for cell: Conjugationgroup) -> Bool {
      candidates().contains { candidate in
        candidate.readingIndices.contains { fits(cell, candidate.verb, readingIndex: $0) }
      }
    }

    private func fits(_ cell: Conjugationgroup, _ verb: Verb, readingIndex: Int) -> Bool {
      verb.reading(at: readingIndex).map { admits(cell, verb, $0, withinBand: false) } ?? false
    }

    private mutating func candidates() -> [(verb: Verb, readingIndices: [Int])] {
      if let weakReadings {
        return weakReadings
      }
      let found = verbs.compactMap { verb -> (verb: Verb, readingIndices: [Int])? in
        let indices = verb.readings.indices.filter { index in
          verb.reading(at: index).map { !QuizDraw.isStrong($0) } ?? false
        }
        return indices.isEmpty ? nil : (verb, indices)
      }
      weakReadings = found
      return found
    }
  }

  /// The drawn questions with the due ones placed among them at random.
  static func mixing(_ due: [QuizDrawnQuestion], into drawn: [QuizDrawnQuestion], using generator: inout some RandomNumberGenerator) -> [QuizDrawnQuestion] {
    var questions = drawn
    for question in due {
      questions.insert(question, at: Int.random(in: 0...questions.count, using: &generator))
    }
    return questions
  }
}
