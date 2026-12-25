import SwiftUI

struct HowConfessionWorksView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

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
                            StepSummaryCard(step: step)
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
            title: "Sign of the Cross",
            detail: "The priest welcomes you. Begin together with the Sign of the Cross."
        ),
        StepSummary(
            id: 2,
            title: "Scripture reading",
            detail: "Optional. The priest may read a short passage from Scripture."
        ),
        StepSummary(
            id: 3,
            title: "Confession",
            detail: "Tell the priest your sins. Gratia puts the words together from the sins you selected."
        ),
        StepSummary(
            id: 4,
            title: "Penance",
            detail: "Listen to the penance the priest gives you to do after confession."
        ),
        StepSummary(
            id: 5,
            title: "Prayer of sorrow",
            detail: "Say a prayer of sorrow aloud. Choose one of the three prayers or use your own words."
        ),
        StepSummary(
            id: 6,
            title: "Absolution and final blessing",
            detail: "The priest gives absolution and blesses you. Answer: “Amen.”"
        ),
        StepSummary(
            id: 7,
            title: "After confession",
            detail: "Return to the pew to do your penance and offer a final prayer."
        )
    ]
}

private struct StepSummary: Identifiable {
    let id: Int
    let title: String
    let detail: String
}

private struct StepSummaryCard: View {
    let step: StepSummary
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
        Text(step.title)
            .font(.system(.title3, design: .serif, weight: .semibold))
            .foregroundStyle(GratiaTheme.accent)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}
