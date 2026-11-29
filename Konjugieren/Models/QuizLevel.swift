// Copyright © 2026 Josh Adams. All rights reserved.

// Semantic ordering: each level adds to the one before.
/// What the quiz asks, chosen by the learner. Each level adds conjugationgroups to the one before,
/// in the order of the ladder in `docs/pedagogy_research.md`, and nothing unlocks.
enum QuizLevel: String, CaseIterable {
  case beginner
  case elementary
  case intermediate
  case advanced

  var localizedName: String {
    switch self {
    case .beginner:
      return L.QuizLevel.beginner
    case .elementary:
      return L.QuizLevel.elementary
    case .intermediate:
      return L.QuizLevel.intermediate
    case .advanced:
      return L.QuizLevel.advanced
    }
  }

  var systemImage: String {
    switch self {
    case .beginner:
      return "gauge.with.dots.needle.0percent"
    case .elementary:
      return "gauge.with.dots.needle.33percent"
    case .intermediate:
      return "gauge.with.dots.needle.67percent"
    case .advanced:
      return "gauge.with.dots.needle.100percent"
    }
  }

  /// The verbs a default quiz draws from, as Josh decided on 2026-11-13. Nil is the whole corpus.
  var band: FrequencyBand? {
    switch self {
    case .beginner:
      return .top100
    case .elementary:
      return .top300
    case .intermediate:
      return .top1000
    case .advanced:
      return nil
    }
  }

  /// Built once a level, since `asks` reads it for every verb a pattern might be asked of.
  var pool: [QuizPoolEntry] {
    Self.pools[self] ?? []
  }

  /// Whether the level asks this cell of the verb's reading: a kind of its pool has the cell and
  /// admits the verb, and the reading has the cell. `withinBand` holds the verb to the level's
  /// band as well, as a sentence and a due key conjugation are held. Without it, the answer is what
  /// the level would ask of the verb wherever it came from, as a verb's mastery and a pattern's
  /// weak verb, chosen from verbs already given, need.
  func asks(_ cell: Conjugationgroup, of verb: Verb, reading: Reading, withinBand: Bool) -> Bool {
    guard reading.has(cell) else {
      return false
    }
    if withinBand, let band, !verb.isIn(band) {
      return false
    }
    return Self.verbsAskedByCell[self]?[cell]?.contains { $0.admits(verb, reading: reading) } ?? false
  }

  private static let pools = Dictionary(uniqueKeysWithValues: allCases.map { ($0, $0.makePool()) })

  /// Each level's cells with the verbs each kind that has the cell may ask, so that `asks`, which
  /// the Mastery page and the achievements call for every strong reading, looks a cell up rather
  /// than searching the pool.
  private static let verbsAskedByCell: [QuizLevel: [Conjugationgroup: [QuizVerbs]]] = Dictionary(uniqueKeysWithValues: allCases.map { level in
    (level, (pools[level] ?? []).reduce(into: [Conjugationgroup: [QuizVerbs]]()) { byCell, entry in
      for cell in entry.cells {
        byCell[cell, default: []].append(entry.verbs)
      }
    })
  })

