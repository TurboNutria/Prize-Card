import Foundation
import SwiftData

final class SwiftDataDeckRepository: DeckRepository {
    private enum Constants {
        static let firstVersionNumber = 1
    }

    private let context: ModelContext
    private let now: () -> Date

    init(context: ModelContext, now: @escaping () -> Date = { .now }) {
        self.context = context
        self.now = now
    }

    func createDeck(name: String, format: GameFormat, heroCardID: String?, archetypeID: String?, cards: [DeckEntry]) throws -> UUID {
        let deck = Deck(name: name, format: format)
        deck.heroCardID = heroCardID
        deck.archetypeID = archetypeID
        deck.createdAt = now()
        deck.updatedAt = deck.createdAt
        context.insert(deck)
        addVersion(Constants.firstVersionNumber, with: cards, to: deck)
        try context.save()
        return deck.uuid
    }

    func saveList(
        _ cards: [DeckEntry], deckID: UUID, replacements: [String: String], suggestionBase: [DeckEntry]?
    ) throws -> VersionSaveAction {
        let deck = try deck(deckID)
        let current = deck.currentVersion
        let previous = current?.sortedCards.map(\.listEntry) ?? []
        // Resolution can suspend while the catalog downloads. Never overwrite
        // a newer edit with the list the suggestion was originally shown for.
        if let suggestionBase, VersioningPolicy.printings(suggestionBase) != VersioningPolicy.printings(previous) {
            throw DeckFixError.listChanged
        }
        guard let current else {
            addVersion(Constants.firstVersionNumber, with: cards, to: deck)
            deck.updatedAt = now()
            try context.save()
            return .createVersion(number: Constants.firstVersionNumber)
        }

        let action = VersioningPolicy.action(
            saving: cards,
            over: previous,
            currentNumber: current.number,
            currentMatchCount: current.matchCount,
            isSuggestion: suggestionBase != nil
        )
        switch action {
        case .nothingChanged:
            return action
        case .updateCurrentVersion:
            for card in current.cards ?? [] { context.delete(card) }
            fill(current, with: cards)
        case .createVersion(let number):
            addVersion(number, with: cards, to: deck)
        }
        keepArtwork(of: deck, in: cards, replacements: replacements)
        deck.updatedAt = now()
        try context.save()
        return action
    }

    func updateSettings(_ settings: DeckSettings, deckID: UUID) throws {
        let deck = try deck(deckID)
        deck.name = settings.name
        deck.format = settings.format
        deck.archetypeID = settings.archetypeID
        deck.heroCardID = settings.heroCardID
        deck.backgroundCardID = settings.backgroundCardID
        deck.updatedAt = now()
        try context.save()
    }

    func setArchived(_ isArchived: Bool, deckID: UUID) throws {
        try deck(deckID).isArchived = isArchived
        try context.save()
    }

    func setFavorite(_ isFavorite: Bool, deckID: UUID) throws {
        try deck(deckID).isFavorite = isFavorite
        try context.save()
    }

    func deleteDeck(deckID: UUID) throws {
        context.delete(try deck(deckID))
        try context.save()
    }

    func createArchetype(name: String, iconCardID: String?) throws -> String {
        let archetype = CustomArchetype(name: name)
        archetype.iconCardID = iconCardID
        archetype.createdAt = now()
        context.insert(archetype)
        try context.save()
        return archetype.archetypeID
    }

    func renameArchetype(_ archetypeID: String, to name: String) throws {
        try customArchetype(archetypeID).name = name
        for match in try matches(against: archetypeID) {
            match.opponentArchetypeName = name
        }
        try context.save()
    }

