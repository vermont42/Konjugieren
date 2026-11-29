// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

/// What a quiz asks about, how many questions it asks, and where it was begun.
struct QuizScope {
  /// Which of the app's quizzes this is. Each mode's own state rides in its case, so a scope
  /// cannot be two modes at once, and everything else the scope says it asks of the kind.
  /// `source`, which says only where the quiz was begun for analytics, decides nothing.
  enum Kind {
    /// Verb Essentials over an ablaut group, alone or mixed with the known groups.
    case ablautPractice(AblautPracticeSession)
    /// The Quiz tab's default quiz over the level's band.
    case allVerbs
    /// A day's challenge, the same five questions on every device.
    case challenge(DailyChallenge.Key)
    /// A collection's quiz, over its verbs and the readings it admits.
    case collection(VerbCollection)
    /// The learner's own choice of conjugationgroups and verbs, from the Quiz tab, with the My
    /// Verbs of the moment it began, should the choice be My Verbs.
    case custom(CustomQuiz, myVerbs: [Verb])
    /// The daily session, whose results extend the streak.
    case daily
    case myVerbs([Verb])
    /// A custom quiz opened from a link or a code, asked at the set's level, or at the learner's
    /// when the set carries none.
    case practiceSet(CustomQuiz, level: QuizLevel?)
    /// Name the Conjugation, which shows a conjugation and asks which verb and cell it is.
    case recognition
    /// Review or My Mistakes, which draw from the practice record.
    case recordSession(QuizRecordSession)
    /// Sentences, which asks a conjugation in a short sentence.
    case sentences
    /// The Speed Round, sixty seconds on mastered items.
    case speedRound
    /// Verb Essentials, which asks each verb's three key conjugations together. Nil asks the
    /// strong and mixed verbs of the learner's band.
    case verbEssentials([Verb]?)
    /// Test Me, three questions over the verb page it sits on, about the reading it shows.
    case verbPage(Verb, readingIndex: Int)
  }

  let kind: Kind
  let source: AnalyticsSource

  /// Nil asks about the level's band of verbs. Read from the kind once, when the scope is made,
  /// since a collection's and a band's are filtered from the whole corpus.
  let verbs: [Verb]?

  init(kind: Kind, source: AnalyticsSource) {
    self.kind = kind
    self.source = source
    verbs = Self.verbs(of: kind)
  }

  private static func verbs(of kind: Kind) -> [Verb]? {
    switch kind {
    case .ablautPractice(let session):
      // The draw reads the group and the record itself, so these are only the group's.
      return AblautPracticeGroup.group(session.exemplar)?.verbs ?? []
    case .collection(let collection):
      return collection.verbs()
    case .custom(let custom, let myVerbs):
      return custom.verbSet?.verbs(myVerbs: myVerbs)
    case .myVerbs(let verbs):
      return verbs
    case .practiceSet(let custom, _):
      return custom.verbSet?.verbs(myVerbs: [])
    case .verbEssentials(let verbs):
      return verbs
    case .verbPage(let verb, _):
      return [verb]
    case .allVerbs, .challenge, .daily, .recognition, .recordSession, .sentences, .speedRound:
      return nil
    }
  }

  /// The reading every question asks about. Nil picks one per question.
  var readingIndex: Int? {
    if case .verbPage(_, let readingIndex) = kind {
      return readingIndex
    }
    return nil
  }

  /// The questions of a first round. Verb Essentials asks a verb's three key conjugations at once,
  /// and a Speed Round draws a batch at a time.
  var questionCount: Int {
    switch kind {
    case .ablautPractice, .verbEssentials:
      return Self.verbEssentialsVerbCount * PracticeItem.Stem.allCases.count
    case .challenge:
      return DailyChallenge.questionCount
    case .daily:
      return DailySession.questionCount
    case .speedRound:
      return SpeedRound.batchSize
    case .verbPage:
      return Self.verbPageQuestionCount
    case .allVerbs, .collection, .custom, .myVerbs, .practiceSet, .recognition, .recordSession, .sentences:
      return Quiz.questionCount
    }
  }

  /// What a quiz in a sheet shows as its title. Nil for the Quiz tab, which is titled Quiz, or by
  /// `sessionTitle`.
  var title: String? {
    switch kind {
    case .ablautPractice(let session):
      return session.title
    case .collection(let collection):
      return collection.title
    case .practiceSet:
      return L.PracticeSet.title
    case .verbPage(let verb, _):
      return verb.infinitiv.inUserRegion
    case .allVerbs, .challenge, .custom, .daily, .myVerbs, .recognition, .recordSession, .sentences, .speedRound, .verbEssentials:
      return nil
    }
  }

  /// What the Quiz tab's bar shows while a session runs there, since its questions look like any
  /// quiz's. Nil for a quiz that the bar calls Quiz.
  var sessionTitle: String? {
    switch kind {
    case .ablautPractice, .verbEssentials:
      return L.VerbEssentials.title
    case .challenge:
      return L.DailyChallenge.title
    case .daily:
      return L.DailySession.title
    case .recognition:
      return L.Recognition.title
    case .recordSession(let session):
      return session.title
    case .sentences:
      return L.Sentences.title
    case .speedRound:
      return L.SpeedRound.title
    case .allVerbs, .collection, .custom, .myVerbs, .practiceSet, .verbPage:
      return nil
    }
  }

