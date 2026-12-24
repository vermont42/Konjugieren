// Copyright © 2026 Josh Adams. All rights reserved.

import SwiftUI

struct OnboardingView: View {
  let isReshow: Bool
  @Environment(\.dismiss) private var dismiss
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var currentPage = 0
  @State private var getStartedOffset: CGFloat = 100
  @State private var getStartedOpacity: Double = 0

  private var lastPageTag: Int {
    Current.languageModelService.isAvailable ? 5 : 4
  }
  fileprivate static let entranceAnimation = Animation.spring(response: 0.6, dampingFraction: 0.7).delay(0.3)

  init(isReshow: Bool = false) {
    self.isReshow = isReshow
  }

  var body: some View {
    ZStack(alignment: .top) {
      Color.customBackground
        .ignoresSafeArea()

      LinearGradient(
        colors: [.customYellow.opacity(0.20), .clear],
        startPoint: .top,
        endPoint: .bottom
      )
      .frame(height: 300)
      .frame(maxWidth: .infinity)
      .allowsHitTesting(false)
      .accessibilityHidden(true)

      VStack {
        HStack {
          Spacer()
          if currentPage < lastPageTag {
            Button(isReshow ? L.Onboarding.dismiss : L.Onboarding.skip) {
              finishOnboarding()
            }
            .foregroundStyle(.customYellow)
            .padding(.trailing, Layout.doubleDefaultSpacing)
          }
        }

        TabView(selection: $currentPage) {
          OnboardingPageView(
            symbolName: "mug.fill",
            title: L.Onboarding.welcomeTitle,
            bodyText: L.Onboarding.welcomeBody,
            infoButtonTitle: L.Onboarding.conjugationgroupButtonTitle,
            sheetHeading: L.Onboarding.conjugationgroupHeading,
            sheetBody: L.Onboarding.conjugationgroupBody
          )
          .tag(0)

          OnboardingPageView(
            symbolName: "list.bullet.rectangle.portrait.fill",
            title: L.Onboarding.browseTitle(Verb.verbs.count),
            bodyText: L.Onboarding.browseBody(Verb.verbs.count),
            navigationButtonTitle: L.Onboarding.browseVerbsButton,
            navigationAction: .navigateToTab(.verbs),
            onNavigate: { finishOnboarding() }
          )
          .tag(1)

          OnboardingPageView(
            symbolName: "figure.and.child.holdinghands",
            title: L.Onboarding.familiesTitle,
            bodyText: L.Onboarding.familiesBody,
            navigationButtonTitle: L.Onboarding.exploreFamiliesButton,
            navigationAction: .navigateToTab(.families),
            onNavigate: { finishOnboarding() }
          )
          .tag(2)

          OnboardingPageView(
            symbolName: "pencil.and.list.clipboard",
            title: L.Onboarding.quizTitle,
            bodyText: L.Onboarding.quizBody,
            navigationButtonTitle: L.Onboarding.startQuizButton,
            navigationAction: .navigateToTab(.quiz),
            onNavigate: { finishOnboarding() }
          )
          .tag(3)

          if Current.languageModelService.isAvailable {
            OnboardingPageView(
              symbolName: "brain.head.profile.fill",
              title: L.Onboarding.aiTitle,
              bodyText: L.Onboarding.aiBody,
              navigationButtonTitle: L.Onboarding.meetTutorButton,
              navigationAction: .navigateToTutor,
              onNavigate: { finishOnboarding() }
            )
            .tag(4)
          }

          OnboardingPageView(
            symbolName: "figure.water.fitness",
            title: L.Onboarding.learnTitle,
            bodyText: L.Onboarding.learnBody,
            navigationButtonTitle: L.Onboarding.readArticlesButton,
            navigationAction: .navigateToTab(.info),
            onNavigate: { finishOnboarding() },
            animateContent: true
          )
          .tag(lastPageTag)
        }
        .tabViewStyle(.page)

        if currentPage == lastPageTag {
          Button(L.Onboarding.getStarted) {
            Current.soundPlayer.play(.chime)
            finishOnboarding()
          }
          .funButton()
          .padding(.bottom, Layout.tripleDefaultSpacing)
          .offset(y: getStartedOffset)
          .opacity(getStartedOpacity)
        }
      }
    }
    .sensoryFeedback(.impact(weight: .light), trigger: currentPage)
    .onChange(of: currentPage) { oldValue, newValue in
      if newValue == lastPageTag {
        withAnimation(reduceMotion ? nil : OnboardingView.entranceAnimation) {
          getStartedOffset = 0
          getStartedOpacity = 1
        }
      } else if oldValue == lastPageTag {
        getStartedOffset = 100
        getStartedOpacity = 0
      }
    }
  }