    func mergeArchetype(_ archetypeID: String, into targetID: String) throws {
        guard archetypeID != targetID else { return }
        let source = try customArchetype(archetypeID)
        let targetName = try archetypeName(targetID)
        for deck in try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.archetypeID == archetypeID })) {
            deck.archetypeID = targetID
        }
        for match in try matches(against: archetypeID) {
            match.opponentArchetypeID = targetID
            match.opponentArchetypeName = targetName
        }
        context.delete(source)
        try context.save()
    }

    func deleteArchetype(_ archetypeID: String) throws {
        let archetype = try customArchetype(archetypeID)
        for deck in try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.archetypeID == archetypeID })) {
            deck.archetypeID = nil
        }
        context.delete(archetype)
        try context.save()
    }

    // MARK: Helpers

    private func customArchetype(_ archetypeID: String) throws -> CustomArchetype {
        var descriptor = FetchDescriptor<CustomArchetype>(predicate: #Predicate { $0.archetypeID == archetypeID })
        descriptor.fetchLimit = 1
        guard let archetype = try context.fetch(descriptor).first else { throw DeckRepositoryError.archetypeNotFound }
        return archetype
    }

    /// A custom archetype's name, or a cached Limitless one's.
    private func archetypeName(_ archetypeID: String) throws -> String {
        if let custom = try? customArchetype(archetypeID) { return custom.name }
        var descriptor = FetchDescriptor<CachedArchetype>(predicate: #Predicate { $0.archetypeID == archetypeID })
        descriptor.fetchLimit = 1
        guard let cached = try context.fetch(descriptor).first else { throw DeckRepositoryError.archetypeNotFound }
        return cached.name
    }

    private func matches(against archetypeID: String) throws -> [Match] {
        try context.fetch(FetchDescriptor<Match>(predicate: #Predicate { $0.opponentArchetypeID == archetypeID }))
    }

    func renumberClashingVersions() throws {
        var renumbered = false
        for deck in try context.fetch(FetchDescriptor<Deck>()) {
            // By number, then age: the same order on every device, so they all
            // reach the same numbers and the change syncs without clashing again.
            let versions = (deck.versions ?? []).sorted { ($0.number, $0.createdAt) < ($1.number, $1.createdAt) }
            guard Set(versions.map(\.number)).count < versions.count, let first = versions.first?.number else { continue }
            for (offset, version) in versions.enumerated() where version.number != first + offset {
                version.number = first + offset
                renumbered = true
            }
        }
        // Saving only when something changed keeps the sync watcher from waking itself.
        if renumbered { try context.save() }
    }

    private func deck(_ uuid: UUID) throws -> Deck {
        var descriptor = FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == uuid })
        descriptor.fetchLimit = 1
        guard let deck = try context.fetch(descriptor).first else { throw DeckRepositoryError.deckNotFound }
        return deck
    }

    private func addVersion(_ number: Int, with cards: [DeckEntry], to deck: Deck) {
        let version = DeckVersion(number: number)
        version.createdAt = now()
        context.insert(version)
        version.deck = deck
        fill(version, with: cards)
    }

    private func keepArtwork(of deck: Deck, in cards: [DeckEntry], replacements: [String: String]) {
        let cardIDs = Set(cards.map(\.cardID))
        if let hero = deck.heroCardID, !cardIDs.contains(hero) {
            deck.heroCardID = replacements[hero].flatMap { cardIDs.contains($0) ? $0 : nil } ?? HeroCardSuggestion.pick(from: cards)
        }
        if let background = deck.backgroundCardID, !cardIDs.contains(background) {
            deck.backgroundCardID = replacements[background].flatMap { cardIDs.contains($0) ? $0 : nil }
        }
    }

    /// One row per printing, in list order.
    private func fill(_ version: DeckVersion, with entries: [DeckEntry]) {
        var rows: [String: DeckCard] = [:]
        for entry in entries where entry.count > 0 {
            if let row = rows[entry.cardID] {
                row.count += entry.count
                continue
            }
            let row = DeckCard(cardID: entry.cardID, name: entry.name, count: entry.count, position: rows.count)
            row.functionalKey = entry.functionalKey?.rawValue
            row.section = entry.category
            context.insert(row)
            row.version = version
            rows[entry.cardID] = row
        }
    }
}
