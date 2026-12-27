import SwiftUI

struct SimpleModeFlowView: View {
    @Bindable var session: ConfessionSession
    @Bindable var settings: GratiaSettings
    @FocusState private var noteFocused: Bool
    @State private var isShowingPenancePrayers = false
    @State private var isShowingFinishConfirmation = false
    @ScaledMetric(relativeTo: .title3) private var simpleRubricBaseSize: CGFloat = 20
    @ScaledMetric(relativeTo: .title2) private var simpleSpokenBaseSize: CGFloat = 27

    private var guideSteps: [SimpleGuideStep] {
        SimpleGuideStep.allCases
    }

    private var simpleRubricSize: CGFloat {
        simpleRubricBaseSize * settings.currentTextScale
    }

    private var simpleSpokenSize: CGFloat {
        simpleSpokenBaseSize * settings.currentTextScale
    }

    private var clampedSimpleGuideIndex: Int {
        min(max(session.simpleGuideStepIndex, 0), guideSteps.count - 1)
    }

    private var currentSimpleStep: SimpleGuideStep {
        SimpleGuideStep(rawValue: clampedSimpleGuideIndex) ?? .signOfTheCross
    }

    var body: some View {
        ZStack {
            GratiaBackground()

            VStack(alignment: .leading, spacing: 0) {
                topBar

                switch session.simpleStage {
                case .sins:
                    simpleSinsView
                case .lastConfession:
                    simpleLastConfessionView
                case .guide:
                    simpleGuideView
                }
            }
        }
        .fontDesign(.serif)
        .preferredColorScheme(.dark)
        .keepScreenAwakeWhileVisible(settings.keepScreenAwake)
        .sheet(isPresented: $isShowingPenancePrayers) {
            PenancePrayersView(settings: settings)
                .preferredColorScheme(.dark)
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
                noteFocused = false
                session.finish()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This erases your selections, typed text, and time since your last confession.")
        }
        .sensoryFeedback(.selection, trigger: session.simpleSelectedSins) { _, _ in
            settings.hapticsEnabled
        }
        .sensoryFeedback(.selection, trigger: session.simpleLastConfession) { _, _ in
            settings.hapticsEnabled
        }
        .sensoryFeedback(.selection, trigger: session.simpleStage) { _, _ in
            settings.hapticsEnabled
        }
    }

    private var topBar: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                Text("Simple Mode")
                    .font(.system(.headline, design: .serif, weight: .semibold))
                    .foregroundStyle(GratiaTheme.secondaryText)
                    .fixedSize(horizontal: true, vertical: false)

                Spacer(minLength: 8)

                LatinToggleButton(settings: settings)
                    .fixedSize(horizontal: true, vertical: false)

                exitButton
                    .fixedSize(horizontal: true, vertical: false)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Simple Mode")
                    .font(.system(.headline, design: .serif, weight: .semibold))
                    .foregroundStyle(GratiaTheme.secondaryText)

