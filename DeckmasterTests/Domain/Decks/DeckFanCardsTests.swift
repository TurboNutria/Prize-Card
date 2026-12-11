import Testing
@testable import Deckmaster

struct DeckFanCardsTests {
    @Test func theMostCopiedOtherPokemonComeFirst() {
        let deck: [DeckEntry] = [
            .pokemon("Dragapult ex", 2, id: "hero"), .pokemon("Pidgey", 1, id: "a"),
            .pokemon("Dreepy", 4, id: "b"), .pokemon("Drakloak", 3, id: "c")
        ]
        #expect(DeckFanCards.pick(heroCardID: "hero", from: deck) == ["b", "c"])
    }

    @Test func tiesKeepListOrder() {
        let deck: [DeckEntry] = [.pokemon("Hero", 1, id: "hero"), .pokemon("Tynamo", 4, id: "a"), .pokemon("Electrike", 4, id: "b")]
        #expect(DeckFanCards.pick(heroCardID: "hero", from: deck) == ["a", "b"])
    }

    @Test func oneCardPerNameAndNeverTheHerosName() {
        let deck: [DeckEntry] = [
            .pokemon("Charizard ex", 2, id: "hero"), .pokemon("Charizard ex", 1, id: "alt-art"),
            .pokemon("Pidgey", 2, id: "a"), .pokemon("Pidgey", 2, id: "a2"), .pokemon("Rotom V", 1, id: "b")
        ]
        #expect(DeckFanCards.pick(heroCardID: "hero", from: deck) == ["a", "b"])
    }

    @Test func trainersAndEnergyAreNeverFanned() {
        let deck: [DeckEntry] = [.pokemon("Hero", 1, id: "hero"), .trainer("Iono", 4), .basicEnergy("Psychic Energy", 8)]
        #expect(DeckFanCards.pick(heroCardID: "hero", from: deck).isEmpty)
    }
}
