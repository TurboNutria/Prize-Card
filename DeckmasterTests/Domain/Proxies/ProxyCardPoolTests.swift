import Foundation
import Testing
@testable import Deckmaster

struct ProxyCardPoolTests {
    private let art = URL(string: "https://assets.tcgdex.net/en/sv/sv02/185")!

    @Test func copiesAddUpAcrossDecksAndTheCollectionCountsOnce() {
        let cards = pool([[.trainer("Iono", 4)], [.trainer("Iono", 4)]], owned: [copies("t-Iono", 2)])

        let iono = cards.first { $0.cardID == "t-Iono" }
        #expect(iono?.count == 8)
        #expect(iono?.owned == 2)
        #expect(ProxyPrintList.copies(of: cards, onlyMissing: true).count == 6)
    }

    @Test func aReprintYouOwnCoversAnotherDecksPrinting() {
        let cards = pool(
            [[.trainer("Iono", 4, id: "sv02-185")], [.trainer("Iono", 4, id: "sv04-237")]],
            owned: [OwnedCopies(cardID: "sv02-185", functionalKey: .trainer(name: "Iono"), quantity: 6)]
        )

        #expect(ProxyPrintList.copies(of: cards, onlyMissing: true).map(\.cardID) == ["sv04-237", "sv04-237"])
    }

    @Test func cardsAreGroupedPokemonFirstThenByName() {
        let cards = pool([
            [.trainer("Ultra Ball", 4), .pokemon("Dreepy", 4), .basicEnergy("Psychic Energy", 6)],
            [.trainer("Iono", 3), .pokemon("Charmander", 3), .trainer("Ultra Ball", 4)],
        ], owned: [])

        #expect(cards.map(\.name) == ["Charmander", "Dreepy", "Iono", "Ultra Ball", "Psychic Energy"])
        #expect(cards.first { $0.name == "Ultra Ball" }?.count == 8)
    }

    @Test func artComesFromTheCatalog() {
        let cards = ProxyCardPool.cards(lists: [[.trainer("Iono", 1)]], owned: [], imageBaseURLs: ["t-Iono": art], setIDs: [:])
        #expect(cards.first?.imageBaseURL == art)
    }

    private func pool(_ lists: [[DeckEntry]], owned: [OwnedCopies]) -> [ProxyCard] {
        ProxyCardPool.cards(lists: lists, owned: owned, imageBaseURLs: [:], setIDs: [:])
    }

    private func copies(_ cardID: String, _ quantity: Int) -> OwnedCopies {
        OwnedCopies(cardID: cardID, functionalKey: nil, quantity: quantity)
    }
}
