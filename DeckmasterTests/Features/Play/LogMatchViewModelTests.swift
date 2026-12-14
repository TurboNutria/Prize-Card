import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct LogMatchViewModelTests {
    private let context: ModelContext
    private let dependencies: AppDependencies
    private let now = Date(timeIntervalSince1970: 2_000_000)
    private let list: [DeckEntry] = [.pokemon("Zekrom", 4, id: "sv10-1")]

    init() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        dependencies = AppDependencies(modelContainer: container, limitless: FakeLimitlessClient(), defaults: UserDefaults(suiteName: UUID().uuidString)!)
        context = container.mainContext
    }

    @Test func aNewMatchStartsWithoutAResultOnTheLastDeckPlayed() throws {
        let zekrom = try dependencies.decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        try dependencies.decks.createDeck(name: "Lucario", format: .standard, cards: list)
        try dependencies.play.logMatch(MatchDraft(date: now.addingTimeInterval(-60), result: .loss, deckID: zekrom))

        let viewModel = LogMatchViewModel.new(dependencies: dependencies, now: now)

        #expect(viewModel.draft.deckID == zekrom)
        #expect(viewModel.draft.date == now)
        #expect(viewModel.result == nil)
        #expect(!viewModel.canSave)
        #expect(!viewModel.save())
        #expect(try context.fetchCount(FetchDescriptor<Match>()) == 1)
        #expect(viewModel.matchID == nil)
    }

    @Test func aPastedLiveGameAddsAGameWithItsResultAndTurnOrder() throws {
        let viewModel = LogMatchViewModel.new(dependencies: dependencies, now: now)

        viewModel.pasteLiveGame(try Fixture.text("live-en-concede"))

        #expect(viewModel.games.count == 1)
        #expect(viewModel.games[0].result == .loss)
        #expect(viewModel.games[0].wentFirst == false)
        #expect(viewModel.result == .loss)
        #expect(viewModel.opponentPokemonSeen == ["Mega Audino ex", "Latias ex", "Mega Rayquaza ex"])
        #expect(viewModel.draft.opponentArchetypeID == nil, "The opponent is left for the trainer")
        #expect(viewModel.save())

        let match = try #require(try context.fetch(FetchDescriptor<Match>()).first)
        let logID = try #require(match.games.first?.logID)
        let log = try #require(try context.fetch(FetchDescriptor<GameLog>()).first)
        #expect(log.uuid == logID)
        #expect(!log.text.contains("PrizeTester_"))
        #expect(!log.text.contains("RivalLake"))
    }

    @Test func aBestOfThreeFromLiveSetsTheMatch() throws {
        let viewModel = LogMatchViewModel.new(dependencies: dependencies, now: now)

        viewModel.pasteLiveGame(try Fixture.text("live-en-concede"))
        viewModel.pasteLiveGame(try Fixture.text("live-es-win"))
        viewModel.pasteLiveGame(try Fixture.text("live-en-prizes"))

        #expect(viewModel.games.map(\.result) == [.loss, .win, .loss])
        #expect(viewModel.result == .loss)
        #expect(!viewModel.canAddGame)
        #expect(viewModel.save())
        #expect(try context.fetchCount(FetchDescriptor<GameLog>()) == 3)
    }

    @Test func pastingTheSameGameTwiceOrSomethingElseIsRefused() throws {
        let viewModel = LogMatchViewModel.new(dependencies: dependencies, now: now)
        let text = try Fixture.text("live-en-prizes")

        viewModel.pasteLiveGame(text)
        viewModel.pasteLiveGame(text)
        #expect(viewModel.games.count == 1)
        #expect(viewModel.liveGameError == .logMatchLiveDuplicateMessage)

        viewModel.pasteLiveGame("4 Dreepy TWM 128")
        #expect(viewModel.games.count == 1)
        #expect(viewModel.liveGameError == .logMatchLiveUnreadableMessage)
    }

    @Test func aGivenDeckWins() throws {
        let lucario = try dependencies.decks.createDeck(name: "Lucario", format: .standard, cards: list)
        #expect(LogMatchViewModel.new(dependencies: dependencies, deckID: lucario, now: now).draft.deckID == lucario)
    }

    @Test func aRoundTakesTheNextNumber() throws {
        let tournamentID = try dependencies.play.createTournament(TournamentDraft(name: "Cup", date: now, category: .leagueCup))
        try dependencies.play.logMatch(MatchDraft(date: now, result: .win, tournamentID: tournamentID, round: 1))

        let viewModel = LogMatchViewModel.new(dependencies: dependencies, tournamentID: tournamentID, now: now)

        #expect(viewModel.isRound)
        #expect(viewModel.draft.round == 2)
    }

    @Test func gamesSetTheResultShown() {
        let viewModel = LogMatchViewModel.new(dependencies: dependencies, now: now)
        viewModel.result = .win
        viewModel.addGame()
        #expect(viewModel.games[0].result == nil)
        #expect(!viewModel.canSave)
        #expect(!viewModel.save())
        viewModel.games[0].result = .loss
        viewModel.addGame()
        viewModel.games[1].result = .loss

        #expect(viewModel.result == .loss)
        #expect(viewModel.canSave)
        #expect(viewModel.gamesScore.scoreText == "0–2")

        viewModel.removeGames(at: [0, 1])
        #expect(viewModel.result == .win, "Without games the picked result is back")
    }

    @Test func aNewGameGuessesWhoGoesFirstFromTheLastResult() {
        let viewModel = LogMatchViewModel.new(dependencies: dependencies, now: now)
        viewModel.addGame()
        #expect(viewModel.games[0].wentFirst == nil)

        viewModel.games[0].result = .loss
        viewModel.addGame()
        #expect(viewModel.games[1].wentFirst == true, "The loser chooses to go first")

        viewModel.games[1].result = .win
        viewModel.addGame()
        #expect(viewModel.games[2].wentFirst == false)
    }

    @Test func atMostThreeGames() {
        let viewModel = LogMatchViewModel.new(dependencies: dependencies, now: now)
        for _ in 0..<5 { viewModel.addGame() }
        #expect(viewModel.games.count == 3)
        #expect(!viewModel.canAddGame)
    }

    @Test func choosingADeckResetsTheVersion() {
        let viewModel = LogMatchViewModel.new(dependencies: dependencies, now: now)
        viewModel.draft.versionNumber = 2
        viewModel.chooseDeck(UUID())
        #expect(viewModel.draft.versionNumber == nil)
    }

    @Test func savingANewMatchWithItsOpponent() throws {
        let viewModel = LogMatchViewModel.new(dependencies: dependencies, now: now)
        viewModel.result = .tie
        viewModel.chooseOpponent(ArchetypeChoice(id: "dragapult-ex", name: "Dragapult"))

        #expect(viewModel.save())

        let match = try #require(try context.fetch(FetchDescriptor<Match>()).first)
        #expect(match.result == .tie)
        #expect(match.opponentArchetypeID == "dragapult-ex")
        #expect(match.opponentArchetypeName == "Dragapult")
    }

    @Test func editingStartsFromTheMatchAndSavesOverIt() throws {
        let deckID = try dependencies.decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let id = try dependencies.play.logMatch(MatchDraft(date: now, result: .win, notes: "Close", deckID: deckID))
        let match = try #require(try context.fetch(FetchDescriptor<Match>()).first)

        let viewModel = LogMatchViewModel.edit(match, dependencies: dependencies)
        #expect(viewModel.matchID == id)
        #expect(viewModel.draft.notes == "Close")
        #expect(viewModel.draft.versionNumber == 1)

        viewModel.result = .loss
        #expect(viewModel.save())
        #expect(try context.fetchCount(FetchDescriptor<Match>()) == 1)
        #expect(match.result == .loss)
    }
}
