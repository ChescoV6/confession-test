import XCTest
@testable import Gratia

final class GratiaSettingsTests: XCTestCase {
    func testDefaults() async {
        await MainActor.run {
            let suiteName = "GratiaTests.\(UUID().uuidString)"
            guard let defaults = UserDefaults(suiteName: suiteName) else {
                XCTFail("Could not create test defaults")
                return
            }
            defaults.removePersistentDomain(forName: suiteName)
            defer { defaults.removePersistentDomain(forName: suiteName) }

            let settings = GratiaSettings(defaults: defaults)

            XCTAssertEqual(settings.textScaleStep, GuideTextSizing.defaultStep)
            XCTAssertEqual(settings.defaultPrayer, .actOfContrition)
            XCTAssertTrue(settings.hapticsEnabled)
            XCTAssertTrue(settings.keepScreenAwake)
            XCTAssertTrue(settings.startupAnimationEnabled)
            XCTAssertEqual(settings.autoEraseDelay, .fiveMinutes)
            XCTAssertFalse(settings.showLatin)
            XCTAssertEqual(settings.guideMode, .fullPage)
            XCTAssertEqual(settings.reminderFrequency, .off)
            XCTAssertFalse(settings.simpleModeEnabled)
        }
    }

    func testSavingPreferences() async {
        await MainActor.run {
            let suiteName = "GratiaTests.\(UUID().uuidString)"
            guard let defaults = UserDefaults(suiteName: suiteName) else {
                XCTFail("Could not create test defaults")
                return
            }
            defaults.removePersistentDomain(forName: suiteName)
            defer { defaults.removePersistentDomain(forName: suiteName) }

            let settings = GratiaSettings(defaults: defaults)
            settings.textScaleStep = 4
            settings.defaultPrayer = .myOwnWords
            settings.hapticsEnabled = false
            settings.keepScreenAwake = false
            settings.startupAnimationEnabled = false
            settings.autoEraseDelay = .oneMinute
            settings.showLatin = true
            settings.guideMode = .stepByStep
            settings.reminderFrequency = .monthly
            settings.simpleModeEnabled = true

            let reloaded = GratiaSettings(defaults: defaults)

            XCTAssertEqual(reloaded.textScaleStep, 4)
            XCTAssertEqual(reloaded.defaultPrayer, .myOwnWords)
            XCTAssertFalse(reloaded.hapticsEnabled)
            XCTAssertFalse(reloaded.keepScreenAwake)
            XCTAssertFalse(reloaded.startupAnimationEnabled)
            XCTAssertEqual(reloaded.autoEraseDelay, .oneMinute)
            XCTAssertTrue(reloaded.showLatin)
            XCTAssertEqual(reloaded.guideMode, .stepByStep)
            XCTAssertEqual(reloaded.reminderFrequency, .monthly)
            XCTAssertTrue(reloaded.simpleModeEnabled)
        }
    }

    func testTextSizeLimitsAndFallbacks() async {
        await MainActor.run {
            let suiteName = "GratiaTests.\(UUID().uuidString)"
            guard let defaults = UserDefaults(suiteName: suiteName) else {
                XCTFail("Could not create test defaults")
                return
            }
            defaults.removePersistentDomain(forName: suiteName)
            defer { defaults.removePersistentDomain(forName: suiteName) }

            let settings = GratiaSettings(defaults: defaults)

            settings.textScaleStep = -10
            XCTAssertEqual(settings.textScaleStep, 0)
            XCTAssertFalse(settings.canDecreaseTextSize)
            settings.decreaseTextSize()
            XCTAssertEqual(settings.textScaleStep, 0)

            settings.textScaleStep = 100
            XCTAssertEqual(settings.textScaleStep, GuideTextSizing.scales.count - 1)
            XCTAssertFalse(settings.canIncreaseTextSize)
            settings.increaseTextSize()
            XCTAssertEqual(settings.textScaleStep, GuideTextSizing.scales.count - 1)

            defaults.set(-5, forKey: "gratia.settings.textScaleStep")
            defaults.set("prayerOfSorrow", forKey: "gratia.settings.defaultPrayer")
            defaults.set("notAMode", forKey: "gratia.settings.guideMode")
            defaults.set("notAFrequency", forKey: "gratia.settings.reminderFrequency")

            let reloaded = GratiaSettings(defaults: defaults)
            XCTAssertEqual(reloaded.textScaleStep, 0)
            XCTAssertEqual(reloaded.defaultPrayer, .actOfContrition)
            XCTAssertEqual(reloaded.guideMode, .fullPage)
            XCTAssertEqual(reloaded.reminderFrequency, .off)
        }
    }

    func testResetToDefaults() async {
        await MainActor.run {
            let suiteName = "GratiaTests.\(UUID().uuidString)"
            guard let defaults = UserDefaults(suiteName: suiteName) else {
                XCTFail("Could not create test defaults")
                return
            }
            defaults.removePersistentDomain(forName: suiteName)
            defer { defaults.removePersistentDomain(forName: suiteName) }

            let settings = GratiaSettings(defaults: defaults)
            settings.textScaleStep = GuideTextSizing.scales.count - 1
            settings.defaultPrayer = .myOwnWords
            settings.hapticsEnabled = false
            settings.keepScreenAwake = false
            settings.startupAnimationEnabled = false
            settings.autoEraseDelay = .immediately
            settings.showLatin = true
            settings.guideMode = .stepByStep
            settings.reminderFrequency = .everyThreeMonths
            settings.simpleModeEnabled = true

            settings.resetToDefaults()

            XCTAssertEqual(settings.textScaleStep, GuideTextSizing.defaultStep)
            XCTAssertEqual(settings.defaultPrayer, .actOfContrition)
            XCTAssertTrue(settings.hapticsEnabled)
            XCTAssertTrue(settings.keepScreenAwake)
            XCTAssertTrue(settings.startupAnimationEnabled)
            XCTAssertEqual(settings.autoEraseDelay, .fiveMinutes)
            XCTAssertFalse(settings.showLatin)
            XCTAssertEqual(settings.guideMode, .fullPage)
            XCTAssertEqual(settings.reminderFrequency, .off)
            XCTAssertFalse(settings.simpleModeEnabled)

            let reloaded = GratiaSettings(defaults: defaults)
            XCTAssertEqual(reloaded.textScaleStep, GuideTextSizing.defaultStep)
            XCTAssertEqual(reloaded.defaultPrayer, .actOfContrition)
            XCTAssertTrue(reloaded.hapticsEnabled)
            XCTAssertTrue(reloaded.keepScreenAwake)
            XCTAssertTrue(reloaded.startupAnimationEnabled)
            XCTAssertEqual(reloaded.autoEraseDelay, .fiveMinutes)
            XCTAssertFalse(reloaded.showLatin)
            XCTAssertEqual(reloaded.guideMode, .fullPage)
            XCTAssertEqual(reloaded.reminderFrequency, .off)
            XCTAssertFalse(reloaded.simpleModeEnabled)
        }
    }
}
