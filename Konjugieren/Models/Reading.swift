// Copyright © 2026 Josh Adams. All rights reserved.

/// One sense of a verb, together with everything that inflects with that sense.
///
/// German verbs frequently differ across readings in more than the auxiliary: *schmelzen*
/// takes sein when something becomes liquid and haben when someone makes it so; *hängen*
/// additionally inflects strong in the first reading and weak in the second; *übersetzen*
/// differs in prefix separability. The unit that varies is therefore the reading, not the
/// auxiliary, and a verb owns an ordered list of them. See `plans/dual_auxiliary.md`.
///
/// Variation by *which codified standard is in force* is deliberately not modeled here; two
/// readings differing only in an auxiliary would tell every user both forms are available to
/// them, which is false under any one standard. That is `auxiliaryIsRegional`.
struct Reading: Hashable {
  /// Marker-free, and always equal to the parent verb's key. A reading may respell `in`
  /// to change prefix separability or the ablaut region, but never to name a different verb.
  let infinitiv: String
  let translation: String
  let family: Family
  let auxiliary: Auxiliary

  /// Ordered outermost to innermost: *an+ge\*hören* is `[.separable("an"), .inseparable("ge")]`.
  let prefixes: [Prefix]

  /// True for the handful of verbs whose Perfekt auxiliary depends on which codified standard
  /// is in force rather than on what the verb means: stehen, sitzen, liegen take haben in the
  /// German standard and sein in the Austrian and Swiss standards.
  let auxiliaryIsRegional: Bool

  /// The cells German lacks for this reading. Nil for nearly every reading.
  let defect: DefectiveCells?

  init(
    infinitiv: String,
    translation: String,
    family: Family,
    auxiliary: Auxiliary,
    prefixes: [Prefix],
    auxiliaryIsRegional: Bool,
    defect: DefectiveCells? = nil
  ) {
    self.infinitiv = infinitiv
    self.translation = translation
    self.family = family
    self.auxiliary = auxiliary
    self.prefixes = prefixes
    self.auxiliaryIsRegional = auxiliaryIsRegional
    self.defect = defect
  }

  /// Whether German has this cell of this reading. The conjugator builds every cell, and the verb
  /// page shows every one, but the quiz asks only the cells this admits (Josh, 2026-11-27).
  func has(_ cell: Conjugationgroup) -> Bool {
    !(defect?.lacks(cell) ?? false)
  }

  var stamm: String {
    if infinitiv.hasSuffix("en") {
      return String(infinitiv.dropLast(2))
    } else {
      return String(infinitiv.dropLast())
    }
  }

  var ablautGroup: String? {
    switch family {
    case .strong(let group, _, _), .mixed(let group, _, _):
      return group
    case .weak, .ieren:
      return nil
    }
  }

  /// The outermost prefix, which is the one the browse screens group and label by.
  var prefix: Prefix {
    prefixes.first ?? .none
  }

  /// anzufangen, in lowercase. The zu-infinitive is one word only when a separable prefix wraps
  /// the zu, so this is nil for "zu vermeiden", whose second word the infinitive already is.
  var zuInfinitive: String? {
    let run = prefixes.separableRun
    guard !run.isEmpty else {
      return nil
    }
    return (run + "zu" + infinitiv.dropFirst(run.count)).lowercased()
  }
}

/// The cells a reading lacks, as `lk` marks them in `Verbs.xml`.
enum DefectiveCells: String, CaseIterable {
  /// The modal verbs. Wollen is among them, though wolle survives in elevated German (Josh,
  /// 2026-11-27).
  case imperativ = "i"
  /// A reading whose subject is never the speaker or the one addressed, such as regnen's: no
  /// first or second person, and so no Imperativ, Sie's included.
  case impersonal = "p"

  func lacks(_ cell: Conjugationgroup) -> Bool {
    switch self {
    case .imperativ:
      return cell.isImperativ
    case .impersonal:
      if cell.isImperativ {
        return true
      }
      guard let personNumber = cell.personNumber else {
        return false
      }
      return personNumber != .thirdSingular && personNumber != .thirdPlural
    }
  }
}

extension [Prefix] {
  /// The characters every prefix contributes to the front of the stem, so that the bare
  /// base can be recovered by dropping them.
  var totalLength: Int {
    reduce(0) { total, prefix in
      switch prefix {
      case .separable(let value), .inseparable(let value):
        return total + value.count
      case .none:
        return total
      }
    }
  }

  /// The leading run of separable prefixes, which is what detaches in the Imperativ:
  /// *nach+voll\*ziehen* yields "nach", giving *vollzieht nach*. A separable prefix sitting
  /// inside an inseparable one does not detach, so the run stops at the first inseparable.
  var separableRun: String {
    var run = ""
    for prefix in self {
      guard case .separable(let value) = prefix else {
        break
      }
      run += value
    }
    return run
  }

  /// Whether the Perfektpartizip infixes *ge-*.
  ///
  /// The rule is positional rather than a count: *ge-* sits immediately before the base
  /// stem, and appears only when the prefix closest to that stem is separable or absent.
  /// So *ab+bauen* keeps it (*abgebaut*) and *an+ge\*hören* suppresses it (*angehört*),
  /// even though both begin with a separable prefix.
  var takesGe: Bool {
    // Unwrapped before the switch because Prefix has a case named `none`, which a switch
    // over the Optional `last` would silently bind to Optional.none instead.
    guard let innermost = last else {
      return true
    }
    switch innermost {
    case .inseparable:
      return false
    case .separable, .none:
      return true
    }
  }
}
