import Foundation

/// A match logged on the watch, on its way to the iPhone, which saves it.
nonisolated struct WatchLoggedMatch: Codable, Hashable, Sendable, Identifiable {
    var formatVersion = WatchPayload.formatVersion
    /// Made on the watch and kept by the saved match: the same match can
    /// arrive twice, by message and by the queue, and is saved once.
    let id: UUID
    var date: Date
    var deckID: UUID
    /// Copied, so the match keeps a name if the deck was deleted meanwhile.
    var deckName: String
    var destination: WatchDestination
    var games: [GameRecord]
    /// Set by the games when there are any, as on the iPhone.
    var result: MatchResult
    var opponent: WatchArchetype?
}
