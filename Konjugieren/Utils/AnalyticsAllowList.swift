// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

/// Every parameter each signal may carry, and every value each may take. `AnalyticsSpy` checks
/// each signal against it, so that any test that drives a quiz, a search, or a page also guards
/// Decision 5: no signal carries an answer, a score, an accuracy, or a verb. A new key or value
/// belongs here only once the privacy policy, or its pending file, says it is sent.
enum AnalyticsAllowList {
  enum Values {
    case nonNegativeInteger
    case oneOf(Set<String>)

    func admits(_ value: String) -> Bool {
      switch self {
      case .nonNegativeInteger:
        return !value.isEmpty && value.allSatisfy(\.isASCIIDigit)
      case .oneOf(let values):
        return values.contains(value)
      }
    }
  }

  static func violations(name: AnalyticsName, parameters: [String: String]) -> [String] {
    let allowed = allowedParameters(for: name)
    return parameters.keys.sorted().compactMap { key in
      guard let parameterKey = ParameterKey(rawValue: key), let values = allowed[parameterKey] else {
        return "\(name.rawValue) may not carry \(key)"
      }
      guard let value = parameters[key], values.admits(value) else {
        return "\(name.rawValue)'s \(key) may not be \(parameters[key] ?? "")"
      }
      return nil
    }
  }

  // swiftlint:disable:next cyclomatic_complexity
  static func allowedParameters(for name: AnalyticsName) -> [ParameterKey: Values] {
    switch name {
    case .abandonQuiz:
      return [.level: levels, .questionNumber: .nonNegativeInteger, .source: sources]
    case .completeQuiz:
      return [.level: levels, .questionCount: .nonNegativeInteger, .source: sources, .streak: streaks]
    case .finishSearch:
      return [
        .matchKind: .oneOf(Set(SearchMatchKind.allCases.map(\.rawValue))),
        .outcome: .oneOf(Set(SearchOutcome.allCases.map(\.rawValue))),
        .queryLength: .oneOf(["1-2", "3-5", "6-9", "10+"]),
        .resultCount: .oneOf(["0", "1", "2-10", "11+"]),
        .resultPosition: .oneOf([AnalyticsBand.noPosition, "1", "2-5", "6+"]),
        .source: sources
      ]
    case .leaveVerbView:
      return [
        .deepestSection: .oneOf(Set(VerbPageSection.allCases.map(\.rawValue))),
        .dwell: .oneOf(["0-5s", "5-15s", "15-60s", "60s+"])
      ]
    case .quitQuiz:
      return [
        .duration: .oneOf(["0-3s", "3-15s", "15-40s", "40s-2m", "2m+"]),
        .level: levels,
        .questionNumber: .nonNegativeInteger,
        .source: sources
      ]
    case .startQuiz:
      return [.collection: quizAndShareCollections, .customChoice: customChoices, .level: levels, .source: sources]
    case .tapDailyReminder:
      return [.enabled: .oneOf(["false", "true", "denied"])]
    case .tapShareChallenge:
      return [.level: levels]
    case .tapShareCollection:
      return [.collection: quizAndShareCollections]
    case .tapSharePracticeSet:
      return [.customChoice: customChoices, .method: .oneOf([PracticeSet.linkMethod, PracticeSet.qrCodeMethod])]
    case .tapStarVerb:
      return [.starred: .oneOf(["false", "true"])]
    case .tapViewAchievements, .tapViewLeaderboard, .viewVerbView:
      return [.source: sources]
    case .viewCollection:
      return [.collection: viewedCollections, .source: sources]
    case .viewPracticeSet:
      return [.outcome: .oneOf(["invalid", "opened"]), .source: sources]
    case .completeWave, .loseGame, .startGame, .tapConjugationgroupArticle, .tapDeleteChatHistory, .tapExplainError, .tapKeepPracticeSet, .tapPlayGame, .tapRateOrReview, .tapResetPractice, .tapRevealReviewCard, .tapSendTutorMessage, .tapShareVerb, .tapShowOnboarding, .tapTestVerb, .viewFamilyBrowseView, .viewFamilyDetailView, .viewInfoBrowseView, .viewInfoView, .viewMastery, .viewQuizView, .viewReviewCard, .viewSettingsView, .viewTutorView, .viewVerbBrowseView:
      return [:]
    }
  }

  private static let levels = Values.oneOf(Set(QuizLevel.allCases.map(\.rawValue)))
  private static let sources = Values.oneOf(Set(AnalyticsSource.allCases.map(\.rawValue)))
  private static let streaks = Values.oneOf(["1", "2-6", "7-29", "30+"])
  private static let customChoices = Values.oneOf(["both", "conjugationgroups", "verbs"])
  private static let featuredCollections = Set(VerbCollection.featured.map(\.key))

  // A quiz or a share names an ablaut group only as one, since a one-verb group's key is its verb
  // (Josh, 2026-11-27). Only a view, outside a correction, names a group, as the browse plan
  // decided, and only a group of several verbs (2026-11-29).
  private static let quizAndShareCollections = Values.oneOf(featuredCollections.union([VerbCollection.ablautGroupSignalValue]))
  private static let viewedCollections = Values.oneOf(
    featuredCollections
      .union([VerbCollection.ablautGroupSignalValue])
      .union(
        AblautGroupInfo.allGroups
          .filter { !VerbCollection.oneVerbAblautExemplars.contains($0.exemplar) }
          .map { VerbCollection.ablautGroup($0.exemplar).key }
      )
  )
}

private extension Character {
  var isASCIIDigit: Bool {
    isASCII && isNumber
  }
}
