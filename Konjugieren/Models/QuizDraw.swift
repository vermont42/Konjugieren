// Copyright © 2026 Josh Adams. All rights reserved.

/// A question as drawn, before it is conjugated.
struct QuizDrawnQuestion: Equatable {
  let verb: Verb
  let conjugationgroup: Conjugationgroup
  let readingIndex: Int

  var key: QuizQuestionKey {
    QuizQuestionKey(infinitiv: verb.infinitiv, conjugationgroup: conjugationgroup, readingIndex: readingIndex)
  }
}

/// What makes two questions one: the verb, the cell, and the reading. A round asks no question
/// twice, and Ten More asks none that the session has asked while others remain (Josh, 2026-11-27).
struct QuizQuestionKey: Hashable {
  let infinitiv: String
  let conjugationgroup: Conjugationgroup
  let readingIndex: Int
}

/// Chooses a quiz's questions from a level's pool. Each question draws a kind by its weight, then
/// a verb that fits the kind, then one of its cells, so that a cell restricted to a few verbs, such
/// as the Präteritum of sein, haben, and the modals, is never asked of another verb. A kind that
/// no verb of the scope fits is left out. No cell is asked that its reading lacks
/// (`Reading.has`), such as a modal's Imperativ or ich regne. No question is drawn twice, so a
/// scope with fewer distinct questions than `count` gets fewer: a one-verb group at Beginner has
/// nine. It samples with `stableRandom`, `stableRandomElement`, and `stableShuffled`, since the
/// daily challenge is this draw and must not move with a toolchain.
enum QuizDraw {
  /// Half of a mixed quiz's questions, rounded down, ask a strong or mixed reading.
  static let strongShareDivisor = 2
  static let minimumCoreQuestions = 2
  static let rareDerivativeRange = 1...3
  /// A prefixed verb in this band draws as freely as a base verb (Josh, 2026-11-13): bekommen and
  /// verstehen are as basic as kommen and stehen.
  static let frequentDerivativeBand = FrequencyBand.top300

  /// With `distinctCells`, for a quiz as short as three questions on a verb's page, no cell is
  /// asked twice and no participle is asked, since every Perfekt among the questions tests the
  /// participle anyway.
  ///
  /// With `mixesVerbs`, for the default quiz, whose verbs the learner did not choose, the round
  /// is balanced: half its questions ask a strong or mixed reading, at least two ask sein, haben,
  /// werden, or a modal, and at least one asks a prefixed verb. Where `verbs` reaches past
  /// `frequentDerivativeBand`, one to three questions ask a prefixed verb from beyond it, and no
  /// other question does. The round is the drawn questions and those they `join`, a due item or a
  /// choice that is in the round already, so the shares count the joined questions too.
  ///
  /// A kind the learner chose (`QuizPoolEntry.isChosen`) that no verb of the scope admits is asked
  /// of every verb instead of being left out.
  ///
  /// `asked` holds questions not to draw, the session's earlier rounds'. `admitsReading` narrows
  /// the readings a question may ask, as a collection's quiz does. Every verb must keep at least
  /// one, or it is never asked.
  static func questions(
    pool: [QuizPoolEntry],
    verbs: [Verb],
    readingIndex: Int?,
    count: Int,
    distinctCells: Bool,
    mixesVerbs: Bool = false,
    joining fixed: [QuizDrawnQuestion] = [],
    excluding asked: Set<QuizQuestionKey> = [], // swiftlint:disable:this function_default_parameter_at_end
    admitsReading: (Reading) -> Bool = { _ in true },
    using generator: inout some RandomNumberGenerator
  ) -> [QuizDrawnQuestion] {
    var candidatesByAdmission: [Admission: [Candidate]] = [:]
    func admitted(by quizVerbs: QuizVerbs, cells: [Conjugationgroup]) -> [Candidate] {
      let admission = Admission(verbs: quizVerbs, cells: cells)
      let candidates = candidatesByAdmission[admission] ?? Self.candidates(of: verbs, admittedBy: admission, readingIndex: readingIndex, admitsReading: admitsReading)
      candidatesByAdmission[admission] = candidates
      return candidates
    }
    let kinds: [Kind] = pool.compactMap { entry in
      if distinctCells, entry.isParticiple {
        return nil
      }
      var candidates = admitted(by: entry.verbs, cells: entry.cells)
      if candidates.isEmpty, entry.isChosen {
        candidates = admitted(by: .all, cells: entry.cells)
      }
      return candidates.isEmpty ? nil : Kind(entry: entry, candidates: candidates)
    }
    guard !kinds.isEmpty, count > 0 else {
      return []
    }

    var used = asked.union(fixed.map(\.key))
    if mixesVerbs {
      return mixedQuestions(from: kinds, count: count, joining: fixed, used: &used, using: &generator)
    }

    // A kind leaves `open` once it has no question left to ask, so the draw ends when every kind
    // has given what it has.
    var open = Array(kinds.indices)
    var matchesByKind: [Int: [Match]] = [:]
    var questions: [QuizDrawnQuestion] = []
    while questions.count < count, let position = kindIndex(from: open.map { kinds[$0] }, using: &generator) {
      let index = open[position]
      let askedCells = distinctCells ? Set(questions.map(\.conjugationgroup)) : []
      var matches = matchesByKind[index] ?? allMatches(of: kinds[index])
      let question = unaskedQuestion(from: kinds[index], matches: &matches, used: used, admitsCell: { !askedCells.contains($0) }, using: &generator)
      matchesByKind[index] = matches
      if let question {
        questions.append(question)
        used.insert(question.key)
      } else {
        open.remove(at: position)
      }
    }
    return questions
  }

