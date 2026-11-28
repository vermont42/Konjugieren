// Copyright © 2026 Josh Adams. All rights reserved.

enum Conjugator {
  /// A rule of the endings that the quiz's diagnosis switches off to build what a learner who
  /// does not know it would write. Every other caller leaves both on.
  enum EndingRule {
    /// arbeitest, gearbeitet, atmet: an e before a consonant ending, after the stems that
    /// `needsEpentheticE` names.
    case epentheticE

    /// du reist, du heißt: du's -st is only -t after a stem in s, ß, x, or z.
    case sibilantSecondSingular
  }

  static func conjugateUnsafely(infinitiv: String, conjugationgroup: Conjugationgroup) -> String {
    let result = conjugate(infinitiv: infinitiv, conjugationgroup: conjugationgroup)
    switch result {
    case .success(let conjugation):
      return conjugation
    case .failure(let error):
      Current.fatalError.fatalError("Conjugation of \(infinitiv) for conjugationgroup \(conjugationgroup) resulted in error \(error).")
      return ""
    }
  }

  // The `auxiliary` parameter exists so that regional variation can be expressed without
  // making this type region-aware. Conjugator is the oracle the classify-and-verify pipeline
  // compares against Wiktionary, and every ConjugatorTests expectation is written in the
  // German standard, so its output must never depend on a user setting. Callers that want a
  // regional reading pass the auxiliary explicitly; see RegionalConjugator.
  //
  // `readingIndex` selects among a verb's readings, which may differ in auxiliary, family,
  // and prefix all at once: hängen inflects strong when intransitive and weak when
  // transitive. It defaults to the primary reading, so existing call sites are unaffected.
  //
  // `clause` defaults to the subordinate clause, which joins a separable prefix to its verb
  // (ankommt), because the joined conjugation is one word: Wiktionary's tables list it, the
  // pipelines in corpus/ map it back to its infinitive, and every ConjugatorTests expectation
  // was written against it. What the learner sees is the main clause, so RegionalConjugator
  // defaults the other way.
  static func conjugate(
    infinitiv: String,
    conjugationgroup: Conjugationgroup,
    auxiliary: Auxiliary? = nil,
    readingIndex: Int = 0,
    clause: Clause = .subordinate
  ) -> Result<String, ConjugatorError> {
    guard infinitiv.count >= Verb.minVerbLength else {
      return .failure(.verbTooShort)
    }

    guard Verb.endingIsValid(infinitiv: infinitiv) else {
      return .failure(.infinitivEndingInvalid)
    }

    guard let verb = Verb.verbs[infinitiv] else {
      return .failure(.verbNotRecognized)
    }

    guard verb.readings.indices.contains(readingIndex) else {
      return .failure(.readingNotRecognized)
    }
    return conjugate(reading: verb.readings[readingIndex], conjugationgroup: conjugationgroup, auxiliary: auxiliary, clause: clause)
  }

