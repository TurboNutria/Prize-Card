import Foundation
import Testing
@testable import Deckmaster

struct CatalogCardFormattingTests {
    @Test(arguments: [
        ("011", 103, "011/103"),
        ("TG01", 30, "TG01"),
        ("SWSH001", 307, "SWSH001"),
        ("011", 0, "011"),
    ])
    func printedNumber(localID: String, official: Int, expected: String) {
        let card = CatalogCard(cardID: "x-\(localID)", setID: "x", localID: localID, name: "Card", sortIndex: 0)
        #expect(card.printedNumber(officialCount: official) == expected)
    }

    @Test(arguments: ["svp", "mep"])
    func promosOmitTheSetSize(setID: String) {
        let card = CatalogCard(cardID: "\(setID)-001", setID: setID, localID: "001", name: "Card", sortIndex: 0)
        #expect(card.printedNumber(officialCount: 225) == "001")
    }

    @Test func ownedCardsRecoverTheirNumberFromTheID() {
        let card = OwnedCard(cardID: "30th-c-027", variant: .normal, quantity: 1)
        card.setID = "30th-c"
        #expect(card.localID == "027")
    }
}
