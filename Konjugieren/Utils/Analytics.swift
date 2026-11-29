// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

enum ParameterKey: String {
  case collection
  case customChoice
  case deepestSection
  case duration
  case dwell
  case enabled
  case level
  case matchKind
  case method
  case outcome
  case queryLength
  case questionCount
  case questionNumber
  case resultCount
  case resultPosition
  case source
  case starred
  case streak
}

enum AnalyticsName: String {
  case abandonQuiz
  case completeQuiz
  case completeWave
  case finishSearch
  case leaveVerbView
  case loseGame
  case quitQuiz
  case startGame
  case startQuiz
  case tapConjugationgroupArticle
  case tapDailyReminder
  case tapDeleteChatHistory
  case tapExplainError
  case tapKeepPracticeSet
  case tapPlayGame
  case tapRateOrReview
  case tapResetPractice
  case tapRevealReviewCard
  case tapSendTutorMessage
  case tapShareChallenge
  case tapShareCollection
  case tapSharePracticeSet
  case tapShareVerb
  case tapShowOnboarding
  case tapStarVerb
  case tapTestVerb
  case tapViewAchievements
  case tapViewLeaderboard
  case viewCollection
  case viewFamilyBrowseView
  case viewFamilyDetailView
  case viewInfoBrowseView
  case viewInfoView
  case viewMastery
  case viewPracticeSet
  case viewQuizView
  case viewReviewCard
  case viewSettingsView
  case viewTutorView
  case viewVerbBrowseView
  case viewVerbView
}

/// How the learner reached a verb page or a collection, began a search, or began a quiz. The
/// signals share one vocabulary so that a verb page, a search, and a quiz reached from the same
/// surface carry the same value. `docs/feature_architecture.md` says which values each sends.
enum AnalyticsSource: String, CaseIterable {
  case ablautAlone
  case ablautMixed
  case browse
  case challenge
  case challengeLink
  case challengeWidget
  case control
  case custom
  case daily
  case deeplink
  case family
  case handoff
  case infoLink
  case list
  case lookup
  case mastery
  case mistakes
  case myVerbs
  case qrCode
  case quickAction
  case quizCorrection
  case recent
  case recognition
  case related
  case reminder
  case resume
  case review
  case reviewCard
  case search
  case searchGuess
  case sentences
  case sharedLink
  case shortcut
  case speedRound
  case spotlight
  case tab
  case verbEssentials
  case verbPage
  case widget
}

enum SearchOutcome: String, CaseIterable {
  case abandoned
  case noResult
  case opened
}

enum SearchMatchKind: String, CaseIterable {
  case conjugation
  case exactFoldedInfinitive
  case exactInfinitive
  case finitePart
  case foldedConjugation
  case foldedInfinitivePrefix
  case foldedInfinitiveSubstring
  case glossSubstring
  case guess
  case infinitivePrefix
  case infinitiveSubstring
  case none
  case wholeWordGloss
}

// Semantic ordering: top of the verb page to bottom.
enum VerbPageSection: String, CaseIterable, Comparable {
  case header
  case simple
  case compound
  case etymology
  case example
  case related

  nonisolated static func < (lhs: VerbPageSection, rhs: VerbPageSection) -> Bool {
    let order = allCases
    return (order.firstIndex(of: lhs) ?? 0) < (order.firstIndex(of: rhs) ?? 0)
  }
}

/// Coarse bands for counts and durations. The privacy policy promises that nothing typed is
/// sent, and an exact query length or dwell time would come closer to identifying what was
/// typed or read than a band does.
enum AnalyticsBand {
  nonisolated static let noPosition = "none"

  nonisolated static func queryLength(_ length: Int) -> String {
    switch length {
    case ...2:
      return "1-2"
    case 3...5:
      return "3-5"
    case 6...9:
      return "6-9"
    default:
      return "10+"
    }
  }

  nonisolated static func resultCount(_ count: Int) -> String {
    switch count {
    case ...0:
      return "0"
    case 1:
      return "1"
    case 2...10:
      return "2-10"
    default:
      return "11+"
    }
  }

  /// `index` counts from zero, as the list does. The band counts from one, as a reader does.
  nonisolated static func resultPosition(_ index: Int?) -> String {
    guard let index else {
      return noPosition
    }
    switch index {
    case ...0:
      return "1"
    case 1...4:
      return "2-5"
    default:
      return "6+"
    }
  }

  /// From a quiz's start to its quit. `docs/pedagogy_research.md` reads a quit within three seconds
  /// as exploring and one after forty as struggling; the longer bands split a round of ten, which
  /// often runs one to three minutes.
  nonisolated static func quizDuration(_ seconds: TimeInterval) -> String {
    switch seconds {
    case ..<3:
      return "0-3s"
    case ..<15:
      return "3-15s"
    case ..<40:
      return "15-40s"
    case ..<120:
      return "40s-2m"
    default:
      return "2m+"
    }
  }

  nonisolated static func dwell(_ seconds: TimeInterval) -> String {
    switch seconds {
    case ..<5:
      return "0-5s"
    case ..<15:
      return "5-15s"
    case ..<60:
      return "15-60s"
    default:
      return "60s+"
    }
  }
}

protocol Analytics {
  func initialize(appID: String)
  func signal(name: AnalyticsName, parameters: [String: String])
}

extension Analytics {
  func signal(name: AnalyticsName) {
    signal(name: name, parameters: [:])
  }
}
