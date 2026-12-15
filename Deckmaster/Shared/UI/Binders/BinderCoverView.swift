import SwiftData
import SwiftUI

/// A binder's cover, its cards looked up by ID. A card not downloaded yet
/// still takes its place.
struct BinderCoverView: View {
    let cardIDs: [String]
    let name: String

    @Query private var cards: [CatalogCard]

    init(cardIDs: [String], name: String = "") {
        self.name = name
        self.cardIDs = cardIDs
        _cards = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
    }

    var body: some View {
        BinderCoverArtView(imageURLs: orderedImageURLs, name: name)
    }

    /// In cover order.
    private var orderedImageURLs: [URL?] {
        let byID = Dictionary(cards.map { ($0.cardID, $0.imageBaseURL) }, uniquingKeysWith: { first, _ in first })
        return cardIDs.map { byID[$0] ?? nil }
    }
}
