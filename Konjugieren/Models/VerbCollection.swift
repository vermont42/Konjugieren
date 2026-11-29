// Copyright © 2026 Josh Adams. All rights reserved.

import Foundation

/// A fixed list of verbs offered as a place to go: something a self-studier can finish and a
/// teacher can assign. Each shows how many of its verbs have been opened, starts a quiz on itself,
/// and is shared as `konjugieren://list/<key>`.
enum VerbCollection: Hashable, Identifiable {
  case ablautGroup(String)
  case modals
  case sein
  case top100

  // Semantic ordering: the order of the Families tab's Collections section.
  static let featured: [VerbCollection] = [.top100, .modals, .sein]

  static let modalInfinitives: Set<String> = ["dürfen", "können", "mögen", "müssen", "sollen", "wollen"]

  private static let ablautKeyPrefix = "ablaut-"

  var id: String {
    key
  }

  /// The deeplink target. A key, once shared, must keep opening the same list.
  var key: String {
    switch self {
    case .ablautGroup(let exemplar):
      return Self.ablautKeyPrefix + exemplar
    case .modals:
      return "modals"
    case .sein:
      return "sein"
    case .top100:
      return "top100"
    }
  }

  init?(key: String) {
    if key.hasPrefix(Self.ablautKeyPrefix) {
      // String equality is canonical, so a link may spell hängen decomposed and still match.
      // The group's own spelling is kept, so that analytics sees one key for one group.
      let exemplar = String(key.dropFirst(Self.ablautKeyPrefix.count))
      guard let group = AblautGroupInfo.allGroups.first(where: { $0.exemplar == exemplar }) else {
        return nil
      }
      self = .ablautGroup(group.exemplar)
      return
    }
    switch key {
    case Self.modals.key:
      self = .modals
    case Self.sein.key:
      self = .sein
    case Self.top100.key:
      self = .top100
    default:
      return nil
    }
  }

  /// The collection's verbs, alphabetically.
  func verbs(region: Region = Current.settings.region) -> [Verb] {
    Verb.verbsSortedAlphabetically.filter { contains($0, region: region) }
  }

  func contains(_ verb: Verb, region: Region = Current.settings.region) -> Bool {
    switch self {
    case .ablautGroup(let exemplar):
      return verb.ablautGroup == exemplar
    case .modals:
      return Self.modalInfinitives.contains(verb.infinitiv)
    case .sein:
      // Any reading counts, so fahren is here for "ist gefahren" though "hat das Auto gefahren"
      // takes haben. liegen, sitzen, and stehen take sein in Austria and Switzerland only.
      return verb.readings.contains { admits($0, region: region) }
    case .top100:
      return verb.isIn(.top100)
    }
  }

  /// Whether a question in the collection's quiz may ask this reading of one of its verbs: the
  /// sein verbs' quiz asks "ist gefahren", never "hat das Auto gefahren", and a group's asks
  /// hängen's strong reading, never weak hängte. A verb belongs to a group by its primary
  /// reading, which is always admitted.
  func admits(_ reading: Reading, region: Region = Current.settings.region) -> Bool {
    switch self {
    case .ablautGroup(let exemplar):
      return reading.ablautGroup == exemplar
    case .modals, .top100:
      return true
    case .sein:
      return reading.regionalAuxiliary(in: region) == .sein
    }
  }

  var title: String {
    switch self {
    case .ablautGroup(let exemplar):
      return L.VerbCollection.ablautGroupTitle(exemplar.inUserRegion)
    case .modals:
      return L.VerbCollection.modalsTitle
    case .sein:
      return L.VerbCollection.seinTitle
    case .top100:
      return L.VerbCollection.top100Title
    }
  }

  /// The ablaut groups' descriptions live on `AblautGroupInfo` and carry markup.
  var shortDescription: String {
    switch self {
    case .ablautGroup(let exemplar):
      return AblautGroupInfo(exemplar: exemplar).description
    case .modals:
      return L.VerbCollection.modalsDescription
    case .sein:
      return L.VerbCollection.seinDescription
    case .top100:
      return L.VerbCollection.top100Description
    }
  }

