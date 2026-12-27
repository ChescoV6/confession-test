import Foundation
import SwiftUI

struct BilingualHeadingView: View {
    let title: BilingualSectionTitle
    let showLatin: Bool
    let primaryFont: Font
    let secondaryFont: Font
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if showLatin, let latin = title.latin, !latin.isEmpty {
                Text(latin)
                    .font(primaryFont)
                    .foregroundStyle(color)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if latin.caseInsensitiveCompare(title.english) != .orderedSame {
                    Text(title.english)
                        .font(secondaryFont)
                        .italic()
                        .foregroundStyle(color.opacity(0.86))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                Text(title.english)
                    .font(primaryFont)
                    .foregroundStyle(color)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PrayerBlock: View {
    let text: PrayerText
    let showLatin: Bool
    let spokenSize: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if showLatin {
                Text(text.latin)
                    .font(.system(size: spokenSize, weight: .regular, design: .serif))
                    .foregroundStyle(GratiaTheme.ivory)
                    .lineSpacing(spokenSize * 0.22)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if let english = text.english {
                    Text(english)
                        .font(.system(size: max(15, spokenSize * 0.66), weight: .regular, design: .serif))
                        .italic()
                        .foregroundStyle(GratiaTheme.ivory.opacity(0.82))
                        .lineSpacing(max(3, spokenSize * 0.12))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else if let english = text.english {
                Text(english)
                    .font(.system(size: spokenSize, weight: .regular, design: .serif))
                    .foregroundStyle(GratiaTheme.ivory)
                    .lineSpacing(spokenSize * 0.22)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct RubricText: View {
    let text: String
    let size: CGFloat

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .medium, design: .serif))
            .italic()
            .foregroundStyle(GratiaTheme.rubric)
            .lineSpacing(size * 0.18)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct LatinToggleButton: View {
    @Bindable var settings: GratiaSettings

    var body: some View {
        Button {
            settings.showLatin.toggle()
        } label: {
            Text("Latin")
                .font(.footnote.weight(.semibold))
                .lineLimit(nil)
                .padding(.horizontal, 4)
        }
        .buttonStyle(.glass)
        .tint(settings.showLatin ? GratiaTheme.accent : GratiaTheme.ivory)
        .buttonBorderShape(.capsule)
        .accessibilityLabel(Text("Show Latin"))
        .accessibilityValue(Text(settings.showLatin ? "On" : "Off"))
        .accessibilityHint(Text("Shows Latin prayers and titles first"))
        .sensoryFeedback(.selection, trigger: settings.showLatin) { _, _ in
            settings.hapticsEnabled
        }
    }
}

struct PenancePrayersButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Penance prayers")
                .font(.subheadline.weight(.semibold))
                .lineLimit(nil)
                .multilineTextAlignment(.center)
        }
        .buttonStyle(.glass)
        .tint(GratiaTheme.ivory)
        .buttonBorderShape(.capsule)
        .accessibilityHint(Text("Opens the Our Father, Hail Mary and Glory Be"))
    }
}
