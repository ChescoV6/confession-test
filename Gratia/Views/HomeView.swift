import SwiftUI

struct HomeView: View {
    @Bindable var session: ConfessionSession
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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

                        Spacer(minLength: 12)

                        GratiaLogoView(maxWidth: 360)
                            .padding(.horizontal, 4)
                            .padding(.bottom, 26)

                        Text("A guide for your confession")
                            .font(.system(.title2, design: .serif, weight: .medium))
                            .foregroundStyle(GratiaTheme.ivory)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.bottom, 34)

                        Button {
                            session.path.append(.examination)
                        } label: {
                            Text("Begin")
                                .font(.headline)
                                .lineLimit(nil)
                                .padding(.horizontal, 28)
                                .padding(.vertical, 4)
                                .frame(minWidth: 160)
                        }
                        .buttonStyle(.glassProminent)
                        .tint(GratiaTheme.accentDeep)
                        .controlSize(.large)
                        .buttonBorderShape(.capsule)
                        .padding(.bottom, 18)

                        Button {
                            withAnimation(reduceMotion ? nil : .smooth(duration: 0.3)) {
                                session.isShowingHowItWorks = true
                            }
                        } label: {
                            Text("How confession works")
                                .font(.subheadline.weight(.semibold))
                                .lineLimit(nil)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .buttonStyle(.glass)
                        .tint(GratiaTheme.ivory)
                        .buttonBorderShape(.capsule)

                        Spacer(minLength: 36)

                        Text("Gratia helps you prepare. It does not replace the sacrament or a priest.")
                            .font(.footnote)
                            .foregroundStyle(GratiaTheme.secondaryText)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .toolbarVisibility(.hidden, for: .navigationBar)
        .navigationTitle("Home")
        .scrollEdgeEffectStyle(.soft, for: .top)
        .scrollEdgeEffectStyle(.soft, for: .bottom)
        .sheet(isPresented: $session.isShowingHowItWorks) {
            HowConfessionWorksView()
                .preferredColorScheme(.dark)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationBackground(GratiaTheme.background)
        }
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
