import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct CardMatcherTests {
    private let matcher: CardMatcher

    init() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        let context = ModelContext(container)
        Self.insertSet("me06", code: "DLR", official: 103, released: 2, into: context)
        Self.insertSet("sv02", code: "PAL", official: 193, released: 1, into: context)
        Self.insertSet("swsh9", code: "BRS", official: 172, released: 0, into: context)
        Self.insertSet("old", code: nil, official: 193, released: -1, into: context)
        Self.insertSet("svp", code: "SVP", official: 225, released: 1, into: context)
        Self.insertSet("swshp", code: "SP", official: 307, released: 0, into: context)
        context.insert(CatalogCard(cardID: "me06-003", setID: "me06", localID: "003", name: "Masquerain", sortIndex: 2))
        context.insert(CatalogCard(cardID: "sv02-185", setID: "sv02", localID: "185", name: "Iono", sortIndex: 184))
        context.insert(CatalogCard(cardID: "swsh9-151", setID: "swsh9", localID: "151", name: "Professor's Research", sortIndex: 150))
        context.insert(CatalogCard(cardID: "old-185", setID: "old", localID: "185", name: "Something Else", sortIndex: 184))
        context.insert(CatalogCard(cardID: "svp-085", setID: "svp", localID: "085", name: "Pikachu", sortIndex: 84))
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

    @Test func anUnknownPromoNumberMatchesNothing() async throws {
        #expect(try await matcher.match(.parse(["SWSH999"])) == nil)
    }

    @Test func nothingReadMatchesNothing() async throws {
        #expect(try await matcher.match(.parse(["HP 110"])) == nil)
    }

    private static func insertSet(_ id: String, code: String?, official: Int, released days: Double, into context: ModelContext) {
        let set = CatalogSet(setID: id, name: id)
        set.ptcglCode = code
        set.officialCardCount = official
        set.releaseDate = Date(timeIntervalSince1970: days * 86_400 * 365)
        context.insert(set)
    }
}
