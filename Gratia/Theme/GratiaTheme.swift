import SwiftUI
import UIKit

enum GratiaTheme {
    static let background = Color(hex: 0x0E0D12)
    static let backgroundLift = Color(hex: 0x17141F)
    static let card = Color(hex: 0x1C1A24)
    static let ivory = Color(hex: 0xF4EFE3)
    static let secondaryText = Color(hex: 0xABA6B5)
    static let accent = Color(hex: 0xD4B26A)
    static let accentDeep = Color(hex: 0x4A3719)
    static let rubric = Color(hex: 0xE0836F)
}

struct GratiaOrnament: View {
    var body: some View {
        HStack(spacing: 10) {
            Rectangle()
                .fill(GratiaTheme.accent.opacity(0.35))
                .frame(width: 42, height: 1)

            Text("†")
                .font(.system(.title3, design: .serif))
                .foregroundStyle(GratiaTheme.accent)

            Rectangle()
                .fill(GratiaTheme.accent.opacity(0.35))
                .frame(width: 42, height: 1)
        }
        .accessibilityHidden(true)
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}

struct GratiaBackground: View {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        ZStack {
            GratiaTheme.background

            if !reduceTransparency {
                LinearGradient(
                    colors: [GratiaTheme.background, GratiaTheme.backgroundLift],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

private struct GratiaScreenChrome: ViewModifier {
    func body(content: Content) -> some View {
        content
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarVisibility(.visible, for: .navigationBar)
    }
}

@MainActor
private struct KeepScreenAwakeModifier: ViewModifier {
    let isEnabled: Bool

    func body(content: Content) -> some View {
        content
            .onAppear {
                UIApplication.shared.isIdleTimerDisabled = isEnabled
            }
            .onChange(of: isEnabled) { _, newValue in
                UIApplication.shared.isIdleTimerDisabled = newValue
            }
            .onDisappear {
                UIApplication.shared.isIdleTimerDisabled = false
            }
    }
}

@MainActor
extension View {
    func gratiaScreenChrome() -> some View {
        modifier(GratiaScreenChrome())
    }

    func keepScreenAwakeWhileVisible(_ isEnabled: Bool) -> some View {
        modifier(KeepScreenAwakeModifier(isEnabled: isEnabled))
    }

    @ViewBuilder
    func gratiaSelected(_ isSelected: Bool) -> some View {
        if isSelected {
            self.accessibilityAddTraits(.isSelected)
        } else {
            self
        }
    }
}
