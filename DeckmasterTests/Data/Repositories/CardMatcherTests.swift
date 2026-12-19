import CoreGraphics
import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct CardMatcherTests {
    private let matcher: CardMatcher

    init() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        let context = ModelContext(container)
        Self.insertSet("me06", code: "DLR", official: 103, into: context)
        Self.insertSet("sv02", code: "PAL", official: 193, into: context)
        Self.insertSet("swsh9", code: "BRS", official: 172, into: context)
        Self.insertSet("old", code: nil, official: 193, into: context)
        Self.insertSet("svp", code: "SVP", official: 225, into: context)
        Self.insertSet("mep", code: "MEP", official: 50, into: context)
        Self.insertSet("swshp", code: "SP", official: 307, into: context)
        Self.insertSet("bw1", code: "BLW", official: 114, year: 2011, into: context)
        Self.insertSet("xy11", code: "STS", official: 114, year: 2016, into: context)
        context.insert(CatalogCard(cardID: "me06-030", setID: "me06", localID: "030", name: "Other", sortIndex: 29))
        context.insert(CatalogCard(cardID: "bw1-30", setID: "bw1", localID: "30", name: "Dewott", sortIndex: 29))
        context.insert(CatalogCard(cardID: "xy11-30", setID: "xy11", localID: "30", name: "Oshawott", sortIndex: 29))
        context.insert(CatalogCard(cardID: "me06-003", setID: "me06", localID: "003", name: "Masquerain", sortIndex: 2))
        context.insert(CatalogCard(cardID: "sv02-185", setID: "sv02", localID: "185", name: "Iono", sortIndex: 184))
        context.insert(CatalogCard(cardID: "swsh9-151", setID: "swsh9", localID: "151", name: "Professor's Research", sortIndex: 150))
        context.insert(CatalogCard(cardID: "old-185", setID: "old", localID: "185", name: "Something Else", sortIndex: 184))
        context.insert(CatalogCard(cardID: "svp-085", setID: "svp", localID: "085", name: "Pikachu", sortIndex: 84))
        context.insert(CatalogCard(cardID: "mep-001", setID: "mep", localID: "001", name: "Meganium", sortIndex: 0))
        context.insert(CatalogCard(cardID: "mep-002", setID: "mep", localID: "002", name: "Pikachu", sortIndex: 1))
        context.insert(CatalogCard(cardID: "mep-003", setID: "mep", localID: "003", name: "Pikachu", sortIndex: 2))
        context.insert(CatalogCard(cardID: "swshp-SWSH001", setID: "swshp", localID: "SWSH001", name: "Grookey", sortIndex: 0))
        try context.save()
        matcher = CardMatcher(modelContainer: container)
    }

    @Test func codeAndNumberIsExact() async throws {
        let match = try await matcher.match(.parse(["J DLR EN 003/103"]))
        #expect(match?.card.cardID == "me06-003")
        #expect(match?.isExact == true)
    }

    @Test func withoutCodeTheNameChoosesAmongSetsOfTheSameSize() async throws {
        let match = try await matcher.match(.parse(["Iono", "185/193"]))
        #expect(match?.card.cardID == "sv02-185")
        #expect(match?.isExact == false)
    }

    @Test func aMisreadCodeFallsBackToNumberAndName() async throws {
        let match = try await matcher.match(.parse(["Iono", "G PAI EN 185/193"]))
        #expect(match?.card.cardID == "sv02-185")
    }

    @Test func aNumberWithoutAMatchingNameIsNotEnough() async throws {
        #expect(try await matcher.match(.parse(["Boss's Orders", "185/193"])) == nil)
    }

    @Test(arguments: [
        (["Oshawott", "Pistola Agua", "Ilus. sui", "30/114•"], "xy11-30"),
        (["G DLR EN", "Oshawott", "30/114"], "xy11-30"),
        (["©2016 Pokémon", "Ilus. sui", "30/114•"], "xy11-30"),
        (["2011 Pokemon", "30 / 114"], "bw1-30"),
        (["Dewott", "Evoluciona de Oshawott", "30/114"], "bw1-30")
    ])
    func olderPrintingsShareANumber(lines: [String], expected: String) async throws {
        let match = try await matcher.match(.parse(lines))
        #expect(match?.card.cardID == expected)
        #expect(match?.isExact == false)
    }

    @Test func binderPageDoesNotBorrowTheUpperCardsCode() async throws {
        let fragments: [PrintedCardClues.Fragment] = [
            ("G OBF EN", CGRect(x: 252, y: 20, width: 86, height: 28)),
            ("049/197", CGRect(x: 345, y: 29, width: 103, height: 24)),
            ("©2023 Pokémon", CGRect(x: 467, y: 55, width: 380, height: 22)),
            ("Oshawott", CGRect(x: 400, y: 240, width: 281, height: 57)),
            ("30", CGRect(x: 1014, y: 1008, width: 65, height: 45)),
            ("©2016 Pokémon", CGRect(x: 229, y: 1461, width: 129, height: 16)),
            ("30/114•", CGRect(x: 956, y: 1435, width: 112, height: 29))
        ]
        let viewport = CGRect(x: 0, y: 0, width: 1500, height: 2000)
        let lines = PrintedCardClues.cameraLines(fragments, viewport: viewport)
        let clues = PrintedCardClues.parse(lines)
        #expect(clues.setCodes.isEmpty)
        #expect(clues.copyrightYear == 2016)
        #expect(try await matcher.match(clues)?.card.cardID == "xy11-30")
    }

    @Test(arguments: [["30/114"], ["©2016 Pokémon", "©2011 Pokémon", "30/114"], ["Oshawott", "Dewott", "30/114"]])
    func ambiguousOlderCardsWaitForMoreClues(lines: [String]) async throws {
        #expect(try await matcher.match(.parse(lines)) == nil)
    }

    @Test func aSpanishStripIsExact() async throws {
        let match = try await matcher.match(.parse(["Masquerain", "J DLR ES 003/103"]))
        #expect(match?.card.cardID == "me06-003")
        #expect(match?.isExact == true)
    }

    @Test func aCodeLikeWordInRulesTextDoesNotHideTheRealCode() async throws {
        let match = try await matcher.match(.parse(["PAL EN", "J DLR ES 003/103"]))
        #expect(match?.card.cardID == "me06-003")
    }

    @Test func aTranslatedNameStillMatchesAUniqueNumber() async throws {
        let match = try await matcher.match(.parse(["Investigacion de Profesores", "151/172"]))
        #expect(match?.card.cardID == "swsh9-151")
        #expect(match?.isExact == false)
    }

    @Test func aPromoStripIsExact() async throws {
        let match = try await matcher.match(.parse(["Pikachu", "G SVP EN 085"]))
        #expect(match?.card.cardID == "svp-085")
        #expect(match?.isExact == true)
    }

    @Test func aPrefixedPromoNumberFindsItsSet() async throws {
        let match = try await matcher.match(.parse(["Grookey", "D SWSH001"]))
        #expect(match?.card.cardID == "swshp-SWSH001")
        #expect(match?.isExact == false)
    }

    @Test(arguments: [["MEP EN", "001"], ["Meganium", "MEP ES"]])
    func incompletePromosNeedConfirmation(lines: [String]) async throws {
        let match = try await matcher.match(.parse(lines))
        #expect(match?.card.cardID == "mep-001")
        #expect(match?.isExact == false)
    }

    @Test(arguments: [
        ["MEP EN", "Pikachu"], ["MEP EN", "Search for Meganium"], ["Meganium"],
        ["MEP EN 999", "Meganium"], ["MEP EN", "Meganium", "Pikachu"]
    ])
    func ambiguousOrContradictoryPromoCluesDoNotMatch(lines: [String]) async throws {
        #expect(try await matcher.match(.parse(lines)) == nil)
    }

    @Test func anUnknownPromoNumberMatchesNothing() async throws {
        #expect(try await matcher.match(.parse(["SWSH999"])) == nil)
    }

    @Test func nothingReadMatchesNothing() async throws {
        #expect(try await matcher.match(.parse(["HP 110"])) == nil)
    }

    private static func insertSet(_ id: String, code: String?, official: Int, year: Int? = nil, into context: ModelContext) {
        let set = CatalogSet(setID: id, name: id)
        set.ptcglCode = code
        set.officialCardCount = official
        set.releaseDate = year.flatMap { TCGdexDate.parse("\($0)-06-01") }
        context.insert(set)
    }
}
