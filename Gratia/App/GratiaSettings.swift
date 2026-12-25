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
    }

    private let defaults: UserDefaults

    private var textScaleStepValue: Int
    private var defaultPrayerValue: PrayerOption
    private var hapticsEnabledValue: Bool
    private var keepScreenAwakeValue: Bool
    private var startupAnimationEnabledValue: Bool
    private var autoEraseDelayValue: AutoEraseDelay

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

        textScaleStepValue = GuideTextSizing.defaultStep
        defaultPrayerValue = .actOfContrition
        hapticsEnabledValue = true
        keepScreenAwakeValue = true
        startupAnimationEnabledValue = true
        autoEraseDelayValue = .fiveMinutes
    }
}
