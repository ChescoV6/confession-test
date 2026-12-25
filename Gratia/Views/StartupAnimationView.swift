import SwiftUI

struct StartupAnimationView: View {
    let onFinished: () -> Void
    let onSkip: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isLogoVisible = false
    @State private var isGlowVisible = false

    var body: some View {
        ZStack {
            GratiaTheme.background
                .ignoresSafeArea()

            RadialGradient(
                colors: [
                    GratiaTheme.accent.opacity(0.32),
                    GratiaTheme.accent.opacity(0.12),
                    Color.clear
                ],
                center: .center,
                startRadius: 10,
                endRadius: 230
            )
            .frame(width: 520, height: 520)
            .blur(radius: 28)
            .opacity(isGlowVisible ? 1 : 0)
            .allowsHitTesting(false)
            .accessibilityHidden(true)

            GratiaLogoView(maxWidth: 330)
                .padding(.horizontal, 32)
                .scaleEffect(reduceMotion ? 1.0 : (isLogoVisible ? 1.0 : 0.92))
                .opacity(isLogoVisible ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(GratiaTheme.background)
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .onTapGesture {
            onSkip()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Gratia"))
        .accessibilityHint(Text("Double tap to skip"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction {
            onSkip()
        }
        .task {
            await playIntro()
        }
    }

    private func playIntro() async {
        if reduceMotion {
            withAnimation(.easeOut(duration: 0.65)) {
                isLogoVisible = true
                isGlowVisible = true
            }
        } else {
            withAnimation(.easeOut(duration: 0.85)) {
                isLogoVisible = true
                isGlowVisible = true
            }
        }

        try? await Task.sleep(for: .milliseconds(1100))
        guard !Task.isCancelled else {
            return
        }
        onFinished()
    }
}
