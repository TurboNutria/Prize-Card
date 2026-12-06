import Foundation
import Testing
@testable import Deckmaster

struct CardSortingTests {
    private let dates = ["old": Date(timeIntervalSince1970: 0), "new": Date(timeIntervalSince1970: 1_000)]

    @Test func setOrderIsOldestSetFirstThenPrintedNumber() {
        let cards = [
            card("new-1", "new", "Arven"),
            card("old-TG05", "old", "Arven"),
            card("old-10", "old", "Arven"),
            card("old-2", "old", "Arven"),
            card("old-10a", "old", "Arven"),
            card("unknown-1", "unknown", "Arven"),
        ]

        let sorted = sort(cards, by: .set)

        #expect(sorted == ["old-2", "old-10", "old-10a", "old-TG05", "new-1", "unknown-1"])
    }

    @Test func pokemonComeFirstThenTrainersThenEnergyThenUnknown() {
        let cards = [
            card("old-1", "old", "Basic Psychic Energy", .energy),
            card("old-2", "old", "Mystery"),
            card("old-3", "old", "Iono", .trainer),
            card("new-1", "new", "Dreepy", .pokemon),
        ]

        #expect(sort(cards, by: .set) == ["new-1", "old-3", "old-1", "old-2"])
        #expect(sort(cards, by: .name) == ["new-1", "old-3", "old-1", "old-2"])
    }

    @Test func nameOrderBreaksTiesBySet() {
        let cards = [
            card("new-5", "new", "Iono", .trainer),
            card("old-9", "old", "Arven", .trainer),
            card("old-185", "old", "Iono", .trainer),
            card("old-2", "old", "Dreepy", .pokemon),
        ]

        #expect(sort(cards, by: .name) == ["old-2", "old-9", "old-185", "new-5"])
    }

    @Test func customOrderKeepsTheCardsAsTheyAre() {
        let cards = [card("old-3", "old", "Iono", .trainer), card("old-1", "old", "Dreepy", .pokemon)]

        #expect(sort(cards, by: .custom) == ["old-3", "old-1"])
    }

    private func sort(_ cards: [SortableCard], by order: CardSortOrder) -> [String] {
        CardSorting.sorted(cards, by: order, releaseDates: dates) { $0 }.map(\.cardID)
    }

    private func card(_ cardID: String, _ setID: String, _ name: String, _ category: CardCategory? = nil) -> SortableCard {
        SortableCard(cardID: cardID, setID: setID, name: name, category: category)
    }
}
