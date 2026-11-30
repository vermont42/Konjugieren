// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing

/// What a drawn question asks, in a form two draws can be compared by.
@MainActor private func signature(_ question: QuizDrawnQuestion) -> String {
  "\(question.verb.infinitiv) \(question.conjugationgroup) \(question.readingIndex)"
}

@MainActor private func signature(_ item: QuizItem) -> String {
  "\(item.verb.infinitiv) \(item.conjugationgroup) \(item.readingIndex)"
}

/// The `offset`th day after 15 November 2026.
@MainActor private func key(_ offset: Int, level: QuizLevel) -> DailyChallenge.Key {
  let start = DailyChallenge.date(fromDayString: "2026-11-15") ?? .now
  let date = WidgetConstants.gregorianCalendar.date(byAdding: .day, value: offset, to: start) ?? start
  return DailyChallenge.Key(date: date, level: level)
}

@MainActor
@Suite("Daily Challenge")
struct DailyChallengeTests {
  /// Every device must make the same seed from the same day and level, in every process and for
  /// all time, so the text and its FNV-1a fold are pinned. A failure here means every challenge
  /// changed for everyone.
  @Test func theSeedIsPinned() {
    let key = DailyChallenge.Key(day: "2026-11-15", level: .intermediate)
    #expect(key.seedText == "challenge-2026-11-15-intermediate")
    #expect(key.seed == 15_168_996_962_080_082_873)
  }

  /// SplitMix64's reference outputs for seed 0. A failure here moves every challenge and every
  /// widget shuffle.
  @Test func theGeneratorIsPinned() {
    var generator = SeededRNG(seed: 0)
    #expect(generator.next() == 0xE220_A839_7B1D_CDAF)
    #expect(generator.next() == 0x6E78_9E6A_A1B9_65F4)
    #expect(generator.next() == 0x06C4_5D18_8009_454F)
  }

  /// The sampling the challenge's draw uses in place of the standard library's, whose use of the
  /// generator a toolchain may change. The values were computed apart from Swift, in Python.
  @Test func theStableSamplingIsPinned() {
    var generator = SeededRNG(seed: 1)
    #expect((0..<5).map { _ in Int.stableRandom(in: 0..<1_000, using: &generator) } == [465, 519, 590, 235, 761])
    #expect((0..<10).stableShuffled(using: &generator) == [6, 9, 3, 7, 2, 4, 1, 5, 0, 8])
    #expect(["a", "b", "c", "d", "e"].stableRandomElement(using: &generator) == "b")
  }

  @Test func theStableSamplingCoversItsRangeEvenly() {
    var generator = SeededRNG(seed: 7)
    var counts = [Int](repeating: 0, count: 3)
    for _ in 0..<3_000 {
      counts[Int.stableRandom(in: 0...2, using: &generator)] += 1
    }
    #expect(counts.allSatisfy { (900...1_100).contains($0) }, "\(counts)")
    #expect(Int.stableRandom(in: 4..<4, using: &generator) == 4)
    #expect([Int]().stableRandomElement(using: &generator) == nil)
  }

  /// A dictionary's order is fixed within a process and changes from launch to launch, so only
  /// sorting makes two devices draw from the same list.
  @Test(arguments: QuizLevel.allCases)
  func theDefaultVerbsAreSorted(level: QuizLevel) {
    let infinitives = Quiz.defaultVerbs(for: level).map(\.infinitiv)
    #expect(infinitives == infinitives.sorted())
  }

  /// One challenge over a made-up pool and corpus, so that neither a verb import nor a change to a
  /// level's pool moves it, and only a change to the draw's code does. When this fails for that
  /// reason, raise `DailyChallenge.drawVersion`, since links from the old build then name other
  /// questions, and pin the new draw.
  @Test func aDrawOverAMadeUpCorpusIsPinned() throws {
    let verbs = try Self.madeUpCorpus()
    let pool = [
      QuizPoolEntry(.präsensIndikativ),
      QuizPoolEntry(.perfektIndikativ),
      QuizPoolEntry(.präteritumIndikativ, verbs: .seinHabenModals)
    ]
    let drawn = DailyChallenge.draw(for: DailyChallenge.Key(day: "2026-11-15", level: .elementary), pool: pool, verbs: verbs).map(signature)
    #expect(drawn == Self.pinnedDraw)
    #expect(DailyChallenge.drawVersion == 1)
  }

