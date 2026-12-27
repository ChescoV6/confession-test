import SwiftUI

struct ConfessionGuideView: View {
    @Bindable var session: ConfessionSession
    @Environment(GratiaSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .title2) private var spokenBaseSize: CGFloat = 23
    @ScaledMetric(relativeTo: .body) private var instructionBaseSize: CGFloat = 16
    @State private var isShowingPenancePrayers = false
    @State private var isShowingFinishConfirmation = false

    private var steps: [GuideStep] {
        GuideStep.allCases
    }

    private var spokenSize: CGFloat {
        spokenBaseSize * settings.currentTextScale
    }

    private var instructionSize: CGFloat {
        instructionBaseSize * settings.currentTextScale
    }

    private var listSpacing: CGFloat {
        max(8, spokenSize * 0.32)
    }

    private var isStepByStep: Bool {
        settings.guideMode == .stepByStep
    }

    private var clampedStepIndex: Int {
        min(max(session.guideStepIndex, 0), steps.count - 1)
    }

    private var currentStep: GuideStep {
        GuideStep(rawValue: clampedStepIndex) ?? .signOfTheCross
    }

    var body: some View {
        ZStack {
            GratiaBackground()

            if isStepByStep {
                stepByStepLayout
            } else {
                fullPageLayout
            }
        }
        .gratiaScreenChrome()
        .keepScreenAwakeWhileVisible(settings.keepScreenAwake)
        .sensoryFeedback(.selection, trigger: session.prayerChoice) { _, _ in
            settings.hapticsEnabled
        }
        .sensoryFeedback(.selection, trigger: settings.textScaleStep) { _, _ in
            settings.hapticsEnabled
        }
        .sheet(isPresented: $isShowingPenancePrayers) {
            PenancePrayersView(settings: settings)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationBackground(GratiaTheme.background)
        }
        .confirmationDialog(
            "Finish and erase everything?",
            isPresented: $isShowingFinishConfirmation,
            titleVisibility: .visible
        ) {
            Button("Finish", role: .destructive) {
                finishGuide()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This erases your selections, typed text, and time since your last confession.")
        }
    }

    private var fullPageLayout: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                guideHeader(showsIntro: true)
                ForEach(steps) { step in
                    stepCard(step)
                }
                closingLogo
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollEdgeEffectStyle(.soft, for: .top)
        .scrollEdgeEffectStyle(.soft, for: .bottom)
        .safeAreaBar(edge: .bottom, spacing: 0) {
            fullPageBottomBar
        }
    }

