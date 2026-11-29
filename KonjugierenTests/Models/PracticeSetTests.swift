// Copyright © 2026 Josh Adams. All rights reserved.

import CoreImage
import Foundation
@testable import Konjugieren
import Testing
import UIKit

@Suite("Practice sets")
@MainActor
struct PracticeSetTests {
  /// On 2026-11-29 the densest link was 1,008 bytes, a code 121 modules a side (version 26), and a
  /// typical thirty verbs made 93. The hundred densest made 2,390 bytes, more than any code holds
  /// at medium correction, so the old cap could not draw its worst case at all.
  private static let densestLinkBound = 1_100
  private static let densestCodeWidthBound = 125

  private static let lists: [QuizVerbSet] = [
    .list(["gehen", "hängen", "grüßen", "fühlen"]),
    .list(["sein"])
  ]

  private static let sets: [PracticeSet] = [
    PracticeSet(custom: CustomQuiz(tables: [.präteritumIndikativ]), level: .beginner),
    PracticeSet(custom: CustomQuiz(verbSet: .collection(.modals)), level: .advanced),
    PracticeSet(custom: CustomQuiz(tables: Set(ConjugationTable.allCases), verbSet: .all), level: nil),
    PracticeSet(custom: CustomQuiz(tables: [.imperativ, .futurKonjunktivI], verbSet: .band(.top1000)), level: nil),
    PracticeSet(custom: CustomQuiz(tables: [.perfektpartizip], verbSet: lists[0]), level: nil),
    PracticeSet(custom: CustomQuiz(verbSet: lists[1]), level: .intermediate),
    PracticeSet(custom: CustomQuiz(verbSet: .collection(.ablautGroup("hängen"))), level: .elementary)
  ]

  private func verbs(_ infinitives: [String]) -> [Verb] {
    infinitives.map { Verb.verbs[$0]! }
  }

  /// A learner who opened `opened` and then starred `starred`, a second apart, in that order.
  private func learnerVerbs(starring starred: [String] = [], opening opened: [String] = []) -> LearnerVerbStore {
    let store = LearnerVerbStore(getterSetter: GetterSetterFake())
    var second = 0.0
    for verb in verbs(opened + starred) {
      second += 1
      store.recordOpen(verb, at: Date(timeIntervalSinceReferenceDate: second))
    }
    for verb in verbs(starred) {
      second += 1
      store.toggleStar(verb, at: Date(timeIntervalSinceReferenceDate: second))
    }
    return store
  }

  private func url(_ string: String) -> URL {
    URL(string: string)!
  }

  // Shared links outlive the version that made them, so their form is permanent.
  @Test func theLinkIsPinned() {
    let set = PracticeSet(custom: CustomQuiz(tables: [.präteritumIndikativ, .imperativ], verbSet: .collection(.modals)), level: nil)
    #expect(set.deeplink(source: .sharedLink)?.absoluteString == "konjugieren://quiz/set?groups=praeteritum_indikativ,imperativ&verbs=modals&source=sharedLink")
    let list = PracticeSet(custom: CustomQuiz(verbSet: .list(["gehen", "hängen"])), level: .beginner)
    #expect(list.deeplink(source: .qrCode)?.absoluteString == "konjugieren://quiz/set?infinitives=gehen,h%C3%A4ngen&level=beginner&source=qrCode")
  }

  // Looped rather than passed as arguments, since Swift Testing builds arguments off the main
  // actor, where PracticeSet's conformances are not available.
  @Test func everySetSurvivesItsLink() throws {
    for set in Self.sets {
      for source in [AnalyticsSource.sharedLink, .qrCode] {
        let link = try #require(set.deeplink(source: source))
        #expect(PracticeSet(url: link) == set)
        #expect(link.analyticsSource == source)
      }
    }
  }

  @Test(arguments: ConjugationTable.allCases)
  func everyTableSurvivesALink(table: ConjugationTable) throws {
    let set = PracticeSet(custom: CustomQuiz(tables: [table]), level: .advanced)
    #expect(PracticeSet(url: try #require(set.deeplink(source: .sharedLink)))?.custom.tables == [table])
  }

