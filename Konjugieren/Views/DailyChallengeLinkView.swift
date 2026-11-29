// Copyright © 2026 Josh Adams. All rights reserved.

import SwiftUI

/// A challenge opened from a link that the Quiz tab does not start at once: one already taken,
/// whose result it shows and shares, or one from another content version, whose note says the
/// questions may differ from the friend's before Start (Josh, 2026-11-27).
struct DailyChallengeLinkView: View {
  let link: DailyChallengeLink
  let onStart: () -> Void
  @Environment(\.dismiss) private var dismiss
  @Environment(\.horizontalSizeClass) private var sizeClass
  @State private var shareButtonFrame = CGRect.zero

  private var isLarge: Bool {
    sizeClass == .regular
  }

  var body: some View {
    NavigationStack {
      ZStack {
        Color.customBackground
          .ignoresSafeArea()

        ScrollView {
          content
            .padding(Layout.doubleDefaultSpacing)
            .frame(maxWidth: isLarge ? 680 : 560)
            .frame(maxWidth: .infinity)
        }
      }
      .navigationTitle(L.DailyChallenge.title)
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button(L.Navigation.dismiss) {
            dismiss()
          }
          .accessibilityIdentifier("challenge_link_dismiss")
        }
      }
    }
  }

  private var content: some View {
    let result = Current.practice.challengeResult(for: link.key)

    return VStack(spacing: isLarge ? Layout.tripleDefaultSpacing * 2 : Layout.tripleDefaultSpacing) {
      VStack(spacing: Layout.defaultSpacing) {
        Image(systemName: result == nil ? "flag.2.crossed" : "flag.2.crossed.fill")
          .font(.system(size: isLarge ? 120 : 72, weight: .semibold))
          .foregroundStyle(.customYellow)
          .accessibilityHidden(true)

        Text(L.DailyChallenge.title)
          .font(isLarge ? .largeTitle.bold() : .title.bold())
          .fontDesign(.serif)
          .foregroundStyle(.customForeground)
          .accessibilityAddTraits(.isHeader)

        Text(verbatim: "\(link.key.longDate()) · \(link.key.level.localizedName)")
          .font(isLarge ? .title3 : .subheadline)
          .foregroundStyle(.secondary)
          .multilineTextAlignment(.center)
      }

      if link.isFromAnotherVersion {
        Label(L.DailyChallenge.otherVersion, systemImage: "info.circle")
          .font(isLarge ? .title3 : .subheadline)
          .foregroundStyle(.customForeground)
          .fixedSize(horizontal: false, vertical: true)
          .frame(maxWidth: .infinity, alignment: .leading)
          .accessibilityIdentifier("challenge_link_other_version")
      }

      if let result {
        taken(result)
      } else {
        Button {
          dismiss()
          onStart()
        } label: {
          Label(L.Quiz.start, systemImage: "play.fill")
        }
        .funButton()
        .scaleEffect(isLarge ? 1.4 : 1)
        .accessibilityHint(L.Accessibility.dailyChallengeStartHint)
        .accessibilityIdentifier("challenge_link_start")
      }
    }
  }

  private func taken(_ result: DailyChallengeResult) -> some View {
    VStack(spacing: Layout.doubleDefaultSpacing) {
      VStack(spacing: Layout.defaultSpacing) {
        Text(L.DailyChallenge.taken)
          .font(isLarge ? .title3.bold() : .headline)
          .foregroundStyle(.customForeground)
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)

        ChallengeDots(outcomes: result.outcomes, size: isLarge ? 24 : 18)

        Text(verbatim: result.pointsLine)
          .font(isLarge ? .title2.bold() : .title3.bold())
          .foregroundStyle(.customYellow)
      }
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(Text(verbatim: "\(L.DailyChallenge.taken) \(result.spokenSummary)"))
      .accessibilityIdentifier("challenge_link_result")

      Button {
        result.share(anchorRect: shareButtonFrame)
      } label: {
        Label(L.DailyChallenge.share, systemImage: "square.and.arrow.up")
      }
      .funButton()
      .onGeometryChange(for: CGRect.self) { proxy in
        proxy.frame(in: .global)
      } action: { frame in
        shareButtonFrame = frame
      }
      .accessibilityHint(L.Accessibility.dailyChallengeShareHint)
      .accessibilityIdentifier("challenge_link_share")
    }
  }
}
