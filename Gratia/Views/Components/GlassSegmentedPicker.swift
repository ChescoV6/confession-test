import SwiftUI

struct GlassSegmentedPicker<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> String
    var preferredColumns: Int = 4

    @Namespace private var selectionNamespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columnCount: Int {
        if dynamicTypeSize.isAccessibilitySize {
            return 1
        }
        if dynamicTypeSize == .xxLarge || dynamicTypeSize == .xxxLarge {
            return min(max(1, preferredColumns), 2)
        }
        return max(1, preferredColumns)
    }

    private var rows: [[Option]] {
        let columns = columnCount
        return stride(from: 0, to: options.count, by: columns).map { start in
            Array(options[start..<min(start + columns, options.count)])
        }
    }

    var body: some View {
        GlassEffectContainer(spacing: 12) {
            VStack(spacing: 6) {
                ForEach(rows.indices, id: \.self) { rowIndex in
                    let row = rows[rowIndex]
                    HStack(alignment: .top, spacing: 6) {
                        ForEach(row, id: \.self) { option in
                            optionButton(option)
                        }

                        if row.count < columnCount {
                            ForEach(0..<(columnCount - row.count), id: \.self) { _ in
                                Color.clear
                                    .frame(maxWidth: .infinity, minHeight: 1)
                            }
                        }
                    }
                }
            }
        }
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(GratiaTheme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(GratiaTheme.ivory.opacity(0.08), lineWidth: 1)
        )
    }

    private func optionButton(_ option: Option) -> some View {
        let isSelected = selection == option
        let label = title(option)

        return Button {
            guard selection != option else {
                return
            }
            withAnimation(reduceMotion ? nil : .smooth(duration: 0.28)) {
                selection = option
            }
        } label: {
            Text(label)
                .font(.subheadline.weight(isSelected ? .semibold : .medium))
                .foregroundStyle(GratiaTheme.ivory)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 8)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color.clear)
                            .glassEffect(
                                .regular.tint(GratiaTheme.accentDeep).interactive(),
                                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .strokeBorder(GratiaTheme.accent.opacity(0.9), lineWidth: 1.25)
                            }
                            .glassEffectID("selection", in: selectionNamespace)
                            .glassEffectTransition(.matchedGeometry)
                    }
                }
                .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
        .accessibilityValue(Text(isSelected ? "Selected" : "Not selected"))
        .gratiaSelected(isSelected)
    }
}
