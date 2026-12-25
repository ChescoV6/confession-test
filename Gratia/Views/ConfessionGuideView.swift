import SwiftUI

struct ConfessionGuideView: View {
    @Bindable var session: ConfessionSession
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .title2) private var spokenBaseSize: CGFloat = 23
    @ScaledMetric(relativeTo: .body) private var instructionBaseSize: CGFloat = 16
    @ScaledMetric(relativeTo: .headline) private var sizeButtonSide: CGFloat = 44

    private var spokenSize: CGFloat {
        spokenBaseSize * session.currentTextScale
    }

    private var instructionSize: CGFloat {
        instructionBaseSize * session.currentTextScale
    }

    private var listSpacing: CGFloat {
        max(8, spokenSize * 0.32)
    }

    var body: some View {
        ZStack {
            GratiaBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    intro
                    signOfTheCrossCard
                    scriptureCard
                    confessionCard
                    penanceCard
                    prayerCard
                    absolutionCard
                    afterConfessionCard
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
                bottomBar
            }
        }
        .gratiaScreenChrome()
        .keepScreenAwakeWhileVisible()
        .sensoryFeedback(.selection, trigger: session.prayerChoice)
        .sensoryFeedback(.selection, trigger: session.guideTextScaleStep)
    }

    private var intro: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Confession Guide")
                .font(.system(.largeTitle, design: .serif, weight: .bold))
                .foregroundStyle(GratiaTheme.ivory)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Text("Say the large serif words aloud. Smaller text is guidance for you.")
                .font(.subheadline)
                .foregroundStyle(GratiaTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var signOfTheCrossCard: some View {
        GuideCard(step: 1, title: "Sign of the Cross") {
            GuideInstructionText(
                text: "The priest welcomes you. Make the Sign of the Cross together and say:",
                size: instructionSize
            )
            GuideSpokenText(
                text: "In the name of the Father, and of the Son, and of the Holy Spirit. Amen.",
                size: spokenSize
            )
        }
    }

    private var scriptureCard: some View {
        GuideCard(step: 2, title: "Scripture reading") {
            GuideInstructionText(
                text: "Optional. The priest may read a short passage from Scripture. Listen quietly.",
                size: instructionSize
            )
        }
    }

    private var confessionCard: some View {
        GuideCard(step: 3, title: "Confession") {
            GuideInstructionText(text: "Say:", size: instructionSize)

            GuideSpokenText(
                text: "Bless me, Father, for I have sinned.",
                size: spokenSize
            )

            GuideSpokenText(
                text: session.lastConfessionSentence,
                size: spokenSize
            )

            GuideSpokenText(
                text: "I want to tell God that I am sorry for the things that I have done and ask God to forgive me. My sins are:",
                size: spokenSize
            )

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

            GuideSpokenText(
                text: "I will try not to do these things that are wrong anymore. For these and all of my sins, I am truly sorry.",
                size: spokenSize
            )
        }
    }

    private var penanceCard: some View {
        GuideCard(step: 4, title: "Penance") {
            GuideInstructionText(
                text: "Listen to the penance the priest gives you to do after confession.",
                size: instructionSize
            )
        }
    }

    private var prayerCard: some View {
        GuideCard(step: 5, title: "Prayer of sorrow") {
            GlassSegmentedPicker(
                options: PrayerOption.allCases,
                selection: $session.prayerChoice,
                title: { $0.title },
                preferredColumns: 2
            )

            GuideInstructionText(text: "Say it aloud.", size: instructionSize)

            if let prayerText = session.prayerChoice.prayerText {
                GuideSpokenText(text: prayerText, size: spokenSize)
                    .privacySensitive()
            } else {
                GuideInstructionText(
                    text: "Use your own words to tell God you are sorry for your sins.",
                    size: instructionSize
                )
            }
        }
    }

    private var absolutionCard: some View {
        GuideCard(step: 6, title: "Absolution and final blessing") {
            GuideInstructionText(
                text: "The priest gives you absolution and blesses you. Answer:",
                size: instructionSize
            )
            GuideSpokenText(text: "Amen.", size: spokenSize)
        }
    }

    private var afterConfessionCard: some View {
        GuideCard(step: 7, title: "After confession") {
            GuideInstructionText(
                text: "Return to the pew to do your penance and offer a final prayer.",
                size: instructionSize
            )
        }
    }

    private var closingLogo: some View {
        GratiaLogoView(maxWidth: 160)
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
            .padding(.bottom, 6)
    }

    private var bottomBar: some View {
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

    private var textSizeControls: some View {
        HStack(spacing: 10) {
            Button {
                withAnimation(reduceMotion ? nil : .smooth(duration: 0.2)) {
                    session.decreaseTextSize()
                }
            } label: {
                Image(systemName: "textformat.size.smaller")
                    .font(.headline.weight(.semibold))
                    .frame(width: sizeButtonSide, height: sizeButtonSide)
                    .contentShape(Circle())
            }
            .buttonStyle(.glass)
            .tint(GratiaTheme.ivory)
            .buttonBorderShape(.circle)
            .disabled(!session.canDecreaseTextSize)
            .accessibilityLabel(Text("Decrease text size"))
            .accessibilityHint(Text("Makes the guide text smaller"))

            Button {
                withAnimation(reduceMotion ? nil : .smooth(duration: 0.2)) {
                    session.increaseTextSize()
                }
            } label: {
                Image(systemName: "textformat.size.larger")
                    .font(.headline.weight(.semibold))
                    .frame(width: sizeButtonSide, height: sizeButtonSide)
                    .contentShape(Circle())
            }
            .buttonStyle(.glass)
            .tint(GratiaTheme.ivory)
            .buttonBorderShape(.circle)
            .disabled(!session.canIncreaseTextSize)
            .accessibilityLabel(Text("Increase text size"))
            .accessibilityHint(Text("Makes the guide text larger"))
        }
    }

    private var finishButton: some View {
        Button {
            withAnimation(reduceMotion ? nil : .smooth(duration: 0.3)) {
                session.finish()
            }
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
        .accessibilityHint(Text("Erases your selections and returns to the home screen"))
    }
}
