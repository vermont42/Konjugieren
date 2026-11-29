// Copyright © 2026 Josh Adams. All rights reserved.

import Observation
import UIKit

@MainActor var Current = World.chooseWorld()

@MainActor
@Observable
class World {
  var settings: Settings
  var gameCenter: GameCenter
  let getterSetter: GetterSetter
  var languageModelService: LanguageModelService
  var reviewPrompter: ReviewPrompter
  var soundPlayer: SoundPlayer
  var utterer: Utterer
  var fatalError: FatalError
  var analytics: Analytics
  var session: URLSession
  var learnerVerbs: LearnerVerbStore
  var practice: PracticeStore
  var reminderScheduler: ReminderScheduler
  var liveActivities: LiveActivities
  var spotlightIndex: SpotlightIndex
  var verb: Verb?
  var verbSource: AnalyticsSource = .deeplink
  var verbMarks: MarkedConjugations?
  var family: String?
  var collection: VerbCollectionRequest?
  var info: Info?
  var searchRequest: SearchRequest?
  var practiceSet: PracticeSetRequest?
  /// A daily session the Quiz tab should start, asked for by the reminder.
  var dailySessionRequest: DailySessionRequest?
  /// A daily challenge the Quiz tab should start, asked for by a shared link or the quiz widget.
  var challengeRequest: DailyChallengeRequest?
  var selectedTab: TabSelection = .verbs
  var shouldNavigateToTutor = false

  init(settings: Settings, gameCenter: GameCenter, getterSetter: GetterSetter, languageModelService: LanguageModelService, reviewPrompter: ReviewPrompter, soundPlayer: SoundPlayer, utterer: Utterer, fatalError: FatalError, analytics: Analytics, session: URLSession, learnerVerbs: LearnerVerbStore, practice: PracticeStore, reminderScheduler: ReminderScheduler, liveActivities: LiveActivities, spotlightIndex: SpotlightIndex) {
    self.settings = settings
    self.gameCenter = gameCenter
    self.getterSetter = getterSetter
    self.languageModelService = languageModelService
    self.reviewPrompter = reviewPrompter
    self.soundPlayer = soundPlayer
    self.utterer = utterer
    self.fatalError = fatalError
    self.analytics = analytics
    self.session = session
    self.learnerVerbs = learnerVerbs
    self.practice = practice
    self.reminderScheduler = reminderScheduler
    self.liveActivities = liveActivities
    self.spotlightIndex = spotlightIndex
  }

  nonisolated static let isRunningUnitTests = NSClassFromString("XCTestCase") != nil

  static func chooseWorld() -> World {
    isRunningUnitTests ? World.unitTest : World.real
  }

  static let real: World = {
    let getterSetter = GetterSetterReal()
    let settings = Settings(getterSetter: getterSetter)
    let sharedGetterSetter = GetterSetterReal(userDefaults: WidgetConstants.sharedDefaults ?? .standard)
    return World(settings: settings, gameCenter: GameCenterReal(), getterSetter: getterSetter, languageModelService: LanguageModelServiceReal(), reviewPrompter: ReviewPrompterReal(settings: settings), soundPlayer: SoundPlayerReal(), utterer: UttererReal(), fatalError: FatalErrorReal(), analytics: AnalyticsReal(), session: .shared, learnerVerbs: LearnerVerbStore(getterSetter: sharedGetterSetter), practice: PracticeStore(getterSetter: sharedGetterSetter), reminderScheduler: ReminderSchedulerReal(), liveActivities: LiveActivitiesReal(), spotlightIndex: SpotlightIndexReal())
  }()

  static let unitTest: World = {
    let getterSetter = GetterSetterFake()
    let settings = Settings(getterSetter: getterSetter)
    return World(settings: settings, gameCenter: GameCenterSpy(), getterSetter: getterSetter, languageModelService: LanguageModelServiceDummy(), reviewPrompter: ReviewPrompterDummy(), soundPlayer: SoundPlayerDummy(), utterer: UttererDummy(), fatalError: FatalErrorSpy(), analytics: AnalyticsSpy(), session: .stubSession(ratingsCount: 1), learnerVerbs: LearnerVerbStore(getterSetter: GetterSetterFake()), practice: PracticeStore(getterSetter: GetterSetterFake()), reminderScheduler: ReminderSchedulerSpy(), liveActivities: LiveActivitiesSpy(), spotlightIndex: SpotlightIndexSpy())
  }()

  static let viewVerbActivityType = "biz.joshadams.Konjugieren.viewVerb"

  private func clearDeeplinkTargets() {
    verb = nil
    verbMarks = nil
    family = nil
    collection = nil
    info = nil
    searchRequest = nil
    practiceSet = nil
    dailySessionRequest = nil
    challengeRequest = nil
  }

