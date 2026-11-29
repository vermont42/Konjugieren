// Copyright © 2026 Josh Adams. All rights reserved.

import SwiftUI
import TipKit

struct FamilyDetailView: View {
  let family: BrowseableFamily
  /// An ablaut group's collection that a link asked for: the page opens with it expanded and
  /// scrolled to.
  var collectionRequest: VerbCollectionRequest?
  let navigateToVerb: (Verb) -> Void
  @State private var sortOrder = SortOrder.alphabetical

  var body: some View {
    ZStack {
      Color.customBackground
        .ignoresSafeArea()

      ScrollViewReader { proxy in
        ScrollView {
          VStack(alignment: .leading, spacing: 0) {
            HStack {
              Image(systemName: family.systemImageName)
                .font(.largeTitle)
                .foregroundStyle(.customYellow)
              Text(family.displayName)
                .font(.largeTitle.bold())
                .foregroundStyle(.customYellow)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.bottom, 16)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            .germanPronunciation(forReal: UserLocale.isGerman)

            RichTextView(blocks: family.longDescription.richTextBlocks)
              .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
              .konjCard()

            SortOrderPicker(selection: $sortOrder)
              .padding(.top, Layout.doubleDefaultSpacing)
              .accessibilityIdentifier("family_sort_order")

            if family.hasPrefixList {
              PrefixGroupedVerbList(family: family, sortOrder: sortOrder, navigateToVerb: navigateToVerb)
            } else if family.hasAblautList {
              AblautGroupedVerbList(family: family, sortOrder: sortOrder, collectionRequest: collectionRequest, navigateToVerb: navigateToVerb)
            } else {
              VerbListSection(verbs: family.verbs.sorted(by: sortOrder), navigateToVerb: navigateToVerb)
            }
          }
          .padding(.horizontal, Layout.doubleDefaultSpacing)
        }
        .task {
          guard let collectionRequest else {
            return
          }
          // The expanded group must be laid out before the scroll can find it.
          try? await Task.sleep(for: .milliseconds(300))
          withAnimation {
            proxy.scrollTo(collectionRequest.collection.key, anchor: .top)
          }
        }
      }
      .navigationBarTitleDisplayMode(.inline)
    }
    .onAppear {
      Current.analytics.signal(name: .viewFamilyDetailView)
      ExploreFamiliesTip().invalidate(reason: .actionPerformed)
    }
  }
}

struct PrefixGroupedVerbList: View {
  let family: BrowseableFamily
  let sortOrder: SortOrder
  let navigateToVerb: (Verb) -> Void
  @Environment(\.horizontalSizeClass) private var sizeClass

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      ForEach(family.verbsByPrefix, id: \.section.id) { group in
        PrefixHeaderView(section: group.section)

        if sizeClass == .regular {
          LazyVGrid(columns: [GridItem(.adaptive(minimum: Layout.verbGridMinimum))], spacing: 0) {
            ForEach(group.verbs.sorted(by: sortOrder)) { verb in
              VerbRow(verb: verb, showFamilyBadge: true) { navigateToVerb(verb) }
            }
          }
        } else {
          ForEach(group.verbs.sorted(by: sortOrder)) { verb in
            VerbRow(verb: verb, showFamilyBadge: true) { navigateToVerb(verb) }

            Divider()
          }
        }
      }
    }
    .padding(.top, 24)
  }
}

struct PrefixHeaderView: View {
  let section: PrefixSection

  var body: some View {
    switch section {
    case .curated(let meaning):
      CuratedPrefixHeaderView(prefix: meaning)
    case .other:
      Text(L.FamilyDetail.otherPrefixesHeading)
        .font(.title2.bold())
        .foregroundStyle(.customYellow)
        .accessibilityAddTraits(.isHeader)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }
  }
}

struct CuratedPrefixHeaderView: View {
  let prefix: PrefixMeaning

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(prefix.prefix)
        .font(.title2.bold())
        .foregroundStyle(.customYellow)
        .accessibilityAddTraits(.isHeader)