  /// Conjugates a reading that need not be one in the corpus. The quiz's diagnosis of a wrong
  /// answer conjugates a strong verb's reading as if it were weak, to recognize gehte as what
  /// a learner who treats gehen as weak would write. Callers with a real verb use the
  /// infinitive-keyed overload above, which validates it. `omitting` builds the conjugation
  /// without one rule of the endings, which only the diagnosis wants: arbeitst, reisst.
  static func conjugate(
    reading: Reading,
    conjugationgroup: Conjugationgroup,
    auxiliary: Auxiliary? = nil,
    clause: Clause = .subordinate,
    omitting omittedRule: EndingRule? = nil
  ) -> Result<String, ConjugatorError> {
    switch conjugationgroup {
    case .präsensIndikativ, .präsensKonjunktivI, .präteritumIndikativ, .präteritumKonjunktivII:
      return conjugateSimpleTense(reading: reading, conjugationgroup: conjugationgroup, omitting: omittedRule).map { conjugation in
        switch clause {
        case .main:
          return withSeparablePrefix(reading: reading, form: conjugation)
        case .subordinate:
          return conjugation
        }
      }

    case .perfektpartizip:
      let (newStamm, isFullOverride) = applyAblaut(stamm: reading.stamm, reading: reading, conjugationgroup: conjugationgroup)
      if isFullOverride {
        return .success(newStamm)
      }
      let rawEnding = conjugationgroup.ending(family: reading.family)
      let adjustedEnding = adjustPerfektpartizipEnding(stamm: newStamm, ending: rawEnding, family: reading.family, omitting: omittedRule)
      switch reading.family {
      case .strong, .mixed, .weak:
        return .success(perfektpartizipWithGeAndPrefix(reading: reading, stamm: newStamm, ending: adjustedEnding))
      case .ieren:
        return .success(newStamm + adjustedEnding)
      }

    case .präsenspartizip:
      return .success(reading.stamm + (hasSyllabicStamm(reading: reading) ? "nd" : "end"))

    case .imperativ(let personNumber):
      return conjugateImperativ(reading: reading, personNumber: personNumber, omitting: omittedRule)

    case .perfektIndikativ(let personNumber):
      return conjugateCompoundTense(reading: reading, auxiliaryInfinitiv: (auxiliary ?? reading.auxiliary).verb, auxiliaryGroup: .präsensIndikativ(personNumber), omitting: omittedRule)

    case .perfektKonjunktivI(let personNumber):
      return conjugateCompoundTense(reading: reading, auxiliaryInfinitiv: (auxiliary ?? reading.auxiliary).verb, auxiliaryGroup: .präsensKonjunktivI(personNumber), omitting: omittedRule)

    case .plusquamperfektIndikativ(let personNumber):
      return conjugateCompoundTense(reading: reading, auxiliaryInfinitiv: (auxiliary ?? reading.auxiliary).verb, auxiliaryGroup: .präteritumIndikativ(personNumber), omitting: omittedRule)

    case .plusquamperfektKonjunktivII(let personNumber):
      return conjugateCompoundTense(reading: reading, auxiliaryInfinitiv: (auxiliary ?? reading.auxiliary).verb, auxiliaryGroup: .präteritumKonjunktivII(personNumber), omitting: omittedRule)

    case .futurIndikativ(let personNumber):
      return conjugateCompoundTense(reading: reading, auxiliaryInfinitiv: "werden", auxiliaryGroup: .präsensIndikativ(personNumber), useInfinitivAsSecondPart: true)

    case .futurKonjunktivI(let personNumber):
      return conjugateCompoundTense(reading: reading, auxiliaryInfinitiv: "werden", auxiliaryGroup: .präsensKonjunktivI(personNumber), useInfinitivAsSecondPart: true)

    case .futurKonjunktivII(let personNumber):
      return conjugateCompoundTense(reading: reading, auxiliaryInfinitiv: "werden", auxiliaryGroup: .präteritumKonjunktivII(personNumber), useInfinitivAsSecondPart: true)
    }
  }

  private static func conjugateSimpleTense(reading: Reading, conjugationgroup: Conjugationgroup, omitting omittedRule: EndingRule?) -> Result<String, ConjugatorError> {
    let (newStamm, isFullOverride) = applyAblaut(stamm: reading.stamm, reading: reading, conjugationgroup: conjugationgroup)
    if isFullOverride {
      return .success(newStamm)
    }
    let rawEnding = conjugationgroup.ending(family: reading.family)
    let adjustedEnding = adjustEndingForPhonology(
      stamm: newStamm,
      ending: rawEnding,
      reading: reading,
      conjugationgroup: conjugationgroup,
      stammIsAblauted: newStamm != reading.stamm,
      omitting: omittedRule
    )
    return .success(newStamm + adjustedEnding)
  }

  private static func conjugateCompoundTense(
    reading: Reading,
    auxiliaryInfinitiv: String,
    auxiliaryGroup: Conjugationgroup,
    useInfinitivAsSecondPart: Bool = false,
    omitting omittedRule: EndingRule? = nil
  ) -> Result<String, ConjugatorError> {
    let auxiliaryResult = conjugate(infinitiv: auxiliaryInfinitiv, conjugationgroup: auxiliaryGroup)

    let secondPartResult: Result<String, ConjugatorError>
    if useInfinitivAsSecondPart {
      secondPartResult = .success(reading.infinitiv)
    } else {
      // The participle must come from the same reading as the auxiliary, since a verb
      // whose readings differ in family also differs in participle: hängen is gehangen
      // intransitive but gehängt transitive.
      secondPartResult = conjugate(reading: reading, conjugationgroup: .perfektpartizip, omitting: omittedRule)
    }

    switch (auxiliaryResult, secondPartResult) {
    case (.success(let auxiliary), .success(let secondPart)):
      return .success(auxiliary + " " + secondPart)
    default:
      return .failure(.conjugationFailed)
    }
  }