  private func makePool() -> [QuizPoolEntry] {
    switch self {
    case .beginner:
      return [
        QuizPoolEntry(.präsensIndikativ),
        QuizPoolEntry(.imperativ, persons: [.secondSingular, .secondPlural, .thirdPlural])
      ]
    case .elementary:
      return [
        QuizPoolEntry(.präsensIndikativ),
        QuizPoolEntry(.imperativ),
        QuizPoolEntry(.perfektIndikativ),
        QuizPoolEntry(.perfektpartizip),
        QuizPoolEntry(.präteritumIndikativ, verbs: .seinHabenModals)
      ]
    case .intermediate:
      return [
        QuizPoolEntry(.präsensIndikativ),
        QuizPoolEntry(.imperativ),
        QuizPoolEntry(.perfektIndikativ),
        QuizPoolEntry(.perfektpartizip),
        QuizPoolEntry(.präteritumIndikativ),
        QuizPoolEntry(.plusquamperfektIndikativ),
        QuizPoolEntry(.futurKonjunktivII),
        QuizPoolEntry(.präteritumKonjunktivII, verbs: .seinHabenWerdenModals),
        QuizPoolEntry(.plusquamperfektKonjunktivII),
        QuizPoolEntry(.futurIndikativ)
      ]
    case .advanced:
      return [
        QuizPoolEntry(.präsensIndikativ),
        QuizPoolEntry(.imperativ),
        QuizPoolEntry(.perfektIndikativ),
        QuizPoolEntry(.perfektpartizip),
        QuizPoolEntry(.präteritumIndikativ),
        QuizPoolEntry(.plusquamperfektIndikativ),
        QuizPoolEntry(.futurKonjunktivII),
        // A weak verb's Präteritum Konjunktiv II (machte) repeats its Präteritum Indikativ, so
        // asking it would teach nothing, as Josh decided on 2026-11-13.
        QuizPoolEntry(.präteritumKonjunktivII, verbs: .strongMixedSeinHabenWerdenModals),
        QuizPoolEntry(.plusquamperfektKonjunktivII),
        QuizPoolEntry(.futurIndikativ),
        QuizPoolEntry(.präsensKonjunktivI),
        QuizPoolEntry(.perfektKonjunktivI),
        QuizPoolEntry(.futurKonjunktivI),
        QuizPoolEntry(.präsenspartizip)
      ]
    }
  }
}

/// One kind of question a level asks: a table's cells, the verbs that may be asked them, and how
/// often the kind is drawn.
struct QuizPoolEntry: Equatable {
  let table: ConjugationTable
  let cells: [Conjugationgroup]
  let verbs: QuizVerbs
  /// A kind the learner chose in a custom quiz. Where none of the quiz's verbs is one `verbs`
  /// admits, every verb is asked it instead, since the learner asked for it: a chosen Präteritum
  /// Konjunktiv II over weak verbs alone asks machte rather than nothing. A level's own kind is
  /// never chosen, so a custom quiz of verbs alone keeps the level's restrictions.
  private(set) var isChosen = false

  init(_ table: ConjugationTable, persons: [PersonNumber]? = nil, verbs: QuizVerbs = .all) {
    self.table = table
    cells = table.cells.filter { cell in
      guard let persons, let personNumber = cell.personNumber else {
        return true
      }
      return persons.contains(personNumber)
    }
    self.verbs = verbs
  }

  func chosen() -> QuizPoolEntry {
    var entry = self
    entry.isChosen = true
    return entry
  }

  // Josh chose these on 2026-11-13. Each kind is weighted as a whole, whatever its number of
  // cells, so a participle's one cell gets the least weight. The three Futurs are light because
  // only their auxiliary varies. The weights never change with what the learner has done,
  // since Josh rejected adapting the quiz to the conjugationgroups opened.
  var weight: Int {
    switch table {
    case .perfektIndikativ, .präsensIndikativ:
      return 3
    case .futurIndikativ, .futurKonjunktivI, .futurKonjunktivII, .perfektpartizip, .präsenspartizip:
      return 1
    case .imperativ, .perfektKonjunktivI, .plusquamperfektIndikativ, .plusquamperfektKonjunktivII, .präsensKonjunktivI, .präteritumIndikativ, .präteritumKonjunktivII:
      return 2
    }
  }

  var isParticiple: Bool {
    cells.count == 1 && cells.first?.personNumber == nil
  }
}

/// Which verbs a kind of question may be asked of.
enum QuizVerbs: Hashable {
  case all
  case seinHabenModals
  case seinHabenWerdenModals
  case strongMixedSeinHabenWerdenModals

  func admits(_ verb: Verb, reading: Reading) -> Bool {
    switch self {
    case .all:
      return true
    case .seinHabenModals:
      return Self.seinHaben.contains(verb.infinitiv) || VerbCollection.modalInfinitives.contains(verb.infinitiv)
    case .seinHabenWerdenModals:
      return verb.infinitiv == "werden" || Self.seinHabenModals.admits(verb, reading: reading)
    case .strongMixedSeinHabenWerdenModals:
      switch reading.family {
      case .mixed, .strong:
        return true
      case .ieren, .weak:
        return Self.seinHabenWerdenModals.admits(verb, reading: reading)
      }
    }
  }

  private static let seinHaben: Set<String> = ["haben", "sein"]
}
