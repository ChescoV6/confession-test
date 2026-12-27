import SwiftUI

struct PenancePrayersView: View {
    @Bindable var settings: GratiaSettings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @ScaledMetric(relativeTo: .title2) private var prayerBaseSize: CGFloat = 24

    private var prayerSize: CGFloat {
        prayerBaseSize * settings.currentTextScale
    }

    var body: some View {
        ZStack {
            GratiaBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(alignment: .top, spacing: 12) {
                        BilingualHeadingView(
                            title: GuideHeadings.penancePrayers,
                            showLatin: settings.showLatin,
                            primaryFont: .system(.largeTitle, design: .serif, weight: .bold),
                            secondaryFont: .system(.title3, design: .serif),
                            color: GratiaTheme.ivory
                        )
                        .accessibilityAddTraits(.isHeader)

                        LatinToggleButton(settings: settings)
                    }

                    GratiaOrnament()
                        .frame(maxWidth: .infinity)

                    prayerCard(title: GuideHeadings.ourFather, text: Prayers.ourFather)
                    prayerCard(title: GuideHeadings.hailMary, text: Prayers.hailMary)
                    prayerCard(title: GuideHeadings.gloryBe, text: Prayers.gloryBe)
                }
                .padding(.horizontal, 18)
                .padding(.top, 24)
                .padding(.bottom, 22)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollEdgeEffectStyle(.soft, for: .top)
            .scrollEdgeEffectStyle(.soft, for: .bottom)
        }
        .safeAreaBar(edge: .bottom, spacing: 0) {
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
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 8)
        }
        .overlay {
            if scenePhase != .active {
                PrivacyShieldView()
            }
        }
        .preferredColorScheme(.dark)
    }

    private func prayerCard(title: BilingualSectionTitle, text: PrayerText) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            BilingualHeadingView(
                title: title,
                showLatin: settings.showLatin,
                primaryFont: .system(.title3, design: .serif, weight: .semibold),
                secondaryFont: .system(.subheadline, design: .serif),
                color: GratiaTheme.accent
            )
            .accessibilityAddTraits(.isHeader)

            PrayerBlock(text: text, showLatin: settings.showLatin, spokenSize: prayerSize)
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
}