  var systemImageName: String {
    switch self {
    case .ablautGroup:
      return "waveform.path"
    case .modals:
      return "hand.raised.fill"
    case .sein:
      return "figure.walk.motion"
    case .top100:
      return "chart.bar.fill"
    }
  }

  /// `konjugieren://list/modals?source=sharedLink`.
  var deeplink: URL? {
    URL.listDeeplink(self, source: .sharedLink)
  }

  /// What the share button sends: the title, the count, the first verbs, a link that opens the
  /// list for someone who has the app, and the App Store link for someone who does not.
  func shareText(region: Region = Current.settings.region) -> String {
    let verbs = verbs(region: region).sorted(by: .frequency)
    let sample = verbs.prefix(Self.shareSampleCount).map { $0.infinitiv.inRegion(region) }
    let more = verbs.count > sample.count ? " …" : ""
    return L.VerbCollection.shareText(
      title: title,
      count: verbs.count,
      sample: sample.joined(separator: ", ") + more,
      link: deeplink?.absoluteString ?? "",
      appStoreLink: URL.appStore.absoluteString
    )
  }

  static let shareSampleCount = 6

  static let ablautGroupSignalValue = "ablautGroup"

  /// The groups whose key is their only verb's infinitive.
  static let oneVerbAblautExemplars = Set(AblautGroupInfo.allGroups.filter { $0.verbCount == 1 }.map(\.exemplar))

  /// What a signal's `collection` parameter says of this collection, or nil for nothing. Eighteen
  /// ablaut groups hold one verb, so a group's key can be a verb. A quiz or a share names a group
  /// only as one (Josh, 2026-11-27). A view names a group of several verbs, as the browse plan
  /// decided, but a group of one only as a group, since no signal carries a verb (2026-11-29). No
  /// view names a group after a correction, which appears only after a wrong answer and would say
  /// which verb was missed.
  func signalValue(for name: AnalyticsName, source: AnalyticsSource) -> String? {
    guard source != .quizCorrection else {
      return nil
    }
    switch self {
    case .ablautGroup(let exemplar):
      return name == .viewCollection && !Self.oneVerbAblautExemplars.contains(exemplar) ? key : Self.ablautGroupSignalValue
    case .modals, .sein, .top100:
      return key
    }
  }

  func signalView(source: AnalyticsSource) {
    var parameters = [ParameterKey.source.rawValue: source.rawValue]
    parameters[ParameterKey.collection.rawValue] = signalValue(for: .viewCollection, source: source)
    Current.analytics.signal(name: .viewCollection, parameters: parameters)
  }

  func signalShare(source: AnalyticsSource) {
    var parameters: [String: String] = [:]
    parameters[ParameterKey.collection.rawValue] = signalValue(for: .tapShareCollection, source: source)
    Current.analytics.signal(name: .tapShareCollection, parameters: parameters)
  }
}

/// How many of a collection's verbs have been opened, in the words of its bar, row, and card.
struct VerbCollectionProgress: Equatable {
  let opened: Int
  let total: Int

  init(opened: Int, total: Int) {
    self.opened = opened
    self.total = total
  }

  init(_ collection: VerbCollection, learnerVerbs: LearnerVerbStore = Current.learnerVerbs) {
    let verbs = collection.verbs()
    self.init(opened: learnerVerbs.openedCount(of: verbs), total: verbs.count)
  }

  /// "3/6", for a row or card with room for no more.
  var count: String {
    "\(opened)/\(total)"
  }

  /// "3 of 6 looked up", which the bar shows and VoiceOver reads for the count.
  var text: String {
    L.VerbCollection.progress(opened: opened, total: total)
  }
}

extension QuizScope {
  static func collection(_ collection: VerbCollection) -> QuizScope {
    QuizScope(
      kind: .collection,
      verbs: collection.verbs(),
      readingIndex: nil,
      questionCount: Quiz.questionCount,
      source: .list,
      title: collection.title,
      collection: collection
    )
  }
}
