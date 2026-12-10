import Foundation
import Testing
@testable import Deckmaster

struct UserDefaultsTableRoundStoreTests {
    private let defaults = UserDefaults(suiteName: UUID().uuidString)!

    @Test func roundsAreKeptPerTournament() {
        let store = UserDefaultsTableRoundStore(defaults: defaults)
        var cup = TableRound(tournamentID: UUID(), deckID: UUID())
        cup.progress.add(.win)
        let regional = TableRound(tournamentID: UUID(), deckID: UUID())

        store.save(cup)
        store.save(regional)

        let reopened = UserDefaultsTableRoundStore(defaults: defaults)
        #expect(reopened.round(tournamentID: cup.tournamentID) == cup)
        #expect(reopened.round(tournamentID: regional.tournamentID) == regional)
    }

    @Test func savingAgainReplacesAndDiscardingRemoves() {
        let store = UserDefaultsTableRoundStore(defaults: defaults)
        var round = TableRound(tournamentID: UUID(), deckID: UUID())
        store.save(round)
        round.timerEndsAt = .now

        store.save(round)
        #expect(store.round(tournamentID: round.tournamentID)?.timerEndsAt != nil)

        store.discardRound(tournamentID: round.tournamentID)
        #expect(store.round(tournamentID: round.tournamentID) == nil)
    }
}
