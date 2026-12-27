import SwiftUI

@main
@MainActor
struct GratiaApp: App {
    @State private var session = ConfessionSession()
    @State private var settings = GratiaSettings()

    var body: some Scene {
        WindowGroup {
            GratiaRootView(session: session, settings: settings)
                .preferredColorScheme(.dark)
        }
    }
}

private enum StartupState: Equatable {
    case pending
    case showing
    case finished
}

@MainActor
struct GratiaRootView: View {
    @Bindable var session: ConfessionSession
    @Bindable var settings: GratiaSettings
    @Environment(\.scenePhase) private var scenePhase
    @State private var backgroundedAt: Date?
    @State private var startupState: StartupState = .pending
    @State private var isShowingLaunchQuestion = false
    @State private var launchQuestionDecisionMade = false

    var body: some View {
        ZStack {
            Group {
                if settings.simpleModeEnabled && !session.isSimpleModeFinished {
                    SimpleModeFlowView(session: session, settings: settings)
                } else {
                    standardNavigation
                }
            }
            .tint(GratiaTheme.accent)
            .allowsHitTesting(!isPrivacyShieldVisible && !showsStartup && !isShowingLaunchQuestion)
            .accessibilityHidden(isPrivacyShieldVisible || showsStartup || isShowingLaunchQuestion)

            if showsStartup {
                StartupAnimationView(onFinished: finishStartup, onSkip: skipStartup)
                    .transition(.opacity)
                    .zIndex(5)
            }

            if isShowingLaunchQuestion {
                LaunchQuestionView(onFinished: finishLaunchQuestion)
                    .transition(.opacity)
                    .zIndex(6)
            }

            if isPrivacyShieldVisible && !showsStartup {
                PrivacyShieldView()
                    .transition(.identity)
                    .zIndex(10)
            }
        }
        .background(GratiaTheme.background.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .fontDesign(.serif)
        .environment(settings)
        .onAppear {
            beginStartupIfNeeded()
        }
        .onChange(of: settings.simpleModeEnabled) { _, enabled in
            if enabled {
                session.isSimpleModeFinished = false
                session.path.removeAll()
                session.resetSimpleFlow()
                if startupState != .finished {
                    startupState = .finished
                }
            }
        }
        .task(id: scenePhase) {
            await handleScenePhase(scenePhase)
        }
    }

    private var standardNavigation: some View {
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
                    case .settings:
                        SettingsView(settings: settings)
                    case .help:
                        HelpView()
                    }
                }
        }
    }

    private var showsStartup: Bool {
        switch startupState {
        case .pending:
            return settings.startupAnimationEnabled && !settings.simpleModeEnabled
        case .showing:
            return true
        case .finished:
            return false
        }
    }

    private var isPrivacyShieldVisible: Bool {
        if scenePhase != .active {
            return true
        }
        if let backgroundedAt,
           Date().timeIntervalSince(backgroundedAt) >= settings.autoEraseDelay.timeInterval {
            return true
        }
        return false
    }

    private func beginStartupIfNeeded() {
        guard startupState == .pending else {
            return
        }
        let shouldShowStartup = settings.startupAnimationEnabled && !settings.simpleModeEnabled
        startupState = shouldShowStartup ? .showing : .finished
        if !shouldShowStartup {
            beginLaunchQuestionIfNeeded()
        }
    }

    private func finishStartup() {
        guard startupState != .finished else {
            return
        }
        withAnimation(.easeInOut(duration: 0.4)) {
            startupState = .finished
        }
        beginLaunchQuestionIfNeeded()
    }

    private func skipStartup() {
        guard startupState != .finished else {
            return
        }
        withAnimation(.easeOut(duration: 0.2)) {
            startupState = .finished
        }
        beginLaunchQuestionIfNeeded()
    }

    private func beginLaunchQuestionIfNeeded() {
        guard !launchQuestionDecisionMade, startupState == .finished else {
            return
        }
        launchQuestionDecisionMade = true
        if settings.launchQuestionShouldShowAndConsumeFirstRun() {
            isShowingLaunchQuestion = true
        }
    }

    private func finishLaunchQuestion() {
        withAnimation(.easeInOut(duration: 0.55)) {
            isShowingLaunchQuestion = false
        }
    }

    private func handleScenePhase(_ phase: ScenePhase) async {
        switch phase {
        case .background:
            if startupState != .finished {
                startupState = .finished
            }

            let delay = settings.autoEraseDelay
            if delay.timeInterval <= 0 {
                session.resetAll()
                backgroundedAt = nil
                return
            }

            let start = Date()
            backgroundedAt = start
            if let sleepDuration = delay.sleepDuration {
                try? await Task.sleep(for: sleepDuration)
            }
            guard !Task.isCancelled else {
                return
            }
            session.resetAll()
            backgroundedAt = nil
        case .active:
            let delay = settings.autoEraseDelay
            if let backgroundedAt,
               Date().timeIntervalSince(backgroundedAt) >= delay.timeInterval {
                session.resetAll()
            }
            backgroundedAt = nil
            beginLaunchQuestionIfNeeded()
        case .inactive:
            break
        @unknown default:
            break
        }
    }
}