  private func finishOnboarding() {
    if !isReshow {
      Current.settings.hasSeenOnboarding = true
    }
    dismiss()
  }
}

private enum OnboardingNavigationAction {
  case none
  case navigateToTab(TabSelection)
  case navigateToTutor
}

private struct OnboardingPageView: View {
  let symbolName: String
  let title: String
  let bodyText: String
  let infoButtonTitle: String?
  let sheetHeading: String?
  let sheetBody: String?
  let navigationButtonTitle: String?
  let navigationAction: OnboardingNavigationAction
  let onNavigate: () -> Void
  let animateContent: Bool

  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var showingSheet = false
  @State private var contentOffset: CGFloat = 100
  @State private var contentOpacity: Double = 0
  @State private var bounceValue = 0

  init(
    symbolName: String,
    title: String,
    bodyText: String,
    infoButtonTitle: String? = nil,
    sheetHeading: String? = nil,
    sheetBody: String? = nil,
    navigationButtonTitle: String? = nil,
    navigationAction: OnboardingNavigationAction = .none,
    onNavigate: @escaping () -> Void = {},
    animateContent: Bool = false
  ) {
    self.symbolName = symbolName
    self.title = title
    self.bodyText = bodyText
    self.infoButtonTitle = infoButtonTitle
    self.sheetHeading = sheetHeading
    self.sheetBody = sheetBody
    self.navigationButtonTitle = navigationButtonTitle
    self.navigationAction = navigationAction
    self.onNavigate = onNavigate
    self.animateContent = animateContent
  }

  var body: some View {
    VStack(spacing: Layout.doubleDefaultSpacing) {
      Spacer()
        .frame(maxHeight: 100)

      Image(systemName: symbolName)
        .font(.system(size: 80))
        .foregroundStyle(.customYellow)
        .symbolEffect(.bounce, value: bounceValue)

      Text(title)
        .headingLabel()
        .foregroundStyle(.customForeground)
        .multilineTextAlignment(.center)

      Text(bodyText)
        .font(.callout)
        .foregroundStyle(.customForeground)
        .multilineTextAlignment(.center)
        .padding(.horizontal, Layout.tripleDefaultSpacing)

      if let infoButtonTitle {
        Button(infoButtonTitle) {
          showingSheet = true
        }
        .funButton()
      }

      if let navigationButtonTitle {
        Button(navigationButtonTitle) {
          Current.soundPlayer.play(.chime)
          switch navigationAction {
          case .navigateToTab(let tab):
            Current.selectedTab = tab
          case .navigateToTutor:
            Current.selectedTab = .info
            Current.shouldNavigateToTutor = true
          case .none:
            break
          }
          onNavigate()
        }
        .funButton()
      }

      Spacer()
    }
    .offset(y: animateContent ? contentOffset : 0)
    .opacity(animateContent ? contentOpacity : 1)
    .onAppear {
      bounceValue += 1
      if animateContent {
        withAnimation(reduceMotion ? nil : OnboardingView.entranceAnimation) {
          contentOffset = 0
          contentOpacity = 1
        }
      }
    }
    .sheet(isPresented: $showingSheet) {
      if let sheetHeading, let sheetBody {
        OnboardingInfoSheet(heading: sheetHeading, bodyText: sheetBody)
      }
    }
  }
}

private struct OnboardingInfoSheet: View {
  let heading: String
  let bodyText: String

  @Environment(\.dismiss) private var dismiss

  var body: some View {
    ZStack {
      Color.customBackground
        .ignoresSafeArea()

      ScrollView {
        VStack(alignment: .leading, spacing: 0) {
          Spacer()
            .frame(height: Layout.tripleDefaultSpacing + Layout.doubleDefaultSpacing)

          Text(heading)
            .font(.largeTitle.bold())
            .foregroundStyle(.customYellow)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.bottom, Layout.defaultSpacing)
            .accessibilityAddTraits(.isHeader)

          RichTextView(blocks: bodyText.richTextBlocks)
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, Layout.doubleDefaultSpacing)
      }
    }
    .overlay(alignment: .topTrailing) {
      Button(L.Onboarding.dismiss) {
        dismiss()
      }
      .foregroundStyle(.customYellow)
      .padding(.trailing, Layout.doubleDefaultSpacing)
      .padding(.top, Layout.defaultSpacing)
    }
  }
}