  static func questions(
    level: QuizLevel,
    verbs: [Verb],
    readingIndex: Int?,
    count: Int,
    distinctCells: Bool,
    mixesVerbs: Bool = false, // swiftlint:disable:this function_default_parameter_at_end
    using generator: inout some RandomNumberGenerator
  ) -> [QuizDrawnQuestion] {
    questions(pool: level.pool, verbs: verbs, readingIndex: readingIndex, count: count, distinctCells: distinctCells, mixesVerbs: mixesVerbs, using: &generator)
  }

  /// Whether `questions` would draw any question not `asked`: whether a kind of the pool has a
  /// verb whose reading has one of its cells. A custom quiz of the modals' Imperativ has none, and
  /// neither has a session that has asked all its scope holds.
  static func asksAnything(
    pool: [QuizPoolEntry],
    verbs: [Verb],
    readingIndex: Int?,
    distinctCells: Bool,
    excluding asked: Set<QuizQuestionKey> = [],
    admitsReading: (Reading) -> Bool
  ) -> Bool {
    pool.contains { entry in
      guard !distinctCells || !entry.isParticiple else {
        return false
      }
      if hasQuestion(entry, verbs: verbs, readingIndex: readingIndex, relaxed: false, excluding: asked, admitsReading: admitsReading) {
        return true
      }
      // As in the draw, a chosen kind is relaxed only when its restriction admits no verb at all.
      return entry.isChosen
        && !hasQuestion(entry, verbs: verbs, readingIndex: readingIndex, relaxed: false, excluding: [], admitsReading: admitsReading)
        && hasQuestion(entry, verbs: verbs, readingIndex: readingIndex, relaxed: true, excluding: asked, admitsReading: admitsReading)
    }
  }

  /// How many distinct questions `questions` could draw, counted no further than `limit`: a first
  /// round's length, which is ten unless the scope holds fewer.
  static func questionCount(
    pool: [QuizPoolEntry],
    verbs: [Verb],
    readingIndex: Int?,
    limit: Int,
    admitsReading: (Reading) -> Bool
  ) -> Int {
    var count = 0
    for entry in pool {
      let relaxed = entry.isChosen && !hasQuestion(entry, verbs: verbs, readingIndex: readingIndex, relaxed: false, excluding: [], admitsReading: admitsReading)
      for verb in verbs {
        for index in readingIndex.map({ [$0] }) ?? Array(verb.readings.indices) {
          guard let reading = verb.reading(at: index), admitsReading(reading), relaxed || entry.verbs.admits(verb, reading: reading) else {
            continue
          }
          count += entry.cells.filter(reading.has).count
          if count >= limit {
            return limit
          }
        }
      }
    }
    return count
  }

  private static func hasQuestion(
    _ entry: QuizPoolEntry,
    verbs: [Verb],
    readingIndex: Int?,
    relaxed: Bool,
    excluding asked: Set<QuizQuestionKey>,
    admitsReading: (Reading) -> Bool
  ) -> Bool {
    verbs.contains { verb in
      (readingIndex.map { [$0] } ?? Array(verb.readings.indices)).contains { index in
        guard let reading = verb.reading(at: index), admitsReading(reading), relaxed || entry.verbs.admits(verb, reading: reading) else {
          return false
        }
        return entry.cells.contains { cell in
          reading.has(cell) && !asked.contains(QuizQuestionKey(infinitiv: verb.infinitiv, conjugationgroup: cell, readingIndex: index))
        }
      }
    }
  }

