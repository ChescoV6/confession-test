import SwiftUI

struct HowConfessionWorksView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(GratiaSettings.self) private var settings

    var body: some View {
        ZStack {
            GratiaBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("How confession works")
                            .font(.system(.largeTitle, design: .serif, weight: .bold))
                            .foregroundStyle(GratiaTheme.ivory)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)

                        Text("A simple overview of the steps you will walk through.")
                            .font(.body)
                            .foregroundStyle(GratiaTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    VStack(spacing: 12) {
                        ForEach(Self.steps) { step in
                            StepSummaryCard(step: step, showLatin: settings.showLatin)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 30)
                .padding(.bottom, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollEdgeEffectStyle(.soft, for: .top)
            .scrollEdgeEffectStyle(.soft, for: .bottom)
        }
        .safeAreaInset(edge: .bottom) {
            GlassEffectContainer(spacing: 12) {
                Button {
                    dismiss()
                } label: {
                    Text("Done")
                        .font(.headline)
                        .lineLimit(nil)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glassProminent)
                .tint(GratiaTheme.accentDeep)
                .controlSize(.large)
                .buttonBorderShape(.capsule)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 8)
        }
        .overlay {
            if scenePhase != .active {
                PrivacyShieldView()
            }
        }
    }
}

private extension HowConfessionWorksView {
    static let steps: [StepSummary] = [
        StepSummary(
            id: 1,
            title: BilingualSectionTitle(english: "Sign of the Cross", latin: "Signum Crucis"),
            detail: "The priest welcomes you. Begin together with the Sign of the Cross."
        ),
        StepSummary(
            id: 2,
            title: BilingualSectionTitle(english: "Scripture reading", latin: "Lectio Scripturae"),
            detail: "Optional. The priest may read a short passage from Scripture."
        ),
        StepSummary(
            id: 3,
            title: BilingualSectionTitle(english: "Confiteor", latin: "Confiteor"),
            detail: "As a preparation, confess your sins with the Confiteor."
        ),
        StepSummary(
            id: 4,
            title: BilingualSectionTitle(english: "Confession", latin: "Confessio"),
            detail: "Tell the priest your sins. Gratia puts the words together from the sins you selected."
        ),
        StepSummary(
            id: 5,
            title: BilingualSectionTitle(english: "Penance", latin: "Paenitentia"),
            detail: "Listen to the penance the priest gives you to do after confession."
        ),
        StepSummary(
            id: 6,
            title: BilingualSectionTitle(english: "Act of Contrition", latin: "Actus Contritionis"),
            detail: "Say an Act of Contrition aloud, or pray in your own words."
        ),
        StepSummary(
            id: 7,
            title: BilingualSectionTitle(english: "Absolution and final blessing", latin: "Absolutio et Benedictio Finalis"),
            detail: "The priest gives you absolution and blesses you. Answer: “Amen.”"
        ),
        StepSummary(
            id: 8,
            title: BilingualSectionTitle(english: "After confession", latin: "Post Confessionem"),
            detail: "Return to the pew to do your penance and offer a final prayer."
        )
    ]
}

private struct StepSummary: Identifiable {
    let id: Int
    let title: BilingualSectionTitle
    let detail: String
}

private struct StepSummaryCard: View {
    let step: StepSummary
    let showLatin: Bool
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    stepBadge
                    titleText
                }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    stepBadge
                    titleText
                }
            }

            Text(step.detail)
                .font(.subheadline)
                .foregroundStyle(GratiaTheme.secondaryText)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(GratiaTheme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(GratiaTheme.ivory.opacity(0.07), lineWidth: 1)
        )
    }

    private var stepBadge: some View {
        Text("\(step.id)")
            .font(.system(.subheadline, design: .serif, weight: .bold))
            .foregroundStyle(GratiaTheme.background)
            .padding(.horizontal, 9)
            .padding(.vertical, 3)
            .background(Capsule().fill(GratiaTheme.accent))
            .accessibilityLabel("Step \(step.id)")
    }

    private var titleText: some View {
        BilingualHeadingView(
            title: step.title,
            showLatin: showLatin,
            primaryFont: .system(.title3, design: .serif, weight: .semibold),
            secondaryFont: .system(.subheadline, design: .serif),
            color: GratiaTheme.accent
        )
        .accessibilityAddTraits(.isHeader)
    }
}