      HStack(spacing: 4) {
        Text("\(Image("EmojiEnglandFlag").renderingMode(.original))")
        Text(prefix.englishMeaning)
          .foregroundStyle(.customForeground)
      }
      .font(.subheadline)

      HStack(spacing: 4) {
        Text("\(Image("EmojiHorse").renderingMode(.original))")
        Text(prefix.pie)
          .foregroundStyle(.customYellow)
          .italic()
        Text("• \(prefix.pieMeaning)")
          .foregroundStyle(.customForeground)
      }
      .font(.subheadline)
    }
    .padding(.top, 16)
    .padding(.bottom, 8)
  }
}

struct VerbRow: View {
  let verb: Verb
  var showFamilyBadge = false
  var showsLookedUp = false
  var leadingInset: CGFloat = 0
  let navigate: () -> Void

  var body: some View {
    HStack {
      VStack(alignment: .leading, spacing: 2) {
        Text(verb.infinitiv.inUserRegion)
          .font(.callout)
          .foregroundStyle(.customYellow)
          .germanPronunciation()
          .accessibilityAddTraits(UserLocale.isGerman ? .isButton : [])
          .accessibilityRemoveTraits(UserLocale.isGerman ? [] : .isButton)
          .accessibilityAction { navigate() }
        Text(verb.translation)
          .font(.footnote)
          .foregroundStyle(.customForeground)
          .englishPronunciation()
          .accessibilityAddTraits(UserLocale.isEnglish ? .isButton : [])
          .accessibilityRemoveTraits(UserLocale.isEnglish ? [] : .isButton)
          .accessibilityAction { navigate() }
      }
      .padding(.leading, leadingInset)

      Spacer()

      if showsLookedUp, Current.learnerVerbs.hasOpened(verb) {
        Image(systemName: "checkmark.circle.fill")
          .font(.footnote)
          .foregroundStyle(.customYellow)
          .accessibilityLabel(L.VerbCollection.lookedUp)
      }

      if showFamilyBadge {
        Text(verb.family.displayName)
          .font(.footnote)
          .foregroundStyle(.secondary)
      }

      Image(systemName: "chevron.right")
        .font(.caption)
        .foregroundStyle(.secondary)
        .accessibilityHidden(true)
    }
    .padding(.vertical, 8)
    .contentShape(Rectangle())
    .onTapGesture { navigate() }
  }
}

struct VerbListSection: View {
  let verbs: [Verb]
  var showsLookedUp = false
  let navigateToVerb: (Verb) -> Void
  @Environment(\.horizontalSizeClass) private var sizeClass

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text(L.FamilyDetail.verbsHeading)
        .font(.title2.bold())
        .foregroundStyle(.customYellow)
        .padding(.top, 24)
        .accessibilityAddTraits(.isHeader)

      if sizeClass == .regular {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: Layout.verbGridMinimum))], spacing: 0) {
          ForEach(verbs) { verb in
            VerbRow(verb: verb, showsLookedUp: showsLookedUp) { navigateToVerb(verb) }
          }
        }
      } else {
        LazyVStack(spacing: 0) {
          ForEach(verbs) { verb in
            VerbRow(verb: verb, showsLookedUp: showsLookedUp) { navigateToVerb(verb) }

            Divider()
          }
        }
      }
    }
  }
}