  /// Whether a question asks a reading that `mixesVerbs` counts as strong.
  static func isStrong(_ reading: Reading) -> Bool {
    switch reading.family {
    case .mixed, .strong:
      return true
    case .ieren, .weak:
      return false
    }
  }

  static func isCore(_ verb: Verb) -> Bool {
    QuizVerbs.seinHabenWerdenModals.admits(verb, reading: verb.primaryReading)
  }

  static func isDerivative(_ reading: Reading) -> Bool {
    reading.prefix != .none
  }

  static func isRareDerivative(_ verb: Verb, reading: Reading) -> Bool {
    isDerivative(reading) && !verb.isIn(frequentDerivativeBand)
  }

  /// What admits a reading to a kind. A kind's cells matter only through the defects that leave
  /// a reading none of them, so the kinds of a pool share a few passes over the band, not one each.
  private struct Admission: Hashable {
    let verbs: QuizVerbs
    let refusedDefects: Set<DefectiveCells>

    init(verbs: QuizVerbs, cells: [Conjugationgroup]) {
      self.verbs = verbs
      refusedDefects = Set(DefectiveCells.allCases.filter { defect in cells.allSatisfy(defect.lacks) })
    }

    func admits(_ verb: Verb, reading: Reading) -> Bool {
      (reading.defect.map { !refusedDefects.contains($0) } ?? true) && verbs.admits(verb, reading: reading)
    }
  }

  private struct Candidate {
    let verb: Verb
    let readings: [(index: Int, reading: Reading)]
  }

  private struct Kind {
    let entry: QuizPoolEntry
    let candidates: [Candidate]

    func hasCandidate(where predicate: (Verb, Reading) -> Bool) -> Bool {
      candidates.contains { candidate in
        candidate.readings.contains { predicate(candidate.verb, $0.reading) }
      }
    }
  }

  // Alphabetical, but `mixedQuestions` assigns them in a fixed order of its own.
  private enum Role {
    case core
    case derivative
    case free
    case rareDerivative
  }

  private struct Slot: Hashable {
    let kindIndex: Int
    var role = Role.free
    var isStrong: Bool?
    /// A fallback's key: any of the kind's verbs, whatever the role and strength.
    var isAnyVerb = false
  }

  private static func candidates(of verbs: [Verb], admittedBy admission: Admission, readingIndex: Int?, admitsReading: (Reading) -> Bool) -> [Candidate] {
    verbs.compactMap { verb in
      let readings: [(index: Int, reading: Reading)] = (readingIndex.map { [$0] } ?? Array(verb.readings.indices)).compactMap { index in
        guard let reading = verb.reading(at: index),
              admitsReading(reading),
              admission.admits(verb, reading: reading) else {
          return nil
        }
        return (index, reading)
      }
      return readings.isEmpty ? nil : Candidate(verb: verb, readings: readings)
    }
  }

  private static func kindIndex(from kinds: [Kind], using generator: inout some RandomNumberGenerator) -> Int? {
    let totalWeight = kinds.reduce(0) { $0 + $1.entry.weight }
    guard totalWeight > 0 else {
      return nil
    }
    var roll = Int.stableRandom(in: 0..<totalWeight, using: &generator)
    return kinds.firstIndex { kind in
      if roll < kind.entry.weight {
        return true
      }
      roll -= kind.entry.weight
      return false
    }
  }

  private typealias Match = (verb: Verb, readingIndices: [Int])

  private static func allMatches(of kind: Kind) -> [Match] {
    kind.candidates.map { ($0.verb, $0.readings.map(\.index)) }
  }

  private static func matches(of kind: Kind, where predicate: (Verb, Reading) -> Bool) -> [Match] {
    kind.candidates.compactMap { candidate in
      let indices = candidate.readings.filter { predicate(candidate.verb, $0.reading) }.map(\.index)
      return indices.isEmpty ? nil : (candidate.verb, indices)
    }
  }

