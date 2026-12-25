import SwiftUI

/// The cover standing in front of a pane of glass with the binder's name and
/// how many cards it holds.
/// Takes values, not the binder: a deleted model traps when read, and this
/// view can render on its own before the page notices.
struct BinderDetailHeaderView: View {
    private enum Constants {
        static let coverWidth: CGFloat = 96
        static let spacing: CGFloat = 16
        static let textSpacing: CGFloat = 4
        static let shadowOpacity = 0.25
        static let shadowRadius: CGFloat = 12
        static let shadowOffset: CGFloat = 6
        /// How far the cover rises over the glass.
        static let overhang: CGFloat = 40
    }

    let name: String
    let coverCardIDs: [String]
    let cardCount: Int
    /// The card count, in the page's tint.
    let secondaryStyle: AnyShapeStyle

    @ScaledMetric(relativeTo: .body) private var coverWidth = Constants.coverWidth

    var body: some View {
        HStack(spacing: Constants.spacing) {
            BinderCoverView(cardIDs: coverCardIDs, name: name)
                .frame(width: coverWidth)
                .shadow(color: .black.opacity(Constants.shadowOpacity), radius: Constants.shadowRadius, y: Constants.shadowOffset)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(name)
                    .font(.title.bold())
                Text(.bindersCardCountLabel(cardCount))
                    .rollingNumber(cardCount)
                    .foregroundStyle(secondaryStyle)
            }
            .padding(.top, Constants.overhang)
            Spacer(minLength: .zero)
        }
        .glassPlate(overhang: Constants.overhang)
        .accessibilityElement(children: .combine)
    }
}
