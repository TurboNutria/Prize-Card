import SwiftUI

struct FilterBar<Selection: Hashable>: View {
    struct Option: Identifiable {
        let filter: Selection
        let title: String

        var id: Selection { filter }
    }

    let options: [Option]
    @Binding var selection: Selection

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var underline

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 20) {
                    ForEach(options) { option in
                        filterButton(option)
                            .id(option.id)
                    }
                }
            }
            .scrollIndicators(.hidden)
            .onChange(of: selection) { _, selected in
                withAnimation(reduceMotion ? nil : Motion.pop) {
                    proxy.scrollTo(selected)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func filterButton(_ option: Option) -> some View {
        let isSelected = option.filter == selection
        return Button {
            withAnimation(reduceMotion ? nil : Motion.pop) { selection = option.filter }
        } label: {
            Text(option.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? AnyShapeStyle(.themeHighlight) : AnyShapeStyle(.secondary))
                .frame(minWidth: 44, minHeight: 44)
                .overlay(alignment: .bottom) {
                    if isSelected {
                        Capsule()
                            .fill(.themeHighlight)
                            .frame(height: 2)
                            .matchedGeometryEffect(id: "selection", in: underline)
                    }
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