  static let pinnedDraw = [
    "haben präsensIndikativ(Konjugieren.PersonNumber.firstPlural) 0",
    "müssen präteritumIndikativ(Konjugieren.PersonNumber.thirdPlural) 0",
    "lernen präsensIndikativ(Konjugieren.PersonNumber.thirdPlural) 0",
    "arbeiten präsensIndikativ(Konjugieren.PersonNumber.firstSingular) 0",
    "verstehen perfektIndikativ(Konjugieren.PersonNumber.firstPlural) 0"
  ]

  static func madeUpCorpus() throws -> [Verb] {
    try ["arbeiten", "bekommen", "gehen", "haben", "kaufen", "kommen", "können", "lernen", "machen", "müssen", "sein", "singen", "spielen", "verstehen", "werden"].map { infinitiv in
      try #require(Verb.verbs[infinitiv])
    }
  }

  /// The version is FNV-1a over what the draw reads, so it is the same for the same pool and
  /// corpus in any process, and changes when a verb joins the band or a reading is reclassified.
  @Test func theContentVersionFollowsWhatTheDrawReads() throws {
    let verbs = try Self.madeUpCorpus()
    let pool = QuizLevel.elementary.pool
    let version = DailyChallenge.contentVersion(pool: pool, verbs: verbs)
    let fahren = try #require(Verb.verbs["fahren"])

    #expect(version.count == 8)
    #expect(version == Self.pinnedContentVersion)
    #expect(DailyChallenge.contentVersion(pool: pool, verbs: verbs + [fahren]) != version)
    #expect(DailyChallenge.contentVersion(pool: QuizLevel.beginner.pool, verbs: verbs) != version)
    #expect(DailyChallenge.contentVersion(for: .beginner) == DailyChallenge.contentVersion(pool: QuizLevel.beginner.pool, verbs: Quiz.defaultVerbs(for: .beginner)))
  }

  static let pinnedContentVersion = "3d37d11b"

  /// The challenge's day is the learner's own: a minute either side of midnight in Berlin are two
  /// days, and the later minute is still the day before in New York. The day's formatter is kept
  /// and set to each call's time zone, so a learner who travels gets the day where they are, and a
  /// call in one zone does not leave the next call its day.
  @Test func theKeysDayIsTheLearnersOwnAtMidnightAndAcrossTimeZones() throws {
    let berlin = try #require(TimeZone(identifier: "Europe/Berlin"))
    let newYork = try #require(TimeZone(identifier: "America/New_York"))
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = berlin
    let midnight = try #require(calendar.date(from: DateComponents(year: 2026, month: 11, day: 30)))
    let before = midnight.addingTimeInterval(-60)
    let after = midnight.addingTimeInterval(60)

    #expect(DailyChallenge.Key(date: before, level: .beginner, timeZone: berlin).day == "2026-11-29")
    #expect(DailyChallenge.Key(date: after, level: .beginner, timeZone: berlin).day == "2026-11-30")
    #expect(DailyChallenge.Key(date: after, level: .beginner, timeZone: newYork).day == "2026-11-29")
    #expect(DailyChallenge.Key(date: after, level: .beginner, timeZone: berlin).day == "2026-11-30")
  }