  @Test func everyVerbSetSurvivesALink() throws {
    let verbSets: [QuizVerbSet] = FrequencyBand.allCases.map(QuizVerbSet.band) + [.all, .collection(.modals), .collection(.sein)]
      + AblautGroupInfo.allGroups.map { .collection(.ablautGroup($0.exemplar)) } + Self.lists
    for verbSet in verbSets {
      let set = PracticeSet(custom: CustomQuiz(verbSet: verbSet), level: .beginner)
      #expect(PracticeSet(url: try #require(set.deeplink(source: .sharedLink)))?.custom.verbSet == verbSet)
    }
  }

  @Test func aListIsStoredApartFromTheSetKeys() {
    let custom = CustomQuiz(tables: [.präsensIndikativ], verbSet: .list(["sein", "gehen"]))
    #expect(custom.rawValue == "groups=praesens_indikativ&infinitives=sein,gehen")
    #expect(CustomQuiz(rawValue: custom.rawValue) == custom)
    // An infinitive that equals a collection's key stays a verb.
    #expect(CustomQuiz(rawValue: "infinitives=sein")?.verbSet == .list(["sein"]))
    #expect(CustomQuiz(rawValue: "verbs=sein")?.verbSet == .collection(.sein))
  }

  @Test func aListDropsUnknownAndRepeatedVerbs() {
    #expect(QuizVerbSet(infinitives: ["gehen", "xyzzy", "gehen", "kommen"]) == .list(["gehen", "kommen"]))
    #expect(QuizVerbSet(infinitives: ["xyzzy"]) == nil)
    #expect(QuizVerbSet(infinitives: []) == nil)
  }

  @Test func aListAsksItsVerbsInOrder() {
    let verbSet = QuizVerbSet.list(["kommen", "gehen"])
    #expect(verbSet.verbs(myVerbs: []).map(\.infinitiv) == ["kommen", "gehen"])
    #expect(!verbSet.mixesVerbs)
    #expect(verbSet.collection == nil)
  }

  @Test func sharingMyVerbsCarriesTheStarredVerbs() {
    let set = PracticeSet(sharing: CustomQuiz(tables: [.imperativ], verbSet: .myVerbs), level: .beginner, learnerVerbs: learnerVerbs(starring: ["machen", "gehen"]))
    #expect(set.custom.verbSet == .list(["gehen", "machen"]))
    #expect(set.level == nil)
  }

  // My Verbs lists the verbs opened lately below the starred ones, and a teacher who starred this
  // week's verbs means to hand the class those alone (Josh, 2026-11-27).
  @Test func aSharedMyVerbsHoldsNoVerbThatIsNotStarred() {
    let store = learnerVerbs(starring: ["machen", "gehen"], opening: ["singen", "laufen", "kommen"])
    #expect(store.myVerbs.count == 5)
    let set = PracticeSet(sharing: CustomQuiz(verbSet: .myVerbs), level: .beginner, learnerVerbs: store)
    #expect(set.custom.verbSet == .list(["gehen", "machen"]))
  }

  @Test func sharingNoStarredVerbsLeavesTheVerbsToTheLevel() {
    let set = PracticeSet(sharing: CustomQuiz(tables: [.imperativ], verbSet: .myVerbs), level: .intermediate, learnerVerbs: learnerVerbs(opening: ["singen"]))
    #expect(set.custom.verbSet == nil)
    #expect(set.level == .intermediate)
  }

  @Test func aSharedListIsCappedAtTheLatestStars() {
    let many = Verb.verbs.keys.sorted().prefix(150)
    let store = learnerVerbs(starring: Array(many))
    let set = PracticeSet(sharing: CustomQuiz(verbSet: .myVerbs), level: .beginner, learnerVerbs: store)
    #expect(set.custom.verbSet == .list(Array(many.reversed().prefix(PracticeSet.maximumListCount))))
  }

