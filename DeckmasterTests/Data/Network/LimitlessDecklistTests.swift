import Foundation
import Testing
@testable import Deckmaster

struct LimitlessDecklistTests {
    @Test func becomesTheLinesOfAPTCGLExport() throws {
        let json = """
        {"placing": 2, "record": {"wins": 6, "losses": 1, "ties": 0},
         "deck": {"id": "dragapult-ex", "name": "Dragapult"},
         "decklist": {
           "pokemon": [{"count": 4, "name": "Dreepy", "set": "TWM", "number": "128"}],
           "trainer": [{"count": 4, "name": "Iono", "set": "PAL", "number": "185"}],
           "energy": [{"count": 3, "name": "Psychic Energy"}]
         }}
        """
        let standing = try JSONDecoder().decode(LimitlessStanding.self, from: Data(json.utf8))
        let list = try #require(standing.decklist).deckList

        #expect(standing.placing == 2)
        #expect(standing.record?.wins == 6)
        #expect(list.entries == [
            DeckListEntry(count: 4, name: "Dreepy", reference: PrintingReference(setCode: "TWM", number: "128"), section: .pokemon),
            DeckListEntry(count: 4, name: "Iono", reference: PrintingReference(setCode: "PAL", number: "185"), section: .trainer),
            DeckListEntry(count: 3, name: "Psychic Energy", reference: nil, section: .energy),
        ])
        #expect(PTCGLCodec.decode(PTCGLCodec.encode(list)).list == list, "Cached as text, read back the same")
    }

    @Test func impossibleCountsAreLeftOut() throws {
        let json = """
        {"pokemon": [{"count": 0, "name": "Dreepy"}, {"count": -4, "name": "Drakloak"},
                     {"count": 9223372036854775807, "name": "Dragapult ex"}, {"count": 2, "name": "Duskull"}]}
        """
        let list = try JSONDecoder().decode(LimitlessDecklist.self, from: Data(json.utf8)).deckList
        #expect(list.entries.map(\.name) == ["Duskull"])
    }

    @Test func aListInAnotherShapeDoesNotFailTheStanding() throws {
        let json = """
        {"placing": null, "deck": {"id": "other", "name": "Other"}, "decklist": "4 Dreepy TWM 128"}
        """
        let standing = try JSONDecoder().decode(LimitlessStanding.self, from: Data(json.utf8))
        #expect(standing.deck?.id == "other")
        #expect(standing.placing == nil)
        #expect(standing.decklist == nil)
    }
}
