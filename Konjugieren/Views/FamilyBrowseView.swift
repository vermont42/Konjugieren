// Copyright © 2026 Josh Adams. All rights reserved.

import SwiftUI
import TipKit

struct FamilyBrowseView: View {
  @Bindable var world = Current
  @Environment(\.horizontalSizeClass) private var sizeClass
  private let exploreFamiliesTip = ExploreFamiliesTip()
  @State private var decorations = DecorationImage.allCases.shuffled()
  @State private var gridWidth: CGFloat = 0
  @State private var navigationPath = NavigationPath()

  private var fillerCount: Int {
    guard gridWidth > 0 else {
      return 0
    }
    let spacing = Layout.doubleDefaultSpacing
    let minimum = Layout.showcaseCardGridMinimum
    let columnCount = max(1, Int((gridWidth + spacing) / (minimum + spacing)))
    let itemCount = BrowseableFamily.allCases.count
    return (columnCount - (itemCount % columnCount)) % columnCount
  }

  var body: some View {
    NavigationStack(path: $navigationPath) {
      ScrollView {
        TipView(exploreFamiliesTip)
          .padding(.horizontal)

        if sizeClass == .regular {
          sectionHeading(L.VerbCollection.heading)

          HStack(alignment: .top, spacing: Layout.doubleDefaultSpacing) {
            ForEach(VerbCollection.featured) { collection in
              NavigationLink(value: VerbCollectionRequest(collection: collection, source: .family)) {
                VerbCollectionCard(collection: collection)
              }
              .buttonStyle(.plain)
              .accessibilityIdentifier("collection_row_\(collection.key)")
            }
          }
          .fixedSize(horizontal: false, vertical: true)
          .padding(.horizontal)

          sectionHeading(L.Navigation.families)

          LazyVGrid(columns: [GridItem(.adaptive(minimum: Layout.showcaseCardGridMinimum))], spacing: Layout.doubleDefaultSpacing) {
            ForEach(BrowseableFamily.allCases) { family in
              NavigationLink(value: family) {
                FamilyShowcaseCard(family: family)
              }
              .buttonStyle(.plain)
              .accessibilityIdentifier("family_row_\(family.rawValue)")
            }

            ForEach(decorations.prefix(fillerCount)) { decoration in
              DecorationImageCard(decoration: decoration)
            }
          }
          .padding(.horizontal)
          .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
          } action: { newWidth in
            gridWidth = newWidth
          }
        } else {
          LazyVStack(spacing: 0) {
            sectionHeading(L.VerbCollection.heading)

            ForEach(VerbCollection.featured) { collection in
              NavigationLink(value: VerbCollectionRequest(collection: collection, source: .family)) {
                VerbCollectionRow(collection: collection)
              }
              .buttonStyle(.plain)
              .accessibilityIdentifier("collection_row_\(collection.key)")

              Divider()
                .padding(.leading)
            }

            sectionHeading(L.Navigation.families)

            ForEach(BrowseableFamily.allCases) { family in
              NavigationLink(value: family) {
                FamilyRowView(family: family)
              }
              .buttonStyle(.plain)
              .accessibilityIdentifier("family_row_\(family.rawValue)")

              Divider()
                .padding(.leading)
            }
          }
        }
      }
      .onAppear { Current.analytics.signal(name: .viewFamilyBrowseView) }
      .navigationTitle(L.Navigation.families)
      .navigationDestination(for: BrowseableFamily.self) { family in
        FamilyDetailView(family: family) { verb in navigationPath.append(VerbDestination(verb: verb, source: .family)) }
      }
      .navigationDestination(for: VerbCollectionRequest.self) { request in
        switch request.collection {
        case .ablautGroup:
          FamilyDetailView(family: .ablaut, collectionRequest: request) { verb in navigationPath.append(VerbDestination(verb: verb, source: .family)) }
        default:
          VerbCollectionView(collection: request.collection, source: request.source) { verb in navigationPath.append(VerbDestination(verb: verb, source: .list)) }
        }
      }
      .navigationDestination(for: VerbDestination.self) { destination in
        VerbView(verb: destination.verb, source: destination.source)
      }
      .navigationDestination(for: RelatedVerbListDestination.self) { destination in
        RelatedVerbListView(destination: destination)
      }
      .onAppear {
        navigateToDeeplinkedFamily()
        navigateToDeeplinkedCollection()
      }
      .onChange(of: world.family) { navigateToDeeplinkedFamily() }
      .onChange(of: world.collection) { navigateToDeeplinkedCollection() }
    }
    .environment(\.verbPagePush, VerbPagePush { navigationPath.append($0) })
  }

  private func navigateToDeeplinkedFamily() {
    guard let name = world.family, let family = BrowseableFamily(rawValue: name) else {
      return
    }
    navigationPath = NavigationPath()
    navigationPath.append(family)
    world.family = nil
  }

  private func navigateToDeeplinkedCollection() {
    guard let request = world.collection else {
      return
    }
    navigationPath = NavigationPath()
    navigationPath.append(request)
    world.collection = nil
  }

  private func sectionHeading(_ text: String) -> some View {
    Text(text)
      .font(.title3.bold())
      .foregroundStyle(.customYellow)
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.horizontal)
      .padding(.top, Layout.doubleDefaultSpacing)
      .padding(.bottom, Layout.defaultSpacing)
      .accessibilityAddTraits(.isHeader)
  }
}

