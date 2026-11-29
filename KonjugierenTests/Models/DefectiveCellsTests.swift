// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing

@Suite("Defective cells")
@MainActor
struct DefectiveCellsTests {
  nonisolated private static let modals = ["dürfen", "können", "mögen", "müssen", "sollen", "wollen"]

  private static let everyCell: [Conjugationgroup] = ConjugationTable.allCases.flatMap(\.cells)

  private func verb(_ infinitiv: String) throws -> Verb {
    try #require(Verb.verbs[infinitiv])
  }

  private func reading(of question: QuizDrawnQuestion) -> Reading {
    question.verb.reading(at: question.readingIndex) ?? question.verb.primaryReading
  }

  /// D1 itself, written apart from `Reading.has` so that a draw that ignored the mark, or a mark
  /// that ignored its rule, could not pass by agreeing with itself.
  private func has(_ question: QuizDrawnQuestion) -> Bool {
    let cell = question.conjugationgroup
    if Self.modals.contains(question.verb.infinitiv) {
      return !cell.isImperativ
    }
    guard reading(of: question).defect == .impersonal else {
      return true
    }
    return !cell.isImperativ && [nil, .thirdSingular, .thirdPlural].contains(cell.personNumber)
  }

  /// A weak verb outside the corpus, for draws whose only candidate must be refused.
  private static func impersonalVerb(_ infinitiv: String = "regnen") -> Verb {
    Verb(
      infinitiv: infinitiv,
      hits: 1,
      hitsAreProvisional: false,
      frequency: 1,
      frequencyIcon: "figure",
      readings: [Reading(infinitiv: infinitiv, translation: "rain", family: .weak, auxiliary: .haben, prefixes: [], auxiliaryIsRegional: false, defect: .impersonal)]
    )
  }

  @Test(arguments: modals)
  func aModalLacksOnlyTheImperativ(infinitiv: String) throws {
    let reading = try verb(infinitiv).primaryReading
    #expect(reading.defect == .imperativ)
    for cell in Self.everyCell {
      #expect(reading.has(cell) == !cell.isImperativ, "\(infinitiv) \(cell)")
    }
  }

  @Test func anImpersonalReadingHasOnlyItsThirdPersonsAndItsParticiples() {
    let reading = Self.impersonalVerb().primaryReading
    for cell in Self.everyCell {
      let expected = !cell.isImperativ && (cell.personNumber.map { [.thirdSingular, .thirdPlural].contains($0) } ?? true)
      #expect(reading.has(cell) == expected, "\(cell)")
    }
    #expect(reading.has(.perfektpartizip))
    #expect(reading.has(.präsenspartizip))
    #expect(reading.has(.präsensIndikativ(.thirdPlural)))
    #expect(!reading.has(.imperativ(.thirdPlural)))
    #expect(!reading.has(.präteritumKonjunktivII(.secondPlural)))
  }

  @Test func anUnmarkedReadingHasEveryCell() throws {
    let reading = try verb("machen").primaryReading
    #expect(reading.defect == nil)
    #expect(Self.everyCell.allSatisfy(reading.has))
  }

  @Test func theParserReadsTheMark() throws {
    let xml = """
    <?xml version="1.0" encoding="utf-8"?>
    <verbs>
      <verb in="regnen" hi="10" ic="fall">
        <reading tn="rain" fa="w" lk="p" />
      </verb>
      <verb in="k^önn^en" hi="20" ic="roll">
        <reading tn="can" fa="m" ag="können" lk="i" />
      </verb>
      <verb in="machen" hi="30" ic="roll">
        <reading tn="make" fa="w" />
      </verb>
    </verbs>
    """
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("DefectiveCellsTests-\(UUID().uuidString).xml")
    try xml.write(to: url, atomically: true, encoding: .utf8)
    defer {
      try? FileManager.default.removeItem(at: url)
    }
    let verbs = VerbParser(contentsOf: url).parse()
    #expect(verbs["regnen"]?.primaryReading.defect == .impersonal)
    #expect(verbs["können"]?.primaryReading.defect == .imperativ)
    #expect(verbs["machen"]?.primaryReading.defect == nil)
  }