    private var stepByStepLayout: some View {
        VStack(alignment: .leading, spacing: 0) {
            stepHeader

            TabView(selection: $session.guideStepIndex) {
                ForEach(steps) { step in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            stepCard(step)

                            if step == .afterConfession {
                                closingLogo
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 8)
                        .padding(.bottom, 20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .scrollEdgeEffectStyle(.soft, for: .top)
                    .scrollEdgeEffectStyle(.soft, for: .bottom)
                    .tag(step.rawValue)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .safeAreaBar(edge: .bottom, spacing: 0) {
            stepBottomBar
        }
    }

    private func guideHeader(showsIntro: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                BilingualHeadingView(
                    title: GuideHeadings.guide,
                    showLatin: settings.showLatin,
                    primaryFont: .system(.largeTitle, design: .serif, weight: .bold),
                    secondaryFont: .system(.title3, design: .serif),
                    color: GratiaTheme.ivory
                )
                .accessibilityAddTraits(.isHeader)

                LatinToggleButton(settings: settings)
            }

            GratiaOrnament()

            if showsIntro {
                RubricText(
                    text: "Say the large serif words aloud. Smaller text is guidance for you.",
                    size: instructionSize
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var stepHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 10) {
                    textSizeControls
                        .fixedSize(horizontal: true, vertical: false)
                    Spacer(minLength: 8)
                    LatinToggleButton(settings: settings)
                        .fixedSize(horizontal: true, vertical: false)
                }

                VStack(alignment: .leading, spacing: 8) {
                    textSizeControls
                    LatinToggleButton(settings: settings)
                }
            }

            BilingualHeadingView(
                title: GuideHeadings.guide,
                showLatin: settings.showLatin,
                primaryFont: .system(.title2, design: .serif, weight: .bold),
                secondaryFont: .system(.subheadline, design: .serif),
                color: GratiaTheme.ivory
            )
            .accessibilityAddTraits(.isHeader)

            progressView
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
        .padding(.bottom, 8)
    }

    private var progressView: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Step \(clampedStepIndex + 1) of \(steps.count)")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(GratiaTheme.rubric)

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(GratiaTheme.ivory.opacity(0.10))

                    Capsule()
                        .fill(GratiaTheme.accent.opacity(0.85))
                        .frame(width: proxy.size.width * CGFloat(clampedStepIndex + 1) / CGFloat(steps.count))
                }
            }
            .frame(height: 3)
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("Step \(clampedStepIndex + 1) of \(steps.count)"))
    }

    @ViewBuilder
    private func stepCard(_ step: GuideStep) -> some View {
        switch step {
        case .signOfTheCross:
            GuideCard(step: step.number, title: step.title, showLatin: settings.showLatin) {
                RubricText(
                    text: "The priest welcomes you. Make the Sign of the Cross together and say:",
                    size: instructionSize
                )
                PrayerBlock(text: Prayers.signOfTheCross, showLatin: settings.showLatin, spokenSize: spokenSize)
            }

        case .scriptureReading:
            GuideCard(step: step.number, title: step.title, showLatin: settings.showLatin) {
                RubricText(
                    text: "Optional. The priest may read a short passage from Scripture.",
                    size: instructionSize
                )
            }

        case .confiteor:
            GuideCard(step: step.number, title: step.title, showLatin: settings.showLatin) {
                RubricText(text: "As a preparation, say the Confiteor:", size: instructionSize)
                PrayerBlock(text: Prayers.confiteor, showLatin: settings.showLatin, spokenSize: spokenSize)
            }

        case .confession:
            GuideCard(step: step.number, title: step.title, showLatin: settings.showLatin) {
                RubricText(text: "Say:", size: instructionSize)
                confessionOpening
                GuideSpokenText(text: "My sins are:", size: spokenSize)
                selectedSinsList
                GuideSpokenText(
                    text: "For these and all the sins of my past life, I am sorry.",
                    size: spokenSize
                )
            }

        case .penance:
            GuideCard(step: step.number, title: step.title, showLatin: settings.showLatin) {
                RubricText(
                    text: "Listen to the penance the priest gives you to do after confession.",
                    size: instructionSize
                )
                PenancePrayersButton {
                    isShowingPenancePrayers = true
                }
            }

        case .actOfContrition:
            GuideCard(step: step.number, title: step.title, showLatin: settings.showLatin) {
                GlassSegmentedPicker(
                    options: PrayerOption.allCases,
                    selection: $session.prayerChoice,
                    title: { $0.title },
                    preferredColumns: 2
                )

                RubricText(text: "Say it aloud.", size: instructionSize)

                if let prayerText = session.prayerChoice.prayerText {
                    PrayerBlock(text: prayerText, showLatin: settings.showLatin, spokenSize: spokenSize)
                        .privacySensitive()
                } else {
                    RubricText(
                        text: "Use your own words to tell God you are sorry for your sins.",
                        size: instructionSize
                    )
                }
            }

        case .absolution:
            GuideCard(step: step.number, title: step.title, showLatin: settings.showLatin) {
                RubricText(text: "Said by the priest only", size: instructionSize)
                PrayerBlock(text: Prayers.absolution, showLatin: settings.showLatin, spokenSize: spokenSize)
                RubricText(
                    text: "The priest gives you a final blessing. Answer: “Amen.”",
                    size: instructionSize
                )
            }

        case .afterConfession:
            GuideCard(step: step.number, title: step.title, showLatin: settings.showLatin) {
                RubricText(
                    text: "Return to the pew to do your penance and offer a final prayer.",
                    size: instructionSize
                )
                PenancePrayersButton {
                    isShowingPenancePrayers = true
                }
            }
        }
    }

    @ViewBuilder
    private var confessionOpening: some View {
        if settings.showLatin {
            PrayerBlock(
                text: PrayerText(latin: Prayers.opening.latin, english: session.lastConfessionSentence),
                showLatin: true,
                spokenSize: spokenSize
            )
        } else {
            GuideSpokenText(text: session.lastConfessionSentence, size: spokenSize)
        }
    }

    private var selectedSinsList: some View {
        VStack(alignment: .leading, spacing: listSpacing) {
            ForEach(session.selectedItems) { item in
                GuideSpokenText(text: item.statement, size: spokenSize)
            }

            if !session.trimmedSomethingElse.isEmpty {
                GuideSpokenText(text: session.trimmedSomethingElse, size: spokenSize)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .privacySensitive()
    }

    private var closingLogo: some View {
        GratiaLogoView(maxWidth: 160)
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
            .padding(.bottom, 6)
    }

    private var fullPageBottomBar: some View {
        GlassEffectContainer(spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    textSizeControls
                        .fixedSize(horizontal: true, vertical: false)
                    Spacer(minLength: 4)
                    finishButton
                        .fixedSize(horizontal: true, vertical: false)
                }

                VStack(spacing: 10) {
                    textSizeControls
                    finishButton
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private var stepBottomBar: some View {
        GlassEffectContainer(spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    stepBackButton
                    stepPrimaryButton
                }

                VStack(spacing: 10) {
                    stepBackButton
                    stepPrimaryButton
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private var stepBackButton: some View {
        Button {
            guard clampedStepIndex > 0 else {
                return
            }
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.22)) {
                session.guideStepIndex = clampedStepIndex - 1
            }
        } label: {
            Text("Back")
                .font(.headline)
                .lineLimit(nil)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .tint(GratiaTheme.ivory)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .disabled(clampedStepIndex == 0)
        .accessibilityHint(Text("Go to the previous step"))
    }

    @ViewBuilder
    private var stepPrimaryButton: some View {
        if clampedStepIndex < steps.count - 1 {
            Button {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.22)) {
                    session.guideStepIndex = clampedStepIndex + 1
                }
            } label: {
                Text("Next")
                    .font(.headline)
                    .lineLimit(nil)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .tint(GratiaTheme.accentDeep)
            .controlSize(.large)
            .buttonBorderShape(.capsule)
            .accessibilityHint(Text("Go to the next step"))
        } else {
            Button {
                isShowingFinishConfirmation = true
            } label: {
                Text("Finish")
                    .font(.headline)
                    .lineLimit(nil)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .tint(GratiaTheme.accentDeep)
            .controlSize(.large)
            .buttonBorderShape(.capsule)
            .accessibilityHint(Text("Asks before erasing your selections and returning home"))
        }
    }

    private var textSizeControls: some View {
        HStack(spacing: 10) {
            TextSizeGlassButton(
                adjustment: .decrease,
                isEnabled: settings.canDecreaseTextSize
            ) {
                withAnimation(reduceMotion ? nil : .smooth(duration: 0.2)) {
                    settings.decreaseTextSize()
                }
            }

            TextSizeGlassButton(
                adjustment: .increase,
                isEnabled: settings.canIncreaseTextSize
            ) {
                withAnimation(reduceMotion ? nil : .smooth(duration: 0.2)) {
                    settings.increaseTextSize()
                }
            }
        }
    }

    private var finishButton: some View {
        Button {
            isShowingFinishConfirmation = true
        } label: {
            Text("Finish")
                .font(.headline)
                .lineLimit(nil)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
        }
        .buttonStyle(.glassProminent)
        .tint(GratiaTheme.accentDeep)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .accessibilityHint(Text("Asks before erasing your selections and returning home"))
    }

    private func finishGuide() {
        withAnimation(reduceMotion ? nil : .smooth(duration: 0.3)) {
            session.finish()
        }
    }
}