  private static func conjugateImperativ(reading: Reading, personNumber: PersonNumber, omitting omittedRule: EndingRule?) -> Result<String, ConjugatorError> {
    let stamm = reading.stamm

    switch personNumber {
    case .secondSingular:
      let (newStamm, isFullOverride) = applyAblaut(stamm: stamm, reading: reading, conjugationgroup: .imperativ(.secondSingular))
      if isFullOverride {
        return .success(withSeparablePrefix(reading: reading, form: newStamm))
      }

      let imperativStamm = newStamm != stamm ? newStamm : applyEToIStemChange(stamm: stamm, reading: reading)

      // A strong verb that changes its stem here keeps the bare imperative (gilt, sieh,
      // nimm) while an unchanged stem takes the epenthetic -e: arbeite, atme, finde.
      let needsE = imperativStamm == stamm && needsEpentheticE(stamm: imperativStamm, omitting: omittedRule)
      let form = needsE ? imperativStamm + "e" : imperativStamm
      return .success(withSeparablePrefix(reading: reading, form: form))

    case .secondPlural:
      let (newStamm, isFullOverride) = applyAblaut(stamm: stamm, reading: reading, conjugationgroup: .imperativ(.secondPlural))
      if isFullOverride {
        return .success(withSeparablePrefix(reading: reading, form: newStamm))
      }
      let ending = needsEpentheticE(stamm: newStamm, omitting: omittedRule) ? "et" : "t"
      return .success(withSeparablePrefix(reading: reading, form: newStamm + ending))

    case .firstPlural, .thirdPlural:
      let pronoun = personNumber == .firstPlural ? "wir" : "Sie"
      let (newStamm, isFullOverride) = applyAblaut(stamm: stamm, reading: reading, conjugationgroup: .imperativ(personNumber))
      if isFullOverride {
        return .success(withSeparablePrefixAndPronoun(reading: reading, form: newStamm, pronoun: pronoun))
      }
      let (konjStamm, konjOverride) = applyAblaut(stamm: stamm, reading: reading, conjugationgroup: .präsensKonjunktivI(personNumber))
      let form = konjOverride ? konjStamm : konjStamm + pluralEnding(reading: reading)
      return .success(withSeparablePrefixAndPronoun(reading: reading, form: form, pronoun: pronoun))

    case .firstSingular, .thirdSingular:
      return .failure(.personNumberNotSupported)
    }
  }

  private static func applyEToIStemChange(stamm: String, reading: Reading) -> String {
    switch reading.family {
    case .strong(ablautGroup: let ablautKey, ablautStartIndex: let ablautStartIndex, ablautEndIndex: let ablautEndIndex),
    .mixed(ablautGroup: let ablautKey, ablautStartIndex: let ablautStartIndex, ablautEndIndex: let ablautEndIndex):
      if
        let ablautGroup = AblautGroup.ablautGroups[ablautKey],
        let ablaut = ablautGroup.ablauts[.präsensIndikativ(.secondSingular)] {
        if ablaut.hasSuffix("*") {
          return stamm
        }

        let startIndex = stamm.index(stamm.startIndex, offsetBy: ablautStartIndex)
        let endIndex = stamm.index(stamm.startIndex, offsetBy: ablautEndIndex)
        let originalRegion = String(stamm[startIndex ..< endIndex])

        if originalRegion.hasPrefix("e") && ablaut.lowercased().hasPrefix("i") {
          var result = stamm
          result.replaceSubrange(startIndex ..< endIndex, with: ablaut)
          return result
        }
      }
      return stamm
    case .weak, .ieren:
      return stamm
    }
  }

  /// A main clause's word order: stand auf from aufstand. Region-free, like everything here, so a
  /// caller splits before it respells, since Swiss ss would move the cut.
  static func withSeparablePrefix(reading: Reading, form: String) -> String {
    let run = reading.prefixes.separableRun
    guard !run.isEmpty else {
      return form
    }
    return String(form.dropFirst(run.count)) + " " + run
  }