struct AblautGroupedVerbList: View {
  let family: BrowseableFamily
  let sortOrder: SortOrder
  var collectionRequest: VerbCollectionRequest?
  let navigateToVerb: (Verb) -> Void
  @State private var expandedGroups: Set<String> = []
  @State private var hasHonoredRequest = false

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      LazyVStack(spacing: 0) {
        ForEach(family.ablautGroups) { group in
          let groupSource = source(of: group)
          AblautGroupSection(
            group: group,
            sortOrder: sortOrder,
            source: groupSource,
            isExpanded: expandedGroups.contains(group.exemplar),
            onToggle: {
              if expandedGroups.contains(group.exemplar) {
                expandedGroups.remove(group.exemplar)
              } else {
                expandedGroups.insert(group.exemplar)
                VerbCollection.ablautGroup(group.exemplar).signalView(source: groupSource)
              }
            },
            navigateToVerb: navigateToVerb
          )
          .id(VerbCollection.ablautGroup(group.exemplar).key)
        }
      }
    }
    .padding(.top, 24)
    .onAppear {
      guard !hasHonoredRequest, let collectionRequest, case .ablautGroup(let exemplar) = collectionRequest.collection else {
        return
      }
      hasHonoredRequest = true
      expandedGroups.insert(exemplar)
      collectionRequest.collection.signalView(source: collectionRequest.source)
    }
  }

  /// The group a request opened keeps the request's source while the page is shown, so that a
  /// group opened from a correction is never named, however often it is collapsed and reopened.
  func source(of group: AblautGroupInfo) -> AnalyticsSource {
    if let collectionRequest, collectionRequest.collection == .ablautGroup(group.exemplar) {
      return collectionRequest.source
    }
    return .family
  }
}

struct AblautGroupSection: View {
  let group: AblautGroupInfo
  let sortOrder: SortOrder
  let source: AnalyticsSource
  let isExpanded: Bool
  let onToggle: () -> Void
  let navigateToVerb: (Verb) -> Void
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.horizontalSizeClass) private var sizeClass

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      AblautGroupHeader(group: group, isExpanded: isExpanded)
        .contentShape(Rectangle())
        .accessibilityAddTraits(.isButton)
        .onTapGesture {
          withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
            onToggle()
          }
        }

      if isExpanded {
        VerbCollectionBar(collection: .ablautGroup(group.exemplar), source: source)
          .padding(.leading, 16)
          .padding(.bottom, Layout.defaultSpacing)

        AblautPracticeCard(exemplar: group.exemplar)
          .padding(.leading, 16)
          .padding(.bottom, Layout.defaultSpacing)

        if sizeClass == .regular {
          LazyVGrid(columns: [GridItem(.adaptive(minimum: Layout.verbGridMinimum))], spacing: 0) {
            ForEach(group.verbs.sorted(by: sortOrder)) { verb in
              VerbRow(verb: verb, showFamilyBadge: true, showsLookedUp: true, leadingInset: 16) { navigateToVerb(verb) }
            }
          }
        } else {
          ForEach(group.verbs.sorted(by: sortOrder)) { verb in
            VerbRow(verb: verb, showFamilyBadge: true, showsLookedUp: true, leadingInset: 16) { navigateToVerb(verb) }

            Divider()
              .padding(.leading, 16)
          }
        }
      }

      Divider()
    }
  }
}

struct AblautGroupHeader: View {
  let group: AblautGroupInfo
  let isExpanded: Bool

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      HStack {
        Text(group.exemplar)
          .font(.title2.bold())
          .foregroundStyle(.customYellow)
          .accessibilityAddTraits(.isHeader)

        Spacer()

        Text("\(group.verbCount)")
          .font(.subheadline)
          .foregroundStyle(.secondary)

        Image(systemName: "chevron.right")
          .font(.caption)
          .foregroundStyle(.secondary)
          .rotationEffect(.degrees(isExpanded ? 90 : 0))
          .animation(.easeInOut(duration: 0.2), value: isExpanded)
          .accessibilityHidden(true)
      }

      BodyTextView(segments: group.description.parseBodyToSegments())
        .font(.subheadline)
        .fixedSize(horizontal: false, vertical: true)
    }
    .padding(.vertical, 12)
    .accessibilityElement(children: .combine)
  }
}

#Preview {
  @Previewable @State var navigationPath = NavigationPath()
  NavigationStack(path: $navigationPath) {
    FamilyDetailView(family: .separable) { verb in navigationPath.append(VerbDestination(verb: verb, source: .family)) }
      .navigationDestination(for: VerbDestination.self) { destination in
        VerbView(verb: destination.verb, source: destination.source)
      }
  }
}
