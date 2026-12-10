import SwiftUI

/// A card in a grid: in colour with a ×n badge when owned, faded grey when missing.
struct CardThumbnailView: View {
    enum Constants {
        /// How visible a missing card is. Shared with decks in M2.
        static let missingOpacity = 0.35
        static let ownedOpacity = 1.0
        static let ownedSaturation = 1.0
        static let missingSaturation = 0.0
        static let badgePadding: CGFloat = 4
    }

    let imageBaseURL: URL?
    let quantity: Int
    var cardName: String?

    var body: some View {
        CardImageView(imageBaseURL: imageBaseURL, cardName: cardName, showsPaperGrain: quantity <= 0)
            .saturation(quantity > 0 ? Constants.ownedSaturation : Constants.missingSaturation)
            .opacity(quantity > 0 ? Constants.ownedOpacity : Constants.missingOpacity)
            .overlay(alignment: .topTrailing) {
                if quantity > 0 {
                    OwnedBadgeView(quantity: quantity)
                        .padding(Constants.badgePadding)
                }
            }
    }
}
