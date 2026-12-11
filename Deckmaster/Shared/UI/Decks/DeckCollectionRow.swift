import SwiftUI

/// How many of the deck's copies the collection covers, reprints included.
struct DeckCollectionRow: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let completeSymbol = "checkmark.circle.fill"
    }

    let cardCount: Int
    let missingCount: Int

    var body: some View {
        if missingCount == .zero {
            Label {
                Text(.deckDetailOwnsEveryCardLabel)
                    .foregroundStyle(.green)
            } icon: {
                Image(systemName: Constants.completeSymbol).symbolTone(.success).drawsOnAppear()
            }
        } else {
            let owned = cardCount - missingCount
            VStack(alignment: .leading, spacing: Constants.spacing) {
                Text(.deckDetailOwnedCardsLabel(owned, cardCount))
                    .rollingNumber(owned)
                ProgressBarView(fraction: cardCount > .zero ? Double(owned) / Double(cardCount) : .zero, fillsOnAppear: true)
            }
            .accessibilityElement(children: .combine)
        }
    }
}
