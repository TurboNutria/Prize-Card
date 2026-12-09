import Foundation

/// A tournament round in progress on the watch, best of three, kept game by
/// game until it ends, so it survives the app closing in between.
nonisolated struct RoundProgress: Codable, Hashable, Sendable {
    nonisolated enum Constants {
        static let gamesToWin = 2
    }

    let tournamentID: UUID
    let deckID: UUID
    var opponent: WatchArchetype?
    private(set) var games: [GameRecord] = []
    /// Whether the trainer goes first in the next game; nil when not noted.
    /// Guessed after each game, as on the iPhone: the loser usually goes first.
    var nextWentFirst: Bool?

    init(tournamentID: UUID, deckID: UUID) {
        self.tournamentID = tournamentID
        self.deckID = deckID
    }

    /// The number the next game takes, from 1.
    var gameNumber: Int {
        games.count + 1
    }

    /// The games so far: "1–0".
    var score: WinLossRecord {
        WinLossRecord(games.map(\.result))
    }

    /// Two games won by either side: the round is over.
    var isDecided: Bool {
        score.wins >= Constants.gamesToWin || score.losses >= Constants.gamesToWin
    }

    /// Nothing worth keeping yet.
    var isUntouched: Bool {
        games.isEmpty && opponent == nil && nextWentFirst == nil
    }

    mutating func add(_ result: MatchResult) {
        guard !isDecided else { return }
        games.append(GameRecord(result, wentFirst: nextWentFirst))
        nextWentFirst = switch result {
        case .loss: true
        case .win: false
        case .tie: nil
        }
    }

    /// Takes the last game back, with the turn it was played on.
    mutating func removeLastGame() {
        guard let last = games.popLast() else { return }
        nextWentFirst = last.wentFirst
    }

    /// The round as a match, its result set by the games as on the iPhone:
    /// when time is called, 1–0 is a win and 1–1 a tie, as Play! rules have
    /// it. Time called before any game ended is a tie.
    func match(id: UUID, date: Date, deckName: String) -> WatchLoggedMatch {
        WatchLoggedMatch(
            id: id,
            date: date,
            deckID: deckID,
            deckName: deckName,
            destination: .tournament(tournamentID),
            games: games,
            result: MatchResultRule.result(from: games) ?? .tie,
            opponent: opponent
        )
    }
}
