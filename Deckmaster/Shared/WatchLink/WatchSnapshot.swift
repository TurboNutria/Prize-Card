import Foundation

/// What the watch shows, sent by the iPhone whenever it changes. The system
/// keeps only the latest one and hands it over even if the watch was off.
nonisolated struct WatchSnapshot: Codable, Hashable, Sendable {
    var formatVersion = WatchPayload.formatVersion
    /// Favorites first, then the most recently played.
    var decks: [WatchDeck] = []
    /// Tournaments and testing sessions in progress, the newest first.
    var events: [WatchEvent] = []
    /// The latest opponents, newest first.
    var recentOpponents: [WatchArchetype] = []
    /// The trainer's own archetypes, by name.
    var customArchetypes: [WatchArchetype] = []
    /// The most played Limitless archetypes, keyed by `GameFormat` raw value.
    var popularArchetypes: [String: [WatchArchetype]] = [:]
    /// The latest matches saved on the iPhone, so the watch knows which of
    /// its own it no longer needs to count.
    var recentMatchIDs: [UUID] = []
}
