/// Wins, losses and ties, of matches (a deck's 7–3–0) or of games (a match's 2–1).
nonisolated struct WinLossRecord: Hashable, Codable, Sendable {
    var wins = 0
    var losses = 0
    var ties = 0

    init(wins: Int = 0, losses: Int = 0, ties: Int = 0) {
        self.wins = wins
        self.losses = losses
        self.ties = ties
    }

    init(_ results: some Sequence<MatchResult>) {
        for result in results {
            add(result)
        }
    }

    var total: Int {
        wins + losses + ties
    }

    /// Ties count as played but not won. Nil before anything is played.
    var winRate: Double? {
        total > 0 ? Double(wins) / Double(total) : nil
    }

    mutating func add(_ result: MatchResult) {
        switch result {
        case .win: wins += 1
        case .loss: losses += 1
        case .tie: ties += 1
        }
    }

    static func + (lhs: WinLossRecord, rhs: WinLossRecord) -> WinLossRecord {
        WinLossRecord(wins: lhs.wins + rhs.wins, losses: lhs.losses + rhs.losses, ties: lhs.ties + rhs.ties)
    }
}
