// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation
@testable import Konjugieren
import SwiftUI
import Testing

@MainActor
@Suite("Review card host")
struct ReviewCardHostTests {
  private let practice = PracticeStore(getterSetter: GetterSetterFake())
  private let settings = Settings(getterSetter: GetterSetterFake())
  private let analytics = AnalyticsSpy()
  private let clock = Clock()

  private final class Clock {
    var now = Date(timeIntervalSince1970: 1_800_000_000)
  }

  private static let monthAgo = Date(timeIntervalSince1970: 1_800_000_000).addingTimeInterval(-30 * 24 * 60 * 60)
  private static let day: TimeInterval = 24 * 60 * 60

  private func host(lookingUp infinitivs: String...) throws -> ReviewCardHost {
    for (offset, infinitiv) in infinitivs.enumerated() {
      practice.recordLookup(try #require(Verb.verbs[infinitiv]), reschedules: true, at: Self.monthAgo.addingTimeInterval(Double(offset) * Self.day))
    }
    let clock = self.clock
    return ReviewCardHost(practice: practice, settings: settings, analytics: analytics) {
      clock.now
    }
  }

  private func reopen(_ host: ReviewCardHost) {
    host.scenePhaseChanged(to: .background)
    host.scenePhaseChanged(to: .active)
  }

  @Test func theCardIsChosenOncePerOpening() throws {
    let host = try host(lookingUp: "singen", "sinken")
    host.listAppeared()
    #expect(host.shownCard?.offer.verb.infinitiv == "singen")

    host.reveal()
    host.listAppeared()
    #expect(host.shownCard?.offer.verb.infinitiv == "singen")
    #expect(host.shownCard?.isRevealed == true)
  }

  @Test func onlyAReturnFromTheBackgroundChoosesAgain() throws {
    let host = try host(lookingUp: "singen", "sinken")
    host.listAppeared()
    host.reveal()

    host.scenePhaseChanged(to: .inactive)
    host.scenePhaseChanged(to: .active)
    #expect(host.shownCard?.offer.verb.infinitiv == "singen")

    host.scenePhaseChanged(to: .background)
    host.scenePhaseChanged(to: .inactive)
    host.scenePhaseChanged(to: .active)
    #expect(host.shownCard?.offer.verb.infinitiv == "sinken")
    #expect(host.shownCard?.isRevealed == false)
  }

  @Test func revealingRecordsOneReviewAndSignalsOnce() throws {
    let host = try host(lookingUp: "singen")
    host.listAppeared()
    host.reveal()
    host.reveal()
    #expect(analytics.signalNames == [.tapRevealReviewCard])
    #expect(practice.cardOffer() == nil)
  }

  @Test func showingSignalsOnce() throws {
    let host = try host(lookingUp: "singen")
    host.listAppeared()
    host.signalShown()
    host.signalShown()
    #expect(analytics.signalNames == [.viewReviewCard])
  }

  @Test func dismissingUnrevealedHidesTheCardForTheDayAndLeavesItsItemsDue() throws {
    let host = try host(lookingUp: "singen", "sinken")
    let dueBefore = practice.dueItems(at: clock.now)
    host.listAppeared()
    host.dismiss()
    #expect(host.shownCard == nil)
    #expect(practice.dueItems(at: clock.now) == dueBefore)
    #expect(practice.dueItems(at: clock.now).count == 6)

    reopen(host)
    #expect(host.shownCard == nil)

    clock.now = Calendar.current.date(byAdding: .day, value: 1, to: clock.now) ?? clock.now
    reopen(host)
    #expect(host.shownCard?.offer.verb.infinitiv == "singen")
  }

  @Test func dismissingARevealedCardHidesNothingElse() throws {
    let host = try host(lookingUp: "singen", "sinken")
    host.listAppeared()
    host.reveal()
    host.dismiss()
    reopen(host)
    #expect(host.shownCard?.offer.verb.infinitiv == "sinken")
  }

  @Test func aLookupAndTwoRevealsDoNotMasterAVerb() throws {
    let singen = try #require(Verb.verbs["singen"])
    clock.now = Self.monthAgo
    practice.recordLookup(singen, reschedules: false, at: clock.now)
    let host = try host()
    for daysLater in [1, 4] {
      clock.now = Self.monthAgo.addingTimeInterval(Double(daysLater) * Self.day)
      reopen(host)
      #expect(host.shownCard?.offer.verb == singen)
      host.reveal()
    }

    for item in PracticeItem.keyConjugations(of: singen) {
      #expect(practice.record.entry(for: item)?.schedule.box == 1)
    }
    #expect(!Mastery.isFullyMastered(singen, in: practice.record))
    #expect(Achievement.progress(in: practice.record)[.tenStrong]?.mastered == 0)
  }

  @Test func theCardOpensItsVerbFromTheReviewCard() throws {
    let host = try host(lookingUp: "singen")
    #expect(host.destination == nil)
    host.listAppeared()
    #expect(host.destination == VerbDestination(verb: try #require(Verb.verbs["singen"]), source: .reviewCard))
  }

  @Test func suppressionHidesTheCardItChoseAndShowsItAgain() throws {
    let host = try host(lookingUp: "singen")
    host.listAppeared()
    settings.reviewCardSuppression = .on
    host.suppressionChanged()
    #expect(host.shownCard == nil)
    #expect(host.card != nil)

    settings.reviewCardSuppression = .off
    host.suppressionChanged()
    #expect(host.shownCard?.offer.verb.infinitiv == "singen")
  }

  @Test func aSuppressedOpeningChoosesWhenSuppressionEnds() throws {
    settings.reviewCardSuppression = .on
    let host = try host(lookingUp: "singen")
    host.listAppeared()
    #expect(host.card == nil)

    settings.reviewCardSuppression = .off
    host.suppressionChanged()
    #expect(host.shownCard?.offer.verb.infinitiv == "singen")
  }
}
