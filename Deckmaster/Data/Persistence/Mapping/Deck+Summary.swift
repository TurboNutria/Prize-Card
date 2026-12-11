extension Deck {
    /// Copies in the current version.
    var cardCount: Int {
        currentVersion?.cards?.reduce(0) { $0 + $1.count } ?? 0
    }

    /// Its own background card, else the hero's art.
    var backdropCardID: String? {
        backgroundCardID ?? heroCardID
    }
}

extension Deck {
    /// The cards fanned behind the hero in the deck's avatar.
    var fanCardIDs: [String] {
        let entries = (currentVersion?.cards ?? []).sorted { $0.position < $1.position }.map(\.listEntry)
        return DeckFanCards.pick(heroCardID: heroCardID, from: entries)
    }
}
