// Copyright © 2026 Josh Adams. All rights reserved.

#if DEBUG
import Foundation

/// Fixed questions for trying the quiz by hand and for the App Store screenshots, chosen by the
/// `KONJUGIEREN_QUIZ_FIXTURE` default, as `docs/screenshot_playbook.md` describes. Each fixture's
/// comment lists the answers worth typing.
extension Quiz {
  /// The fixture's questions, or nil when none is set or the scope is not the fixture's. Never
  /// under unit tests, whose draws must be the scope's own whatever the simulator's defaults hold.
  func fixtureQuestions() -> [QuizItem]? {
    guard !World.isRunningUnitTests else {
      return nil
    }
    switch UserDefaults.standard.string(forKey: "KONJUGIEREN_QUIZ_FIXTURE") {
    case "screenshot":
      let items = Array(generateScreenshotFixture().prefix(scope.questionCount))
      exportFixtureAnswers(items)
      return items
    case "grading":
      return generateGradingFixture()
    case "frames":
      return generateFramesFixture()
    case "corrections":
      return generateCorrectionsFixture()
    case "slips":
      return generateSlipsFixture()
    case "diagnoses":
      return generateDiagnosesFixture()
    case "essentials" where scope.ablautPractice == nil && scope.isVerbEssentials:
      return generateVerbEssentialsFixture()
    case "recognition" where scope.isRecognition:
      return generateRecognitionFixture()
    case "sentences" where scope.isSentences:
      return generateSentencesFixture()
    case "choices" where scope.mixesChoiceQuestions:
      return generateChoicesFixture()
    default:
      return nil
    }
  }

  // Prompts for Name the Conjugation, each offered every table,
  // several with more than one right answer: käme (ich or er), fuhr (either reading of fahren),
  // kam an (ankommen, not kommen), weiß (wissen's ich or er, or weißen's du Imperativ), machte
  // (the Präteritum or the Konjunktiv II), ist gegangen, gesungen (no person), kommen (the
  // Präsens or the Konjunktiv I, wir or sie), seien Sie, and hättest gehabt. Answers worth
  // trying: komen with the right cell (check the infinitive), kommen · Präteritum Indikativ · ich
  // for käme (check the conjugationgroup), fahren · Präteritum Indikativ · du for fuhr (check
  // the person), kommen · Präteritum Indikativ · ich for kam an (check the infinitive: kam alone
  // is kommen's, but kam an is ankommen's), and gehen · Perfektpartizip for fuhr (nothing right,
  // so the correction at once).
  private func generateRecognitionFixture() -> [QuizItem] {
    let plan: [(infinitiv: String, group: Conjugationgroup)] = [
      ("kommen", .präteritumKonjunktivII(.firstSingular)),
      ("fahren", .präteritumIndikativ(.thirdSingular)),
      ("ankommen", .präteritumIndikativ(.firstSingular)),
      ("wissen", .präsensIndikativ(.firstSingular)),
      ("machen", .präteritumIndikativ(.thirdSingular)),
      ("gehen", .perfektIndikativ(.thirdSingular)),
      ("singen", .perfektpartizip),
      ("kommen", .präsensIndikativ(.firstPlural)),
      ("sein", .imperativ(.thirdPlural)),
      ("haben", .plusquamperfektKonjunktivII(.secondSingular))
    ]
    let tables = RecognitionQuestion.tables(for: QuizLevel.advanced.pool)
    return plan.map { spec in
      guard let verb = Verb.verbs[spec.infinitiv] else {
        preconditionFailure("Quiz fixture references missing verb: \(spec.infinitiv)")
      }
      return makeRecognitionItem(verb: verb, conjugationgroup: spec.group, readingIndex: 0, tables: tables)
    }
  }

  // Gap sentences, one per kind of frame, drafts included, with
  // answers worth trying: one blank (kommst), the Perfekt's two (sind / gegangen), a separable
  // verb's two in a main clause (fängt / an) and its one after weil (anfängt, where "fängt an" is
  // wrong), the Sie Imperativ with Sie given (Nehmen), the du Imperativ (Komm), a Präteritum
  // (war), a würde (würde / kommen), and a Konjunktiv I in reported speech (habe).
  private func generateSentencesFixture() -> [QuizItem] {
    let ids = [
      "kommen.praesens.1",
      "gehen.perfekt.1",
      "anfangen.praesens.1",
      "anfangen.praesens.2",
      "nehmen.imperativ.1",
      "kommen.imperativ.1",
      "sein.praeteritum.1",
      "kommen.futur_konjunktiv_ii.1",
      "haben.konjunktiv_i.1",
      "machen.perfekt.1"
    ]
    return ids.map { id in
      guard let sentence = GapSentences.all.first(where: { $0.id == id }), let item = makeSentenceItem(sentence) else {
        preconditionFailure("Quiz fixture references missing sentence: \(id)")
      }
      return item
    }
  }

