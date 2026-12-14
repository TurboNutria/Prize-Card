import Testing
@testable import Deckmaster

struct DeckListDraftTests {
    private let list: [DeckEntry] = [.pokemon("Dreepy", 4, id: "sv06-128"), .trainer("Iono", 4, id: "sv02-185"), .basicEnergy("Psychic Energy", 8, id: "sve-5")]

    @Test func repeatedPrintingsAreMerged() {
        let draft = DeckListDraft([.trainer("Iono", 2, id: "sv02-185"), .trainer("Iono", 2, id: "sv02-185")])
        #expect(draft.entries.map(\.count) == [4])
    }

    @Test func aCardAlreadyInTheListGetsOneMoreCopy() {
        var draft = DeckListDraft(list)
        draft.add(.trainer("Iono", 1, id: "sv02-185"))
        #expect(draft.count(of: "sv02-185") == 5)
        #expect(draft.cardCount == 17)
    }

    @Test func addingCopiesCanSupplyAMissingSectionForAnExistingPrinting() {
        var draft = DeckListDraft([DeckEntry(cardID: "sv06-129", name: "Drakloak", count: 1)])
        draft.add(.pokemon("Drakloak", 1, id: "sv06-129", basic: false), copies: 3)
        #expect(draft.entries.map(\.count) == [4])
        #expect(draft.entries.first?.category == .pokemon)
    }

    @Test func aNewCardGoesAtTheEndOfItsSection() {
        var draft = DeckListDraft(list)
        draft.add(.pokemon("Drakloak", 1, id: "sv06-129", basic: false))
        draft.add(DeckEntry(cardID: "x-1", name: "Unknown", count: 1))
        #expect(draft.entries.map(\.cardID) == ["sv06-128", "sv06-129", "sv02-185", "sve-5", "x-1"])
    }

    @Test func zeroCopiesRemovesTheCard() {
        var draft = DeckListDraft(list)
        draft.setCount(0, of: "sv02-185")
        #expect(draft.entries.map(\.cardID) == ["sv06-128", "sve-5"])
    }

    @Test func aReplacementKeepsThePlaceAndCopies() {
        var draft = DeckListDraft(list)
        draft.replace("sv02-185", with: .trainer("Iono", 1, id: "sv04.5-080"))
        #expect(draft.entries.map(\.cardID) == ["sv06-128", "sv04.5-080", "sve-5"])
        #expect(draft.count(of: "sv04.5-080") == 4)
    }

    @Test func aReplacementAlreadyInTheListJoinsIt() {
        var draft = DeckListDraft(list)
        draft.replace("sv02-185", with: .pokemon("Dreepy", 1, id: "sv06-128"))
        #expect(draft.entries.map(\.cardID) == ["sv06-128", "sve-5"])
        #expect(draft.count(of: "sv06-128") == 8)
    }

    @Test func cuttingANameTakesFromItsLastPrintingsFirst() {
        var draft = DeckListDraft([.trainer("Iono", 2, id: "sv02-185"), .pokemon("Dreepy", 4, id: "sv06-128"), .trainer("Iono", 2, id: "sv04-254")])

        draft.cut(3, named: "IONO")

        #expect(draft.entries.map(\.cardID) == ["sv02-185", "sv06-128"])
        #expect(draft.count(of: "sv02-185") == 1)
    }
}
