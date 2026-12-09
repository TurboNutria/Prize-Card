import Foundation
import SwiftData

/// Reads for the watch on a context of its own: it walks every deck's
/// matches after each burst of saves, and would otherwise hold up the main thread.
actor SwiftDataWatchReader: ModelActor, WatchReading {
    private enum Constants {
        /// Matches read to find recent opponents, as for Siri, and to tell
        /// the watch which of its matches are saved.
        static let recentMatchWindow = 50
    }

    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelExecutor = QueueModelExecutor(modelContainer: modelContainer, label: String(describing: Self.self))
    }

    func snapshotSource() throws -> WatchSnapshotSource {
        let decks = try modelContext.fetch(FetchDescriptor<Deck>(predicate: #Predicate { !$0.isArchived }))
        let tournaments = try modelContext.fetch(FetchDescriptor<Tournament>(predicate: #Predicate { !$0.isFinished }))
        let sessions = try modelContext.fetch(FetchDescriptor<TestingSession>(predicate: #Predicate { !$0.isFinished }))
        let cached = try modelContext.fetch(FetchDescriptor<CachedArchetype>())
        let custom = try modelContext.fetch(FetchDescriptor<CustomArchetype>()).map(\.choice)
        return WatchSnapshotSource(
            decks: decks.map { deck in
                WatchDeckSource(
                    id: deck.uuid,
                    name: deck.name,
                    format: deck.format,
                    isFavorite: deck.isFavorite,
                    lastPlayedAt: deck.lastPlayedAt,
                    heroCardID: deck.heroCardID,
                    matches: deck.matches.map(\.summary)
                )
            },
            events: tournaments.map { tournament in
                let rounds = tournament.matches ?? []
                return WatchEventSource(
                    id: tournament.uuid,
                    kind: .tournament,
                    name: tournament.name,
                    date: tournament.date,
                    deckID: tournament.deckID,
                    results: rounds.map(\.result),
                    roundNumbers: rounds.map(\.round)
                )
            } + sessions.map { session in
                WatchEventSource(
                    id: session.uuid,
                    kind: .testing,
                    name: session.name,
                    date: session.date,
                    deckID: session.deckID,
                    results: (session.matches ?? []).map(\.result),
                    roundNumbers: []
                )
            },
            recentOpponents: try recentOpponents(known: custom + cached.map { $0.choice(in: .standard) }),
            customArchetypes: custom,
            limitlessArchetypes: Dictionary(uniqueKeysWithValues: GameFormat.allCases.map { format in
                (format, cached.map { $0.choice(in: format) })
            }),
            recentMatchIDs: try recentMatchIDs()
        )
    }

    /// By when they were saved, so a match logged now for last week still shows.
    private func recentMatchIDs() throws -> [UUID] {
        var descriptor = FetchDescriptor<Match>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        descriptor.fetchLimit = Constants.recentMatchWindow
        descriptor.propertiesToFetch = [\.uuid]
        return try modelContext.fetch(descriptor).map(\.uuid)
    }

    func imageBaseURLs(cardIDs: Set<String>) throws -> [String: URL] {
        let ids = Array(cardIDs)
        var descriptor = FetchDescriptor<CatalogCard>(predicate: #Predicate { ids.contains($0.cardID) })
        descriptor.propertiesToFetch = [\.cardID, \.imageBaseURL]
        let cards = try modelContext.fetch(descriptor)
        return Dictionary(cards.compactMap { card in card.imageBaseURL.map { (card.cardID, $0) } }, uniquingKeysWith: { first, _ in first })
    }

    nonisolated func changes() -> AsyncStream<Void> {
        StoreSaves.changes()
    }

    /// Newest first, each once. An archetype no longer known keeps the name the match copied.
    private func recentOpponents(known: [ArchetypeChoice]) throws -> [ArchetypeChoice] {
        var recent = FetchDescriptor<Match>(
            predicate: #Predicate { $0.opponentArchetypeID != nil },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        recent.fetchLimit = Constants.recentMatchWindow
        let byID = Dictionary(known.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var seen: Set<String> = []
        return try modelContext.fetch(recent).compactMap { match in
            guard let id = match.opponentArchetypeID, seen.insert(id).inserted else { return nil }
            return byID[id] ?? match.opponentArchetypeName.map { ArchetypeChoice(id: id, name: $0) }
        }
    }
}
