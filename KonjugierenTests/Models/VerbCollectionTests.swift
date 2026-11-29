// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import Testing

@MainActor
struct VerbCollectionTests {
  // A parameterized test evaluates its arguments off the main actor, where AblautGroupInfo's
  // groups, isolated by the module's default, cannot be read. So these tests loop instead.
  private var allCollections: [VerbCollection] {
    VerbCollection.featured + AblautGroupInfo.allGroups.map { VerbCollection.ablautGroup($0.exemplar) }
  }

  @Test func everyKeyRoundTrips() {
    for collection in allCollections {
      #expect(VerbCollection(key: collection.key) == collection, "\(collection.key)")
    }
  }

  @Test(arguments: ["", "top99", "ablaut-", "ablaut-nope", "Modals"])
  func unknownKeyFindsNothing(key: String) {
    #expect(VerbCollection(key: key) == nil)
  }

  @Test func everyCollectionHasVerbs() {
    for collection in allCollections {
      #expect(!collection.verbs(region: .north).isEmpty, "\(collection.key)")
    }
  }

  @Test func modalsAreTheSixModalVerbs() {
    let infinitives = Set(VerbCollection.modals.verbs(region: .north).map(\.infinitiv))
    #expect(infinitives == ["dürfen", "können", "mögen", "müssen", "sollen", "wollen"])
  }

  @Test func top100IsTheBand() {
    let verbs = VerbCollection.top100.verbs(region: .north)
    #expect(verbs.count == FrequencyBand.top100.verbCount)
    #expect(verbs.allSatisfy { $0.isIn(.top100) })
  }

  @Test func verbsArriveAlphabetically() {
    let verbs = VerbCollection.top100.verbs(region: .north)
    let expected = Verb.verbsSortedAlphabetically.filter { $0.isIn(.top100) }
    #expect(verbs.map(\.infinitiv) == expected.map(\.infinitiv))
  }

  // The title received the exemplar as stored, so the quiz sheet and the share text kept the ß.
  @Test func ablautGroupTitleFollowsTheRegion() {
    Current.settings.region = .switzerland
    defer { Current.settings.region = .north }
    let title = VerbCollection.ablautGroup("schließen").title

    #expect(title.contains("schliessen"), "\(title)")
    #expect(!title.contains("ß"), "\(title)")
  }

  @Test func progressCountsOpenedVerbsOfTheCollection() {
    let store = LearnerVerbStore(getterSetter: GetterSetterFake())
    for infinitiv in ["können", "sollen", "machen"] {
      if let verb = Verb.verbs[infinitiv] {
        store.recordOpen(verb)
      }
    }
    let progress = VerbCollectionProgress(.modals, learnerVerbs: store)

    #expect(progress == VerbCollectionProgress(opened: 2, total: 6))
    #expect(progress.count == "2/6")
    #expect(progress.text == L.VerbCollection.progress(opened: 2, total: 6))
  }

  @Test(arguments: ["gehen", "kommen", "werden", "fahren"])
  func seinHoldsVerbsThatTakeSein(infinitiv: String) {
    let infinitives = VerbCollection.sein.verbs(region: .north).map(\.infinitiv)
    #expect(infinitives.contains(infinitiv))
  }

  @Test(arguments: ["machen", "haben", "sagen"])
  func seinLeavesOutVerbsThatTakeHaben(infinitiv: String) {
    let infinitives = VerbCollection.sein.verbs(region: .north).map(\.infinitiv)
    #expect(!infinitives.contains(infinitiv))
  }

  @Test(arguments: zip([Region.north, .austria, .switzerland], [false, true, true]))
  func seinFollowsTheRegionForRegionalVerbs(region: Region, includesLiegen: Bool) {
    let infinitives = VerbCollection.sein.verbs(region: region).map(\.infinitiv)
    #expect(infinitives.contains("liegen") == includesLiegen)
  }

