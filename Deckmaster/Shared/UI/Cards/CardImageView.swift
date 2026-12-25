import SwiftUI

/// A card's art from TCGdex at card proportions, from the image cache when possible.
/// Given the card's name, a basic Energy TCGdex has no art for shows its type's token.
struct CardImageView: View {
    enum Constants {
        /// A Pokémon card is 63 × 88 mm.
        static let aspectRatio: CGFloat = 63 / 88
        static let largeCornerRadius: CGFloat = 14
        static let smallCornerRadius: CGFloat = 5
    }

    let imageBaseURL: URL?
    var quality: CardImageQuality = .low
    var cardName: String?
    /// Where the placeholder's spinner or glyph sits, for views that show only part of the card.
    var placeholderAnchor: UnitPoint = .center
    var showsPaperGrain = false
    var detailVariant: CardVariant?
    var allowsDetailTilt = true

    @Environment(\.artwork) private var artwork
    /// Kept with its URL, so a view handed another card never shows the last one's art.
    @State private var loaded: (url: URL, image: PlatformImage)?
    @State private var failedURL: URL?

    var body: some View {
        let image = shownImage
        Group {
            if let image {
                let artwork = Image(platformImage: image)
                    .resizable()
                    .scaledToFit()
                    .colorEffect(ShaderLibrary.missingCardPaperGrain(), isEnabled: showsPaperGrain)
                if let detailVariant {
                    artwork.modifier(CardDetailTiltModifier(
                        variant: detailVariant,
                        allowsTilt: allowsDetailTilt,
                        cornerRadius: cornerRadius
                    ))
                } else {
                    artwork
                        .clipShape(.rect(cornerRadius: cornerRadius))
                }
            } else {
                CardPlaceholderView(
                    energyType: energyType,
                    isLoading: imageBaseURL != nil && failedURL != imageBaseURL,
                    contentAnchor: placeholderAnchor
                )
                .clipShape(.rect(cornerRadius: cornerRadius))
            }
        }
        .aspectRatio(Constants.aspectRatio, contentMode: .fit)
        .routeZoomAnchor(in: .rect(cornerRadius: cornerRadius))
        // Goes by what was drawn, not by another look in memory: art another
        // view loads there meanwhile still has to be shown here, and art
        // dropped from there loaded again.
        .task(id: image == nil ? imageBaseURL : nil) {
            guard let imageBaseURL, image == nil else { return }
            failedURL = nil
            do {
                loaded = (imageBaseURL, try await artwork.card(imageBaseURL, quality: quality))
            } catch {
                // Retries already happened in the cache; the next appearance tries again.
                failedURL = imageBaseURL
            }
        }
    }

    private var cornerRadius: CGFloat {
        quality == .high ? Constants.largeCornerRadius : Constants.smallCornerRadius
    }

    /// Read from memory in the body, so a cell scrolling back in never shows its placeholder.
    private var shownImage: PlatformImage? {
        guard let imageBaseURL else { return nil }
        if let loaded, loaded.url == imageBaseURL { return loaded.image }
        return artwork.cachedCard(imageBaseURL, quality: quality)
    }

    /// TCGdex has no art for recent basic Energy, so it gets its type's token.
    private var energyType: CardHue? {
        guard imageBaseURL == nil, let cardName else { return nil }
        return CardHue.basicEnergyTypes(inCardsNamed: [cardName])?.first
    }
}