  // A default round of choice questions, one per reason and drafts included, the right sentence
  // first and second by turns, at whatever level is set.
  private func generateChoicesFixture() -> [QuizItem] {
    let ids = [
      "machen.perfekt.1",
      "sein.praeteritum.1",
      "rufen.erzaehlung.1",
      "kaufen.wuerde.1",
      "können.konjunktiv_ii.1",
      "fahren.zukunft.1",
      "regnen.futur.1",
      "sein.konjunktiv_i.1",
      "kommen.indikativ.1",
      "sein.futur.1"
    ]
    return ids.enumerated().map { index, id in
      guard let question = ChoiceQuestions.all.first(where: { $0.id == id }), let item = makeChoiceItem(ChoicePrompt(question: question, rightIndex: index % 2)) else {
        preconditionFailure("Quiz fixture references missing choice: \(id)")
      }
      return item
    }
  }

  private func generateScreenshotFixture() -> [QuizItem] {
    let plan: [(infinitiv: String, group: Conjugationgroup)] = [
      ("machen", .präsensIndikativ(.firstSingular)),
      ("haben", .präsensIndikativ(.thirdSingular)),
      ("sein", .perfektIndikativ(.firstSingular)),
      ("werden", .futurIndikativ(.thirdSingular)),
      ("gehen", .perfektpartizip),
      ("kommen", .perfektpartizip),
      ("lesen", .präsenspartizip),
      ("sprechen", .präsensIndikativ(.secondSingular)),
      ("singen", .präteritumIndikativ(.firstSingular)),
      ("denken", .präteritumIndikativ(.firstSingular)),
      ("sehen", .präsensIndikativ(.thirdSingular)),
      ("essen", .perfektIndikativ(.firstSingular)),
      ("trinken", .präteritumIndikativ(.firstSingular)),
      ("fahren", .präsensIndikativ(.thirdSingular)),
      ("laufen", .präsensIndikativ(.thirdSingular)),
      ("geben", .präsensIndikativ(.firstSingular)),
      ("nehmen", .präsensIndikativ(.firstSingular)),
      ("finden", .perfektIndikativ(.thirdSingular)),
      ("helfen", .imperativ(.secondSingular)),
      ("geben", .imperativ(.secondSingular)),
      ("studieren", .perfektIndikativ(.firstSingular)),
      ("verstehen", .präsensIndikativ(.firstSingular)),
      ("bringen", .präteritumIndikativ(.firstSingular)),
      ("wissen", .präsensIndikativ(.firstSingular)),
      ("können", .präsensIndikativ(.firstSingular)),
      ("müssen", .präsensIndikativ(.firstSingular)),
      ("wollen", .präsensIndikativ(.firstSingular)),
      ("schreiben", .präteritumIndikativ(.firstSingular)),
      ("bleiben", .perfektIndikativ(.thirdSingular)),
      ("ankommen", .präsensIndikativ(.thirdSingular))
    ]
    return plan.map { spec in
      guard let verb = Verb.verbs[spec.infinitiv] else {
        preconditionFailure("Screenshot fixture references missing verb: \(spec.infinitiv)")
      }
      return makeQuizItem(verb: verb, conjugationgroup: spec.group, readingIndex: 0)
    }
  }

  // Answers the grader accepts beside the conjugation shown, one per question, for trying by hand:
  // ihr habt ferngeguckt, uebernehme, stossen Sie um, stuende, sammle, verglich, gehe, kämst,
  // sandte, and erkennt an.
  private func generateGradingFixture() -> [QuizItem] {
    let plan: [(infinitiv: String, group: Conjugationgroup)] = [
      ("ferngucken", .perfektIndikativ(.secondPlural)),
      ("übernehmen", .präsensIndikativ(.firstSingular)),
      ("umstoßen", .imperativ(.thirdPlural)),
      ("stehen", .präteritumKonjunktivII(.firstSingular)),
      ("sammeln", .präsensIndikativ(.firstSingular)),
      ("vergleichen", .präteritumIndikativ(.firstSingular)),
      ("gehen", .imperativ(.secondSingular)),
      ("kommen", .präteritumKonjunktivII(.secondSingular)),
      ("senden", .präteritumIndikativ(.firstSingular)),
      ("anerkennen", .präsensIndikativ(.thirdSingular))
    ]
    return repeatedFixture(plan)
  }