  /// Josh's ruling of 2026-11-28 on `plans/pedagogy_phase5_impersonal_audit.md`: tier A, and the
  /// half of tier B leaning to mark. A reading index follows a colon; none means the first.
  nonisolated private static let ruledImpersonal = [
    "gelingen", "erfolgen", "passieren:0", "stattfinden", "geschehen", "lohnen", "klappen", "vorliegen", "basieren",
    "beinhalten", "entfallen", "beruhen", "erwachsen", "ereignen", "ergehen", "regnen", "besagen", "einfließen",
    "verlauten", "unterlaufen:1", "durchwachsen", "vonstattengehen", "herumsprechen", "fehlschlagen", "gären",
    "schieflaufen", "verheilen", "anklingen", "anbetreffen", "zustoßen", "offenbleiben", "zuwachsen", "naheliegen",
    "zufrieren", "entgegenschlagen", "leichtfallen", "brachliegen", "nachklingen", "überhandnehmen", "schwären",
    "vorhergehen", "erfließen", "zuschwellen", "verlohnen", "statthaben", "aufschwellen", "entzweigehen", "anlauten",
    "auslauten", "niederrinnen", "ablaufen:0", "verlaufen:0", "erklingen", "zugehen", "frieren:1", "verstreichen:0",
    "ausschlagen:1", "abklingen", "verklingen", "schallen", "erschallen", "ersterben", "aufklingen", "mitklingen",
    "durchklingen", "rinnen", "ausrinnen", "durchrinnen"
  ]

  /// The personal readings of verbs split by the ruling, tier B's half leaning to leave, and verbs
  /// a source flags that are personal after all.
  nonisolated private static let ruledPersonal = [
    "passieren:1", "unterlaufen:0", "ablaufen:1", "verlaufen:1", "frieren:0", "verstreichen:1", "ausschlagen:0",
    "verfallen", "gefrieren", "entbrennen", "fortbestehen", "nachwachsen", "abhandenkommen", "verlöschen",
    "herausdringen", "zusammengehören", "bedeuten", "vorkommen", "gelten"
  ]

  private func reading(_ spec: String) throws -> Reading {
    let parts = spec.split(separator: ":")
    let verb = try verb(String(parts[0]))
    return try #require(verb.reading(at: parts.count > 1 ? Int(parts[1]) ?? 0 : 0), "\(spec)")
  }

  @Test(arguments: ruledImpersonal)
  func aRuledReadingIsImpersonal(spec: String) throws {
    #expect(try reading(spec).defect == .impersonal)
  }

  @Test(arguments: ruledPersonal)
  func aRuledPersonalReadingIsUnmarked(spec: String) throws {
    #expect(try reading(spec).defect == nil)
  }

  @Test func aCorpusImpersonalPromptIsNotAlsoItsIhr() {
    let asked = RecognitionCell(infinitiv: "regnen", readingIndex: 0, conjugationgroup: .präsensIndikativ(.thirdSingular))
    let cells = RecognitionQuestion.cells(writing: "regnet", asked: asked, map: .bundled)
    #expect(cells.contains(asked))
    #expect(!cells.contains { $0.infinitiv == "regnen" && $0.conjugationgroup.personNumber == .secondPlural })
  }

  /// D1 changes what the quiz asks, not what the tables show.
  @Test(arguments: modals)
  func theVerbPageKeepsEveryCell(infinitiv: String) {
    for cell in ConjugationTable.imperativ.cells {
      #expect(!RegionalConjugator.conjugateUnsafely(infinitiv: infinitiv, conjugationgroup: cell, readingIndex: 0).isEmpty, "\(infinitiv) \(cell)")
    }
  }

