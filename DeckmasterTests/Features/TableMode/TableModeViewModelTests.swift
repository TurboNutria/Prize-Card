import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct TableModeViewModelTests {
    private let context: ModelContext
    private let dependencies: AppDependencies
    private let zekrom: UUID
    private let list: [DeckEntry] = [.pokemon("Zekrom", 4, id: "sv10-1")]

    init() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        dependencies = AppDependencies(modelContainer: container, limitless: FakeLimitlessClient(), defaults: UserDefaults(suiteName: UUID().uuidString)!)
        context = container.mainContext
        zekrom = try dependencies.decks.createDeck(name: "Zekrom", format: .standard, cards: list)
    }

    private func makeViewModel(deckID: UUID?, preferred: QuickLogDestination? = nil) -> TableModeViewModel {
        TableModeViewModel(deckID: deckID, preferred: preferred, dependencies: dependencies)
    }

    private func startTournament() throws -> QuickLogDestination {
        let id = try dependencies.play.createTournament(TournamentDraft(name: "Cup", date: .now, category: .leagueCup, deckID: zekrom))
        return .tournament(TournamentReference(id: id, name: "Cup"))
    }

    private func matches() throws -> [Match] {
        try context.fetch(FetchDescriptor<Match>())
    }

    @Test func withoutADeckItTakesTheLastOnePlayed() throws {
        try dependencies.play.logMatch(MatchDraft(date: .now, result: .win, deckID: zekrom))

        #expect(makeViewModel(deckID: nil).deckID == zekrom)
    }

    @Test func thePreferredDestinationWinsWhenTheDeckCanLogToIt() throws {
        let tournament = try startTournament()
        let session = try dependencies.play.createTestingSession(TestingSessionDraft(name: "Testing", date: .now, deckID: zekrom))

        #expect(makeViewModel(deckID: zekrom).destination == .testing(TestingSessionReference(id: session, name: "Testing")))
        #expect(makeViewModel(deckID: zekrom, preferred: tournament).destination == tournament)
    }

    @Test func casualLogsOneMatchAndGuessesTheNextTurn() throws {
        let viewModel = makeViewModel(deckID: zekrom)
        viewModel.wentFirst = true

        viewModel.log(.loss)

        #expect(try matches().count == 1)
        #expect(try matches().first?.games == [GameRecord(.loss, wentFirst: true)])
        #expect(viewModel.confirmation?.result == .loss)
        #expect(viewModel.wentFirst == true, "The loser usually goes first")
    }

    @Test func aRoundSavesOnlyOnceASideWinsTwo() throws {
        let viewModel = makeViewModel(deckID: zekrom, preferred: try startTournament())
        viewModel.opponent = ArchetypeChoice(id: "dragapult-ex", name: "Dragapult ex")

        viewModel.log(.win)
        viewModel.log(.loss)
        #expect(try matches().isEmpty)

        viewModel.log(.win)

        let match = try #require(try matches().first)
        #expect(match.result == .win)
        #expect(match.games.map(\.result) == [.win, .loss, .win])
        #expect(match.round == 1)
        #expect(match.opponentArchetypeName == "Dragapult ex")
        #expect(viewModel.confirmation?.gameScore == WinLossRecord(wins: 2, losses: 1))
        #expect(viewModel.round?.progress.games.isEmpty == true, "The next round starts blank")
        #expect(viewModel.opponent == nil)
        #expect(viewModel.roundNumber == 2)
    }

    @Test func timeCalledSavesTheGamesSoFar() throws {
        let viewModel = makeViewModel(deckID: zekrom, preferred: try startTournament())
        viewModel.log(.win)

        viewModel.callTime()

        #expect(try matches().first?.result == .win, "1–0 when time is called is a win")
    }

    @Test func undoingASavedRoundBringsItBack() throws {
        let viewModel = makeViewModel(deckID: zekrom, preferred: try startTournament())
        viewModel.log(.win)
        viewModel.startTimer()
        viewModel.log(.win)

        viewModel.undo()

        #expect(try matches().isEmpty)
        #expect(viewModel.round?.progress.games.map(\.result) == [.win])
        #expect(viewModel.round?.timerEndsAt != nil)
        #expect(viewModel.roundNumber == 1)
    }

    @Test func undoTakesBackTheLastGameOfARound() throws {
        let viewModel = makeViewModel(deckID: zekrom, preferred: try startTournament())
        viewModel.log(.loss)

        viewModel.undo()

        #expect(viewModel.round?.progress.games.isEmpty == true)
        #expect(viewModel.wentFirst == nil)
        #expect(!viewModel.canUndo)
    }

    @Test func anUnfinishedRoundOutlivesTheScreen() throws {
        let tournament = try startTournament()
        makeViewModel(deckID: zekrom, preferred: tournament).log(.loss)

        let reopened = makeViewModel(deckID: zekrom, preferred: tournament)

        #expect(reopened.round?.progress.games.map(\.result) == [.loss])
        #expect(reopened.wentFirst == true)
    }

    @Test func switchingDestinationLetsGoOfUndo() throws {
        let tournament = try startTournament()
        let viewModel = makeViewModel(deckID: zekrom, preferred: .casual)
        viewModel.log(.win)

        viewModel.destination = tournament

        #expect(viewModel.confirmation == nil)
        #expect(viewModel.round != nil)
    }
}

extension TableModeViewModelTests {
    @Test func aSavedRoundWaitsForTheNextOneToStart() throws {
        let viewModel = makeViewModel(deckID: zekrom, preferred: try startTournament())
        viewModel.log(.win)
        viewModel.log(.win)
        #expect(viewModel.isBetweenRounds)

        viewModel.startNextRound()

        #expect(!viewModel.isBetweenRounds)
        #expect(try matches().count == 1, "The round stays saved")
    }
}
