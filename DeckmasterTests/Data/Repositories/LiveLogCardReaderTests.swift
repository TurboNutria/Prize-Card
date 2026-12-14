import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct LiveLogCardReaderTests {
    private nonisolated final class FakeNames: LocalizedCardNamesFetching {
        let requests = LockedBox<Int>(0)
        let cards: [TCGdexCardBrief]

        init(_ cards: [(id: String, name: String)]) {
            self.cards = cards.map { TCGdexCardBrief(id: $0.id, localId: "", name: $0.name, image: nil) }
        }

        func cardNames(language: LiveLogLanguage) async throws -> [TCGdexCardBrief] {
            requests.update { $0 += 1 }
            return cards
        }
    }

    private let container: ModelContainer
    private let folder = URL.temporaryDirectory.appending(path: "LiveLogCardReaderTests-\(UUID().uuidString)")
    private let names = FakeNames([
        ("me01-077", "Mega-Lucario ex"),
        ("me01-114", "Órdenes de Jefes"),
        ("sv02-172", "Órdenes de Jefes"),
        ("mee-016", "Energía Metálica Básica"),
    ])

    init() throws {
        container = try StoreFactory.makeContainer(at: .inMemory)
        let context = ModelContext(container)
        for (setID, year) in [("me01", 2025), ("mee", 2025), ("sv02", 2023)] {
            let set = CatalogSet(setID: setID, name: setID)
            set.isStandardLegal = true
            set.releaseDate = DateComponents(calendar: .init(identifier: .gregorian), year: year, month: 1, day: 1).date
            context.insert(set)
        }
        for (id, name) in [("me01-077", "Mega Lucario ex"), ("me01-114", "Boss's Orders"), ("sv02-172", "Boss's Orders"), ("mee-016", "Basic Metal Energy")] {
            let card = CatalogCard(cardID: id, setID: String(id.prefix { $0 != "-" }), localID: String(id.split(separator: "-").last!), name: name, sortIndex: 0)
            card.imageBaseURL = URL(string: "https://assets.tcgdex.net/en/\(id)")
            context.insert(card)
        }
        try context.save()
    }

    private func useCase(reader: LiveLogCardReader) -> ResolveLiveLogArtUseCase {
        ResolveLiveLogArtUseCase(reader: reader, resolver: CardResolver(modelContainer: container, now: { Date(timeIntervalSince1970: 1_800_000_000) }))
    }

    @Test func spanishNamesFindTheCatalogsCardsAndTheDecksOwnPrinting() async throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        let reader = LiveLogCardReader(modelContainer: container, client: names, folder: folder)

        let art = try await useCase(reader: reader).execute(
            names: ["Mega-Lucario ex", "Órdenes de Jefes", "Energía Metálica Básica", "Carta inventada"],
            language: .spanish,
            deckCardIDs: ["sv02-172"],
            format: .standard
        )

        #expect(art["Mega-Lucario ex"] == LiveCardArt(englishName: "Mega Lucario ex", imageBaseURL: URL(string: "https://assets.tcgdex.net/en/me01-077")))
        #expect(art["Órdenes de Jefes"]?.imageBaseURL == URL(string: "https://assets.tcgdex.net/en/sv02-172"), "The deck's own printing")
        #expect(art["Energía Metálica Básica"]?.englishName == "Basic Metal Energy")
        #expect(art["Carta inventada"] == nil)
    }

    @Test func englishNamesNeedNoDownload() async throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        let reader = LiveLogCardReader(modelContainer: container, client: names, folder: folder)

        let art = try await useCase(reader: reader).execute(names: ["Boss's Orders"], language: .english, deckCardIDs: [], format: .standard)

        #expect(art["Boss's Orders"]?.imageBaseURL == URL(string: "https://assets.tcgdex.net/en/me01-114"), "The newest printing")
        #expect(names.requests.value == 0)
    }

    @Test func theNamesAreDownloadedOnceAWeek() async throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        let now = LockedBox(Date.now)
        let first = LiveLogCardReader(modelContainer: container, client: names, folder: folder, now: { now.value })
        _ = try await first.englishNames(for: ["Mega-Lucario ex"], language: .spanish)
        _ = try await first.englishNames(for: ["Órdenes de Jefes"], language: .spanish)
        #expect(names.requests.value == 1)

        let later = LiveLogCardReader(modelContainer: container, client: names, folder: folder, now: { now.value })
        #expect(try await later.englishNames(for: ["Mega-Lucario ex"], language: .spanish) == ["Mega-Lucario ex": "Mega Lucario ex"])
        #expect(names.requests.value == 1, "Read from disk")

        now.update { $0 = $0.addingTimeInterval(.days(8)) }
        let nextWeek = LiveLogCardReader(modelContainer: container, client: names, folder: folder, now: { now.value })
        _ = try await nextWeek.englishNames(for: ["Mega-Lucario ex"], language: .spanish)
        #expect(names.requests.value == 2)
    }
}
