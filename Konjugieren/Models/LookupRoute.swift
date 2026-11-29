// Copyright © 2026 Josh Adams. All rights reserved.

/// Which ways to a verb's page count as looking the verb up, which sends its key conjugations back
/// to the first box. Only search says "I had to look this up": the search list's results, its
/// guess, and Look Up a Verb. A correction's link, My Verbs, a related verb, a collection, the
/// widget, the review card, the Mastery page, and a link only enter items not yet in the record
/// (Josh, 2026-11-27).
enum LookupRoute {
  /// The switch names every source, so that a new one must be placed here, and renaming or
  /// splitting a reporting value cannot silently change review scheduling.
  static func isSearch(_ source: AnalyticsSource) -> Bool {
    switch source {
    case .lookup,
         .search,
         .searchGuess:
      return true
    case .ablautAlone,
         .ablautMixed,
         .browse,
         .challenge,
         .challengeLink,
         .challengeWidget,
         .control,
         .custom,
         .daily,
         .deeplink,
         .family,
         .handoff,
         .infoLink,
         .list,
         .mastery,
         .mistakes,
         .myVerbs,
         .qrCode,
         .quickAction,
         .quizCorrection,
         .recent,
         .recognition,
         .related,
         .reminder,
         .resume,
         .review,
         .reviewCard,
         .sentences,
         .sharedLink,
         .shortcut,
         .speedRound,
         .spotlight,
         .tab,
         .verbEssentials,
         .verbPage,
         .widget:
      return false
    }
  }
}