  /// A thousand default rounds a level, and sixty days of challenges, take minutes in a debug
  /// build, so an ordinary run draws 25 rounds and 10 days, and `TEST_RUNNER_KONJUGIEREN_DRAW_SWEEP=1`
  /// asks for the whole sweep. The small pools below draw a thousand rounds every run, since
  /// chance cannot pass them.
  private static let isSweep = ProcessInfo.processInfo.environment["KONJUGIEREN_DRAW_SWEEP"] != nil
  private static let roundCount = isSweep ? 1_000 : 25
  private static let challengeDayCount = isSweep ? 60 : 10

  private static let rounds: [QuizLevel: [[QuizDrawnQuestion]]] = Dictionary(uniqueKeysWithValues: QuizLevel.allCases.map { level in
    let verbs = Quiz.defaultVerbs(for: level)
    return (level, (0..<UInt64(roundCount)).map { seed in
      var generator = SeededRNG(seed: seed)
      return QuizDraw.questions(level: level, verbs: verbs, readingIndex: nil, count: Quiz.questionCount, distinctCells: false, mixesVerbs: true, using: &generator)
    })
  })

  /// Every verb but sein is a modal, and the Imperativ is two fifths of Beginner's weight, so a
  /// draw that ignored the mark would ask a modal's Imperativ in nearly every round.
  @Test func noRoundOfTheModalsAsksAnImperativ() throws {
    let verbs = try (Self.modals + ["sein"]).map(verb)
    for seed in UInt64(0)..<1_000 {
      var generator = SeededRNG(seed: seed)
      let round = QuizDraw.questions(level: .beginner, verbs: verbs, readingIndex: nil, count: Quiz.questionCount, distinctCells: false, mixesVerbs: true, using: &generator)
      #expect(round.count == Quiz.questionCount, "seed \(seed)")
      for question in round where !has(question) {
        Issue.record("seed \(seed): \(question.verb.infinitiv) \(question.conjugationgroup)")
      }
    }
  }

  @Test func noRoundOfAnImpersonalVerbAsksAFirstOrSecondPerson() throws {
    let verbs = try [Self.impersonalVerb(), verb("machen")]
    for seed in UInt64(0)..<1_000 {
      var generator = SeededRNG(seed: seed)
      let round = QuizDraw.questions(level: .advanced, verbs: verbs, readingIndex: nil, count: Quiz.questionCount, distinctCells: false, using: &generator)
      #expect(round.count == Quiz.questionCount, "seed \(seed)")
      for question in round where !has(question) {
        Issue.record("seed \(seed): \(question.verb.infinitiv) \(question.conjugationgroup)")
      }
    }
  }

  @Test(arguments: QuizLevel.allCases)
  func noDefaultRoundAsksACellItsReadingLacks(level: QuizLevel) {
    let rounds = Self.rounds[level] ?? []
    #expect(rounds.count == Self.roundCount)
    for (seed, round) in rounds.enumerated() {
      #expect(round.count == Quiz.questionCount, "seed \(seed)")
      for question in round where !has(question) {
        Issue.record("seed \(seed): \(question.verb.infinitiv) \(question.conjugationgroup)")
      }
    }
  }

  /// Two fifths of the Beginner pool's weight is the Imperativ, so refusing the modals' could cost
  /// the round its core questions.
  @Test func aBeginnerRoundStillAsksTwoCoreQuestionsAndAModalOnlyInThePräsens() {
    for (seed, round) in (Self.rounds[.beginner] ?? []).enumerated() {
      #expect(round.filter { QuizDraw.isCore($0.verb) }.count >= QuizDraw.minimumCoreQuestions, "seed \(seed)")
      for question in round where Self.modals.contains(question.verb.infinitiv) {
        #expect(question.conjugationgroup.table == .präsensIndikativ, "seed \(seed)")
      }
    }
  }

  @Test func aModalIsStillAskedAtBeginner() {
    let modalQuestions = (Self.rounds[.beginner] ?? []).joined().filter { Self.modals.contains($0.verb.infinitiv) }
    #expect(modalQuestions.count > Self.roundCount / 2)
    #expect(modalQuestions.allSatisfy { $0.conjugationgroup.table == .präsensIndikativ })
  }

