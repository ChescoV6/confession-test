import SwiftUI

struct HomeView: View {
    @Bindable var session: ConfessionSession
    @Environment(GratiaSettings.self) private var settings
    @ScaledMetric(relativeTo: .headline) private var settingsButtonSide: CGFloat = 44

    var body: some View {
        ZStack {
            GratiaBackground()

            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        HStack(spacing: 0) {
                            Spacer(minLength: 0)
                            settingsButton
                        }

                        GratiaLogoView(maxWidth: 340)
                            .padding(.horizontal, 4)
                            .padding(.top, 2)
                            .padding(.bottom, 14)

                        Text("A guide for your confession")
                            .font(.system(.title2, design: .serif, weight: .medium))
                            .foregroundStyle(GratiaTheme.ivory)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 4)
                            .padding(.bottom, 22)

                        beginButton
                            .padding(.bottom, 16)

                        optionsCard
                            .padding(.bottom, 4)

                        Spacer(minLength: 28)

                        Text("Gratia helps you prepare. It does not replace the sacrament or a priest.")
                            .font(.footnote)
                            .foregroundStyle(GratiaTheme.secondaryText)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .toolbarVisibility(.hidden, for: .navigationBar)
        .navigationTitle("Home")
        .scrollEdgeEffectStyle(.soft, for: .top)
        .scrollEdgeEffectStyle(.soft, for: .bottom)
    }

    private var beginButton: some View {
        Button {
            session.path.append(.examination)
        } label: {
            Text("Begin")
                .font(.system(.title3, design: .serif, weight: .semibold))
                .lineLimit(nil)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glassProminent)
        .tint(GratiaTheme.accentDeep)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .frame(maxWidth: 320)
    }

    private var optionsCard: some View {
        VStack(spacing: 0) {
            optionRow(title: "New or been a while?", systemImage: "questionmark.circle.fill") {
                session.path.append(.help)
            }

            Rectangle()
                .fill(GratiaTheme.ivory.opacity(0.10))
                .frame(height: 1)
                .padding(.horizontal, 16)
                .accessibilityHidden(true)

            optionRow(title: "Simple Mode", systemImage: "sparkles") {
                session.path.removeAll()
                session.resetSimpleFlow()
                settings.simpleModeEnabled = true
            }
        }
        .frame(maxWidth: .infinity)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func optionRow(
        title: String,
        systemImage: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(GratiaTheme.accent)
                    .frame(width: 26)
                    .accessibilityHidden(true)

                Text(title)
                    .font(.system(.body, design: .serif, weight: .semibold))
                    .foregroundStyle(GratiaTheme.ivory)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(GratiaTheme.secondaryText)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 15)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
    }

    private var settingsButton: some View {
        Button {
            session.path.append(.settings)
        } label: {
            Image(systemName: "gearshape")
                .font(.headline.weight(.semibold))
                .frame(width: settingsButtonSide, height: settingsButtonSide)
                .contentShape(Circle())
        }
        .buttonStyle(.glass)
        .tint(GratiaTheme.ivory)
        .buttonBorderShape(.circle)
        .accessibilityLabel(Text("Settings"))
    }
}