  @Test func deeplinkNamesTheCollectionAndSharedLink() throws {
    let url = try #require(VerbCollection.ablautGroup("hängen").deeplink)
    #expect(url.host == URL.listHost)
    #expect(url.pathComponents.last == "ablaut-hängen")
    #expect(url.analyticsSource == .sharedLink)
  }

  @Test func shareTextCarriesBothLinksAndStartsWithTheMostFrequentVerb() throws {
    let text = VerbCollection.modals.shareText(region: .north)
    let link = try #require(VerbCollection.modals.deeplink)
    let mostFrequent = try #require(VerbCollection.modals.verbs(region: .north).min { $0.frequency < $1.frequency })
    #expect(text.contains(link.absoluteString))
    #expect(text.contains(URL.appStore.absoluteString))
    #expect(text.contains("(6 verbs): \(mostFrequent.infinitiv),"))
    #expect(!text.contains("…"))
  }

  @Test func shareTextOfALongListSaysThereIsMore() {
    #expect(VerbCollection.top100.shareText(region: .north).contains(" …"))
  }

  @Test func quizScopeAsksAboutTheCollectionUnranked() {
    let scope = QuizScope.collection(.modals)
    #expect(Set(scope.verbs?.map(\.infinitiv) ?? []) == VerbCollection.modalInfinitives)
    #expect(scope.source == .list)
    #expect(scope.collectionKey == "modals")
    #expect(scope.questionCount == Quiz.questionCount)
    #expect(scope.title == VerbCollection.modals.title)
    #expect(!scope.isRanked)
  }

