import SwiftData
import SwiftUI

/// The deck as a PDF, an image or proxies. It reads the catalog and the
/// collection itself, so the deck page and the Decks grid can both open it.
struct DeckShareView: View {
    let deck: Deck
    let kind: DeckShareKind

    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    @Query private var catalog: [CatalogCard]
    /// Other printings of the deck's Trainers and Energy, for reprints that keep them legal.
    @Query private var sameName: [CatalogCard]
    @Query private var sets: [CatalogSet]
    @Query private var owned: [OwnedCard]
    /// The deck's archetype, whichever kind it is, for the image.
    @Query private var cachedArchetypes: [CachedArchetype]
    @Query private var customArchetypes: [CustomArchetype]
    @Environment(\.dependencies) private var dependencies

    init(deck: Deck, kind: DeckShareKind) {
        self.deck = deck
        self.kind = kind
        let cardIDs = (deck.currentVersion?.cards ?? []).map(\.cardID) + [deck.heroCardID].compactMap(\.self)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
        let names = Array(Set((deck.currentVersion?.cards ?? []).filter { $0.section != .pokemon }.map { NameNormalizer.normalize($0.name) }))
        _sameName = Query(filter: #Predicate<CatalogCard> { names.contains($0.normalizedName) })
        let archetypeID = deck.archetypeID ?? ""
        _cachedArchetypes = Query(filter: #Predicate<CachedArchetype> { $0.archetypeID == archetypeID })
        _customArchetypes = Query(filter: #Predicate<CustomArchetype> { $0.archetypeID == archetypeID })
    }

    var body: some View {
        let data = DeckDetailViewData(
            cards: deck.currentVersion?.sortedCards ?? [],
            catalog: catalog,
            sameName: sameName,
            sets: sets,
            owned: owned,
            format: deck.format,
            now: .now
        )
        switch kind {
        case .pdf:
            DeckPDFView(viewModel: DeckPDFViewModel(
                deckName: deck.name,
                list: data.exportList,
                playerID: profiles.first?.playerID
            ))
        case .image:
            let hero = catalog.first { $0.cardID == deck.heroCardID }
            DeckImageView(viewModel: DeckImageViewModel(
                content: DeckImageContent(
                    name: deck.name,
                    format: deck.format,
                    archetypeName: customArchetypes.first?.name ?? cachedArchetypes.first?.name,
                    record: deck.record,
                    heroImageBaseURL: hero?.imageBaseURL,
                    sections: data.sections
                ),
                dependencies: dependencies
            ))
        case .proxies:
            NavigationStack {
                ProxySheetView(
                    viewModel: ProxySheetViewModel(
                        source: .deck(name: deck.name),
                        cards: data.sections.flatMap(\.cells).map {
                            ProxyCard(cardID: $0.id, name: $0.name, count: $0.count, owned: $0.owned, imageBaseURL: $0.imageBaseURL)
                        },
                        dependencies: dependencies
                    )
                )
            }
            .sheetFrame()
        }
    }
}
