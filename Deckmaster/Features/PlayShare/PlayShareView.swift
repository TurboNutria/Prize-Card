import SwiftData
import SwiftUI

/// A tournament's or testing session's result as an image, with the list
/// it was played with: a deck version, not the deck's current one. Reads the
/// catalog itself, as `DeckShareView` does.
struct PlayShareView: View {
    let version: DeckVersion?
    /// Copied on the tournament or session, so it outlives the deck.
    let deckName: String
    let record: WinLossRecord
    let event: DeckImageContent.Event

    @Query private var catalog: [CatalogCard]
    @Query private var sets: [CatalogSet]
    @Query private var cachedArchetypes: [CachedArchetype]
    @Query private var customArchetypes: [CustomArchetype]
    @Environment(\.dependencies) private var dependencies

    init(version: DeckVersion?, deckName: String, record: WinLossRecord, event: DeckImageContent.Event) {
        self.version = version
        self.deckName = deckName
        self.record = record
        self.event = event
        let deck = version?.deck
        let cardIDs = (version?.cards ?? []).map(\.cardID) + [deck?.heroCardID].compactMap(\.self)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
        let archetypeID = deck?.archetypeID ?? ""
        _cachedArchetypes = Query(filter: #Predicate<CachedArchetype> { $0.archetypeID == archetypeID })
        _customArchetypes = Query(filter: #Predicate<CustomArchetype> { $0.archetypeID == archetypeID })
    }

    var body: some View {
        let deck = version?.deck
        let data = DeckDetailViewData(
            cards: version?.sortedCards ?? [],
            catalog: catalog,
            sets: sets,
            owned: [],
            format: deck?.format ?? .standard,
            now: .now
        )
        let heroCardID = deck?.heroCardID
        DeckImageView(viewModel: DeckImageViewModel(
            content: DeckImageContent(
                name: deckName,
                format: deck?.format,
                archetypeName: customArchetypes.first?.name ?? cachedArchetypes.first?.name,
                record: record,
                heroImageBaseURL: catalog.first { $0.cardID == heroCardID }?.imageBaseURL,
                sections: data.sections,
                event: event
            ),
            dependencies: dependencies
        ))
    }
}

extension PlayShareView {
    /// With its placing and venue.
    init(tournament: Tournament) {
        self.init(
            version: tournament.version,
            deckName: tournament.deckName,
            record: tournament.record,
            event: DeckImageContent.Event(
                name: tournament.name,
                placing: tournament.isFinished ? tournament.placingText : nil,
                venue: tournament.venueText,
                date: tournament.date
            )
        )
    }

    /// A session can try several versions; the image shows the last one played.
    init(session: TestingSession) {
        let lastVersion = (session.matches ?? [])
            .filter { $0.version != nil }
            .max { ($0.date, $0.createdAt) < ($1.date, $1.createdAt) }?
            .version
        self.init(
            version: lastVersion,
            deckName: session.deckName,
            record: session.record,
            event: DeckImageContent.Event(name: session.name, placing: nil, venue: nil, date: session.date)
        )
    }
}