  private static func withSeparablePrefixAndPronoun(reading: Reading, form: String, pronoun: String) -> String {
    let run = reading.prefixes.separableRun
    guard !run.isEmpty else {
      return form + " " + pronoun
    }
    return String(form.dropFirst(run.count)) + " " + pronoun + " " + run
  }

  private static func applyAblaut(stamm: String, reading: Reading, conjugationgroup: Conjugationgroup) -> (stamm: String, isFullOverride: Bool) {
    switch reading.family {
    case .strong(ablautGroup: let ablautKey, ablautStartIndex: let ablautStartIndex, ablautEndIndex: let ablautEndIndex),
    .mixed(ablautGroup: let ablautKey, ablautStartIndex: let ablautStartIndex, ablautEndIndex: let ablautEndIndex):
      if
        let ablautGroup = AblautGroup.ablautGroups[ablautKey],
        let ablaut = ablautGroup.ablauts[conjugationgroup] {
        if ablaut.hasSuffix("*") {
          // An override spells out the base verb's whole conjugation, so a derivative's
          // prefixes go back in front of it: be + darf. A participle override already carries
          // its ge-, which an inseparable prefix must take back out: ver + tan, not ver + getan.
          let prefixHead = String(stamm.prefix(reading.prefixes.totalLength))
          var overrideValue = String(ablaut.dropLast())
          if conjugationgroup == .perfektpartizip && !reading.prefixes.takesGe && overrideValue.hasPrefix("ge") {
            overrideValue = String(overrideValue.dropFirst(2))
          }
          return (prefixHead + overrideValue, true)
        }

        var result = stamm
        let startIndex = result.index(result.startIndex, offsetBy: ablautStartIndex)
        let endIndex = result.index(result.startIndex, offsetBy: ablautEndIndex)
        result.replaceSubrange(startIndex ..< endIndex, with: ablaut)
        return (result, false)
      }
      return (stamm, false)
    case .weak, .ieren:
      return (stamm, false)
    }
  }

  // The ge- of the Perfektpartizip sits immediately before the base stem, behind every
  // prefix, and appears only when the prefix closest to that stem is separable or absent.
  // That is why an+ge*hören gives angehört while ab+bauen gives abgebaut: both open with a
  // separable prefix, but only the first has an inseparable one against the stem.
  private static func perfektpartizipWithGeAndPrefix(reading: Reading, stamm: String, ending: String) -> String {
    let prefixes = reading.prefixes
    let head = String(stamm.prefix(prefixes.totalLength))
    let base = String(stamm.dropFirst(prefixes.totalLength))
    return head + (prefixes.takesGe ? "ge" : "") + base + ending
  }

  // A stem already ending in -e absorbs an ending-initial e, because German does not write
  // that ee across the boundary: schrie + en is schrien, schrie + est is schriest, and
  // schrie + e is schrie, which makes the Konjunktiv II singular identical to the
  // Präteritum. The doubled spellings were correct until the 1996 reform, which is why older
  // sources disagree; the corpus in corpus/ is mostly pre-reform and writes schrieen for the
  // plain indicative plural.
  //
  // The test is on the stem rather than the infinitive, unlike hasSyllabicStamm above,
  // because the e appears only after ablaut: schreien's Präsens stem is schrei and takes the
  // full ending (wir schreien), while its Präteritum stem is schrie (wir schrien). It is
  // lowercased because an ablauted stem carries its replacement in uppercase, so the stem
  // here reads schrIE and a case-sensitive test would silently never fire.
  //
  // The rule is general rather than a schreien special case, though schrie and spie are the
  // only stems it reaches today: a weak verb shows it too, in ich knie rather than kniee.
  private static func absorbingLeadingE(stamm: String, ending: String) -> String? {
    guard ending.hasPrefix("e"), stamm.lowercased().hasSuffix("e") else {
      return nil
    }
    return String(ending.dropFirst())
  }

  private static func adjustPerfektpartizipEnding(stamm: String, ending: String, family: Family, omitting omittedRule: EndingRule?) -> String {
    if let absorbed = absorbingLeadingE(stamm: stamm, ending: ending) {
      return absorbed
    }
    guard ending == "t", needsEpentheticE(stamm: stamm, omitting: omittedRule) else {
      return ending
    }
    switch family {
    case .weak, .ieren:
      return "et"
    // gesandt, gewandt, gebrannt: the mixed participle attaches -t to the ablauted
    // stem directly, exactly as its Präteritum attaches -te.
    case .mixed, .strong:
      return ending
    }
  }

