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

extension TableModeConfirmation {
    /// "Win logged", or "Round won 2–1".
    var title: LocalizedStringResource {
        if let score = gameScore?.scoreText {
            switch result {
            case .win: .tableModeRoundWonLabel(score)
            case .loss: .tableModeRoundLostLabel(score)
            case .tie: .tableModeRoundTiedLabel(score)
            }
        } else {
            switch result {
            case .win: .tableModeLoggedWinLabel
            case .loss: .tableModeLoggedLossLabel
            case .tie: .tableModeLoggedTieLabel
            }
        }
    }
}