  /// The collection whose verbs these are, which `startQuiz` names and which chooses the
  /// readings a question may ask.
  var collection: VerbCollection? {
    switch kind {
    case .ablautPractice(let session):
      return session.collection
    case .collection(let collection):
      return collection
    case .custom(let custom, _), .practiceSet(let custom, _):
      return custom.verbSet?.collection
    case .allVerbs, .challenge, .daily, .myVerbs, .recognition, .recordSession, .sentences, .speedRound, .verbEssentials, .verbPage:
      return nil
    }
  }

  var collectionKey: String? {
    collection?.key
  }

  /// The level the quiz asks at whatever the learner's: a challenge's, so that every device asks
  /// the same five, and a practice set's, so that every learner who opens it is asked the same
  /// set. Nil asks at the learner's own level.
  var level: QuizLevel? {
    switch kind {
    case .challenge(let key):
      return key.level
    case .practiceSet(_, let level):
      return level
    case .ablautPractice, .allVerbs, .collection, .custom, .daily, .myVerbs, .recognition, .recordSession, .sentences, .speedRound, .verbEssentials, .verbPage:
      return nil
    }
  }

  /// The learner's own choice of conjugationgroups and verbs, or a practice set's.
  var custom: CustomQuiz? {
    switch kind {
    case .custom(let custom, _), .practiceSet(let custom, _):
      return custom
    case .ablautPractice, .allVerbs, .challenge, .collection, .daily, .myVerbs, .recognition, .recordSession, .sentences, .speedRound, .verbEssentials, .verbPage:
      return nil
    }
  }

  var recordSession: QuizRecordSession? {
    if case .recordSession(let session) = kind {
      return session
    }
    return nil
  }

  var ablautPractice: AblautPracticeSession? {
    if case .ablautPractice(let session) = kind {
      return session
    }
    return nil
  }

  var challenge: DailyChallenge.Key? {
    if case .challenge(let key) = kind {
      return key
    }
    return nil
  }

  /// An ablaut group's practice is Verb Essentials too, over the group's verbs.
  var isVerbEssentials: Bool {
    switch kind {
    case .ablautPractice, .verbEssentials:
      return true
    case .allVerbs, .challenge, .collection, .custom, .daily, .myVerbs, .practiceSet, .recognition, .recordSession, .sentences, .speedRound, .verbPage:
      return false
    }
  }

  var isRecognition: Bool {
    if case .recognition = kind {
      return true
    }
    return false
  }

  var isSentences: Bool {
    if case .sentences = kind {
      return true
    }
    return false
  }

  var isSpeedRound: Bool {
    if case .speedRound = kind {
      return true
    }
    return false
  }

  var isDaily: Bool {
    if case .daily = kind {
      return true
    }
    return false
  }

  var isChallenge: Bool {
    challenge != nil
  }

  /// Only a default quiz posts, to the leaderboard of its level, as Josh decided on 2026-11-13: a
  /// score over a learner's own verbs or conjugationgroups, or over three questions, compares with
  /// nothing. Only its first round posts, and it holds no due items, so every ranked round is the
  /// level's own mix.
  var isRanked: Bool {
    isDefaultQuiz
  }

  /// Only the default quiz mixes in items the practice record says are due, up to
  /// `QuizDraw.dueItemLimit` a round, from Ten More on (Josh, 2026-11-27). A quiz over chosen
  /// verbs or conjugationgroups asks what was chosen.
  var mixesDueItems: Bool {
    isDefaultQuiz
  }

  /// Only the default quiz, and its Ten More, asks a choice question, one a round, at the levels
  /// that have them.
  var mixesChoiceQuestions: Bool {
    isDefaultQuiz
  }

  /// Asked of the kind alone, so that a new mode is unranked and mixes in nothing until it says
  /// otherwise.
  private var isDefaultQuiz: Bool {
    if case .allVerbs = kind {
      return true
    }
    return false
  }

  /// A correction links to its verb's page, except in Test Me, which sits over that page.
  var showsVerbLink: Bool {
    if case .verbPage = kind {
      return false
    }
    return true
  }

  /// Whether a missed question returns later in the round. A challenge's do not, so that its
  /// results are the five questions its shared text reports, and a Speed Round's do not, since
  /// it never stops for a correction.
  var reasks: Bool {
    switch kind {
    case .challenge, .speedRound:
      return false
    case .ablautPractice, .allVerbs, .collection, .custom, .daily, .myVerbs, .practiceSet, .recognition, .recordSession, .sentences, .verbEssentials, .verbPage:
      return true
    }
  }

