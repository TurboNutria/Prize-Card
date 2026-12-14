import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct TechCardReaderTests {
    private let container: ModelContainer
    private let client = FakeTCGdexClient()
    private let reader: TechCardReader
    private let hoppip = MatchupAdviceFacts.TechCandidate(
        name: "Hoppip", listsPlaying: 3, listCount: 10, reference: PrintingReference(setCode: "PAL", number: "1")
    )
    private let iono = MatchupAdviceFacts.TechCandidate(
        name: "Iono", listsPlaying: 4, listCount: 10, reference: PrintingReference(setCode: "PAL", number: "185")
    )

    init() throws {
        container = try StoreFactory.makeContainer(at: .inMemory)
        let context = ModelContext(container)
        let set = CatalogSet(setID: "sv02", name: "Paldea Evolved")
        set.ptcglCode = "PAL"
        context.insert(set)
        context.insert(CatalogCard(cardID: "sv02-001", setID: "sv02", localID: "001", name: "Hoppip", sortIndex: 0))
        context.insert(CatalogCard(cardID: "sv02-185", setID: "sv02", localID: "185", name: "Iono", sortIndex: 1))
        try context.save()
        reader = TechCardReader(
            modelContainer: container, resolver: CardResolver(modelContainer: container),
            cardDetails: CardDetailsLoader(modelContainer: container, client: client)
        )
    }

    @Test func loadsPrintedEffectsAndAttackConditionsOnce() async throws {
        let cards = try await reader.withCardText([iono, hoppip], format: .expanded)
        #expect(cards.map(\.name) == ["Iono", "Hoppip"])
        #expect(cards.first?.evidence?.cardID == "sv02-185")
        #expect(cards.first?.evidence?.text.contains("Each player shuffles") == true)
        #expect(cards.last?.evidence?.text.contains("Splashing Dodge (Grass): 10") == true)
        #expect(cards.last?.evidence?.text.contains("Flip a coin") == true)
        _ = try await reader.withCardText([iono, hoppip], format: .expanded)
        #expect(client.requests.value.sorted() == ["card-sv02-001", "card-sv02-185"])
    }

    @Test func rejectsMissingReferencesNameFallbacksAndDifferentNames() async throws {
        var noPrinting = iono
        noPrinting.reference = nil
        var wrongPrinting = hoppip
        wrongPrinting.reference = iono.reference
        var unknown = iono
        unknown.reference = PrintingReference(setCode: "PAL", number: "999")
        let mismatch = MatchupAdviceFacts.TechCandidate(name: "Unknown", listsPlaying: 3, listCount: 10, reference: hoppip.reference)
        let cards = try await reader.withCardText([noPrinting, wrongPrinting, unknown, mismatch], format: .standard)
        #expect(cards.isEmpty)
        #expect(client.requests.value.isEmpty)
    }

    @Test func anExactMatchCannotLendItsTextToAnotherPrintingOfTheSameName() async throws {
        var other = hoppip
        other.reference = PrintingReference(setCode: "PAL", number: "999")
        let cards = try await reader.withCardText([hoppip, other], format: .expanded)
        #expect(cards.map(\.reference) == [hoppip.reference])
    }

    @Test func partialFailureKeepsCachedAbilityAndSkipsMissingText() async throws {
        let context = ModelContext(container)
        let card = try #require(try context.fetch(FetchDescriptor<CatalogCard>()).first { $0.cardID == "sv02-001" })
        card.abilities = [CardAbility(name: "Test", effect: "Once during your turn, draw a card.")]
        card.detailsFetchedAt = .distantPast
        try context.save()
        client.failing.value = ["card-sv02-001", "card-sv02-185"]

        let cards = try await reader.withCardText([iono, hoppip], format: .standard)
        #expect(cards.map(\.name) == ["Hoppip"])
        #expect(cards.first?.evidence?.text == "Ability Test: Once during your turn, draw a card.")
    }
}