  /// The draw tries for five distinct verbs, and a band too small to give them, as no level's is,
  /// still gets a full challenge: the last attempt's.
  @Test func aDrawThatCannotAvoidRepeatingAVerbStillAsksFive() throws {
    let verbs = try ["machen", "sagen"].map { try #require(Verb.verbs[$0]) }
    let drawn = DailyChallenge.draw(for: DailyChallenge.Key(day: "2026-11-15", level: .beginner), pool: [QuizPoolEntry(.präsensIndikativ)], verbs: verbs)

    #expect(drawn.count == DailyChallenge.questionCount)
    #expect(drawn.allSatisfy { verbs.contains($0.verb) })
  }

  @Test func aDayRoundTrips() throws {
    let date = try #require(DailyChallenge.date(fromDayString: "2026-11-15"))
    #expect(DailyChallenge.dayString(for: date) == "2026-11-15")
    #expect(DailyChallenge.Key(date: date, level: .beginner).day == "2026-11-15")
  }

  @Test(arguments: ["2026-02-30", "2026-1-5", "tomorrow", ""])
  func aDayThatIsNotADateNamesNoChallenge(day: String) {
    #expect(DailyChallenge.Key(dayString: day, level: .beginner) == nil)
  }

  /// At 20:00 UTC on 29 November it is already 30 November in Kiribati, UTC+14, so a friend there
  /// can have taken the 30th's, and no one the 1st's.
  @Test func aDayHasBegunOnceItHasBegunAnywhere() throws {
    let now = try #require(ISO8601DateFormatter().date(from: "2026-11-29T20:00:00Z"))
    #expect(DailyChallenge.Key(day: "2026-11-15", level: .beginner).hasBegun(at: now))
    #expect(DailyChallenge.Key(day: "2026-11-30", level: .beginner).hasBegun(at: now))
    #expect(!DailyChallenge.Key(day: "2026-12-01", level: .beginner).hasBegun(at: now))
  }

  /// At 12:00 UTC on 29 November, 30 November has begun in Kiribati and 1 December nowhere.
  @Test func aLinkDatedTomorrowEverywhereStartsNothing() throws {
    let now = try #require(ISO8601DateFormatter().date(from: "2026-11-29T12:00:00Z"))
    let early = try #require(URL(string: "konjugieren://quiz/challenge?date=2026-11-30&level=beginner&source=challengeLink"))
    let ahead = try #require(URL(string: "konjugieren://quiz/challenge?date=2026-12-01&level=beginner&source=challengeLink"))
    #expect(World.challengeRequest(in: early, level: .advanced, source: .challengeLink, now: now)?.key == DailyChallenge.Key(day: "2026-11-30", level: .beginner))
    #expect(World.challengeRequest(in: ahead, level: .advanced, source: .challengeLink, now: now) == nil)
    let undated = try #require(URL(string: "konjugieren://quiz/challenge?source=challengeWidget"))
    #expect(World.challengeRequest(in: undated, level: .advanced, source: .challengeWidget, now: now)?.key == nil)
  }

  /// A link carries the version of the app that made it, and one from another version is told apart.
  @Test func aLinkFromAnotherVersionIsRecognized() throws {
    let key = DailyChallenge.Key(day: "2026-11-15", level: .intermediate)
    let version = DailyChallenge.contentVersion(for: .intermediate)
    let other = version == "00000000" ? "00000001" : "00000000"
    let own = try #require(URL.challengeDeeplink(key, source: .challengeLink, version: version))
    let foreign = try #require(URL.challengeDeeplink(key, source: .challengeLink, version: other))
    let unversioned = try #require(URL.challengeDeeplink(key, source: .challengeLink))

    #expect(World.challengeRequest(in: own, level: .beginner, source: .challengeLink)?.isFromAnotherVersion == false)
    #expect(World.challengeRequest(in: foreign, level: .beginner, source: .challengeLink)?.isFromAnotherVersion == true)
    #expect(World.challengeRequest(in: foreign, level: .beginner, source: .challengeLink)?.version == other)
    #expect(World.challengeRequest(in: unversioned, level: .beginner, source: .challengeLink)?.isFromAnotherVersion == false)
  }

  /// Two devices on the same date: the same draw, whatever happened in between, and the cached
  /// questions are the drawn ones.
  @Test(arguments: QuizLevel.allCases)
  func theSameKeyDrawsTheSameChallenge(level: QuizLevel) {
    let key = key(0, level: level)
    let first = DailyChallenge.draw(for: key).map(signature)
    _ = DailyChallenge.draw(for: DailyChallenge.Key(day: "2026-11-16", level: level))
    #expect(DailyChallenge.draw(for: key).map(signature) == first)
    #expect(DailyChallenge.questions(for: key).map(signature) == first)
  }

  @Test func daysAndLevelsHaveChallengesOfTheirOwn() {
    let days = Set((0..<7).map { DailyChallenge.questions(for: key($0, level: .beginner)).map(signature) })
    #expect(days.count == 7)
    #expect(DailyChallenge.questions(for: key(0, level: .beginner)).map(signature) != DailyChallenge.questions(for: key(0, level: .advanced)).map(signature))
  }

  /// The default quiz's mix in five questions: the level's cells and band, two strong or mixed
  /// readings, two of sein, haben, werden, or a modal, a prefixed verb, and no verb twice.
  @Test(arguments: QuizLevel.allCases)
  func aChallengeIsFiveBalancedQuestionsAtItsLevel(level: QuizLevel) {
    let cells = Set(level.pool.flatMap(\.cells))
    let band = Set(Quiz.defaultVerbs(for: level).map(\.infinitiv))
    for offset in 0..<20 {
      let questions = DailyChallenge.questions(for: key(offset, level: level))
      let readings = questions.compactMap { $0.verb.reading(at: $0.readingIndex) }
      #expect(questions.count == DailyChallenge.questionCount)
      #expect(questions.allSatisfy { cells.contains($0.conjugationgroup) && band.contains($0.verb.infinitiv) })
      #expect(Set(questions.map(\.verb.infinitiv)).count == questions.count, "\(questions.map(signature))")
      #expect(readings.filter(QuizDraw.isStrong).count >= 2)
      #expect(questions.filter { QuizDraw.isCore($0.verb) }.count >= QuizDraw.minimumCoreQuestions)
      #expect(readings.contains(where: QuizDraw.isDerivative))
    }
  }

  @Test func aResultCountsItsFiveQuestionsAsFirstAsked() throws {
    let verb = try #require(Verb.verbs["gehen"])
    func item(isCorrect: Bool?, firstAttempt: String? = nil) -> QuizItem {
      var item = QuizItem(verb: verb, conjugationgroup: .präsensIndikativ(.firstSingular), correctAnswer: "gehe")
      item.isCorrect = isCorrect
      item.firstAttempt = firstAttempt
      return item
    }
    let questions = [item(isCorrect: true), item(isCorrect: true), item(isCorrect: true, firstAttempt: "geh"), item(isCorrect: false), item(isCorrect: true)]
    let result = DailyChallengeResult(key: key(0, level: .intermediate), questions: questions)

    #expect(result.outcomes == [.right, .right, .secondTry, .wrong, .right])
    #expect(result.score == 35)
    #expect(result.dots == "🟡🟡🟠🔴🟡")
    #expect(result.pointsLine == "35 / 50")
    #expect(result.spokenSummary == L.DailyChallenge.spokenResult(right: 3, secondTry: 1, count: 5, score: 35, maximum: 50))
  }

  /// The text Josh approved on 2026-11-15, in English, the language the suite runs in.
  @Test func theSharedTextIsTheAgreedText() {
    let result = DailyChallengeResult(key: DailyChallenge.Key(day: "2026-11-15", level: .intermediate), outcomes: [.right, .right, .secondTry, .wrong, .right])
    let expected = """
      Konjugieren · Daily Challenge
      November 15, 2026 · \(L.QuizLevel.intermediate)
      🟡🟡🟠🔴🟡  35 / 50

      Take this challenge in Konjugieren:
      konjugieren://quiz/challenge?date=2026-11-15&level=intermediate&version=\(DailyChallenge.contentVersion(for: .intermediate))&source=challengeLink

      Get Konjugieren on the App Store:
      \(URL.appStore.absoluteString)
      """
    #expect(result.shareText(locale: Locale(identifier: "en_US")) == expected)
  }

  @Test func theSharedDateFollowsTheAppsLanguage() {
    let result = DailyChallengeResult(key: DailyChallenge.Key(day: "2026-11-15", level: .beginner), outcomes: [.right])
    #expect(result.shareText(locale: Locale(identifier: "de_DE")).contains("15. November 2026"))
  }

  /// The quiz widget's question is the first of the day's challenge at the level, with three
  /// wrong answers of the same reading, none of them right.
  @Test(arguments: QuizLevel.allCases)
  func theWidgetsQuestionAgreesWithTheChallenge(level: QuizLevel) throws {
    let fallback = try #require(Verb.verbs["gehen"])
    for offset in 0..<10 {
      let key = key(offset, level: level)
      let first = try #require(DailyChallenge.questions(for: key).first)
      let question = WidgetSnapshotWriter.quizQuestion(on: key.date, level: level, fallbackVerb: fallback)
      let expected = RegionalConjugator.conjugateUnsafely(infinitiv: first.verb.infinitiv, conjugationgroup: first.conjugationgroup, readingIndex: first.readingIndex).lowercased()

      #expect(question.infinitiv == first.verb.infinitiv)
      #expect(question.conjugationgroupDisplay == first.conjugationgroup.displayName(lang: Current.settings.conjugationgroupLang))
      #expect(question.pronoun == first.conjugationgroup.quizPronoun)
      #expect(question.correctAnswer == expected)
      #expect(question.questionID == "\(key.day)-\(level.rawValue)-\(first.verb.infinitiv)")
      #expect(question.wrongAnswers.count == 3)
      #expect(Set(question.wrongAnswers).count == 3)
      #expect(!question.wrongAnswers.contains(question.correctAnswer))
      // The wir and Sie Imperativ carry their pronoun (dürfen wir), which gives them away. A du
      // Imperativ may still appear, as the ich Präsens it often equals (erwarte).
      if first.conjugationgroup.table != .imperativ {
        #expect(question.wrongAnswers.allSatisfy { answer in
          ![Conjugationgroup.imperativ(.firstPlural), .imperativ(.thirdPlural)].contains { cell in
            (try? RegionalConjugator.conjugate(infinitiv: first.verb.infinitiv, conjugationgroup: cell, readingIndex: first.readingIndex).get().lowercased()) == answer
          }
        }, "\(question.wrongAnswers)")
      }
    }
  }

  @Test func theWidgetsBundleAsksEachDaysChallenge() throws {
    let start = try #require(DailyChallenge.date(fromDayString: "2026-11-15"))
    let bundle = try #require(WidgetSnapshotWriter.generateBundle(startDate: start, level: .elementary))
    for (offset, snapshot) in bundle.snapshots.enumerated() {
      #expect(snapshot.quizQuestion.infinitiv == DailyChallenge.questions(for: key(offset, level: .elementary)).first?.verb.infinitiv)
    }
  }
}

