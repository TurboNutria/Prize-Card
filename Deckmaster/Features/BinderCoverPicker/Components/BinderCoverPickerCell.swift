import SwiftUI

/// A card of the binder, with its place on the cover when chosen.
struct BinderCoverPickerCell: View {
    private enum Constants {
        static let badgePadding: CGFloat = 4
        static let badgeSide: CGFloat = 24
        static let unchosenOpacity = 0.6
        static let namePadding: CGFloat = 8
    }

    let item: BinderDetailViewData.Item
    /// 1 to 4, or nil when it's not on the cover.
    let place: Int?

    @ScaledMetric(relativeTo: .caption) private var badgeSide = Constants.badgeSide

    var body: some View {
        CardImageView(imageBaseURL: item.imageBaseURL, cardName: item.name)
            .overlay(alignment: .bottom) {
                // TCGdex has no art for some cards, such as recent basic Energy.
                if item.imageBaseURL == nil {
                    Text(item.name)
                        .font(.caption.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .padding(Constants.namePadding)
                }
            }
            .opacity(place == nil ? Constants.unchosenOpacity : 1)
            .overlay(alignment: .topTrailing) {
                if let place {
                    Text(place, format: .number)
                        .font(.caption.bold())
                        .foregroundStyle(.themeOnHighlight)
                        .frame(width: badgeSide, height: badgeSide)
                        .background(.themeHighlight, in: .circle)
                        .padding(Constants.badgePadding)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(item.name))
            .accessibilityValue(place.map { Text(.binderCoverPlaceAccessibilityValue($0)) } ?? Text(verbatim: ""))
            .accessibilityAddTraits(place == nil ? [] : .isSelected)
    }
}