struct FamilyRowView: View {
  let family: BrowseableFamily

  var body: some View {
    HStack(alignment: .top, spacing: 12) {
      Image(systemName: family.systemImageName)
        .font(.title2)
        .foregroundStyle(.customYellow)
        .frame(width: 32)

      VStack(alignment: .leading, spacing: 4) {
        Text(family.displayName)
          .tableText()
        Text(family.shortDescription)
          .tableSubtext()
      }

      Spacer()

      Text("\(family.verbCount)")
        .font(.caption)
        .foregroundStyle(.secondary)
    }
    .contentShape(Rectangle())
    .padding(.horizontal)
    .padding(.vertical, 12)
    .accessibilityElement(children: .combine)
    .scrollTransition(.animated) { content, phase in
      content.opacity(1 - abs(phase.value) * 0.15)
    }
  }
}

private struct FamilyShowcaseCard: View {
  let family: BrowseableFamily
  private var settings: Settings { Current.settings }
  @ScaledMetric(relativeTo: .caption) private var pronounColumnWidth = Layout.pronounColumnWidth

  private var conjugationgroupLabel: String {
    Conjugationgroup.präsensIndikativ(.firstSingular).displayName(lang: settings.conjugationgroupLang)
  }

  var body: some View {
    VStack(alignment: .leading, spacing: Layout.defaultSpacing) {
      HStack {
        Image(systemName: family.systemImageName)
          .font(.title2)
          .foregroundStyle(.customYellow)

        Spacer()

        Text("\(family.verbCount)")
          .font(.caption)
          .foregroundStyle(.secondary)
      }

      Text(family.displayName)
        .tableText()
      Text(family.shortDescription)
        .tableSubtext()

      Divider()

      Text(conjugationgroupLabel)
        .font(.caption)
        .foregroundStyle(.secondary)

      HStack(alignment: .top, spacing: Layout.doubleDefaultSpacing) {
        VStack(alignment: .leading, spacing: 4) {
          ForEach(PersonNumber.allCases.prefix(3), id: \.self) { personNumber in
            conjugationRow(personNumber: personNumber)
          }
        }
        VStack(alignment: .leading, spacing: 4) {
          ForEach(PersonNumber.allCases.suffix(3), id: \.self) { personNumber in
            conjugationRow(personNumber: personNumber)
          }
        }
      }

      HStack(spacing: Layout.defaultSpacing) {
        ForEach(family.topVerbs) { verb in
          Text(verb.infinitiv.inUserRegion)
            .font(.caption)
            .foregroundStyle(.customYellow)
            .padding(.horizontal, Layout.defaultSpacing)
            .padding(.vertical, 4)
            .background(Color.customYellow.opacity(0.08))
            .clipShape(Capsule())
        }
      }
    }
    .padding()
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(LinearGradient(colors: [.customYellow.opacity(0.05), .clear], startPoint: .topLeading, endPoint: .bottomTrailing))
    .clipShape(RoundedRectangle(cornerRadius: 12))
    .contentShape(Rectangle())
    .accessibilityElement(children: .combine)
  }

  private func conjugationRow(personNumber: PersonNumber) -> some View {
    let infinitiv = family.representativeInfinitiv
    let result = RegionalConjugator.conjugate(infinitiv: infinitiv, conjugationgroup: .präsensIndikativ(personNumber))
    let conjugation: String
    switch result {
    case .success(let value):
      conjugation = value
    case .failure:
      conjugation = "—"
    }

    return HStack(spacing: Layout.defaultSpacing) {
      Text(personNumber.pronoun)
        .font(.caption)
        .foregroundStyle(.secondary)
        .frame(width: pronounColumnWidth, alignment: .leading)
      Text(mixedCaseString: conjugation)
        .font(.callout)
    }
  }
}

private enum DecorationImage: String, CaseIterable, Identifiable {
  case hat = "Hat"
  case bundestag = "Bundestag"
  case pretzel = "Pretzel"
  var id: String { rawValue }
}

private struct DecorationImageCard: View {
  let decoration: DecorationImage

  var body: some View {
    Image(decoration.rawValue)
      .resizable()
      .scaledToFit()
      .padding(Layout.tripleDefaultSpacing)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(LinearGradient(colors: [.customYellow.opacity(0.05), .clear], startPoint: .topLeading, endPoint: .bottomTrailing))
      .clipShape(RoundedRectangle(cornerRadius: 12))
      .accessibilityHidden(true)
  }
}

#Preview {
  FamilyBrowseView()
}