  @Test func viewSignalNamesTheCollection() {
    let spy = Current.analytics as! AnalyticsSpy
    let initialCount = spy.signalNames.count
    VerbCollection.ablautGroup("gehen").signalView(source: .family)
    #expect(Array(spy.signalNames.dropFirst(initialCount)) == [.viewCollection])
    #expect(spy.signalParameters.last == [
      ParameterKey.collection.rawValue: "ablaut-gehen",
      ParameterKey.source.rawValue: "family"
    ])
  }

  @Test func viewSignalFromACorrectionNamesNoCollection() {
    let spy = Current.analytics as! AnalyticsSpy
    let initialCount = spy.signalNames.count
    VerbCollection.ablautGroup("gehen").signalView(source: .quizCorrection)
    #expect(Array(spy.signalNames.dropFirst(initialCount)) == [.viewCollection])
    #expect(spy.signalParameters.last == [ParameterKey.source.rawValue: "quizCorrection"])
  }

  @Test func aQuizOrAShareNamesAnAblautGroupOnlyAsOne() {
    let group = VerbCollection.ablautGroup("bitten")
    #expect(group.signalValue(for: .startQuiz, source: .custom) == "ablautGroup")
    #expect(group.signalValue(for: .tapShareCollection, source: .family) == "ablautGroup")
    #expect(group.signalValue(for: .viewCollection, source: .family) == "ablautGroup")
    #expect(VerbCollection.ablautGroup("singen").signalValue(for: .viewCollection, source: .family) == "ablaut-singen")
    #expect(VerbCollection.modals.signalValue(for: .startQuiz, source: .custom) == "modals")
    #expect(VerbCollection.sein.signalValue(for: .tapShareCollection, source: .list) == "sein")
    #expect(VerbCollection.top100.signalValue(for: .viewCollection, source: .family) == "top100")
  }

  /// Every route to a quiz over a group of one verb: a custom quiz, a practice set, the group's own
  /// quiz, and the group's practice. A group's key is `ablaut-` and its exemplar, so a value that
  /// contains the verb is one that names it.
  @Test func noQuizOverAOneVerbGroupNamesItsVerb() throws {
    let groups = AblautGroupInfo.allGroups.filter { $0.verbs.count == 1 }
    #expect(!groups.isEmpty)
    let spy = Current.analytics as! AnalyticsSpy
    for group in groups {
      let collection = VerbCollection.ablautGroup(group.exemplar)
      let verb = try #require(group.verbs.first).infinitiv
      let custom = CustomQuiz(verbSet: .collection(collection))
      let routes: [(String, QuizScope)] = [
        ("custom", .custom(custom, myVerbs: [])),
        ("practiceSet", PracticeSet(custom: custom, level: .advanced).scope(source: .sharedLink)),
        ("collection", .collection(collection)),
        ("ablautAlone", .ablautPractice(AblautPracticeSession(exemplar: group.exemplar, mode: .alone)))
      ]
      for (route, scope) in routes {
        let before = spy.signalNames.count
        let quiz = Quiz(timerInterval: 0.001, randomSource: SeededRNG(seed: 1))
        quiz.start(scope: scope)
        quiz.quit()
        let signals = Array(zip(spy.signalNames, spy.signalParameters).dropFirst(before))
        let start = signals.first { $0.0 == .startQuiz }?.1
        #expect(start?[ParameterKey.collection.rawValue] == "ablautGroup", "\(verb) by \(route)")
        for (name, parameters) in signals {
          #expect(!parameters.values.contains { $0.contains(verb) }, "\(verb) by \(route): \(name) \(parameters)")
        }
      }
    }
  }

  /// A view names a group of several verbs, as the browse plan decided, but a group of one only as
  /// a group, since its key is its verb.
  @Test(arguments: [AnalyticsSource.family, .sharedLink, .deeplink])
  func noViewOfAOneVerbGroupNamesItsVerb(source: AnalyticsSource) throws {
    let groups = AblautGroupInfo.allGroups.filter { $0.verbs.count == 1 }
    #expect(groups.count == 18)
    let spy = Current.analytics as! AnalyticsSpy
    for group in groups {
      let verb = try #require(group.verbs.first).infinitiv
      VerbCollection.ablautGroup(group.exemplar).signalView(source: source)
      let parameters = try #require(spy.signalParameters.last)
      #expect(parameters[ParameterKey.collection.rawValue] == "ablautGroup", "\(verb)")
      #expect(!parameters.values.contains { $0.contains(verb) }, "\(verb): \(parameters)")
    }
  }

  @Test func aShareFromAGroupOpenedByACorrectionNamesNoGroup() {
    let spy = Current.analytics as! AnalyticsSpy
    let before = spy.signalNames.count
    VerbCollection.ablautGroup("bitten").signalShare(source: .quizCorrection)
    #expect(Array(spy.signalNames.dropFirst(before)) == [.tapShareCollection])
    #expect(spy.signalParameters.last?.isEmpty == true)
  }

  /// The Ablaut page that a correction opens gives the bar of the group it opened the request's
  /// source, and every other group the page's own.
  @Test func theGroupACorrectionOpenedKeepsItsSource() {
    let request = VerbCollectionRequest(collection: .ablautGroup("bitten"), source: .quizCorrection)
    let list = AblautGroupedVerbList(family: .ablaut, sortOrder: .frequency, collectionRequest: request) { _ in }
    let bitten = AblautGroupInfo(exemplar: "bitten")
    let singen = AblautGroupInfo(exemplar: "singen")
    #expect(list.source(of: bitten) == .quizCorrection)
    #expect(list.source(of: singen) == .family)
  }

  @Test func storeCountsOpenedVerbs() throws {
    let store = LearnerVerbStore(getterSetter: GetterSetterFake())
    let verbs = VerbCollection.modals.verbs(region: .north)
    let können = try #require(Verb.verbs["können"])
    let müssen = try #require(Verb.verbs["müssen"])
    store.recordOpen(können)
    store.toggleStar(müssen)
    #expect(store.openedCount(of: verbs) == 1)
    #expect(store.hasOpened(können))
    #expect(!store.hasOpened(müssen))
  }
}
