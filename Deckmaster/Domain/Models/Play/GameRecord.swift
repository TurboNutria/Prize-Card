import Foundation

/// One game of a match. Stored as a `Codable` array on the match, so the
/// coding keys are persisted and must never change.
nonisolated struct GameRecord: Hashable, Codable, Sendable {
    var result: MatchResult
    /// Nil when it wasn't noted; going first or second stats skip the game.
    var wentFirst: Bool?
    /// The `GameLog` the game was imported from Live with. Nil when typed in.
    var logID: UUID?

    init(_ result: MatchResult, wentFirst: Bool? = nil, logID: UUID? = nil) {
        self.result = result
        self.wentFirst = wentFirst
        self.logID = logID
    }
}