  /// A question of the kind, from a random one of `matches`, that `used` does not hold and whose
  /// cell `admitsCell`. A match found to have no such question is removed, which is sound because
  /// `used` only grows within a session, so a pool small enough to run out gives every question it
  /// has rather than about as many. Nil once no match has one.
  private static func unaskedQuestion(
    from kind: Kind,
    matches: inout [Match],
    used: Set<QuizQuestionKey>,
    admitsCell: (Conjugationgroup) -> Bool = { _ in true },
    using generator: inout some RandomNumberGenerator
  ) -> QuizDrawnQuestion? {
    while let position = matches.indices.stableRandomElement(using: &generator) {
      let match = matches[position]
      let open: [(readingIndex: Int, cells: [Conjugationgroup])] = match.readingIndices.compactMap { readingIndex in
        guard let reading = match.verb.reading(at: readingIndex) else {
          return nil
        }
        let cells = kind.entry.cells.filter { cell in
          reading.has(cell) && admitsCell(cell) && !used.contains(QuizQuestionKey(infinitiv: match.verb.infinitiv, conjugationgroup: cell, readingIndex: readingIndex))
        }
        return cells.isEmpty ? nil : (readingIndex, cells)
      }
      if let reading = open.stableRandomElement(using: &generator), let cell = reading.cells.stableRandomElement(using: &generator) {
        return QuizDrawnQuestion(verb: match.verb, conjugationgroup: cell, readingIndex: reading.readingIndex)
      }
      matches.remove(at: position)
    }
    return nil
  }

  /// Draws every slot's kind first, then gives the slots their roles and their strong-or-weak
  /// share, and only then a verb that fits all three, so that the counts come out exact rather
  /// than about right. A kind whose verbs are all core, such as Elementary's Präteritum, already
  /// counts toward the core questions, and so does a joined question that fits a role or is
  /// strong: the shares are of the whole round (Josh, 2026-11-27).
  private static func mixedQuestions(
    from kinds: [Kind],
    count: Int,
    joining fixed: [QuizDrawnQuestion],
    used: inout Set<QuizQuestionKey>,
    using generator: inout some RandomNumberGenerator
  ) -> [QuizDrawnQuestion] {
    var slots = (0..<count).compactMap { _ in
      kindIndex(from: kinds, using: &generator).map { Slot(kindIndex: $0) }
    }
    let reachesRareDerivatives = kinds.contains { $0.hasCandidate(where: isRareDerivative) }

    func fits(_ role: Role) -> (Verb, Reading) -> Bool {
      switch role {
      case .core:
        return { verb, _ in isCore(verb) }
      case .derivative:
        return { _, reading in isDerivative(reading) }
      case .free:
        return { verb, reading in !reachesRareDerivatives || !isRareDerivative(verb, reading: reading) }
      case .rareDerivative:
        return isRareDerivative
      }
    }

    func joined(_ role: Role) -> Int {
      let roleFits = fits(role)
      return fixed.filter { roleFits($0.verb, $0.verb.reading(at: $0.readingIndex) ?? $0.verb.primaryReading) }.count
    }

    // A core-only slot takes no role: it is a core question already, and giving it the core
    // role would count it twice.
    let coreOnly = slots.indices.filter { !kinds[slots[$0].kindIndex].hasCandidate(where: { verb, _ in !isCore(verb) }) }
    var roleNeeds: [(role: Role, count: Int)] = [(.core, max(0, minimumCoreQuestions - coreOnly.count - joined(.core)))]
    if reachesRareDerivatives {
      roleNeeds.append((.rareDerivative, max(0, Int.stableRandom(in: rareDerivativeRange, using: &generator) - joined(.rareDerivative))))
    } else {
      roleNeeds.append((.derivative, max(0, 1 - joined(.derivative))))
    }
    var unassigned = slots.indices.filter { !coreOnly.contains($0) }.stableShuffled(using: &generator)
    for (role, needed) in roleNeeds {
      for _ in 0..<needed {
        guard let position = unassigned.firstIndex(where: { kinds[slots[$0].kindIndex].hasCandidate(where: fits(role)) }) else {
          break
        }
        slots[unassigned.remove(at: position)].role = role
      }
    }

    var flexible: [Int] = []
    for index in slots.indices {
      let roleFits = fits(slots[index].role)
      let admitsStrong = kinds[slots[index].kindIndex].hasCandidate { roleFits($0, $1) && isStrong($1) }
      let admitsWeak = kinds[slots[index].kindIndex].hasCandidate { roleFits($0, $1) && !isStrong($1) }
      if admitsStrong, admitsWeak {
        flexible.append(index)
      } else {
        slots[index].isStrong = admitsStrong
      }
    }
    let joinedStrong = fixed.filter { isStrong($0.verb.reading(at: $0.readingIndex) ?? $0.verb.primaryReading) }.count
    let strongNeeded = (count + fixed.count) / strongShareDivisor - joinedStrong - slots.filter { $0.isStrong == true }.count
    for (offset, index) in flexible.stableShuffled(using: &generator).enumerated() {
      slots[index].isStrong = offset < strongNeeded
    }

    // Slots alike in kind, role, and strength share one filtering pass over the band. A slot
    // whose matches are all asked falls back to its role alone, then to its kind, then to any
    // kind, so that a round falls short only when the scope has nothing left to ask.
    var matchesBySlot: [Slot: [Match]] = [:]
    func question(for slot: Slot) -> QuizDrawnQuestion? {
      let kind = kinds[slot.kindIndex]
      var matches = matchesBySlot[slot] ?? {
        guard !slot.isAnyVerb else {
          return allMatches(of: kind)
        }
        let roleFits = fits(slot.role)
        return Self.matches(of: kind) { verb, reading in roleFits(verb, reading) && (slot.isStrong.map { $0 == isStrong(reading) } ?? true) }
      }()
      let question = unaskedQuestion(from: kind, matches: &matches, used: used, using: &generator)
      matchesBySlot[slot] = matches
      return question
    }

    func question(fallingBackFrom slot: Slot) -> QuizDrawnQuestion? {
      for fallback in [slot, Slot(kindIndex: slot.kindIndex, role: slot.role), Slot(kindIndex: slot.kindIndex, isAnyVerb: true)] {
        if let question = question(for: fallback) {
          return question
        }
      }
      for other in kinds.indices.filter({ $0 != slot.kindIndex }).stableShuffled(using: &generator) {
        if let question = question(for: Slot(kindIndex: other, isAnyVerb: true)) {
          return question
        }
      }
      return nil
    }

    var questions: [QuizDrawnQuestion] = []
    for slot in slots {
      if let question = question(fallingBackFrom: slot) {
        questions.append(question)
        used.insert(question.key)
      }
    }
    return questions
  }
}

