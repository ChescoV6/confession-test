import Foundation
import SwiftUI

struct SettingsView: View {
    @Bindable var settings: GratiaSettings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .title2) private var previewSpokenBaseSize: CGFloat = 23
    @ScaledMetric(relativeTo: .body) private var previewInstructionBaseSize: CGFloat = 16
    @State private var isShowingHowItWorks = false
    @State private var isShowingResetConfirmation = false
    @State private var isShowingReminderDenied = false

    var body: some View {
        ZStack {
            GratiaBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Settings")
                        .font(.system(.largeTitle, design: .serif, weight: .bold))
                        .foregroundStyle(GratiaTheme.ivory)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)

                    readingCard
                    prayerCard
                    guideCard
                    experienceCard
                    reminderCard
                    privacyCard
                    moreCard
                    aboutCard
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 28)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollEdgeEffectStyle(.soft, for: .top)
            .scrollEdgeEffectStyle(.soft, for: .bottom)
        }
        .gratiaScreenChrome()
        .sheet(isPresented: $isShowingHowItWorks) {
            HowConfessionWorksView()
                .environment(settings)
                .preferredColorScheme(.dark)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationBackground(GratiaTheme.background)
        }
        .confirmationDialog(
            "Reset all settings?",
            isPresented: $isShowingResetConfirmation,
            titleVisibility: .visible
        ) {
            Button("Reset settings", role: .destructive) {
                ReminderManager.cancel()
                settings.resetToDefaults()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This restores the default text size, prayer, Latin, guide style, haptics, screen wake, startup animation, simple mode, reminder and auto-erase timing. It does not clear anything you have entered in this session.")
        }
        .alert("Notifications are not allowed", isPresented: $isShowingReminderDenied) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("To turn on reminders, open the Settings app, tap Notifications, find Gratia, and allow notifications. Then return to Gratia and choose a reminder again.")
        }
        .sensoryFeedback(.selection, trigger: settings.textScaleStep) { _, _ in
            settings.hapticsEnabled
        }
        .sensoryFeedback(.selection, trigger: settings.defaultPrayer) { _, _ in
            settings.hapticsEnabled
        }
        .sensoryFeedback(.selection, trigger: settings.autoEraseDelay) { _, _ in
            settings.hapticsEnabled
        }
        .sensoryFeedback(.selection, trigger: settings.showLatin) { _, _ in
            settings.hapticsEnabled
        }
        .sensoryFeedback(.selection, trigger: settings.guideMode) { _, _ in
            settings.hapticsEnabled
        }
        .sensoryFeedback(.selection, trigger: settings.reminderFrequency) { _, _ in
            settings.hapticsEnabled
        }
    }

    private var readingCard: some View {
        SettingsCard(title: "Reading") {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 12) {
                    textSizeTitle
                        .fixedSize(horizontal: true, vertical: false)
                    Spacer(minLength: 8)
                    textSizeButtons
                        .fixedSize(horizontal: true, vertical: false)
                }

                VStack(alignment: .leading, spacing: 10) {
                    textSizeTitle
                    textSizeButtons
                }
            }

            textSizePreview
        }
    }

    private var textSizeTitle: some View {
        Text("Text size")
            .font(.body.weight(.semibold))
            .foregroundStyle(GratiaTheme.ivory)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var textSizeButtons: some View {
        HStack(spacing: 10) {
            TextSizeGlassButton(
                adjustment: .decrease,
                isEnabled: settings.canDecreaseTextSize
            ) {
                withAnimation(reduceMotion ? nil : .smooth(duration: 0.2)) {
                    settings.decreaseTextSize()
                }
            }

            TextSizeGlassButton(
                adjustment: .increase,
                isEnabled: settings.canIncreaseTextSize
            ) {
                withAnimation(reduceMotion ? nil : .smooth(duration: 0.2)) {
                    settings.increaseTextSize()
                }
            }
        }
    }

    private var textSizePreview: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Preview")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(GratiaTheme.secondaryText)

            Text("O my God, I am heartily sorry for having offended Thee.")
                .font(.system(size: previewSpokenBaseSize * settings.currentTextScale, weight: .regular, design: .serif))
                .foregroundStyle(GratiaTheme.ivory)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            RubricText(
                text: "Say it aloud.",
                size: previewInstructionBaseSize * settings.currentTextScale
            )
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(GratiaTheme.background)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(GratiaTheme.ivory.opacity(0.06), lineWidth: 1)
        )
    }

    private var prayerCard: some View {
        SettingsCard(title: "Prayer") {
            SettingsMenuRow(
                title: "Default prayer of sorrow",
                options: PrayerOption.allCases,
                selection: settings.defaultPrayer,
                optionTitle: { $0.title },
                onSelect: { option in
                    settings.defaultPrayer = option
                }
            )
            SettingsDivider()
            SettingsToggleRow(title: "Show Latin", isOn: $settings.showLatin)
            Text("When on, prayers, responses and titles appear in Latin first, with English beneath.")
                .font(.footnote)
                .foregroundStyle(GratiaTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var guideCard: some View {
        SettingsCard(title: "Guide") {
            SettingsMenuRow(
                title: "Guide style",
                options: GuideDisplayMode.allCases,
                selection: settings.guideMode,
                optionTitle: { $0.title },
                onSelect: { option in
                    settings.guideMode = option
                }
            )
        }
    }

    private var experienceCard: some View {
        SettingsCard(title: "Experience") {
            SettingsToggleRow(title: "Haptics", isOn: $settings.hapticsEnabled)
            SettingsDivider()
            SettingsToggleRow(title: "Keep screen awake during the guide", isOn: $settings.keepScreenAwake)
            SettingsDivider()
            SettingsToggleRow(title: "Startup animation", isOn: $settings.startupAnimationEnabled)
            SettingsDivider()
            SettingsToggleRow(title: "Simple Mode", isOn: $settings.simpleModeEnabled)
        }
    }

    private var reminderCard: some View {
        SettingsCard(title: "Reminder") {
            SettingsMenuRow(
                title: "Confession reminder",
                options: ReminderFrequency.allCases,
                selection: settings.reminderFrequency,
                optionTitle: { $0.title },
                onSelect: { option in
                    handleReminderSelection(option)
                }
            )
            SettingsDivider()
            Text("A private local notification on this iPhone: “Gratia: a gentle reminder.” No server is used, and your sins, notes or last-confession time are never placed in a notification.")
                .font(.footnote)
                .foregroundStyle(GratiaTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var privacyCard: some View {
        SettingsCard(title: "Privacy") {
            SettingsMenuRow(
                title: "Auto-erase after leaving the app",
                options: AutoEraseDelay.allCases,
                selection: settings.autoEraseDelay,
                optionTitle: { $0.title },
                onSelect: { option in
                    settings.autoEraseDelay = option
                }
            )
            SettingsDivider()
            Text("Selections, typed text and time since your last confession are never saved. They stay in memory only and are erased after this time when you leave Gratia.")
                .font(.footnote)
                .foregroundStyle(GratiaTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var moreCard: some View {
        SettingsCard(title: "More") {
            SettingsNavigationRow(title: "New or been a while?", destination: .help)
            SettingsDivider()
            SettingsActionRow(title: "How confession works") {
                isShowingHowItWorks = true
            }
            SettingsDivider()
            SettingsActionRow(title: "Reset settings", systemImage: "arrow.counterclockwise") {
                isShowingResetConfirmation = true
            }
        }
    }

    private var aboutCard: some View {
        SettingsCard(title: "About Gratia") {
            Text("Version \(appVersion)")
                .font(.body.weight(.semibold))
                .foregroundStyle(GratiaTheme.ivory)
                .fixedSize(horizontal: false, vertical: true)

            Text("Gratia helps you prepare. It does not replace the sacrament or a priest.")
                .font(.footnote)
                .foregroundStyle(GratiaTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    private func handleReminderSelection(_ option: ReminderFrequency) {
        if option == .off {
            ReminderManager.cancel()
            settings.reminderFrequency = .off
            return
        }

        Task { @MainActor in
            let granted = await ReminderManager.requestAuthorization()
            guard granted else {
                ReminderManager.cancel()
                settings.reminderFrequency = .off
                isShowingReminderDenied = true
                return
            }
            settings.reminderFrequency = option
            ReminderManager.schedule(option)
        }
    }
}

private struct SettingsCard<Content: View>: View {
    let title: String
    private let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(.title3, design: .serif, weight: .semibold))
                .foregroundStyle(GratiaTheme.accent)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(GratiaTheme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(GratiaTheme.ivory.opacity(0.07), lineWidth: 1)
        )
    }
}

private struct SettingsDivider: View {
    var body: some View {
        Rectangle()
            .fill(GratiaTheme.ivory.opacity(0.07))
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}

private struct SettingsToggleRow: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            Text(title)
                .font(.body.weight(.semibold))
                .foregroundStyle(GratiaTheme.ivory)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .toggleStyle(.switch)
        .tint(GratiaTheme.accent)
    }
}

private struct SettingsActionRow: View {
    let title: String
    var systemImage: String = "chevron.right"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SettingsRowLabel(title: title, systemImage: systemImage)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
    }
}

private struct SettingsNavigationRow: View {
    let title: String
    let destination: AppRoute

    var body: some View {
        NavigationLink(value: destination) {
            SettingsRowLabel(title: title, systemImage: "chevron.right")
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
    }
}

private struct SettingsRowLabel: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.body.weight(.semibold))
                .foregroundStyle(GratiaTheme.ivory)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 8)

            Image(systemName: systemImage)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(GratiaTheme.secondaryText)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }
}

private struct SettingsMenuRow<Option: Hashable>: View {
    let title: String
    let options: [Option]
    let selection: Option
    let optionTitle: (Option) -> String
    let onSelect: (Option) -> Void

    var body: some View {
        Menu {
            ForEach(options, id: \.self) { option in
                Button {
                    onSelect(option)
                } label: {
                    if option == selection {
                        Label(optionTitle(option), systemImage: "checkmark")
                    } else {
                        Text(optionTitle(option))
                    }
                }
            }
        } label: {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(GratiaTheme.ivory)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(optionTitle(selection))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(GratiaTheme.accent)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.up.chevron.down")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(GratiaTheme.secondaryText)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityLabel(Text(title))
        .accessibilityValue(Text(optionTitle(selection)))
    }
}
