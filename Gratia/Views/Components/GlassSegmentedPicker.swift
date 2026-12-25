import SwiftUI

struct GlassSegmentedPicker<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> String
    var preferredColumns: Int = 4
    var isDimmed: Bool = false

    @State private var optionFrames: [Option: CGRect] = [:]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var pickerCoordinateSpace: NamedCoordinateSpace {
        .named("GlassSegmentedPicker")
    }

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
        optionGrid
            .background(alignment: .topLeading) {
                selectionHighlight
            }
            .coordinateSpace(pickerCoordinateSpace)
            .onPreferenceChange(SegmentedOptionFramePreferenceKey<Option>.self) { frames in
                optionFrames = frames
            }
            .padding(6)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(GratiaTheme.card.opacity(isDimmed ? 0.55 : 1))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(GratiaTheme.ivory.opacity(isDimmed ? 0.05 : 0.08), lineWidth: 1)
            )
    }

    @ViewBuilder
    private var selectionHighlight: some View {
        if !isDimmed, let frame = optionFrames[selection] {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.clear)
                .frame(width: frame.width, height: frame.height)
                .glassEffect(
                    .regular.tint(GratiaTheme.accentDeep),
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(GratiaTheme.accent.opacity(0.9), lineWidth: 1.25)
                }
                .offset(x: frame.minX, y: frame.minY)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private var optionGrid: some View {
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

    private func optionButton(_ option: Option) -> some View {
        let isSelected = selection == option
        let isHighlighted = isSelected && !isDimmed
        let label = title(option)
        let labelColor: Color = isDimmed
            ? GratiaTheme.secondaryText
            : (isHighlighted ? GratiaTheme.ivory : GratiaTheme.ivory.opacity(0.85))

        return Button {
            guard selection != option else {
                return
            }
            withAnimation(reduceMotion ? nil : .smooth(duration: 0.28)) {
                selection = option
            }
        } label: {
            Text(label)
                .font(.subheadline.weight(isHighlighted ? .semibold : .medium))
                .foregroundStyle(labelColor)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 8)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, minHeight: 48)
                .animation(nil, value: isSelected)
                .background {
                    GeometryReader { proxy in
                        Color.clear.preference(
                            key: SegmentedOptionFramePreferenceKey<Option>.self,
                            value: [option: proxy.frame(in: pickerCoordinateSpace)]
                        )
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

private struct SegmentedOptionFramePreferenceKey<Option: Hashable>: PreferenceKey {
    static var defaultValue: [Option: CGRect] { [:] }

    static func reduce(value: inout [Option: CGRect], nextValue: () -> [Option: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, latest in latest })
    }
}
