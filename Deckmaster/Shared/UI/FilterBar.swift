import SwiftUI

/// A row of filters on a capsule of glass, with the chosen one pressed into
/// it. As wide as its filters, or scrolling when they don't fit.
struct FilterBar<Selection: Hashable>: View {
    struct Option: Identifiable {
        let filter: Selection
        let title: String

        var id: Selection { filter }
    }

    /// Computed: a generic type can't store statics.
    private enum Constants {
        static var side: CGFloat { 44 }
        static var horizontalPadding: CGFloat { 16 }
        static var pillInset: CGFloat { 4 }
        static var pillOpacity: Double { 0.16 }
        static var pillID: String { "selection" }
    }

    let options: [Option]
    @Binding var selection: Selection

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var pill

    var body: some View {
        ScrollViewReader { proxy in
            ViewThatFits(in: .horizontal) {
                filters
                ScrollView(.horizontal) { filters }
                    .scrollIndicators(.hidden)
            }
            .clipShape(.capsule)
            .glassPanel(.capsule)
            .onChange(of: selection) { _, selected in
                withAnimation(reduceMotion ? nil : Motion.pop) {
                    proxy.scrollTo(selected)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private var filters: some View {
        HStack(spacing: .zero) {
            ForEach(options) { option in
                filterButton(option)
                    .id(option.id)
            }
        }
    }

    private func filterButton(_ option: Option) -> some View {
        let isSelected = option.filter == selection
        return Button {
            withAnimation(reduceMotion ? nil : Motion.pop) { selection = option.filter }
        } label: {
            Text(option.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? .themeText : .themeSecondaryText)
                .lineLimit(1)
                .padding(.horizontal, Constants.horizontalPadding)
                .frame(minWidth: Constants.side, minHeight: Constants.side)
                .background {
                    if isSelected {
                        Capsule()
                            .fill(.primary.opacity(Constants.pillOpacity))
                            .padding(Constants.pillInset)
                            .matchedGeometryEffect(id: Constants.pillID, in: pill)
                    }
                }
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
