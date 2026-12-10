import Foundation

/// The match Table mode saved last, which Undo takes back.
struct TableModeConfirmation: Equatable {
    let matchID: UUID
    let result: MatchResult
    /// A round's games: "2–1". Nil for a one-tap match.
    let gameScore: WinLossRecord?
    /// What a finished round goes back to if it's undone.
    let restoring: TableRound?
}