/// One question of a default round: a typed question, or the choice between two sentences.
enum QuizRoundQuestion {
  case choice(ChoicePrompt)
  case drawn(QuizDrawnQuestion)
}

extension QuizDraw {
  /// A round of the default quiz: the choice, at the levels that have one, from Ten More on the
  /// due items, and a balanced draw for the rest, `count` in all. The mix is of the whole round,
  /// so the choice and the due items count toward its strong half, its core questions, and its
  /// prefixed verbs (Josh, 2026-11-27). No question repeats another of the round or one `asked`.
  /// A choice whose question is also due gives way to the due item.
  static func defaultRound(
    pool: [QuizPoolEntry],
    verbs: [Verb],
    count: Int,
    due: [QuizDrawnQuestion],
    choice: ChoicePrompt?,
    excluding asked: Set<QuizQuestionKey>,
    using generator: inout some RandomNumberGenerator
  ) -> [QuizRoundQuestion] {
    let dueKeys = Set(due.map(\.key))
    let choiceQuestion = choice?.question.rightQuestion.flatMap { dueKeys.contains($0.key) ? nil : $0 }
    let fixed = due + [choiceQuestion].compactMap { $0 }
    let drawn = questions(
      pool: pool,
      verbs: verbs,
      readingIndex: nil,
      count: max(0, count - fixed.count),
      distinctCells: false,
      mixesVerbs: true,
      joining: fixed,
      excluding: asked,
      using: &generator
    )
    var round = mixing(due, into: drawn, using: &generator).map(QuizRoundQuestion.drawn)
    if let choice, choiceQuestion != nil {
      round.insert(.choice(choice), at: choicePosition(in: round.count, using: &generator))
    }
    return round
  }
}

/// Lets `Quiz` hold either the system's generator or a seeded one for tests.
struct AnyRandomNumberGenerator: RandomNumberGenerator {
  private var base: any RandomNumberGenerator

  init(_ base: any RandomNumberGenerator) {
    self.base = base
  }

  mutating func next() -> UInt64 {
    base.next()
  }
}
