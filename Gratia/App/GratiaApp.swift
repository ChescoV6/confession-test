import SwiftUI

@main
@MainActor
struct GratiaApp: App {
    @State private var session = ConfessionSession()

    var body: some Scene {
        WindowGroup {
            GratiaRootView(session: session)
                .preferredColorScheme(.dark)
        }
    }
}

private enum PrivacyTiming {
    static let backgroundLimit: TimeInterval = 300
    static let backgroundSleep: Duration = .seconds(300)
}

@MainActor
struct GratiaRootView: View {
    @Bindable var session: ConfessionSession
    @Environment(\.scenePhase) private var scenePhase
    @State private var backgroundedAt: Date?

    var body: some View {
        ZStack {
            NavigationStack(path: $session.path) {
                HomeView(session: session)
                    .navigationDestination(for: AppRoute.self) { route in
                        switch route {
                        case .examination:
                            ExaminationView(session: session)
                        case .lastConfession:
                            LastConfessionView(session: session)
                        case .guide:
                            ConfessionGuideView(session: session)
                        }
                    }
            }
            .tint(GratiaTheme.accent)
            .accessibilityHidden(isPrivacyShieldVisible)

            if isPrivacyShieldVisible {
                PrivacyShieldView()
                    .transition(.identity)
                    .zIndex(10)
            }
        }
        .background(GratiaTheme.background.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .task(id: scenePhase) {
            await handleScenePhase(scenePhase)
        }
    }

    private var isPrivacyShieldVisible: Bool {
        if scenePhase != .active {
            return true
        }
        if let backgroundedAt,
           Date().timeIntervalSince(backgroundedAt) >= PrivacyTiming.backgroundLimit {
            return true
        }
        return false
    }

    private func handleScenePhase(_ phase: ScenePhase) async {
        switch phase {
        case .background:
            let start = Date()
            backgroundedAt = start
            try? await Task.sleep(for: PrivacyTiming.backgroundSleep)
            guard !Task.isCancelled else {
                return
            }
            session.resetAll()
            backgroundedAt = nil
        case .active:
            if let backgroundedAt,
               Date().timeIntervalSince(backgroundedAt) >= PrivacyTiming.backgroundLimit {
                session.resetAll()
            }
            backgroundedAt = nil
        case .inactive:
            break
        @unknown default:
            break
        }
    }
}