  @Test func theLevelTravelsOnlyWhileAPartIsLeftToIt() {
    let both = PracticeSet(sharing: CustomQuiz(tables: [.imperativ], verbSet: .all), level: .beginner, learnerVerbs: learnerVerbs())
    let tables = PracticeSet(sharing: CustomQuiz(tables: [.imperativ]), level: .beginner, learnerVerbs: learnerVerbs())
    let verbSet = PracticeSet(sharing: CustomQuiz(verbSet: .all), level: .beginner, learnerVerbs: learnerVerbs())
    #expect(both.level == nil)
    #expect(tables.level == .beginner)
    #expect(verbSet.level == .beginner)
  }

  @Test(arguments: [
    "konjugieren://quiz/set",
    "konjugieren://quiz/set?source=sharedLink",
    "konjugieren://quiz/set?groups=bogus&verbs=nothing",
    "konjugieren://quiz/set?verbs=myVerbs",
    "konjugieren://quiz/set?infinitives=xyzzy,plugh",
    "konjugieren://quiz/start?groups=imperativ",
    "konjugieren://verb/set?groups=imperativ",
    "konjugieren://quiz/set/extra?groups=imperativ",
    "https://example.com/quiz/set?groups=imperativ"
  ])
  func aLinkThatNamesNothingIsNoSet(string: String) {
    #expect(PracticeSet(url: url(string)) == nil)
  }

  @Test func aLinkKeepsWhatItCanRead() {
    let set = PracticeSet(url: url("konjugieren://quiz/set?groups=imperativ,bogus&verbs=ablaut-nonexistent&level=expert"))
    #expect(set == PracticeSet(custom: CustomQuiz(tables: [.imperativ]), level: nil))
  }

  @Test func aLinkNamingMyVerbsDropsThatPart() {
    let set = PracticeSet(url: url("konjugieren://quiz/set?groups=imperativ&verbs=myVerbs"))
    #expect(set == PracticeSet(custom: CustomQuiz(tables: [.imperativ]), level: nil))
  }

  @Test func aSetsScopeIsUnrankedAndCarriesItsLevel() {
    for set in Self.sets {
      let scope = set.scope(source: .qrCode)
      #expect(!scope.isRanked)
      #expect(scope.continues)
      #expect(scope.questionCount == Quiz.questionCount)
      #expect(scope.source == .qrCode)
      #expect(scope.level == set.level)
      #expect(scope.custom == set.custom)
    }
  }

  @Test func aListSetsScopeAsksItsVerbs() {
    let scope = PracticeSet(custom: CustomQuiz(verbSet: .list(["gehen", "hängen"])), level: .beginner).scope(source: .sharedLink)
    #expect(scope.verbs?.map(\.infinitiv) == ["gehen", "hängen"])
    #expect(!scope.mixesVerbs)
  }

  @Test func theShareTextCarriesBothLinks() throws {
    let set = PracticeSet(custom: CustomQuiz(tables: [.präteritumIndikativ], verbSet: .collection(.modals)), level: nil)
    let text = set.shareText(lang: .german, levelFallback: .beginner)
    let link = try #require(set.deeplink(source: .sharedLink))
    #expect(text.contains(link.absoluteString))
    #expect(text.contains(URL.appStore.absoluteString))
    #expect(text.contains(VerbCollection.modals.title))
  }

  @Test func theQRCodeReadsBackAsTheLink() throws {
    let set = PracticeSet(custom: CustomQuiz(tables: [.imperativ], verbSet: .list(["gehen", "hängen", "grüßen"])), level: nil)
    let link = try #require(set.deeplink(source: .qrCode)).absoluteString
    let image = try #require(QRCode.image(for: link))
    let ciImage = try #require(CIImage(image: image))
    let detector = try #require(CIDetector(ofType: CIDetectorTypeQRCode, context: nil, options: [CIDetectorAccuracy: CIDetectorAccuracyHigh]))
    let messages = detector.features(in: ciImage).compactMap { ($0 as? CIQRCodeFeature)?.messageString }
    #expect(messages == [link])
  }

