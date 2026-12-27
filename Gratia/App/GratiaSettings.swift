import CoreGraphics
import Foundation
import Observation

enum GuideTextSizing {
    static let scales: [CGFloat] = [0.85, 1.0, 1.15, 1.3, 1.45, 1.6]
    static let defaultStep = 1
}

enum AutoEraseDelay: String, CaseIterable, Identifiable, Hashable, Sendable {
    case immediately
    case oneMinute
    case fiveMinutes

    var id: Self { self }

    var title: String {
        switch self {
        case .immediately:
            return "Immediately"
        case .oneMinute:
            return "1 minute"
        case .fiveMinutes:
            return "5 minutes"
        }
    }

    var timeInterval: TimeInterval {
        switch self {
        case .immediately:
            return 0
        case .oneMinute:
            return 60
        case .fiveMinutes:
            return 300
        }
    }

    var sleepDuration: Duration? {
        switch self {
        case .immediately:
            return nil
        case .oneMinute:
            return .seconds(60)
        case .fiveMinutes:
            return .seconds(300)
        }
    }
}

enum GuideDisplayMode: String, CaseIterable, Identifiable, Hashable, Sendable {
    case fullPage
    case stepByStep

    var id: Self { self }

    var title: String {
        switch self {
        case .fullPage:
            return "Full page"
        case .stepByStep:
            return "Step by step"
        }
    }
}

enum ReminderFrequency: String, CaseIterable, Identifiable, Hashable, Sendable {
    case off
    case everyTwoWeeks
    case monthly
    case everyThreeMonths

    var id: Self { self }

    var title: String {
        switch self {
        case .off:
            return "Off"
        case .everyTwoWeeks:
            return "Every 2 weeks"
        case .monthly:
            return "Monthly"
        case .everyThreeMonths:
            return "Every 3 months"
        }
    }

    var interval: TimeInterval? {
        switch self {
        case .off:
            return nil
        case .everyTwoWeeks:
            return 1_209_600
        case .monthly:
            return 2_592_000
        case .everyThreeMonths:
            return 7_776_000
        }
    }
}

@MainActor
@Observable
final class GratiaSettings {
    private enum Key {
        static let textScaleStep = "gratia.settings.textScaleStep"
        static let defaultPrayer = "gratia.settings.defaultPrayer"
        static let hapticsEnabled = "gratia.settings.hapticsEnabled"
        static let keepScreenAwake = "gratia.settings.keepScreenAwake"
        static let startupAnimationEnabled = "gratia.settings.startupAnimationEnabled"
        static let autoEraseDelay = "gratia.settings.autoEraseDelay"
        static let showLatin = "gratia.settings.showLatin"
        static let guideMode = "gratia.settings.guideMode"
        static let reminderFrequency = "gratia.settings.reminderFrequency"
        static let simpleModeEnabled = "gratia.settings.simpleModeEnabled"
        static let showLaunchQuestion = "gratia.settings.showLaunchQuestion"
    }

    private let defaults: UserDefaults

    private var textScaleStepValue: Int
    private var defaultPrayerValue: PrayerOption
    private var hapticsEnabledValue: Bool
    private var keepScreenAwakeValue: Bool
    private var startupAnimationEnabledValue: Bool
    private var autoEraseDelayValue: AutoEraseDelay
    private var showLatinValue: Bool
    private var guideModeValue: GuideDisplayMode
    private var reminderFrequencyValue: ReminderFrequency
    private var simpleModeEnabledValue: Bool
    private var showLaunchQuestionValue: Bool
    private var launchQuestionIsFirstRunDefault: Bool

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let storedStep = defaults.object(forKey: Key.textScaleStep) as? Int ?? GuideTextSizing.defaultStep
        self.textScaleStepValue = min(max(storedStep, 0), GuideTextSizing.scales.count - 1)

        let storedPrayer = defaults.string(forKey: Key.defaultPrayer) ?? PrayerOption.actOfContrition.rawValue
        self.defaultPrayerValue = PrayerOption(rawValue: storedPrayer) ?? .actOfContrition

        self.hapticsEnabledValue = defaults.object(forKey: Key.hapticsEnabled) as? Bool ?? true
        self.keepScreenAwakeValue = defaults.object(forKey: Key.keepScreenAwake) as? Bool ?? true
        self.startupAnimationEnabledValue = defaults.object(forKey: Key.startupAnimationEnabled) as? Bool ?? true

        let storedDelay = defaults.string(forKey: Key.autoEraseDelay) ?? AutoEraseDelay.fiveMinutes.rawValue
        self.autoEraseDelayValue = AutoEraseDelay(rawValue: storedDelay) ?? .fiveMinutes

        self.showLatinValue = defaults.object(forKey: Key.showLatin) as? Bool ?? false

        let storedMode = defaults.string(forKey: Key.guideMode) ?? GuideDisplayMode.fullPage.rawValue
        self.guideModeValue = GuideDisplayMode(rawValue: storedMode) ?? .fullPage

        let storedReminder = defaults.string(forKey: Key.reminderFrequency) ?? ReminderFrequency.off.rawValue
        self.reminderFrequencyValue = ReminderFrequency(rawValue: storedReminder) ?? .off

        self.simpleModeEnabledValue = defaults.object(forKey: Key.simpleModeEnabled) as? Bool ?? false