  @Test(arguments: QuizLevel.allCases)
  func noChallengeAsksACellItsReadingLacks(level: QuizLevel) throws {
    let start = try #require(DailyChallenge.Key(dayString: "2026-11-01", level: level))
    let calendar = Calendar(identifier: .gregorian)
    for offset in 0..<Self.challengeDayCount {
      let date = try #require(calendar.date(byAdding: .day, value: offset, to: start.date))
      let key = DailyChallenge.Key(date: date, level: level)
      for question in DailyChallenge.draw(for: key) where !has(question) {
        Issue.record("\(key.day): \(question.verb.infinitiv) \(question.conjugationgroup)")
      }
    }
  }

  @Test func aVerbPagesQuestionsOnAModalAskNoImperativ() throws {
    let können = try verb("können")
    for seed in UInt64(0)..<200 {
      var generator = SeededRNG(seed: seed)
      let drawn = QuizDraw.questions(level: .advanced, verbs: [können], readingIndex: 0, count: QuizScope.verbPageQuestionCount, distinctCells: true, using: &generator)
      #expect(drawn.count == QuizScope.verbPageQuestionCount)
      #expect(drawn.allSatisfy(has), "seed \(seed)")
    }
  }

  /// The only weak verb lacks the cell, so a draw that ignored the mark would always ask it.
  @Test func aPatternIsNeverAskedOfAVerbThatLacksItsCell() throws {
    let regnen = Self.impersonalVerb()
    let machen = try verb("machen")
    let ich = PracticeItem.exercised(by: .präsensIndikativ(.firstSingular), of: machen, readingIndex: 0)
    let er = PracticeItem.exercised(by: .präsensIndikativ(.thirdSingular), of: machen, readingIndex: 0)
    var generator = SeededRNG(seed: 1)

    let review = QuizDraw.recordQuestions(for: [ich, er], pool: nil, verbs: [regnen], limit: 10, using: &generator)
    #expect(review.map { $0.item } == [er])

    let due = QuizDraw.dueQuestions(for: [ich], pool: QuizLevel.beginner.pool, verbs: [regnen], using: &generator)
    #expect(due.isEmpty)

    for seed in UInt64(0)..<100 {
      var generator = SeededRNG(seed: seed)
      let drawn = QuizDraw.recordQuestions(for: [ich], pool: nil, verbs: [regnen, machen], limit: 10, using: &generator)
      #expect(drawn.map { $0.question.verb.infinitiv } == ["machen"], "seed \(seed)")
    }

    let speed = QuizDraw.speedRoundQuestions(for: [ich, er], pool: QuizLevel.beginner.pool, verbs: [regnen], count: 4, using: &generator)
    #expect(speed.allSatisfy { $0.conjugationgroup == .präsensIndikativ(.thirdSingular) })
    #expect(speed.count == 4)
  }

  @Test(arguments: modals)
  func aSpeedRoundAsksAMasteredModalNoImperativ(infinitiv: String) throws {
    let modal = try verb(infinitiv)
    let cells = QuizDraw.speedRoundCells(of: .präsens, verb: modal, reading: modal.primaryReading, pool: QuizLevel.advanced.pool)
    #expect(cells.contains(.präsensIndikativ(.firstSingular)))
    #expect(!cells.contains { $0.isImperativ })
  }

  private func custom(_ tables: Set<ConjugationTable>, _ verbSet: QuizVerbSet?) -> CustomQuiz {
    CustomQuiz(tables: tables, verbSet: verbSet)
  }

  @Test(arguments: QuizLevel.allCases)
  func aCustomQuizOfTheModalsImperativAsksNothing(level: QuizLevel) {
    let scope = QuizScope.custom(custom([.imperativ], .collection(.modals)), myVerbs: [])
    #expect(!scope.asksAnything(level: level))
    var generator = SeededRNG(seed: 1)
    let drawn = QuizDraw.questions(
      pool: scope.pool(level: level),
      verbs: scope.verbs ?? [],
      readingIndex: nil,
      count: Quiz.questionCount,
      distinctCells: false,
      relaxesRestrictions: true,
      using: &generator
    )
    #expect(drawn.isEmpty)
  }

