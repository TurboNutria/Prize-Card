import Foundation
import Testing
@testable import Deckmaster

struct RoundProgressTests {
    private let tournamentID = UUID()
    private let deckID = UUID()

    private var round: RoundProgress {
        RoundProgress(tournamentID: tournamentID, deckID: deckID)
    }

    @Test func theLoserIsGuessedToGoFirstNext() {
        var round = round
        round.nextWentFirst = true
        round.add(.win)
        #expect(round.nextWentFirst == false)

        round.add(.loss)
        #expect(round.nextWentFirst == true)
        #expect(round.games.map(\.wentFirst) == [true, false])
        #expect(round.gameNumber == 3)
    }

    @Test func twoGamesWonEndTheRound() {
        var round = round
        round.add(.win)
        round.add(.loss)
        #expect(!round.isDecided)

        round.add(.win)
        #expect(round.isDecided)
        #expect(round.score == WinLossRecord(wins: 2, losses: 1))

        round.add(.loss)
        #expect(round.games.count == 3)
    }

    @Test func removingAGameBringsBackItsTurn() {
        var round = round
        round.nextWentFirst = false
        round.add(.loss)
        round.removeLastGame()

        #expect(round.games.isEmpty)
        #expect(round.nextWentFirst == false)
    }

    @Test(arguments: [
        ([MatchResult.win, .win], MatchResult.win),
        ([.loss, .win, .loss], .loss),
        ([.win], .win),
        ([.win, .loss], .tie),
        ([], .tie),
    ])
    func theMatchResultFollowsTheGames(games: [MatchResult], expected: MatchResult) {
        var round = round
        round.opponent = WatchArchetype(id: "gardevoir-ex", name: "Gardevoir ex")
        games.forEach { round.add($0) }

        let match = round.match(id: UUID(), date: .now, deckName: "Zekrom")

        #expect(match.result == expected)
        #expect(match.destination == .tournament(tournamentID))
        #expect(match.games.count == games.count)
        #expect(match.opponent?.id == "gardevoir-ex")
    }

    @Test func aRoundRoundTrips() throws {
        var round = round
        round.add(.win)

        #expect(try JSONDecoder().decode(RoundProgress.self, from: JSONEncoder().encode(round)) == round)
    }
}
