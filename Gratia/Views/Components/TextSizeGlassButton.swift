import SwiftUI

enum TextSizeAdjustment {
    case decrease
    case increase

    var sign: String {
        switch self {
        case .decrease:
            return "−"
        case .increase:
            return "+"
        }
    }

    var accessibilityLabel: String {
        switch self {
        case .decrease:
            return "Decrease text size"
        case .increase:
            return "Increase text size"
        }
    }

    var accessibilityHint: String {
        switch self {
        case .decrease:
            return "Makes the guide text smaller"
        case .increase:
            return "Makes the guide text larger"
        }
    }
}

struct TextSizeGlassButton: View {
    let adjustment: TextSizeAdjustment
    let isEnabled: Bool
    let action: () -> Void

    @ScaledMetric(relativeTo: .headline) private var buttonSide: CGFloat = 48
    @ScaledMetric(relativeTo: .caption) private var badgeSide: CGFloat = 19
    @ScaledMetric(relativeTo: .caption) private var signFontSize: CGFloat = 15

    var body: some View {
        Button(action: action) {
            HStack(spacing: 2) {
                Image(systemName: "textformat.size")
                    .font(.headline.weight(.semibold))

                Text(adjustment.sign)
                    .font(.system(size: signFontSize, weight: .heavy, design: .rounded))
                    .foregroundStyle(GratiaTheme.accent)
                    .frame(width: badgeSide, height: badgeSide)
                    .background(Circle().fill(GratiaTheme.background))
                    .overlay(
                        Circle()
                            .strokeBorder(GratiaTheme.accent.opacity(0.9), lineWidth: 1.25)
                    )
            }
            .frame(width: buttonSide, height: buttonSide)
            .contentShape(Circle())
        }
        .buttonStyle(.glass)
        .tint(GratiaTheme.ivory)
        .buttonBorderShape(.circle)
        .disabled(!isEnabled)
        .accessibilityLabel(Text(adjustment.accessibilityLabel))
        .accessibilityHint(Text(adjustment.accessibilityHint))
    }
}
