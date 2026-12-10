import Foundation

/// A tournament round being played in Table mode: its games, kept until the
/// round ends so folding the phone away doesn't lose them, and its timer.
nonisolated struct TableRound: Codable, Hashable, Sendable {
    nonisolated enum Constants {
        /// A best-of-three round at Play! Pokémon events.
        static let length: TimeInterval = 50 * 60
    }

    var progress: RoundProgress
    /// Nil until the trainer starts the timer.
    var timerEndsAt: Date?

    init(tournamentID: UUID, deckID: UUID) {
        progress = RoundProgress(tournamentID: tournamentID, deckID: deckID)
    }

    var tournamentID: UUID {
        progress.tournamentID
    }
}