extension QuizTests {
  @MainActor
  @Suite("Daily Challenge in a Quiz")
  struct DailyChallengeQuizTests {
    private func restore() {
      Current.practice = PracticeStore(getterSetter: GetterSetterFake())
      Current.settings.quizLevel = Settings.quizLevelDefault
    }

    /// A challenge answered right throughout but for the questions at `wrong`.
    @discardableResult
    private func finishChallenge(_ key: DailyChallenge.Key, wrong: Set<Int> = [], seed: UInt64 = 8) throws -> Quiz {
      let quiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: seed))
      quiz.start(scope: .challenge(key))
      while quiz.isInProgress {
        if quiz.correction != nil {
          quiz.continueAfterCorrection()
          continue
        }
        let question = try #require(quiz.currentQuestion)
        quiz.submitAnswer(wrong.contains(quiz.currentIndex) ? "zzzzzzzz" : question.correctAnswer)
      }
      return quiz
    }

    /// Two devices: different random sources, levels, and practice records ask the same five.
    @Test func aChallengeAsksItsKeysQuestionsWhateverTheDevice() throws {
      defer { restore() }
      let key = DailyChallenge.Key(day: "2026-11-15", level: .intermediate)
      let expected = DailyChallenge.draw(for: key).map(signature)

      Current.settings.quizLevel = .beginner
      let first = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 1))
      first.start(scope: .challenge(key))
      let firstAsked = first.questions.map(signature)
      first.quit()

      Current.settings.quizLevel = .advanced
      let practice = PracticeStore(getterSetter: GetterSetterFake())
      let now = Date(timeIntervalSince1970: 1_800_000_000)
      practice.recordAnswer(verb: try #require(Verb.verbs["machen"]), conjugationgroup: .perfektIndikativ(.secondPlural), readingIndex: 0, answer: .wrong, at: now.addingTimeInterval(-3 * 86_400))
      Current.practice = practice
      let second = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 99), now: { now })
      second.start(scope: .challenge(key))

      #expect(firstAsked == expected)
      #expect(second.questions.map(signature) == expected)
      #expect(second.level == .intermediate)
      #expect(second.questions.allSatisfy { $0.choice == nil })
      second.quit()
    }

    @Test func finishingKeepsTheResultOnceAndRanksNothing() throws {
      defer { restore() }
      let spy = Current.analytics as! AnalyticsSpy
      let gameCenter = Current.gameCenter as! GameCenterSpy
      let initialScores = gameCenter.submissions.count
      let key = DailyChallenge.Key(day: "2026-11-15", level: .elementary)
      let quiz = try finishChallenge(key, wrong: [1])

      #expect(quiz.shouldShowResults)
      #expect(quiz.questions.count == DailyChallenge.questionCount)
      #expect(quiz.reaskCount == 0)
      #expect(!quiz.canContinue)
      #expect(quiz.challengeResult?.outcomes == [.right, .wrong, .right, .right, .right])
      #expect(Current.practice.challengeResult(for: key) == quiz.challengeResult)
      #expect(Current.practice.lastResult?.kind == .challenge)
      #expect(gameCenter.submissions.count == initialScores)
      let completion = try #require(Array(zip(spy.signalNames, spy.signalParameters)).last { $0.0 == .completeQuiz }?.1)
      #expect(completion[ParameterKey.source.rawValue] == "challenge")
      #expect(completion[ParameterKey.level.rawValue] == "elementary")

      let again = try finishChallenge(key)
      #expect(!again.isInProgress)
      #expect(again.questions.isEmpty)
      #expect(Current.practice.challengeResult(for: key) == quiz.challengeResult)
      #expect(Current.practice.challengeResults.count == 1)
    }

    @Test func aWrongAnswerIsHeldButNotAskedAgain() throws {
      defer { restore() }
      let quiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 3))
      quiz.start(scope: .challenge(DailyChallenge.Key(day: "2026-11-15", level: .beginner)))
      quiz.submitAnswer("zzzzzzzz")

      #expect(quiz.correction?.willBeReasked == false)
      #expect(quiz.questions.count == DailyChallenge.questionCount)
      quiz.quit()
    }

    /// Taken from its first answer (Josh, 2026-11-27): a quit keeps the result with the four
    /// questions not answered counted wrong, and the challenge cannot be started again.
    @Test func aChallengeQuitAfterOneAnswerIsTaken() throws {
      defer { restore() }
      let key = DailyChallenge.Key(day: "2026-11-15", level: .beginner)
      let quiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 3))
      quiz.start(scope: .challenge(key))
      quiz.submitAnswer(try #require(quiz.currentQuestion).correctAnswer)
      quiz.quit()

      #expect(Current.practice.challengeResult(for: key)?.outcomes == [.right, .wrong, .wrong, .wrong, .wrong])

      let again = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 3))
      again.start(scope: .challenge(key))
      #expect(!again.isInProgress)
      #expect(again.questions.isEmpty)
    }

    @Test func aChallengeQuitBeforeAnyAnswerIsNotTaken() throws {
      defer { restore() }
      let key = DailyChallenge.Key(day: "2026-11-15", level: .beginner)
      let quiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 3))
      quiz.start(scope: .challenge(key))
      quiz.quit()

      #expect(Current.practice.challengeResult(for: key) == nil)
      quiz.start(scope: .challenge(key))
      #expect(quiz.isInProgress)
      quiz.quit()
    }

    /// The app left during a challenge, and the next launch: the store read afresh holds the
    /// result as it stood, a first attempt that earned a second counting as wrong.
    @Test func aChallengeLeftPartWayIsTakenAtTheNextLaunch() throws {
      defer { restore() }
      let getterSetter = GetterSetterFake()
      Current.practice = PracticeStore(getterSetter: getterSetter)
      let key = DailyChallenge.Key(day: "2026-11-15", level: .intermediate)
      let quiz = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 3))
      quiz.start(scope: .challenge(key))
      quiz.submitAnswer("zzzzzzzz")
      quiz.continueAfterCorrection()
      let second = try #require(quiz.currentQuestion)
      quiz.submitAnswer(String(second.correctAnswer.dropLast()))
      #expect(quiz.currentQuestion?.isAwaitingSecondAttempt == true)

      let relaunched = PracticeStore(getterSetter: getterSetter)
      let outcomes = try #require(relaunched.challengeResult(for: key)?.outcomes)
      #expect(outcomes == [.wrong, .wrong, .wrong, .wrong, .wrong])
      Current.practice = relaunched
      let next = Quiz(timerInterval: 10_000, randomSource: SeededRNG(seed: 3))
      next.start(scope: .challenge(key))
      #expect(!next.isInProgress)
    }

    /// Results are kept one a key, and past the limit the oldest day goes first, so that any
    /// number of links to other days leaves today's.
    @Test func linksToOtherDaysCannotPushOutTodays() {
      defer { restore() }
      let practice = PracticeStore(getterSetter: GetterSetterFake())
      let today = key(0, level: .beginner)
      practice.recordChallenge(DailyChallengeResult(key: today, outcomes: [.right]))
      for offset in 1...(DailyChallengeResult.keptCount * 2) {
        practice.recordChallenge(DailyChallengeResult(key: key(-offset, level: QuizLevel.allCases[offset % QuizLevel.allCases.count]), outcomes: [.wrong]))
      }
      practice.recordChallenge(DailyChallengeResult(key: key(1, level: .advanced), outcomes: [.wrong]))

      #expect(practice.challengeResults.count == DailyChallengeResult.keptCount)
      #expect(practice.challengeResult(for: today)?.outcomes == [.right])
      #expect(practice.challengeResult(for: key(1, level: .advanced)) != nil)
      #expect(practice.challengeResult(for: key(-1, level: .elementary)) != nil)
      #expect(practice.challengeResult(for: key(-DailyChallengeResult.keptCount * 2, level: .beginner)) == nil)

      practice.recordChallenge(DailyChallengeResult(key: today, outcomes: [.right, .secondTry]))
      #expect(practice.challengeResult(for: today)?.outcomes == [.right, .secondTry])
      #expect(practice.challengeResults.filter { $0.key == today }.count == 1)
    }

    /// What a link or the widget does: a link to a taken challenge shows its result, a link from
    /// another version shows its note, the widget's request for a taken challenge does nothing,
    /// and any other starts.
    @Test func aRequestShowsStartsOrLeavesTheHub() throws {
      defer { restore() }
      let now = try #require(DailyChallenge.date(fromDayString: "2026-11-15"))
      let today = DailyChallenge.Key(date: now, level: .elementary)
      let yesterday = key(-1, level: .elementary)
      let practice = PracticeStore(getterSetter: GetterSetterFake())
      let foreign = DailyChallenge.contentVersion(for: .elementary) == "00000000" ? "00000001" : "00000000"
      func action(_ key: DailyChallenge.Key?, version: String? = nil) -> DailyChallengeRequest.Action {
        DailyChallengeRequest(key: key, source: .challengeLink, version: version).action(level: .elementary, practice: practice, now: now)
      }

      #expect(action(nil) == .start(today))
      #expect(action(yesterday) == .start(yesterday))
      #expect(action(yesterday, version: foreign) == .show(DailyChallengeLink(key: yesterday, source: .challengeLink, isFromAnotherVersion: true)))

      practice.recordChallenge(DailyChallengeResult(key: today, outcomes: [.right]))
      practice.recordChallenge(DailyChallengeResult(key: yesterday, outcomes: [.wrong]))
      #expect(action(nil) == .none)
      #expect(action(today) == .show(DailyChallengeLink(key: today, source: .challengeLink, isFromAnotherVersion: false)))
      #expect(action(yesterday, version: DailyChallenge.contentVersion(for: .elementary)) == .show(DailyChallengeLink(key: yesterday, source: .challengeLink, isFromAnotherVersion: false)))
    }

    @Test func theResultsSurviveALaunch() {
      defer { restore() }
      let getterSetter = GetterSetterFake()
      let result = DailyChallengeResult(key: key(0, level: .advanced), outcomes: [.right, .secondTry])
      PracticeStore(getterSetter: getterSetter).recordChallenge(result)
      #expect(PracticeStore(getterSetter: getterSetter).challengeResult(for: result.key) == result)
    }

    /// Sharing says which level's challenge was shared, and never how it went.
    @Test func sharingSendsTheLevelAlone() throws {
      let spy = Current.analytics as! AnalyticsSpy
      DailyChallengeResult(key: key(0, level: .advanced), outcomes: [.right, .wrong]).signalShare()
      let parameters = try #require(Array(zip(spy.signalNames, spy.signalParameters)).last { $0.0 == .tapShareChallenge }?.1)
      #expect(parameters == [ParameterKey.level.rawValue: "advanced"])
    }
  }
}
