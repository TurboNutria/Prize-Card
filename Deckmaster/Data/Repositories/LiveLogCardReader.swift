import Foundation
import OSLog
import SwiftData

/// Matches the card names in a Live log to the catalog.
///
/// A log in another language is matched through TCGdex's list of names in
/// that language: the name gives TCGdex ids, and the ids give the catalog's
/// English name. The list is about 2 MB, so it is kept on disk for a week
/// and only downloaded once a log in that language is opened.
actor LiveLogCardReader: ModelActor, LiveLogCardReading {
    private enum Constants {
        static let cacheFolder = "LiveLogNames"
        static let fileExtension = "json"
        static let maxAge: TimeInterval = .days(7)
    }

    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor
    private let client: any LocalizedCardNamesFetching
    private let folder: URL
    private let now: @Sendable () -> Date
    /// Normalized name in that language → TCGdex ids.
    private var indexes: [LiveLogLanguage: [String: [String]]] = [:]

    init(
        modelContainer: ModelContainer,
        client: any LocalizedCardNamesFetching = TCGdexLocalizedClient(),
        folder: URL = .cachesDirectory.appending(path: Constants.cacheFolder),
        now: @escaping @Sendable () -> Date = { .now }
    ) {
        self.modelContainer = modelContainer
        self.modelExecutor = QueueModelExecutor(modelContainer: modelContainer, label: String(describing: Self.self))
        self.client = client
        self.folder = folder
        self.now = now
    }

    func englishNames(for names: [String], language: LiveLogLanguage) async throws -> [String: String] {
        guard language != .english else {
            return Dictionary(names.map { ($0, $0) }, uniquingKeysWith: { first, _ in first })
        }
        let index = try await index(for: language)
        let idsByName = Dictionary(
            names.map { ($0, index[NameNormalizer.normalize($0)] ?? []) },
            uniquingKeysWith: { first, _ in first }
        )
        let ids = Array(Set(idsByName.values.flatMap { $0 }))
        guard !ids.isEmpty else { return [:] }
        let cards = try modelContext.fetch(FetchDescriptor<CatalogCard>(predicate: #Predicate { ids.contains($0.cardID) }))
        let englishByID = Dictionary(cards.map { ($0.cardID, $0.name) }, uniquingKeysWith: { first, _ in first })
        return idsByName.compactMapValues { ids in
            // The most common English name: a reprint can be named a little differently.
            let counts = Dictionary(ids.compactMap { englishByID[$0] }.map { ($0, 1) }, uniquingKeysWith: +)
            return counts.max { $0.value == $1.value ? $0.key > $1.key : $0.value < $1.value }?.key
        }
    }

    func art(forCardIDs cardIDs: [String]) throws -> [String: URL] {
        guard !cardIDs.isEmpty else { return [:] }
        let cards = try modelContext.fetch(FetchDescriptor<CatalogCard>(predicate: #Predicate { cardIDs.contains($0.cardID) }))
        return Dictionary(
            cards.compactMap { card in card.imageBaseURL.map { (card.normalizedName, $0) } },
            uniquingKeysWith: { first, _ in first }
        )
    }

    // MARK: Index

    private func index(for language: LiveLogLanguage) async throws -> [String: [String]] {
        if let index = indexes[language] { return index }
        let file = folder.appending(path: language.rawValue).appendingPathExtension(Constants.fileExtension)
        let saved = savedIndex(at: file)
        if let saved, !saved.isStale {
            indexes[language] = saved.index
            return saved.index
        }
        do {
            let cards = try await client.cardNames(language: language)
            let index = Dictionary(grouping: cards, by: { NameNormalizer.normalize($0.name) }).mapValues { $0.map(\.id) }
            indexes[language] = index
            save(index, to: file)
            return index
        } catch {
            // An old list still names nearly every card; offline, it's better than none.
            guard let saved else { throw error }
            Logger.data.error("Kept the old \(language.rawValue, privacy: .public) card names: \(error.localizedDescription, privacy: .public)")
            indexes[language] = saved.index
            return saved.index
        }
    }

    private func savedIndex(at file: URL) -> (index: [String: [String]], isStale: Bool)? {
        guard let data = try? Data(contentsOf: file),
              let index = try? JSONDecoder().decode([String: [String]].self, from: data)
        else { return nil }
        let modified = (try? file.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
        return (index, now().timeIntervalSince(modified) > Constants.maxAge)
    }

    private func save(_ index: [String: [String]], to file: URL) {
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try JSONEncoder().encode(index).write(to: file, options: .atomic)
        } catch {
            Logger.data.error("Couldn't keep the card names: \(error.localizedDescription, privacy: .public)")
        }
    }
}
