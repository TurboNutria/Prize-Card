import SwiftUI

/// Artwork and count rules for a card's location. Decks supply their own
/// owned/required badge rather than a collection count.
nonisolated enum CardPresentation {
    case collection, binder, set, search, deck

    func showsCount(_ quantity: Int) -> Bool {
        switch self {
        case .collection: quantity > 1
        case .deck: false
        default: quantity > 0
        }
    }

    struct Artwork: Equatable {
        let opacity: Double
        let saturation: Double
        static let full = Artwork(opacity: 1, saturation: 1)
    }

    func artwork(complete: Bool) -> Artwork {
        guard !complete else { return .full }
        switch self {
        case .search, .collection: return .full
        case .binder: return Artwork(opacity: 0.35, saturation: 0)
        case .set: return Artwork(opacity: 0.55, saturation: 0)
        case .deck: return Artwork(opacity: 0.8, saturation: 0.35)
        }
    }
}

struct CardThumbnailView: View {
    let imageBaseURL: URL?
    let quantity: Int
    var cardName: String?
    let presentation: CardPresentation

    var body: some View {
        let art = presentation.artwork(complete: quantity > 0)
        CardImageView(imageBaseURL: imageBaseURL, cardName: cardName, showsPaperGrain: art.saturation == 0)
            .saturation(art.saturation)
            .opacity(art.opacity)
            .overlay(alignment: .topTrailing) {
                if presentation.showsCount(quantity) {
                    OwnedBadgeView(quantity: quantity)
                        .padding(4)
                }
            }
    }
}