  // One question per shape of answer frame, with its right answer: angekommen, ankommend, ich
  // stehe auf, sie (3p) kommen an, ihr seid angekommen, (du) komm an!, (ihr) geht!, steigen wir
  // nach!, stoßen Sie um!, and gehen Sie!
  private func generateFramesFixture() -> [QuizItem] {
    let plan: [(infinitiv: String, group: Conjugationgroup)] = [
      ("ankommen", .perfektpartizip),
      ("ankommen", .präsenspartizip),
      ("aufstehen", .präsensIndikativ(.firstSingular)),
      ("ankommen", .präsensIndikativ(.thirdPlural)),
      ("ankommen", .perfektIndikativ(.secondPlural)),
      ("ankommen", .imperativ(.secondSingular)),
      ("gehen", .imperativ(.secondPlural)),
      ("nachsteigen", .imperativ(.firstPlural)),
      ("umstoßen", .imperativ(.thirdPlural)),
      ("gehen", .imperativ(.thirdPlural))
    ]
    return repeatedFixture(plan)
  }

  // Questions to answer wrongly by hand, with a wrong answer for each that shows a kind of
  // marking: fahrt (a missing umlaut), komst (a missing letter),
  // ankomt (nearer the joined conjugation than kommt an), hat gemachen (a weak verb, which links
  // to its family), studirt (an -ieren verb), dachte (a mixed verb's wrong cell), gehne Sie (two
  // swapped letters), and singte (a strong verb made weak).
  private func generateCorrectionsFixture() -> [QuizItem] {
    let plan: [(infinitiv: String, group: Conjugationgroup)] = [
      ("fahren", .präsensIndikativ(.thirdSingular)),
      ("kommen", .präsensIndikativ(.secondSingular)),
      ("ankommen", .präsensIndikativ(.thirdSingular)),
      ("machen", .perfektIndikativ(.thirdSingular)),
      ("studieren", .präsensIndikativ(.thirdSingular)),
      ("denken", .präsensIndikativ(.firstSingular)),
      ("gehen", .imperativ(.thirdPlural)),
      ("singen", .präteritumIndikativ(.firstSingular))
    ]
    return repeatedFixture(plan)
  }

  // Answers to type by hand. Each slip below is offered one
  // more try: komst (a missing letter), sanf (a wrong letter), ubernehme (a missing umlaut,
  // which is not a digraph), and bin aufgestandn. fahrst is offered one too, as a weak
  // conjugation, not as a slip, since the umlaut is the lesson. Each of these goes straight to
  // the correction instead: weis (the ß is part of wissen's changed stem), sung for sang (the
  // changed vowel), kommt (er's cell, not du's), geb (under four letters), musstest (the
  // Präteritum Indikativ, not the Konjunktiv II), and fahrt for er fährt (a missing umlaut, but
  // also ihr fahrt).
  private func generateSlipsFixture() -> [QuizItem] {
    let plan: [(infinitiv: String, group: Conjugationgroup)] = [
      ("fahren", .präsensIndikativ(.secondSingular)),
      ("kommen", .präsensIndikativ(.secondSingular)),
      ("wissen", .präsensIndikativ(.firstSingular)),
      ("singen", .präteritumIndikativ(.firstSingular)),
      ("übernehmen", .präsensIndikativ(.firstSingular)),
      ("aufstehen", .perfektIndikativ(.firstSingular)),
      ("kommen", .präsensIndikativ(.secondSingular)),
      ("geben", .imperativ(.secondSingular)),
      ("müssen", .präteritumKonjunktivII(.secondSingular)),
      ("fahren", .präsensIndikativ(.thirdSingular))
    ]
    return repeatedFixture(plan)
  }