  /// Shows the verb list with its search field. A nil `text` keeps what the field holds, as
  /// Command-F does; an empty one clears it.
  func openSearch(text: String?, source: AnalyticsSource) {
    clearDeeplinkTargets()
    selectedTab = .verbs
    searchRequest = SearchRequest(text: text, source: source)
  }

  func handleUserActivity(_ userActivity: NSUserActivity) {
    guard
      userActivity.activityType == Self.viewVerbActivityType,
      let infinitiv = userActivity.userInfo?["infinitiv"] as? String
    else {
      return
    }
    if let url = URL.verbDeeplink(infinitiv, source: .handoff) {
      handleURL(url)
    }
  }

  /// The grammar is in docs/feature_architecture.md § Deeplink System.
  func handleURL(_ url: URL) {
    guard url.isDeeplink else {
      return
    }

    // The search route alone takes no target, so it comes before the check for one.
    if url.host == URL.searchHost {
      if url.pathComponents.count <= 1 {
        openSearch(text: url.deeplinkQueryValue(named: URL.searchTextQueryName) ?? "", source: url.analyticsSource ?? .deeplink)
      }
      return
    }

    guard url.hasExpectedNumberOfDeeplinkComponents else {
      return
    }

    // Pending targets are cleared only once a route has found its own, so that a link to
    // nothing leaves a pending search or practice set where it was.
    let target = url.pathComponents[1]
    let source = url.analyticsSource ?? .deeplink
    switch url.host {
    case URL.verbHost:
      guard let found = target == "random" ? VerbDraw.randomVerb(myVerbs: learnerVerbs.myVerbs) : Verb.verbs[target] else {
        return
      }
      clearDeeplinkTargets()
      verbSource = source
      verbMarks = url.deeplinkQueryValue(named: URL.matchQueryName).flatMap { MarkedConjugations(text: $0, on: found) }
      verb = found
      selectedTab = .verbs
    case URL.quizHost:
      clearDeeplinkTargets()
      // A practice set shows over whatever tab is open, as a sheet with Start.
      if target == URL.practiceSetTarget {
        practiceSet = PracticeSetRequest(practiceSet: PracticeSet(url: url), source: source)
      } else if target == URL.dailySessionTarget {
        dailySessionRequest = DailySessionRequest(source: source)
        selectedTab = .quiz
      } else if target == URL.challengeTarget {
        challengeRequest = Self.challengeRequest(in: url, level: settings.quizLevel, source: source)
        selectedTab = .quiz
      } else {
        selectedTab = .quiz
      }
    case URL.familyHost:
      guard BrowseableFamily(rawValue: target) != nil else {
        return
      }
      clearDeeplinkTargets()
      family = target
      selectedTab = .families
    case URL.listHost:
      guard let found = VerbCollection(key: target) else {
        return
      }
      clearDeeplinkTargets()
      collection = VerbCollectionRequest(collection: found, source: source)
      selectedTab = .families
    case URL.infoHost:
      guard let found = Info.info(deeplinkTarget: target) else {
        return
      }
      clearDeeplinkTargets()
      info = found
      selectedTab = .info
    default:
      return
    }
  }
}

extension World {
  /// The challenge a link names. A link without a valid date asks for today's, and one without a
  /// level asks at the learner's.
  static func challengeKey(in url: URL, level: QuizLevel) -> DailyChallenge.Key? {
    guard let day = url.deeplinkQueryValue(named: URL.dateQueryName) else {
      return nil
    }
    let linkedLevel = url.deeplinkQueryValue(named: URL.levelQueryName).flatMap(QuizLevel.init(rawValue:)) ?? level
    return DailyChallenge.Key(dayString: day, level: linkedLevel)
  }

  /// What a `quiz/challenge` link asks the Quiz tab to start, with the version of the app that made
  /// it. Nil for a day that has begun nowhere, which only a hand-made link can name.
  static func challengeRequest(in url: URL, level: QuizLevel, source: AnalyticsSource, now: Date = .now) -> DailyChallengeRequest? {
    let key = challengeKey(in: url, level: level)
    if let key, !key.hasBegun(at: now) {
      return nil
    }
    return DailyChallengeRequest(key: key, source: source, version: url.deeplinkQueryValue(named: URL.versionQueryName))
  }
}

/// A collection to show in the Families tab, and the surface that asked: a deeplink, or a row.
struct VerbCollectionRequest: Hashable {
  let collection: VerbCollection
  let source: AnalyticsSource
}

/// A request, from a deeplink or a command, that the verb list show its search field.
struct SearchRequest: Equatable {
  /// Nil keeps what the field holds.
  let text: String?
  let source: AnalyticsSource
}
