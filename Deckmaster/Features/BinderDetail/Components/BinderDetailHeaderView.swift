import SwiftUI

/// The cover beside the binder's name and how many cards it holds.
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
    }

    let name: String
    let coverCardIDs: [String]
    let cardCount: Int
    /// The card count, in the page's tint.
    let secondaryStyle: Color

    @ScaledMetric(relativeTo: .body) private var coverWidth = Constants.coverWidth

    var body: some View {
        HStack(alignment: .bottom, spacing: Constants.spacing) {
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
            Spacer(minLength: .zero)
        }
        .accessibilityElement(children: .combine)
    }
}