  /// Whether a question may ask this reading. A collection's quiz asks only the readings that
  /// earn a verb its place.
  func admits(_ reading: Reading, region: Region = Current.settings.region) -> Bool {
    collection?.admits(reading, region: region) ?? true
  }

  /// A Review or My Mistakes session's length is the number of items due or missed, when fewer
  /// than ten, so its signals carry neither the questions asked nor the question reached: either
  /// would tell how many answers were wrong, and no signal carries accuracy. A
  /// mixed ablaut round can be short too, when the known groups hold few verbs, and which groups
  /// are known comes from the learner's answers. A Speed Round's length is how many questions the
  /// learner answered in a minute, which measures the answers themselves.
  var sendsQuestionCounts: Bool {
    switch kind {
    case .ablautPractice(let session):
      return session.mode != .mixed
    case .recordSession, .speedRound:
      return false
    case .allVerbs, .challenge, .collection, .custom, .daily, .myVerbs, .practiceSet, .recognition, .sentences, .verbEssentials, .verbPage:
      return true
    }
  }

  /// Whether a round after the first sends `completeQuiz`, `quitQuiz`, or `abandonQuiz`. A Review
  /// or My Mistakes session offers another round only while due or missed items remain, so any
  /// signal from a second round would say that more than ten were missed. It signals its first
  /// round alone (Josh, 2026-11-27 and 2026-11-29).
  var signalsLaterRounds: Bool {
    switch kind {
    case .recordSession:
      return false
    case .ablautPractice, .allVerbs, .challenge, .collection, .custom, .daily, .myVerbs, .practiceSet, .recognition, .sentences, .speedRound, .verbEssentials, .verbPage:
      return true
    }
  }

  /// A Review, My Mistakes, or ablaut-group session asks the same whatever the level.
  var asksByLevel: Bool {
    switch kind {
    case .ablautPractice, .recordSession:
      return false
    case .allVerbs, .challenge, .collection, .custom, .daily, .myVerbs, .practiceSet, .recognition, .sentences, .speedRound, .verbEssentials, .verbPage:
      return true
    }
  }

  /// Whether the quiz draws from its pool, as the default quiz, a custom quiz, a practice set, a
  /// collection's, My Verbs', and Test Me do, so that it can run out of questions to ask.
  var drawsFromPool: Bool {
    switch kind {
    case .allVerbs, .collection, .custom, .myVerbs, .practiceSet, .verbPage:
      return true
    case .ablautPractice, .challenge, .daily, .recognition, .recordSession, .sentences, .speedRound, .verbEssentials:
      return false
    }
  }

  /// A quiz whose verbs the learner did not list is balanced as the default quiz is. A custom
  /// quiz's bands and corpus are chosen for their size, not their verbs, and are balanced too.
  var mixesVerbs: Bool {
    switch kind {
    case .custom(let custom, _), .practiceSet(let custom, _):
      return custom.verbSet?.mixesVerbs ?? true
    case .verbEssentials(let verbs):
      return verbs == nil
    case .ablautPractice, .collection, .myVerbs, .verbPage:
      return false
    case .allVerbs, .challenge, .daily, .recognition, .recordSession, .sentences, .speedRound:
      return true
    }
  }

  /// Whether a round's questions ask three distinct cells and no participle, as Test Me's three
  /// do, so that three questions over one verb show three of its conjugations.
  var asksDistinctCells: Bool {
    if case .verbPage = kind {
      return true
    }
    return false
  }

  func pool(level: QuizLevel) -> [QuizPoolEntry] {
    custom?.pool(level: level) ?? level.pool
  }

  /// Whether the results offer Ten More, or for Verb Essentials five more verbs. Every quiz does but
  /// a verb page's three questions, a Speed Round, whose results offer a new round instead, a
  /// daily session, whose next session is one of its own, and a challenge, taken once.
  var continues: Bool {
    switch kind {
    case .challenge, .daily, .speedRound, .verbPage:
      return false
    case .ablautPractice, .allVerbs, .collection, .custom, .myVerbs, .practiceSet, .recognition, .recordSession, .sentences, .verbEssentials:
      return true
    }
  }

  /// Whether the quiz shows a Live Activity. Test Me's three questions and a challenge's five are
  /// over before one would be noticed, and a Speed Round shows none either. A daily session, which
  /// does not continue, is long enough to want one.
  var showsLiveActivity: Bool {
    switch kind {
    case .challenge, .speedRound, .verbPage:
      return false
    case .ablautPractice, .allVerbs, .collection, .custom, .daily, .myVerbs, .practiceSet, .recognition, .recordSession, .sentences, .verbEssentials:
      return true
    }
  }

  static let verbPageQuestionCount = 3

  static let allVerbs = QuizScope(kind: .allVerbs, source: .tab)

  static func myVerbs(_ verbs: [Verb]) -> QuizScope {
    QuizScope(kind: .myVerbs(verbs), source: .myVerbs)
  }

  static func verbPage(_ verb: Verb, readingIndex: Int) -> QuizScope {
    QuizScope(kind: .verbPage(verb, readingIndex: readingIndex), source: .verbPage)
  }
}
