import Foundation

/// What the trainer page shows, worked out from the records the view queries.
struct TrainerViewData {
    let stats: TrainerStats
    let signatureDeck: Deck?
    /// Whether any tournament has a place to show on the venue map.
    let hasVenues: Bool

    init(
        profile: TrainerProfile?,
        matches: [Match],
        tournaments: [Tournament],
        decks: [Deck],
        owned: [OwnedCard],
        binderCount: Int,
        sets: [CatalogSet]
    ) {
        let officialCounts = Dictionary(sets.map { ($0.setID, $0.officialCardCount) }, uniquingKeysWith: { first, _ in first })
        stats = TrainerStatsCalculator.stats(
            matches: matches.map(\.summary),
            stamps: tournaments.map(\.stamp),
            collection: TrainerStatsCalculator.collection(
                owned: owned.map { .init(cardID: $0.cardID, quantity: $0.quantity, progress: $0.progressEntry) },
                officialCounts: officialCounts,
                binderCount: binderCount
            ),
            decks: decks.map { .init(format: $0.format, isArchived: $0.isArchived) }
        )
        let signatureDeckID = profile?.signatureDeckID
        signatureDeck = signatureDeckID.flatMap { id in decks.first { $0.uuid == id } }
        hasVenues = tournaments.contains { $0.latitude != nil && $0.longitude != nil }
    }
}