  private static let vowels: Set<Character> = ["a", "e", "i", "o", "u", "ä", "ö", "ü"]

  private static func needsEpentheticE(stamm: String, omitting omittedRule: EndingRule?) -> Bool {
    omittedRule != .epentheticE && needsEpentheticE(stamm: stamm)
  }

  private static func needsEpentheticE(stamm: String) -> Bool {
    let characters = Array(stamm.lowercased())
    guard let last = characters.last else {
      return false
    }

    if ["t", "d"].contains(last) {
      return true
    }

    guard ["m", "n"].contains(last), characters.count >= 2 else {
      return false
    }

    let penultimate = characters[characters.count - 2]
    if ["l", "r", "m", "n"].contains(penultimate) || vowels.contains(penultimate) {
      return false
    }

    // A silent Dehnungs-h lengthens the vowel before it rather than closing the
    // syllable, so ahnen and wohnen behave like vowel stems and take no -e. The h of
    // rechnen and zeichnen is half of ch, a real cluster, and does take one.
    if penultimate == "h" {
      let beforeH = characters.count >= 3 ? characters[characters.count - 3] : " "
      return !vowels.contains(beforeH)
    }

    return true
  }

  // An -ern or -eln stem ends in a syllabic er/el that already supplies the e, so its
  // plural ending reduces to -n and its Präsenspartizip to -nd: wir ändern, ändernd.
  // The test is on the infinitive rather than the stem because verheeren's stem also
  // ends in er, and because tun and sein end in -n without the syllable: wir taten.
  private static func hasSyllabicStamm(reading: Reading) -> Bool {
    reading.infinitiv.hasSuffix("ern") || reading.infinitiv.hasSuffix("eln")
  }

  private static func pluralEnding(reading: Reading) -> String {
    hasSyllabicStamm(reading: reading) ? "n" : "en"
  }

  private static func adjustEndingForPhonology(
    stamm: String,
    ending: String,
    reading: Reading,
    conjugationgroup: Conjugationgroup,
    stammIsAblauted: Bool,
    omitting omittedRule: EndingRule?
  ) -> String {
    if let absorbed = absorbingLeadingE(stamm: stamm, ending: ending) {
      return absorbed
    }

    if ending == "en" {
      return pluralEnding(reading: reading)
    }

    let lastChar = stamm.last.map { String($0).lowercased() } ?? ""

    if ending == "st", ["s", "ß", "x", "z"].contains(lastChar), omittedRule != .sibilantSecondSingular {
      return "t"
    }

    // The endingless Präsens 3s survives only in strong verbs that change their stem
    // there: er hält, er tritt. An unablauted stem takes the ordinary ending, and a
    // t-final one takes the epenthetic -e below: ihr haltet, er findet.
    if case .präsensIndikativ = conjugationgroup, ending == "t", lastChar == "t", stammIsAblauted, case .strong = reading.family {
      return ""
    }

    guard needsEpentheticE(stamm: stamm, omitting: omittedRule) else {
      return ending
    }

    switch reading.family {
    case .weak, .ieren:
      switch conjugationgroup {
      case .präteritumIndikativ, .präteritumKonjunktivII:
        if ["te", "test", "ten", "tet"].contains(ending) {
          return "e" + ending
        }
      case .präsensIndikativ(let personNumber):
        if personNumber == .secondSingular && ending == "st" {
          return "est"
        }
        if [.thirdSingular, .secondPlural].contains(personNumber) && ending == "t" {
          return "et"
        }
      default:
        break
      }
    case .strong:
      let applies: Bool
      switch conjugationgroup {
      case .präsensIndikativ:
        applies = !stammIsAblauted
      case .präteritumIndikativ:
        applies = true
      default:
        applies = false
      }
      if applies {
        if ending == "st" {
          return "est"
        }
        if ending == "t" {
          return "et"
        }
      }
    case .mixed:
      // du sendest but sandte: the mixed Präteritum attaches -te to the ablauted stem
      // directly, so only the Präsens takes an epenthetic -e.
      if case .präsensIndikativ = conjugationgroup, !stammIsAblauted {
        if ending == "st" {
          return "est"
        }
        if ending == "t" {
          return "et"
        }
      }
    }

    return ending
  }
}
