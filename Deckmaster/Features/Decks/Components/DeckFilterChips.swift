import SwiftUI

/// A row of glass capsules above the deck grid: All, each archetype in use,
/// Archived. The tinted capsule flows from the old choice to the new one.
struct DeckFilterChips: View {
    struct Option: Identifiable {
        let filter: DecksFilter
        let title: String

        var id: DecksFilter { filter }
    }

    private enum Constants {
        static let spacing: CGFloat = 8
        static let horizontalPadding: CGFloat = 14
        static let verticalPadding: CGFloat = 8
        /// Light enough that the label, in the same colour, stays readable,
        /// as the bordered chips were.
        static let selectionTintOpacity = 0.3
    }

    /// The tinted capsule keeps one id wherever it sits, so it flows from chip
    /// to chip; the plain capsules are each their own filter's.
    nonisolated private enum GlassID: Hashable, Sendable {
        case selection
        /// By position: the filter itself is tied to the main actor.
        case chip(Int)
    }

    let options: [Option]
    @Binding var selection: DecksFilter

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.self) private var environment
    @Namespace private var glass

    var body: some View {
        ScrollView(.horizontal) {
            GlassEffectContainer(spacing: Constants.spacing) {
                HStack(spacing: Constants.spacing) {
                    ForEach(Array(options.enumerated()), id: \.element.id) { index, option in
                        chip(option, at: index)
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func chip(_ option: Option, at index: Int) -> some View {
        let isSelected = option.filter == selection
        return Button {
            withAnimation(reduceMotion ? nil : Motion.pop) { selection = option.filter }
        } label: {
            Text(option.title)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundStyle(isSelected ? AnyShapeStyle(.themeHighlight) : AnyShapeStyle(.primary))
                .padding(.horizontal, Constants.horizontalPadding)
                .padding(.vertical, Constants.verticalPadding)
        }
        .buttonStyle(.plain)
        .glassEffect(isSelected ? .regular.tint(ThemeColor.themeHighlight.resolve(in: environment).opacity(Constants.selectionTintOpacity)).interactive() : .regular.interactive(), in: .capsule)
        .glassEffectID(isSelected ? GlassID.selection : GlassID.chip(index), in: glass)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
