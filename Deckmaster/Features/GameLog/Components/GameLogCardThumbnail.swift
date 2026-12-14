import SwiftUI

/// A card from a Live log at card proportions. Until it's matched, or when
/// the catalog has no such card, the placeholder carries the name.
struct GameLogCardThumbnail: View {
    let name: String
    let art: LiveCardArt?

    var body: some View {
        CardImageView(imageBaseURL: art?.imageBaseURL, cardName: art?.englishName ?? name)
            .aspectRatio(CardImageView.Constants.aspectRatio, contentMode: .fit)
            .accessibilityHidden(true)
    }
}