  // A link carries a hundred verbs and a code thirty, the most a classroom can scan from the
  // back of the room (Josh, 2026-11-27).
  @Test func aListOfFortyMakesALinkOfFortyAndACodeOfThirty() throws {
    let forty = Array(Verb.verbs.keys.sorted().prefix(40))
    let set = PracticeSet(custom: CustomQuiz(tables: [.imperativ], verbSet: .list(forty)), level: nil)
    let link = try #require(set.deeplink(source: .sharedLink))
    let code = try #require(set.deeplink(source: .qrCode))
    #expect(PracticeSet(url: link)?.custom.verbSet == .list(forty))
    #expect(PracticeSet(url: code)?.custom.verbSet == .list(Array(forty.prefix(PracticeSet.maximumQRCodeListCount))))
    #expect(set.listCount == 40)
    #expect(set.forQRCode.listCount == PracticeSet.maximumQRCodeListCount)
    #expect(set.forQRCode.deeplink(source: .qrCode) == code)
  }

  @Test func theShareMenuSaysWhatAMyVerbsSetCarries() {
    let myVerbs = CustomQuiz(verbSet: .myVerbs)
    #expect(PracticeSet.starredVerbsNote(for: CustomQuiz(verbSet: .all), starredCount: 5) == nil)
    #expect(PracticeSet.starredVerbsNote(for: myVerbs, starredCount: 0) == L.PracticeSet.sharesNoStarredVerbs)
    #expect(PracticeSet.starredVerbsNote(for: myVerbs, starredCount: 12) == L.PracticeSet.sharesStarredVerbs(12))
    #expect(PracticeSet.starredVerbsNote(for: myVerbs, starredCount: 120) == L.PracticeSet.sharesLatestStarredVerbs(100, of: 120))
  }

  @Test func theSummarySaysTheVerbsAreStarredAndALinkDoesNot() throws {
    let set = PracticeSet(sharing: CustomQuiz(tables: [.imperativ], verbSet: .myVerbs), level: .beginner, learnerVerbs: learnerVerbs(starring: ["machen", "gehen"]))
    #expect(set.summary(lang: .english, levelFallback: .beginner).contains(L.PracticeSet.starredVerbs))
    let opened = try #require(set.deeplink(source: .sharedLink).flatMap(PracticeSet.init(url:)))
    #expect(!opened.summary(lang: .english, levelFallback: .beginner).contains(L.PracticeSet.starredVerbs))
  }

  @Test func aListThatFitsACodeIsWhole() {
    let set = PracticeSet(custom: CustomQuiz(verbSet: Self.lists[0]), level: .beginner)
    #expect(set.forQRCode == set)
    #expect(set.deeplink(source: .qrCode).flatMap(PracticeSet.init(url:))?.custom.verbSet == Self.lists[0])
  }

  /// An infinitive's length in a link, where each umlaut and ß takes six bytes.
  private func linkLength(_ infinitiv: String) -> Int {
    infinitiv.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)?.utf8.count ?? 0
  }

  // The densest code a set can make: the longest infinitives in a link, with every
  // conjugationgroup. It must read back as its own link, and its link must stay short enough for a
  // code a classroom can scan. The bounds leave room for a few longer infinitives, and no more.
  @Test func theLongestListFitsACode() throws {
    let longest = Verb.verbs.keys.sorted { (linkLength($1), $0) < (linkLength($0), $1) }.prefix(PracticeSet.maximumListCount)
    let set = PracticeSet(custom: CustomQuiz(tables: Set(ConjugationTable.allCases), verbSet: .list(Array(longest))), level: nil)
    let link = try #require(set.deeplink(source: .qrCode)).absoluteString
    #expect(link.utf8.count <= Self.densestLinkBound, "\(link.utf8.count) bytes")
    let width = try #require(QRCode.image(for: link, moduleSize: 1)?.size.width)
    #expect(width <= CGFloat(Self.densestCodeWidthBound), "\(width) modules with the quiet zone")
    let image = try #require(QRCode.image(for: link))
    let ciImage = try #require(CIImage(image: image))
    let detector = try #require(CIDetector(ofType: CIDetectorTypeQRCode, context: nil, options: [CIDetectorAccuracy: CIDetectorAccuracyHigh]))
    let messages = detector.features(in: ciImage).compactMap { ($0 as? CIQRCodeFeature)?.messageString }
    #expect(messages == [link])
  }

  @Test func aKeptListIsKeptBetweenLaunches() {
    let fake = GetterSetterFake()
    let settings = Settings(getterSetter: fake)
    let custom = CustomQuiz(tables: [.perfektIndikativ], verbSet: .list(["gehen", "hängen"]))
    settings.customQuiz = custom
    #expect(Settings(getterSetter: fake).customQuiz == custom)
  }
}

