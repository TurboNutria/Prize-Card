import Foundation

/// Saves a round played game by game as the tournament's next round. Its
/// result follows the games as on the watch: when time is called, 1–0 is a
/// win and 1–1 a tie, and time called before any game ended is a tie.
struct LogRoundUseCase {
    private let play: any PlayRepository

    init(play: any PlayRepository) {
        self.play = play
    }

    /// Returns the new match's id.
    @discardableResult
    func execute(_ round: RoundProgress, now: Date) throws -> UUID {
        var draft = try PrepareMatchUseCase(play: play).execute(deckID: nil, tournamentID: round.tournamentID, now: now)
        draft.games = round.games
        draft.result = MatchResultRule.result(from: round.games) ?? .tie
        draft.opponentArchetypeID = round.opponent?.id
        draft.opponentArchetypeName = round.opponent?.name
        return try LogMatchUseCase(play: play).execute(draft)
    }
}
