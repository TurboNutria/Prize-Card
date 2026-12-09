import SwiftData
import SwiftUI

/// The proxy sheet for several decks, with their cards pooled. It reads the
/// catalog for the art and the whole collection, as reprints count.
struct MultiDeckProxyContent: View {
    let decks: [Deck]

    @Query private var catalog: [CatalogCard]
    @Query private var owned: [OwnedCard]
    @Environment(\.dependencies) private var dependencies

    init(decks: [Deck]) {
        self.decks = decks
        let cardIDs = Array(Set(decks.flatMap { ($0.currentVersion?.cards ?? []).map(\.cardID) }))
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
    }

    var body: some View {
        let catalogByID = Dictionary(catalog.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        let cards = ProxyCardPool.cards(
            lists: decks.map { ($0.currentVersion?.sortedCards ?? []).map(\.listEntry) },
            owned: owned.map(\.copies),
            imageBaseURLs: catalogByID.compactMapValues(\.imageBaseURL),
            setIDs: catalogByID.mapValues(\.setID)
        )
        ProxySheetView(viewModel: ProxySheetViewModel(source: .decks(count: decks.count), cards: cards, dependencies: dependencies))
    }
}