  // One question per `AnswerDiagnosis` case, with the wrong answer that
  // shows it: hängte (hängen's other reading), aufsteh (the prefix at the end), gestanden auf
  // (the participle is one word), gegangen (the auxiliary missing), hat gegangen (the wrong
  // auxiliary), macht (no ge-), geverstanden (ge- on an inseparable verb), gestudiert (on an
  // -ieren verb), geaufstanden (ge- before the prefix), gehte (strong made weak), denkte (mixed
  // made weak), gehaut (a participle strong only in its ending), arbeitst (no epenthetic e),
  // reisst (du's -st after an s), könnte (a weak conjugation that is the Konjunktiv II, so named
  // as that cell), kommt (another person), and ging (another conjugationgroup). Each prompts one
  // more try; a second wrong answer shows the correction with the line again.
  private func generateDiagnosesFixture() -> [QuizItem] {
    let plan: [(infinitiv: String, group: Conjugationgroup, readingIndex: Int)] = [
      ("hängen", .präteritumIndikativ(.firstSingular), 0),
      ("aufstehen", .imperativ(.secondSingular), 0),
      ("aufstehen", .perfektpartizip, 0),
      ("gehen", .perfektIndikativ(.firstSingular), 0),
      ("gehen", .perfektIndikativ(.thirdSingular), 0),
      ("machen", .perfektpartizip, 0),
      ("verstehen", .perfektpartizip, 0),
      ("studieren", .perfektpartizip, 0),
      ("aufstehen", .perfektpartizip, 0),
      ("gehen", .präteritumIndikativ(.firstSingular), 0),
      ("denken", .präteritumIndikativ(.firstSingular), 0),
      ("hauen", .perfektpartizip, 0),
      ("arbeiten", .präsensIndikativ(.secondSingular), 0),
      ("reisen", .präsensIndikativ(.secondSingular), 0),
      ("können", .präteritumIndikativ(.firstSingular), 0),
      ("kommen", .präsensIndikativ(.secondSingular), 0),
      ("gehen", .perfektIndikativ(.firstSingular), 0)
    ]
    return plan.map { spec in
      guard let verb = Verb.verbs[spec.infinitiv] else {
        preconditionFailure("Quiz fixture references missing verb: \(spec.infinitiv)")
      }
      return makeQuizItem(verb: verb, conjugationgroup: spec.group, readingIndex: spec.readingIndex)
    }
  }

  // Five verbs for Verb Essentials, one of each kind: fahren as travel (an umlaut and sein: fährt,
  // fuhr, ist gefahren), aufstehen (separable: steht auf, stand auf, ist aufgestanden), verstehen
  // (inseparable: versteht, verstand, hat verstanden), denken (mixed: denkt, dachte, hat
  // gedacht), and gehen (sein: geht, ging, ist gegangen). Wrong answers worth typing: fahrt,
  // standete auf, hat verstehen, denkte, and hat gegangen.
  private func generateVerbEssentialsFixture() -> [QuizItem] {
    let plan: [(infinitiv: String, readingIndex: Int)] = [("fahren", 1), ("aufstehen", 0), ("verstehen", 0), ("denken", 0), ("gehen", 0)]
    return plan.flatMap { spec in
      guard let verb = Verb.verbs[spec.infinitiv] else {
        preconditionFailure("Quiz fixture references missing verb: \(spec.infinitiv)")
      }
      return makeStep(QuizDraw.verbEssentialsStep(verb: verb, readingIndex: spec.readingIndex))
    }
  }

  // Repeated to a round's length, so that the progress dots and the finish behave as usual.
  // Each repeat is a new item, since the dots tell items apart by id.
  private func repeatedFixture(_ plan: [(infinitiv: String, group: Conjugationgroup)]) -> [QuizItem] {
    (0..<scope.questionCount).map { index in
      let spec = plan[index % plan.count]
      guard let verb = Verb.verbs[spec.infinitiv] else {
        preconditionFailure("Quiz fixture references missing verb: \(spec.infinitiv)")
      }
      return makeQuizItem(verb: verb, conjugationgroup: spec.group, readingIndex: 0)
    }
  }

  private func exportFixtureAnswers(_ items: [QuizItem]) {
    let payload = items.map { item -> [String: String] in
      [
        "infinitiv": item.verb.infinitiv,
        "group": "\(item.conjugationgroup)",
        // Lowercased because this JSON exists to be typed into the answer field by
        // scripts/take_screenshots.sh, and a screenshot depicts what a user typed. The
        // conjugator's capitals are correct output, marking ablaut for the UI to highlight,
        // and 22 of these 30 answers carry them, so pasting them verbatim puts "IST
        // geblIEben" where a human would write "ist geblieben". Nothing about the
        // conjugator or the highlighting should change to accommodate this; only what gets
        // typed. Grading is unaffected: it compares against correctAnswer in memory and
        // never reads this file.
        //
        // Lowercasing here rather than in the shell is deliberate. `tr '[:upper:]'
        // '[:lower:]'` operates on bytes and would leave fÄhrt, lÄUft, and the capital ẞ in
        // wEIẞ untouched; String.lowercased() maps all of them, ẞ to ß included. Safe for
        // the whole fixture today because no answer contains a legitimately capitalized
        // word. Revisit if the plan above ever adds a formal-Sie imperative.
        "answer": item.correctAnswer.lowercased()
      ]
    }
    guard let data = try? JSONSerialization.data(withJSONObject: payload, options: .prettyPrinted),
          let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
      return
    }
    try? data.write(to: docs.appendingPathComponent("screenshot_fixture_answers.json"))
  }
}
#endif