                HStack(spacing: 10) {
                    LatinToggleButton(settings: settings)
                    exitButton
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 8)
    }

    private var exitButton: some View {
        Button {
            exitSimpleMode()
        } label: {
            Text("Exit Simple Mode")
                .font(.headline)
                .lineLimit(nil)
        }
        .buttonStyle(.glass)
        .tint(GratiaTheme.ivory)
        .buttonBorderShape(.capsule)
        .accessibilityHint(Text("Returns to the full Gratia app"))
    }

    private var simpleSinsView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                BilingualHeadingView(
                    title: GuideHeadings.chooseSins,
                    showLatin: settings.showLatin,
                    primaryFont: .system(.largeTitle, design: .serif, weight: .bold),
                    secondaryFont: .system(.title3, design: .serif),
                    color: GratiaTheme.ivory
                )
                .accessibilityAddTraits(.isHeader)

                RubricText(
                    text: "For serious sins, tell the priest exactly what and about how many times.",
                    size: simpleRubricSize
                )

                RubricText(text: "Tap everything that applies.", size: simpleRubricSize)

                VStack(spacing: 10) {
                    ForEach(SimpleSin.allCases) { sin in
                        simpleSinRow(sin)
                    }
                }

                simpleNoteField

                Button {
                    openFullList()
                } label: {
                    Text("See the full list")
                        .font(.system(.title3, design: .serif, weight: .semibold))
                        .lineLimit(nil)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
                .tint(GratiaTheme.ivory)
                .controlSize(.large)
                .buttonBorderShape(.capsule)
                .accessibilityHint(Text("Leaves Simple Mode and opens the full examination of conscience"))
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .scrollEdgeEffectStyle(.soft, for: .top)
        .scrollEdgeEffectStyle(.soft, for: .bottom)
        .safeAreaBar(edge: .bottom, spacing: 0) {
            simplePrimaryBar(title: "Continue", isEnabled: session.simpleHasInput) {
                noteFocused = false
                session.simpleStage = .lastConfession
            }
        }
    }

    private func simpleSinRow(_ sin: SimpleSin) -> some View {
        let isSelected = session.simpleSelectedSins.contains(sin)

        return Button {
            session.toggleSimpleSin(sin)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(isSelected ? GratiaTheme.accent : GratiaTheme.ivory)
                    .frame(minWidth: 28, alignment: .top)
                    .accessibilityHidden(true)

                Text(sin.text)
                    .font(.system(.title3, design: .serif, weight: .regular))
                    .foregroundStyle(GratiaTheme.ivory)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(GratiaTheme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(
                        isSelected ? GratiaTheme.accent : GratiaTheme.ivory.opacity(0.08),
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(sin.text))
        .accessibilityValue(Text(isSelected ? "Selected" : "Not selected"))
        .gratiaSelected(isSelected)
        .privacySensitive()
    }

    private var simpleNoteField: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Something else")
                .font(.system(.title3, design: .serif, weight: .semibold))
                .foregroundStyle(GratiaTheme.ivory)
                .fixedSize(horizontal: false, vertical: true)

            TextField("", text: $session.simpleSomethingElse, axis: .vertical)
                .font(.system(.title3, design: .serif))
                .foregroundStyle(GratiaTheme.ivory)
                .tint(GratiaTheme.accent)
                .lineLimit(2...5)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(GratiaTheme.background)
                )
                .overlay(alignment: .topLeading) {
                    if session.simpleSomethingElse.isEmpty {
                        Text("Something else")
                            .font(.system(.title3, design: .serif))
                            .foregroundStyle(GratiaTheme.secondaryText)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(
                            noteFocused ? GratiaTheme.accent : GratiaTheme.ivory.opacity(0.12),
                            lineWidth: noteFocused ? 1.5 : 1
                        )
                )
                .focused($noteFocused)
                .textInputAutocapitalization(.sentences)
                .autocorrectionDisabled(true)
                .privacySensitive()
                .accessibilityLabel("Something else")
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(GratiaTheme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(GratiaTheme.ivory.opacity(0.08), lineWidth: 1)
        )
    }

    private var simpleLastConfessionView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                BilingualHeadingView(
                    title: GuideHeadings.lastConfession,
                    showLatin: settings.showLatin,
                    primaryFont: .system(.largeTitle, design: .serif, weight: .bold),
                    secondaryFont: .system(.title3, design: .serif),
                    color: GratiaTheme.ivory
                )
                .accessibilityAddTraits(.isHeader)

                RubricText(
                    text: "How long has it been since your last confession?",
                    size: simpleRubricSize
                )

                RubricText(text: "Choose one.", size: simpleRubricSize)

                VStack(spacing: 10) {
                    ForEach(SimpleLastConfession.allCases) { option in
                        simpleLastConfessionRow(option)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollEdgeEffectStyle(.soft, for: .top)
        .scrollEdgeEffectStyle(.soft, for: .bottom)
        .safeAreaBar(edge: .bottom, spacing: 0) {
            simpleNavigationBar(
                backTitle: "Back",
                backAction: {
                    session.simpleStage = .sins
                },
                primaryTitle: "Continue",
                isEnabled: session.simpleLastConfession != nil,
                primaryAction: {
                    session.simpleStage = .guide
                    session.simpleGuideStepIndex = 0
                }
            )
        }
    }

    private func simpleLastConfessionRow(_ option: SimpleLastConfession) -> some View {
        let isSelected = session.simpleLastConfession == option

        return Button {
            session.simpleLastConfession = option
        } label: {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(isSelected ? GratiaTheme.accent : GratiaTheme.ivory)
                    .frame(minWidth: 28)
                    .accessibilityHidden(true)

                Text(option.title)
                    .font(.system(.title2, design: .serif, weight: .regular))
                    .foregroundStyle(GratiaTheme.ivory)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(GratiaTheme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(
                        isSelected ? GratiaTheme.accent : GratiaTheme.ivory.opacity(0.08),
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(option.title))
        .accessibilityValue(Text(isSelected ? "Selected" : "Not selected"))
        .gratiaSelected(isSelected)
        .privacySensitive()
    }

    private var simpleGuideView: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Step \(clampedSimpleGuideIndex + 1) of \(guideSteps.count)")
                        .font(.system(.headline, design: .serif, weight: .semibold))
                        .foregroundStyle(GratiaTheme.rubric)

                    BilingualHeadingView(
                        title: currentSimpleStep.title,
                        showLatin: settings.showLatin,
                        primaryFont: .system(.largeTitle, design: .serif, weight: .bold),
                        secondaryFont: .system(.title3, design: .serif),
                        color: GratiaTheme.ivory
                    )
                    .accessibilityAddTraits(.isHeader)

                    simpleStepContent(currentSimpleStep)
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollEdgeEffectStyle(.soft, for: .top)
            .scrollEdgeEffectStyle(.soft, for: .bottom)
        }
        .safeAreaBar(edge: .bottom, spacing: 0) {
            simpleNavigationBar(
                backTitle: "Back",
                backAction: {
                    simpleGuideBack()
                },
                primaryTitle: currentSimpleStep == .afterConfession ? "Finish" : "Next",
                isEnabled: true,
                primaryAction: {
                    simpleGuidePrimary()
                }
            )
        }
    }

    @ViewBuilder
    private func simpleStepContent(_ step: SimpleGuideStep) -> some View {
        switch step {
        case .signOfTheCross:
            RubricText(text: "Make the Sign of the Cross.", size: simpleRubricSize)
            PrayerBlock(text: Prayers.signOfTheCross, showLatin: settings.showLatin, spokenSize: simpleSpokenSize)

        case .confessionOpening:
            RubricText(text: "Say aloud:", size: simpleRubricSize)
            simpleOpeningBlock

        case .confessionSins:
            GuideSpokenText(
                text: "I want to tell God that I am sorry for the things that I have done and ask God to forgive me. My sins are:",
                size: simpleSpokenSize
            )
            simpleSelectedSinsList
            GuideSpokenText(
                text: "I will try not to do these things that are wrong anymore. For these and all of my sins, I am truly sorry.",
                size: simpleSpokenSize
            )
            Button {
                openFullList()
            } label: {
                Text("See the full list")
                    .font(.system(.body, design: .serif, weight: .semibold))
                    .lineLimit(nil)
                    .multilineTextAlignment(.center)
            }
            .buttonStyle(.glass)
            .tint(GratiaTheme.ivory)
            .buttonBorderShape(.capsule)
            .accessibilityHint(Text("Leaves Simple Mode and opens the full examination of conscience"))

        case .penance:
            RubricText(
                text: "Listen to the penance the priest gives you to do after confession.",
                size: simpleRubricSize
            )
            PenancePrayersButton {
                isShowingPenancePrayers = true
            }

        case .contrition:
            RubricText(text: "Say it aloud.", size: simpleRubricSize)
            PrayerBlock(text: Prayers.simpleContrition, showLatin: settings.showLatin, spokenSize: simpleSpokenSize)
                .privacySensitive()

        case .absolution:
            RubricText(text: "Said by the priest only", size: simpleRubricSize)
            PrayerBlock(text: Prayers.absolution, showLatin: settings.showLatin, spokenSize: simpleSpokenSize)
            RubricText(
                text: "The priest gives you a final blessing. Answer: “Amen.”",
                size: simpleRubricSize
            )

        case .afterConfession:
            RubricText(
                text: "Return to the pew to do your penance and offer a final prayer.",
                size: simpleRubricSize
            )
            PenancePrayersButton {
                isShowingPenancePrayers = true
            }
        }
    }

    @ViewBuilder
    private var simpleOpeningBlock: some View {
        if settings.showLatin {
            PrayerBlock(
                text: PrayerText(latin: Prayers.opening.latin, english: session.simpleConfessionLine),
                showLatin: true,
                spokenSize: simpleSpokenSize
            )
        } else {
            GuideSpokenText(text: session.simpleConfessionLine, size: simpleSpokenSize)
        }
    }

    private var simpleSelectedSinsList: some View {
        VStack(alignment: .leading, spacing: max(10, simpleSpokenSize * 0.35)) {
            ForEach(session.simpleSelectedSinsInOrder) { sin in
                GuideSpokenText(text: sin.text, size: simpleSpokenSize)
            }

            if !session.simpleTrimmedSomethingElse.isEmpty {
                GuideSpokenText(text: session.simpleTrimmedSomethingElse, size: simpleSpokenSize)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .privacySensitive()
    }

    private func simplePrimaryBar(
        title: String,
        isEnabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        GlassEffectContainer(spacing: 12) {
            Button(action: action) {
                Text(title)
                    .font(.system(.title3, design: .serif, weight: .semibold))
                    .lineLimit(nil)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
            }
            .buttonStyle(.glassProminent)
            .tint(GratiaTheme.accentDeep)
            .controlSize(.large)
            .buttonBorderShape(.capsule)
            .disabled(!isEnabled)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private func simpleNavigationBar(
        backTitle: String,
        backAction: @escaping () -> Void,
        primaryTitle: String,
        isEnabled: Bool,
        primaryAction: @escaping () -> Void
    ) -> some View {
        GlassEffectContainer(spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    Button(action: backAction) {
                        Text(backTitle)
                            .font(.system(.title3, design: .serif, weight: .semibold))
                            .lineLimit(nil)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.glass)
                    .tint(GratiaTheme.ivory)
                    .controlSize(.large)
                    .buttonBorderShape(.capsule)

                    Button(action: primaryAction) {
                        Text(primaryTitle)
                            .font(.system(.title3, design: .serif, weight: .semibold))
                            .lineLimit(nil)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(GratiaTheme.accentDeep)
                    .controlSize(.large)
                    .buttonBorderShape(.capsule)
                    .disabled(!isEnabled)
                }

                VStack(spacing: 10) {
                    Button(action: primaryAction) {
                        Text(primaryTitle)
                            .font(.system(.title3, design: .serif, weight: .semibold))
                            .lineLimit(nil)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(GratiaTheme.accentDeep)
                    .controlSize(.large)
                    .buttonBorderShape(.capsule)
                    .disabled(!isEnabled)

                    Button(action: backAction) {
                        Text(backTitle)
                            .font(.system(.title3, design: .serif, weight: .semibold))
                            .lineLimit(nil)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.glass)
                    .tint(GratiaTheme.ivory)
                    .controlSize(.large)
                    .buttonBorderShape(.capsule)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private func simpleGuideBack() {
        if clampedSimpleGuideIndex == 0 {
            session.simpleStage = .lastConfession
        } else {
            session.simpleGuideStepIndex = clampedSimpleGuideIndex - 1
        }
    }

    private func simpleGuidePrimary() {
        if currentSimpleStep == .afterConfession {
            isShowingFinishConfirmation = true
        } else {
            session.simpleGuideStepIndex = clampedSimpleGuideIndex + 1
        }
    }

    private func exitSimpleMode() {
        noteFocused = false
        session.resetAll()
        settings.simpleModeEnabled = false
    }

    private func openFullList() {
        noteFocused = false
        session.resetSimpleFlow()
        settings.simpleModeEnabled = false
        session.path = [.examination]
    }
}
