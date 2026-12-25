import SwiftUI

/// A binder on the collection page: its cover, name and card count.
struct BinderTileView: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let textSpacing: CGFloat = 2
        static let nameLineLimit = 2
    }

    let binder: Binder
    let width: CGFloat

    var body: some View {
        if binder.isAlive {
            content
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            BinderCoverView(cardIDs: binder.displayedCoverCardIDs, name: binder.name)
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(binder.name)
                    .font(.footnote.weight(.semibold))
                    .lineLimit(Constants.nameLineLimit)
                Text(.bindersCardCountLabel(binder.uniqueCardCount))
                    .rollingNumber(binder.uniqueCardCount)
                    .font(.caption)
                    .foregroundStyle(.themeSecondaryText)
            }
        }
        .frame(width: width)
        .accessibilityElement(children: .combine)
    }
}