extension DeeplinkTests {
  @Test func aPracticeSetLinkShowsTheSetWithoutChangingTab() throws {
    let set = PracticeSet(custom: CustomQuiz(tables: [.imperativ], verbSet: .collection(.modals)), level: nil)
    Current.handleURL(try #require(set.deeplink(source: .qrCode)))
    #expect(Current.practiceSet?.practiceSet == set)
    #expect(Current.practiceSet?.source == .qrCode)
    #expect(Current.selectedTab == .settings)
  }

  @Test func aPracticeSetLinkThatNamesNothingShowsTheFailure() {
    Current.handleURL(URL(string: "konjugieren://quiz/set?groups=bogus")!)
    #expect(Current.practiceSet != nil)
    #expect(Current.practiceSet?.practiceSet == nil)
    #expect(Current.practiceSet?.source == .deeplink)
  }

  @Test func theQuizStartLinkOpensTheQuizTab() {
    Current.handleURL(URL(string: "konjugieren://quiz/start")!)
    #expect(Current.selectedTab == .quiz)
    #expect(Current.practiceSet == nil)
  }

  @Test func aLaterLinkReplacesAPracticeSet() {
    Current.handleURL(URL(string: "konjugieren://quiz/set?groups=imperativ")!)
    Current.handleURL(URL(string: "konjugieren://verb/gehen")!)
    #expect(Current.practiceSet == nil)
    #expect(Current.verb?.infinitiv == "gehen")
  }
}

// Nested in QuizTests so that its .serialized trait keeps these from racing it over Current.
extension QuizTests {
  @MainActor
  @Suite("Practice set sessions")
  struct PracticeSetSessionTests {
    @Test func aSessionAsksAtTheSetsLevel() {
      Current.settings.quizLevel = .advanced
      let set = PracticeSet(custom: CustomQuiz(tables: [.präsensIndikativ]), level: .beginner)
      let quiz = Quiz(timerInterval: 0.001, randomSource: SeededRNG(seed: 5))
      quiz.start(scope: set.scope(source: .sharedLink))
      #expect(quiz.level == .beginner)
      #expect(quiz.questions.allSatisfy { $0.conjugationgroup.table == .präsensIndikativ && $0.verb.isIn(.top100) })
      #expect(Current.settings.quizLevel == .advanced)
      quiz.quit()
    }

    @Test func startQuizNamesTheLinkAndTheSetsLevel() {
      Current.settings.quizLevel = .advanced
      let spy = Current.analytics as! AnalyticsSpy
      let before = spy.signalNames.count
      let set = PracticeSet(custom: CustomQuiz(verbSet: .collection(.modals)), level: .elementary)
      let quiz = Quiz(timerInterval: 0.001, randomSource: SeededRNG(seed: 5))
      quiz.start(scope: set.scope(source: .qrCode))
      let signals = Array(zip(spy.signalNames, spy.signalParameters).dropFirst(before))
      let start = signals.first { $0.0 == .startQuiz }?.1
      #expect(start?[ParameterKey.source.rawValue] == "qrCode")
      #expect(start?[ParameterKey.level.rawValue] == "elementary")
      #expect(start?[ParameterKey.customChoice.rawValue] == "verbs")
      #expect(start?[ParameterKey.collection.rawValue] == "modals")
      quiz.quit()
    }

    @Test func aSetsSessionPostsNoScore() {
      let spy = Current.gameCenter as! GameCenterSpy
      let before = spy.submissions.count
      let set = PracticeSet(custom: CustomQuiz(tables: [.präsensIndikativ]), level: .beginner)
      let quiz = Quiz(timerInterval: 0.001, randomSource: SeededRNG(seed: 5))
      quiz.start(scope: set.scope(source: .sharedLink))
      while quiz.isInProgress {
        quiz.submitAnswer(quiz.currentQuestion!.correctAnswer)
      }
      #expect(quiz.canContinue)
      #expect(spy.submissions.count == before)
    }
  }
}
