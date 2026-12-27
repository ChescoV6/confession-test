import SwiftUI

struct GuideCard<Content: View>: View {
    let step: Int
    let title: BilingualSectionTitle
    let showLatin: Bool
    private let content: Content
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(
        step: Int,
        title: BilingualSectionTitle,
        showLatin: Bool,
        @ViewBuilder content: () -> Content
    ) {
        self.step = step
        self.title = title
        self.showLatin = showLatin
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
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

            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(GratiaTheme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(GratiaTheme.ivory.opacity(0.07), lineWidth: 1)
        )
    }

    private var stepBadge: some View {
        Text("\(step)")
            .font(.system(.subheadline, design: .serif, weight: .bold))
            .foregroundStyle(GratiaTheme.background)
            .padding(.horizontal, 9)
            .padding(.vertical, 3)
            .background(Capsule().fill(GratiaTheme.accent))
            .accessibilityLabel(Text("Step \(step)"))
    }

    private var titleText: some View {
        BilingualHeadingView(
            title: title,
            showLatin: showLatin,
            primaryFont: .system(.title3, design: .serif, weight: .semibold),
            secondaryFont: .system(.subheadline, design: .serif),
            color: GratiaTheme.accent
        )
        .accessibilityAddTraits(.isHeader)
    }
}

struct GuideSpokenText: View {
    let text: String
    let size: CGFloat

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .regular, design: .serif))
            .foregroundStyle(GratiaTheme.ivory)
            .lineSpacing(size * 0.24)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct GuideInstructionText: View {
    let text: String
    let size: CGFloat

    var body: some View {
        RubricText(text: text, size: size)
    }
}