  @Test func aPracticeSetOfTheModalsImperativAsksNothing() {
    let practiceSet = PracticeSet(custom: custom([.imperativ], .collection(.modals)), level: nil)
    #expect(!practiceSet.scope(source: .sharedLink).asksAnything(level: .beginner))
  }

  @Test(arguments: [("wollen", "wollt"), ("sollen", "sollt"), ("können", "könnt"), ("müssen", "müsst")])
  func aModalsIhrPräsensIsNotAlsoItsImperativ(infinitiv: String, prompt: String) {
    let asked = RecognitionCell(infinitiv: infinitiv, readingIndex: 0, conjugationgroup: .präsensIndikativ(.secondPlural))
    let cells = RecognitionQuestion.cells(writing: prompt, asked: asked, map: .bundled)
    #expect(cells.contains(asked))
    #expect(!cells.contains { $0.infinitiv == infinitiv && $0.conjugationgroup.isImperativ })
  }

  @Test func noSentenceAsksACellItsReadingLacks() throws {
    for sentence in GapSentences.all {
      let verb = try verb(sentence.verb)
      let cell = try #require(sentence.conjugationgroup, "\(sentence.id)")
      let reading = try #require(verb.reading(at: sentence.readingIndex), "\(sentence.id)")
      #expect(reading.has(cell), "\(sentence.id)")
    }
  }

  @Test func noChoiceItemAsksACellItsReadingLacks() throws {
    for item in ChoiceQuestions.all {
      for sentence in [item.rightSentence, item.otherSentence] {
        let verb = try verb(sentence.verb)
        let cell = try #require(sentence.conjugationgroup, "\(item.id)")
        let reading = try #require(verb.reading(at: sentence.readingIndex), "\(item.id)")
        #expect(reading.has(cell), "\(item.id)")
      }
    }
  }
}

extension QuizTests {
  @MainActor
  @Suite("Defective cells in a quiz")
  struct DefectiveCellsQuizTests {
    private func restore() {
      Current.practice = PracticeStore(getterSetter: GetterSetterFake())
      Current.settings.quizLevel = Settings.quizLevelDefault
    }

    private func custom(_ tables: Set<ConjugationTable>, _ verbSet: QuizVerbSet?) -> CustomQuiz {
      CustomQuiz(tables: tables, verbSet: verbSet)
    }

    @Test func startingACustomQuizOfTheModalsImperativStartsNothing() {
      defer { restore() }
      let quiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 1))
      quiz.start(scope: .custom(custom([.imperativ], .collection(.modals)), myVerbs: []))
      #expect(!quiz.isInProgress)
      #expect(quiz.questions.isEmpty)
    }

    /// Each choice, and whether it asks anything.
    private static let choices: [(tables: Set<ConjugationTable>, verbSet: QuizVerbSet?, asks: Bool)] = [
      ([.imperativ], .collection(.modals), false),
      ([.imperativ, .präsensIndikativ], .collection(.modals), true),
      ([.imperativ], .collection(.top100), true),
      ([], .collection(.modals), true),
      ([.imperativ], nil, true),
      ([.imperativ], .list(["können", "sollen"]), false),
      ([.imperativ], .list(["können", "machen"]), true)
    ]

    /// `asksAnything` must say what the draw does, so each choice is checked both ways.
    @Test(arguments: 0..<7)
    func asksAnythingSaysWhatTheDrawDoes(choice: Int) throws {
      try #require(Self.choices.count == 7)
      let (tables, verbSet, asks) = Self.choices[choice]
      defer { restore() }
      let scope = QuizScope.custom(custom(tables, verbSet), myVerbs: [])
      #expect(scope.asksAnything(level: .beginner) == asks)
      let quiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 1))
      quiz.start(scope: scope)
      #expect(quiz.questions.isEmpty == !asks)
      if quiz.isInProgress {
        quiz.quit()
      }
    }
  }
}
