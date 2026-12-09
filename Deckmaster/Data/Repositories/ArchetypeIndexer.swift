import Foundation
import SwiftData

/// Builds the archetype cache from Limitless without an API key: the full
/// archetype list needs one, but every player in a tournament's standings
/// carries their deck's archetype.
///
/// It reads the standings of the busiest recent tournaments in each format
/// and counts players per archetype. An archetype that stops showing up keeps
/// its row with a count of zero, so old matches still find their name.
///
/// The same standings carry every player's list, so the best placed ones are
/// kept as community lists without any extra request.
actor ArchetypeIndexer: ModelActor {
    nonisolated enum Constants {
        static let tournamentsListed = 50
        /// About 14 requests a refresh, well inside 50 every 5 minutes.
        static let standingsRead: [GameFormat: Int] = [.standard: 8, .expanded: 4]
        /// Limitless files decks it couldn't place under this id.
        static let unplacedDeckID = "other"
        static let maxConcurrentRequests = 3
    }

    private struct Sighting {
        var name: String
        var icons: [String]
        var players = 0
    }

    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor
    private let client: any LimitlessFetching
    private let now: @Sendable () -> Date

    init(modelContainer: ModelContainer, client: any LimitlessFetching, now: @escaping @Sendable () -> Date = { .now }) {
        self.modelContainer = modelContainer
        self.modelExecutor = QueueModelExecutor(modelContainer: modelContainer, label: String(describing: Self.self))
        self.client = client
        self.now = now
    }

    func indexArchetypes() async throws {
        let client = client
        var seen: [GameFormat: [String: Sighting]] = [:]
        var drafts: [CommunityDeckListDraft] = []
        for format in GameFormat.allCases {
            let listed = try await client.tournaments(format: format, limit: Constants.tournamentsListed)
            let busiest = listed
                .sorted { ($0.players ?? 0) > ($1.players ?? 0) }
                .prefix(Constants.standingsRead[format] ?? 0)
            var sightings: [String: Sighting] = [:]
            try await forEachConcurrently(Array(busiest), limit: Constants.maxConcurrentRequests) { tournament in
                (tournament, try await client.standings(tournamentID: tournament.id))
            } handle: { tournament, standings in
                for standing in standings {
                    guard let deck = standing.deck, deck.id != Constants.unplacedDeckID else { continue }
                    sightings[deck.id, default: Sighting(name: deck.name, icons: deck.icons ?? [])].players += 1
                    if let draft = Self.draft(of: standing, deck: deck, in: tournament, format: format) {
                        drafts.append(draft)
                    }
                }
            }
            seen[format] = sightings
        }
        // Nothing read at all means the API changed or failed quietly; keep the cache as it is.
        guard seen.values.contains(where: { !$0.isEmpty }) else { return }
        try store(seen)
        try store(CommunityListSelection.pick(drafts))
    }

    /// Only finished tournaments have placings, and only submitted lists count.
    private static func draft(
        of standing: LimitlessStanding,
        deck: LimitlessDeck,
        in tournament: LimitlessTournament,
        format: GameFormat
    ) -> CommunityDeckListDraft? {
        guard let placing = standing.placing, let decklist = standing.decklist,
              let date = date(from: tournament.date)
        else { return nil }
        return CommunityDeckListDraft(
            archetypeID: deck.id,
            format: format,
            tournamentID: tournament.id,
            tournamentName: tournament.name,
            tournamentDate: date,
            playerCount: tournament.players,
            placing: placing,
            record: standing.record.map { WinLossRecord(wins: $0.wins, losses: $0.losses, ties: $0.ties) } ?? WinLossRecord(),
            list: decklist.deckList
        )
    }

    private static func date(from text: String) -> Date? {
        (try? Date(text, strategy: Date.ISO8601FormatStyle(includingFractionalSeconds: true)))
            ?? (try? Date(text, strategy: .iso8601))
    }

    private func store(_ seen: [GameFormat: [String: Sighting]]) throws {
        let date = now()
        var cached = Dictionary(
            try modelContext.fetch(FetchDescriptor<CachedArchetype>()).map { ($0.archetypeID, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        for archetype in cached.values {
            archetype.standardPlayerCount = 0
            archetype.expandedPlayerCount = 0
        }
        for format in GameFormat.allCases {
            for (id, sighting) in seen[format] ?? [:] {
                let archetype = cached[id] ?? {
                    let new = CachedArchetype(archetypeID: id, name: sighting.name)
                    modelContext.insert(new)
                    cached[id] = new
                    return new
                }()
                archetype.name = sighting.name
                archetype.icons = sighting.icons
                archetype.updatedAt = date
                switch format {
                case .standard: archetype.standardPlayerCount = sighting.players
                case .expanded: archetype.expandedPlayerCount = sighting.players
                }
            }
        }
        try modelContext.save()
    }

    /// Lists are a cache: a refresh that kept any replaces them all. One that
    /// kept none (every tournament still running, say) leaves the old ones.
    private func store(_ lists: [CommunityDeckListDraft]) throws {
        guard !lists.isEmpty else { return }
        let date = now()
        try modelContext.delete(model: CachedDeckList.self)
        for list in lists {
            modelContext.insert(CachedDeckList(draft: list, updatedAt: date))
        }
        try modelContext.save()
    }
}

extension ArchetypeIndexer: ArchetypeIndexing {}