        if let storedShowLaunchQuestion = defaults.object(forKey: Key.showLaunchQuestion) as? Bool {
            self.showLaunchQuestionValue = storedShowLaunchQuestion
            self.launchQuestionIsFirstRunDefault = false
        } else {
            self.showLaunchQuestionValue = true
            self.launchQuestionIsFirstRunDefault = true
        }
    }

    var textScaleStep: Int {
        get { textScaleStepValue }
        set {
            let clamped = min(max(newValue, 0), GuideTextSizing.scales.count - 1)
            guard clamped != textScaleStepValue else {
                return
            }
            textScaleStepValue = clamped
            defaults.set(clamped, forKey: Key.textScaleStep)
        }
    }

    var defaultPrayer: PrayerOption {
        get { defaultPrayerValue }
        set {
            guard newValue != defaultPrayerValue else {
                return
            }
            defaultPrayerValue = newValue
            defaults.set(newValue.rawValue, forKey: Key.defaultPrayer)
        }
    }

    var hapticsEnabled: Bool {
        get { hapticsEnabledValue }
        set {
            guard newValue != hapticsEnabledValue else {
                return
            }
            hapticsEnabledValue = newValue
            defaults.set(newValue, forKey: Key.hapticsEnabled)
        }
    }

    var keepScreenAwake: Bool {
        get { keepScreenAwakeValue }
        set {
            guard newValue != keepScreenAwakeValue else {
                return
            }
            keepScreenAwakeValue = newValue
            defaults.set(newValue, forKey: Key.keepScreenAwake)
        }
    }

    var startupAnimationEnabled: Bool {
        get { startupAnimationEnabledValue }
        set {
            guard newValue != startupAnimationEnabledValue else {
                return
            }
            startupAnimationEnabledValue = newValue
            defaults.set(newValue, forKey: Key.startupAnimationEnabled)
        }
    }

    var autoEraseDelay: AutoEraseDelay {
        get { autoEraseDelayValue }
        set {
            guard newValue != autoEraseDelayValue else {
                return
            }
            autoEraseDelayValue = newValue
            defaults.set(newValue.rawValue, forKey: Key.autoEraseDelay)
        }
    }

    var showLatin: Bool {
        get { showLatinValue }
        set {
            guard newValue != showLatinValue else {
                return
            }
            showLatinValue = newValue
            defaults.set(newValue, forKey: Key.showLatin)
        }
    }

    var guideMode: GuideDisplayMode {
        get { guideModeValue }
        set {
            guard newValue != guideModeValue else {
                return
            }
            guideModeValue = newValue
            defaults.set(newValue.rawValue, forKey: Key.guideMode)
        }
    }

    var reminderFrequency: ReminderFrequency {
        get { reminderFrequencyValue }
        set {
            guard newValue != reminderFrequencyValue else {
                return
            }
            reminderFrequencyValue = newValue
            defaults.set(newValue.rawValue, forKey: Key.reminderFrequency)
        }
    }

    var simpleModeEnabled: Bool {
        get { simpleModeEnabledValue }
        set {
            guard newValue != simpleModeEnabledValue else {
                return
            }
            simpleModeEnabledValue = newValue
            defaults.set(newValue, forKey: Key.simpleModeEnabled)
        }
    }

    var showLaunchQuestion: Bool {
        get { showLaunchQuestionValue }
        set {
            launchQuestionIsFirstRunDefault = false
            showLaunchQuestionValue = newValue
            defaults.set(newValue, forKey: Key.showLaunchQuestion)
        }
    }

    func launchQuestionShouldShowAndConsumeFirstRun() -> Bool {
        guard showLaunchQuestionValue else {
            launchQuestionIsFirstRunDefault = false
            return false
        }
        if launchQuestionIsFirstRunDefault {
            launchQuestionIsFirstRunDefault = false
            showLaunchQuestionValue = false
            defaults.set(false, forKey: Key.showLaunchQuestion)
        }
        return true
    }

    var currentTextScale: CGFloat {
        GuideTextSizing.scales[textScaleStepValue]
    }

    var canDecreaseTextSize: Bool {
        textScaleStepValue > 0
    }

    var canIncreaseTextSize: Bool {
        textScaleStepValue < GuideTextSizing.scales.count - 1
    }

    func decreaseTextSize() {
        textScaleStep = textScaleStepValue - 1
    }

    func increaseTextSize() {
        textScaleStep = textScaleStepValue + 1
    }

    func resetToDefaults() {
        defaults.removeObject(forKey: Key.textScaleStep)
        defaults.removeObject(forKey: Key.defaultPrayer)
        defaults.removeObject(forKey: Key.hapticsEnabled)
        defaults.removeObject(forKey: Key.keepScreenAwake)
        defaults.removeObject(forKey: Key.startupAnimationEnabled)
        defaults.removeObject(forKey: Key.autoEraseDelay)
        defaults.removeObject(forKey: Key.showLatin)
        defaults.removeObject(forKey: Key.guideMode)
        defaults.removeObject(forKey: Key.reminderFrequency)
        defaults.removeObject(forKey: Key.simpleModeEnabled)
        defaults.removeObject(forKey: Key.showLaunchQuestion)

        textScaleStepValue = GuideTextSizing.defaultStep
        defaultPrayerValue = .actOfContrition
        hapticsEnabledValue = true
        keepScreenAwakeValue = true
        startupAnimationEnabledValue = true
        autoEraseDelayValue = .fiveMinutes
        showLatinValue = false
        guideModeValue = .fullPage
        reminderFrequencyValue = .off
        simpleModeEnabledValue = false
        showLaunchQuestionValue = true
        launchQuestionIsFirstRunDefault = true
    }
}
