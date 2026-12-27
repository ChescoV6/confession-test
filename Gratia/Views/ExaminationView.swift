import SwiftUI

struct ExaminationView: View {
    @Bindable var session: ConfessionSession
    @Environment(GratiaSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var somethingElseFocused: Bool
    @State private var isShowingClearConfirmation = false
    @ScaledMetric(relativeTo: .body) private var instructionSize: CGFloat = 16

    var body: some View {
        ZStack {
            GratiaBackground()

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    header

                    ForEach(ExaminationGroup.all) { group in
                        VStack(alignment: .leading, spacing: 0) {
                            ExaminationSectionHeader(title: group.title, showLatin: settings.showLatin)

                            VStack(spacing: 10) {
                                ForEach(group.items) { item in
                                    SinRow(
                                        item: item,
                                        isSelected: session.selectedIDs.contains(item.id)
                                    ) {
                                        toggle(item)
                                    }
                                }
                            }
                            .padding(.horizontal, 18)
                            .padding(.bottom, 18)
                        }
                    }

                    somethingElseCard
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollEdgeEffectStyle(.soft, for: .top)
            .scrollEdgeEffectStyle(.soft, for: .bottom)
            .safeAreaBar(edge: .bottom, spacing: 0) {
                bottomBar
            }
        }
        .gratiaScreenChrome()
        .sensoryFeedback(.selection, trigger: session.selectedIDs) { _, _ in
            settings.hapticsEnabled
        }
        .confirmationDialog(
            "Clear everything you have entered?",
            isPresented: $isShowingClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("Clear all", role: .destructive) {
                somethingElseFocused = false
                withAnimation(reduceMotion ? nil : .smooth(duration: 0.25)) {
                    session.clearExamination()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes your selected sins and the “Something else” text.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            BilingualHeadingView(
                title: GuideHeadings.examination,
                showLatin: settings.showLatin,
                primaryFont: .system(.largeTitle, design: .serif, weight: .bold),
                secondaryFont: .system(.title3, design: .serif),
                color: GratiaTheme.ivory
            )
            .accessibilityAddTraits(.isHeader)

            GratiaOrnament()

            RubricText(
                text: "Select each sin you have committed since your last confession.",
                size: instructionSize
            )
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var somethingElseCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Something else")
                .font(.system(.title3, design: .serif, weight: .semibold))
                .foregroundStyle(GratiaTheme.accent)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Text("Anything not listed above. It will be added at the end of your confession.")
                .font(.subheadline)
                .foregroundStyle(GratiaTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            TextField("", text: $session.somethingElse, axis: .vertical)
                .font(.body)
                .foregroundStyle(GratiaTheme.ivory)
                .tint(GratiaTheme.accent)
                .lineLimit(2...6)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(GratiaTheme.background)
                )
                .overlay(alignment: .topLeading) {
                    if session.somethingElse.isEmpty {
                        Text("Something else")
                            .font(.body)
                            .foregroundStyle(GratiaTheme.secondaryText)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(
                            somethingElseFocused ? GratiaTheme.accent : GratiaTheme.ivory.opacity(0.12),
                            lineWidth: somethingElseFocused ? 1.5 : 1
                        )
                )
                .focused($somethingElseFocused)
                .textInputAutocapitalization(.sentences)
                .autocorrectionDisabled(true)
                .privacySensitive()
                .accessibilityLabel("Something else")
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(GratiaTheme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(
                    somethingElseFocused ? GratiaTheme.accent.opacity(0.6) : GratiaTheme.ivory.opacity(0.07),
                    lineWidth: 1
                )
        )
        .padding(.horizontal, 18)
        .padding(.top, 4)
        .padding(.bottom, 18)
    }

    private var bottomBar: some View {
        GlassEffectContainer(spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    countBadge
                        .fixedSize(horizontal: true, vertical: false)
                    Spacer(minLength: 4)
                    clearButton
                        .fixedSize(horizontal: true, vertical: false)
                    nextButton
                        .fixedSize(horizontal: true, vertical: false)
                }

                VStack(spacing: 10) {
                    countBadge
                    clearButton
                    nextButton
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private var countBadge: some View {
        Text(selectionCountText)
            .font(.subheadline.weight(.semibold).monospacedDigit())
            .foregroundStyle(GratiaTheme.ivory)
            .multilineTextAlignment(.center)
            .contentTransition(.numericText())
            .lineLimit(nil)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .glassEffect(.regular, in: .capsule)
            .accessibilityLabel(Text(selectionCountText))
    }

    private var clearButton: some View {
        Button {
            somethingElseFocused = false
            isShowingClearConfirmation = true
        } label: {
            Text("Clear")
                .font(.headline)
                .lineLimit(nil)
        }
        .buttonStyle(.glass)
        .tint(GratiaTheme.ivory)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .disabled(!session.hasExaminationInput)
    }

    private var nextButton: some View {
        Button {
            somethingElseFocused = false
            session.path.append(.lastConfession)
        } label: {
            Text("Next")
                .font(.headline)
                .lineLimit(nil)
        }
        .buttonStyle(.glassProminent)
        .tint(GratiaTheme.accentDeep)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .disabled(!session.canProceedToLastConfession)
    }

    private var selectionCountText: String {
        session.selectedIDs.count == 1 ? "1 selected" : "\(session.selectedIDs.count) selected"
    }

    private func toggle(_ item: ExaminationItem) {
        withAnimation(reduceMotion ? nil : .snappy(duration: 0.22)) {
            session.toggleSelection(item.id)
        }
    }
}

private struct ExaminationSectionHeader: View {
    let title: BilingualSectionTitle
    let showLatin: Bool

    var body: some View {
        BilingualHeadingView(
            title: title,
            showLatin: showLatin,
            primaryFont: .system(.title3, design: .serif, weight: .semibold),
            secondaryFont: .system(.subheadline, design: .serif),
            color: GratiaTheme.accent
        )
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 10)
        .accessibilityAddTraits(.isHeader)
    }
}

private struct SinRow: View {
    let item: ExaminationItem
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(isSelected ? GratiaTheme.accent : GratiaTheme.secondaryText)
                    .frame(minWidth: 24, minHeight: 24, alignment: .top)
                    .accessibilityHidden(true)

                Text(item.question)
                    .font(.body)
                    .foregroundStyle(GratiaTheme.ivory)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(GratiaTheme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isSelected ? GratiaTheme.accent : Color.clear, lineWidth: 1.5)
            )
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(item.question))
        .accessibilityValue(Text(isSelected ? "Selected" : "Not selected"))
        .accessibilityHint(Text(isSelected ? "Double tap to deselect" : "Double tap to select"))
        .gratiaSelected(isSelected)
        .privacySensitive()
    }
}
