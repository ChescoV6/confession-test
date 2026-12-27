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
            XCTAssertTrue(settings.showLaunchQuestion)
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
            settings.showLaunchQuestion = false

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
            XCTAssertFalse(reloaded.showLaunchQuestion)

            reloaded.showLaunchQuestion = true
            let reloadedAgain = GratiaSettings(defaults: defaults)
            XCTAssertTrue(reloadedAgain.showLaunchQuestion)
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
            defaults.set("notABool", forKey: "gratia.settings.showLaunchQuestion")

            let reloaded = GratiaSettings(defaults: defaults)
            XCTAssertEqual(reloaded.textScaleStep, 0)
            XCTAssertEqual(reloaded.defaultPrayer, .actOfContrition)
            XCTAssertEqual(reloaded.guideMode, .fullPage)
            XCTAssertEqual(reloaded.reminderFrequency, .off)
            XCTAssertTrue(reloaded.showLaunchQuestion)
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
            settings.showLaunchQuestion = false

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
            XCTAssertTrue(settings.showLaunchQuestion)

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
            XCTAssertTrue(reloaded.showLaunchQuestion)
            XCTAssertTrue(reloaded.launchQuestionShouldShowAndConsumeFirstRun())
            XCTAssertFalse(reloaded.showLaunchQuestion)
        }
    }

    func testLaunchQuestionFirstRunOnlyAndToggle() async {
        await MainActor.run {
            let suiteName = "GratiaTests.\(UUID().uuidString)"
            guard let defaults = UserDefaults(suiteName: suiteName) else {
                XCTFail("Could not create test defaults")
                return
            }
            defaults.removePersistentDomain(forName: suiteName)
            defer { defaults.removePersistentDomain(forName: suiteName) }

            let firstLaunch = GratiaSettings(defaults: defaults)
            XCTAssertTrue(firstLaunch.showLaunchQuestion)
            XCTAssertTrue(firstLaunch.launchQuestionShouldShowAndConsumeFirstRun())
            XCTAssertFalse(firstLaunch.showLaunchQuestion)

            let secondLaunch = GratiaSettings(defaults: defaults)
            XCTAssertFalse(secondLaunch.launchQuestionShouldShowAndConsumeFirstRun())
            XCTAssertFalse(secondLaunch.showLaunchQuestion)

            secondLaunch.showLaunchQuestion = true
            let thirdLaunch = GratiaSettings(defaults: defaults)
            XCTAssertTrue(thirdLaunch.showLaunchQuestion)
            XCTAssertTrue(thirdLaunch.launchQuestionShouldShowAndConsumeFirstRun())
            XCTAssertTrue(thirdLaunch.showLaunchQuestion)

            let fourthLaunch = GratiaSettings(defaults: defaults)
            XCTAssertTrue(fourthLaunch.launchQuestionShouldShowAndConsumeFirstRun())
            XCTAssertTrue(fourthLaunch.showLaunchQuestion)

            fourthLaunch.showLaunchQuestion = false
            let fifthLaunch = GratiaSettings(defaults: defaults)
            XCTAssertFalse(fifthLaunch.launchQuestionShouldShowAndConsumeFirstRun())
            XCTAssertFalse(fifthLaunch.showLaunchQuestion)
        }
    }
}
