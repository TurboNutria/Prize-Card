import Foundation

/// What the iPhone reads to build the watch's snapshot.
nonisolated struct WatchSnapshotSource: Hashable, Sendable {
    /// Not archived.
    var decks: [WatchDeckSource] = []
    /// Unfinished tournaments and testing sessions.
    var events: [WatchEventSource] = []
    /// Newest first.
    var recentOpponents: [ArchetypeChoice] = []
    var customArchetypes: [ArchetypeChoice] = []
    /// Limitless archetypes with their player counts in each format.
    var limitlessArchetypes: [GameFormat: [ArchetypeChoice]] = [:]
    /// The latest matches saved, newest first.
    var recentMatchIDs: [UUID] = []
}
