// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

/// What the Quiz tab's hub shows of the practice record, computed once a render from one date.
/// Every date the hub shows is a day's: a due date falls at the start of a day, and the streak, the
/// challenge, and the last result's "yesterday" count days. So the hub needs a new date only when
/// the day changes, and a test can give it any.
struct QuizHubModel {
  /// Review or My Mistakes: how many questions it can ask, and what its row says.
  struct RecordRow: Equatable {
    let session: QuizRecordSession
    let askableCount: Int
    let detail: String

    var canStart: Bool {
      askableCount > 0
    }
  }

  let date: Date
  let streak: DailyStreak.Status
  /// Today's challenge at the learner's level.
  let challengeKey: DailyChallenge.Key
  let challengeResult: DailyChallengeResult?
  /// Review, then My Mistakes.
  let recordRows: [RecordRow]
  let masteryDetail: String
  let lastResult: LastQuizResult?
  /// Whole days since the last result, none fewer than zero, since a clock set back would
  /// otherwise make the last quiz tomorrow's.
  let lastResultDaysAgo: Int?
  let levelBest: Int?
  let hasSentences: Bool
  /// The mastered items the Speed Round can ask, at any level, since a mastered item stays
  /// mastered when the level changes.
  let speedRoundMasteredCount: Int
  let speedRoundBest: Int?

  init(practice: PracticeStore, level: QuizLevel, at date: Date) {
    self.date = date
    streak = practice.streakStatus(at: date)
    challengeKey = DailyChallenge.Key(date: date, level: level)
    challengeResult = practice.challengeResult(for: challengeKey)
    let daysUntilNextDue = practice.daysUntilNextDue(at: date)
    recordRows = [QuizRecordSession.review, .mistakes].map { session in
      let count = session.askableCount(from: practice, at: date)
      return RecordRow(session: session, askableCount: count, detail: session.hubDetail(count: count, daysUntilNextDue: daysUntilNextDue))
    }
    let mastery = Mastery(level: level, record: practice.record)
    masteryDetail = L.Mastery.hubSummary(mastery.masteredPatternCount, mastery.patternCount, mastery.masteredVerbCount, mastery.verbCount)
    lastResult = practice.lastResult
    lastResultDaysAgo = practice.lastResult.flatMap { PracticeRecord.daysBetween($0.date, and: date, calendar: practice.calendar) }.map { max($0, 0) }
    levelBest = practice.levelBest(at: level)
    hasSentences = !GapSentences.askable(at: level).isEmpty
    speedRoundMasteredCount = SpeedRound.masteredItems(in: practice.record).count
    speedRoundBest = practice.speedRoundBest
  }

  var dailySystemImage: String {
    streak.length > 0 ? "flame.fill" : "calendar"
  }

  var challengeDetail: String {
    challengeResult.map { L.DailyChallenge.doneToday($0.pointsLine) } ?? L.DailyChallenge.description
  }

  var opensSpeedRound: Bool {
    speedRoundMasteredCount >= SpeedRound.minimumMasteredCount
  }

  var speedRoundDetail: String {
    guard opensSpeedRound else {
      return L.SpeedRound.locked(needed: SpeedRound.minimumMasteredCount, mastered: speedRoundMasteredCount)
    }
    return speedRoundBest.map { L.SpeedRound.descriptionWithBest($0) } ?? L.SpeedRound.description
  }

  var sentencesDetail: String {
    hasSentences ? L.Sentences.description : L.Sentences.empty
  }
}

/// What the Custom segment can start, which its description, Start, and Start's hint all read.
struct CustomQuizStatus: Equatable {
  /// Nothing chosen yet.
  let isEmpty: Bool
  /// A custom quiz kept from an earlier launch may name My Verbs after they have been cleared.
  let lacksMyVerbs: Bool
  /// A custom quiz of cells German lacks, such as the modals' Imperativ.
  let asksNothing: Bool
  /// The length of a choice that holds fewer than ten questions, which it asks once each in a
  /// shorter round. Nil for a full round.
  let shortRound: Int?

  init(custom: CustomQuiz, myVerbs: [Verb], level: QuizLevel) {
    let scope = QuizScope.custom(custom, myVerbs: myVerbs)
    isEmpty = custom.isEmpty
    lacksMyVerbs = custom.verbSet == .myVerbs && myVerbs.isEmpty
    asksNothing = !scope.asksAnything(level: level)
    let length = scope.firstRoundLength(level: level)
    shortRound = length < Quiz.questionCount ? length : nil
  }

  var canStart: Bool {
    !isEmpty && !lacksMyVerbs && !asksNothing
  }

  var description: String {
    if isEmpty {
      return L.CustomQuiz.emptyDescription
    }
    if lacksMyVerbs {
      return L.Quiz.myVerbsEmpty
    }
    return asksNothing ? L.CustomQuiz.asksNothing : shortRound.map(L.CustomQuiz.fewQuestions) ?? L.CustomQuiz.description
  }

  var startHint: String {
    asksNothing ? L.CustomQuiz.asksNothing : shortRound.map(L.CustomQuiz.fewQuestions) ?? L.Accessibility.customQuizStartHint
  }
}

extension QuizRecordSession {
  /// What the session's row on the hub says: how many questions wait, or, for Review with none,
  /// when the next is due.
  func hubDetail(count: Int, daysUntilNextDue: Int?) -> String {
    switch self {
    case .mistakes:
      return count > 0 ? L.PracticeSession.mistakesCount(count) : L.PracticeSession.mistakesEmpty
    case .review:
      if count > 0 {
        return L.PracticeSession.reviewCount(count)
      }
      return daysUntilNextDue.map { L.PracticeSession.reviewNextDue($0) } ?? L.PracticeSession.reviewEmpty
    }
  }
}
