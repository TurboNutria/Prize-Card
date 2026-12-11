import SwiftData
import SwiftUI

/// One small card fanned behind a deck's avatar, looked up by its ID: the
/// low-quality art with corners and a rim to its own scale, and a shadow
/// so it reads as tucked behind.
struct DeckFanCardView: View {
    private enum Constants {
        static let cornerFraction: CGFloat = 0.08
        static let shadowOpacity = 0.2
        static let shadowRadius: CGFloat = 1
        static let shadowY: CGFloat = 0.5
    }

    @Query private var cards: [CatalogCard]
    @Environment(\.artwork) private var artwork
    @State private var image: PlatformImage?

    init(cardID: String) {
        var descriptor = FetchDescriptor<CatalogCard>(predicate: #Predicate { $0.cardID == cardID })
        descriptor.fetchLimit = 1
        _cards = Query(descriptor)
    }

    var body: some View {
        // A card missing from the catalog isn't fanned rather than shown blank.
        if cards.first != nil {
            card
        }
    }

    private var card: some View {
        GeometryReader { proxy in
            let shape = RoundedRectangle(cornerRadius: proxy.size.width * Constants.cornerFraction, style: .continuous)
            Group {
                if let image {
                    Image(platformImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Rectangle().fill(.fill.secondary)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipShape(shape)
            .overlay { DimensionalRim(shape: shape) }
            .shadow(color: .black.opacity(Constants.shadowOpacity), radius: Constants.shadowRadius, y: Constants.shadowY)
        }
        .aspectRatio(CardImageView.Constants.aspectRatio, contentMode: .fit)
        .task(id: cards.first?.imageBaseURL) {
            guard let url = cards.first?.imageBaseURL else { return }
            image = try? await artwork.card(url, quality: .low)
        }
    }
}
