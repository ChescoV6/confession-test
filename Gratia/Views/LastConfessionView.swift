import SwiftUI

struct LastConfessionView: View {
    @Bindable var session: ConfessionSession
    @Environment(GratiaSettings.self) private var settings
    @FocusState private var amountFocused: Bool

    var body: some View {
        ZStack {
            GratiaBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    heading
                    durationSection
                    specialChoices
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 18)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollEdgeEffectStyle(.soft, for: .top)
            .scrollEdgeEffectStyle(.soft, for: .bottom)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                bottomBar
            }
        }
        .gratiaScreenChrome()
        .sensoryFeedback(.selection, trigger: selectionFeedbackTrigger) { _, _ in
            settings.hapticsEnabled
        }
        .onChange(of: amountFocused) { _, isFocused in
            if isFocused && session.lastConfessionKind != .duration {
                session.lastConfessionKind = .duration
                if session.lastConfessionUnit == nil {
                    session.lastConfessionUnit = .weeks
                }
            }
        }
        .onChange(of: session.lastConfessionAmount) { _, newValue in
            let digits = String(newValue.filter { "0123456789".contains($0) }.prefix(4))
            if digits != newValue {
                session.lastConfessionAmount = digits
            }
            if !digits.isEmpty {
                if session.lastConfessionUnit == nil {
                    session.lastConfessionUnit = .weeks
                }
                if session.lastConfessionKind != .duration {
                    session.lastConfessionKind = .duration
                }
            }
        }
        .onChange(of: session.lastConfessionUnit) { _, newValue in
            if newValue != nil && session.lastConfessionKind != .duration {
                session.lastConfessionKind = .duration
            }
        }
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 12) {
            BilingualHeadingView(
                title: GuideHeadings.lastConfession,
                showLatin: settings.showLatin,
                primaryFont: .system(.largeTitle, design: .serif, weight: .bold),
                secondaryFont: .system(.title3, design: .serif),
                color: GratiaTheme.ivory
            )
            .accessibilityAddTraits(.isHeader)

            Text("How long has it been since your last confession?")
                .font(.system(.title2, design: .serif, weight: .semibold))
                .foregroundStyle(GratiaTheme.ivory)
                .fixedSize(horizontal: false, vertical: true)

            RubricText(
                text: "Enter a number and choose days, weeks, months or years, or choose one of the options below.",
                size: 15
            )
        }
    }

    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Number")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(GratiaTheme.secondaryText)
                    .accessibilityHidden(true)

                TextField("", text: $session.lastConfessionAmount)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(isDurationActive ? GratiaTheme.ivory : GratiaTheme.secondaryText)
                    .tint(GratiaTheme.accent)
                    .keyboardType(.numberPad)
                    .autocorrectionDisabled(true)
                    .focused($amountFocused)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(amountFieldFill)
                    )
                    .overlay(alignment: .leading) {
                        if session.lastConfessionAmount.isEmpty {
                            Text("e.g. 3")
                                .font(.title2.weight(.semibold))
                                .foregroundStyle(GratiaTheme.secondaryText)
                                .padding(.horizontal, 16)
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                        }
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(amountBorderColor, lineWidth: amountFocused ? 1.5 : 1)
                    )
                    .accessibilityLabel("Number")

                Text("Enter a number greater than zero, or choose an option below.")
                    .font(.footnote)
                    .foregroundStyle(GratiaTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .opacity(showsAmountPrompt ? 1 : 0)
                    .accessibilityHidden(!showsAmountPrompt)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(GratiaTheme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(GratiaTheme.ivory.opacity(0.07), lineWidth: 1)
            )

            GlassSegmentedPicker(
                options: unitOptions,
                selection: $session.lastConfessionUnit,
                title: { $0?.title ?? "" },
                preferredColumns: 4,
                isDimmed: !isDurationActive
            )
        }
    }

    private var specialChoices: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Or choose one")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(GratiaTheme.secondaryText)
                .accessibilityAddTraits(.isHeader)

            VStack(spacing: 12) {
                specialChoiceRow(.unknown, title: "I don't remember")
                specialChoiceRow(.first, title: "This is my first confession")
            }
        }
    }

    private var bottomBar: some View {
        GlassEffectContainer(spacing: 12) {
            Button {
                amountFocused = false
                session.showGuide(defaultPrayer: settings.defaultPrayer)
            } label: {
                Text("Show my guide")
                    .font(.headline)
                    .lineLimit(nil)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 2)
            }
            .buttonStyle(.glassProminent)
            .tint(GratiaTheme.accentDeep)
            .controlSize(.large)
            .buttonBorderShape(.capsule)
            .disabled(!session.canShowGuide)
            .accessibilityHint(Text("Opens your step-by-step confession guide"))
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private var unitOptions: [TimeUnit?] {
        TimeUnit.allCases.map { Optional($0) }
    }

    private var isDurationActive: Bool {
        session.lastConfessionKind == .duration
    }

    private var selectionFeedbackTrigger: String {
        let kind: String
        switch session.lastConfessionKind {
        case .duration:
            kind = "duration"
        case .unknown:
            kind = "unknown"
        case .first:
            kind = "first"
        }
        return "\(kind):\(session.lastConfessionUnit?.rawValue ?? "none")"
    }

    private var showsAmountPrompt: Bool {
        session.durationAmount == nil
    }

    private var amountFieldFill: Color {
        isDurationActive ? GratiaTheme.background : GratiaTheme.background.opacity(0.55)
    }

    private var amountBorderColor: Color {
        guard isDurationActive else {
            return GratiaTheme.ivory.opacity(0.10)
        }
        return amountFocused ? GratiaTheme.accent : GratiaTheme.accent.opacity(0.5)
    }

    private func specialChoiceRow(_ kind: LastConfessionKind, title: String) -> some View {
        let isSelected = session.lastConfessionKind == kind

        return Button {
            amountFocused = false
            withAnimation(.easeOut(duration: 0.15)) {
                if isSelected {
                    session.lastConfessionKind = .duration
                    if session.lastConfessionUnit == nil {
                        session.lastConfessionUnit = .weeks
                    }
                } else {
                    session.lastConfessionKind = kind
                    session.lastConfessionUnit = nil
                }
            }
        } label: {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    Image(systemName: "circle")
                        .foregroundStyle(GratiaTheme.ivory)
                        .opacity(isSelected ? 0 : 1)

                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(GratiaTheme.accent)
                        .opacity(isSelected ? 1 : 0)
                }
                .font(.title3.weight(.semibold))
                .frame(minWidth: 24, minHeight: 24)
                .accessibilityHidden(true)

                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(GratiaTheme.ivory)
                    .multilineTextAlignment(.leading)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(
                    isSelected ? GratiaTheme.accent : GratiaTheme.ivory.opacity(0.10),
                    lineWidth: 1.5
                )
        )
        .accessibilityLabel(Text(title))
        .accessibilityValue(Text(isSelected ? "Selected" : "Not selected"))
        .gratiaSelected(isSelected)
    }
}
