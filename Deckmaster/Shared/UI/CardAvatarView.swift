import SwiftData
import SwiftUI

/// A card from the catalog as avatar, looked up by its ID.
struct CardAvatarView: View {
    @Query private var cards: [CatalogCard]

    init(cardID: String) {
        var descriptor = FetchDescriptor<CatalogCard>(predicate: #Predicate { $0.cardID == cardID })
        descriptor.fetchLimit = 1
        _cards = Query(descriptor)
    }

    var body: some View {
        if let card = cards.first {
            CardArtworkCircleView(imageBaseURL: card.imageBaseURL)
                .dimensionalFinish(in: Circle())
        } else {
            // The catalog store was lost, or the card is not indexed yet.
            TrainerAvatarSymbolView()
        }
    }
}
