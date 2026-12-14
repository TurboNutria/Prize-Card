import Foundation

/// A `.deckmaster` file: everything that syncs, and nothing the catalog
/// can download again. Fields only ever get added; `formatVersion` goes up
/// when an older app couldn't read the file correctly.
nonisolated struct BackupFile: Codable, Sendable, Equatable {
    static let currentFormatVersion = 1
    static let formatName = "deckmaster-backup"

    var format = Self.formatName
    var formatVersion = Self.currentFormatVersion
    var exportedAt: Date
    var profile: BackupProfile?
    var ownedCards: [BackupOwnedCard]
    var customArchetypes: [BackupCustomArchetype]
    var decks: [BackupDeck]
    var tournaments: [BackupTournament]
    var testingSessions: [BackupTestingSession]
    var matches: [BackupMatch]
    /// Added after format 1 shipped: nil in older files.
    var binders: [BackupBinder]?
    /// Added after format 1 shipped: nil in older files.
    var gameLogs: [BackupGameLog]?
}

nonisolated struct BackupGameLog: Codable, Sendable, Equatable {
    var uuid: UUID
    var matchID: UUID
    var text: String
    var createdAt: Date
}

nonisolated struct BackupProfile: Codable, Sendable, Equatable {
    var name: String
    var avatarCardID: String?
    /// The photo's bytes; base64 in the JSON.
    var avatarPhoto: Data?
    var createdAt: Date
    /// Added after format 1 shipped: nil in older files.
    var playerID: String?
    var signatureDeckID: UUID?
}

nonisolated struct BackupOwnedCard: Codable, Sendable, Equatable {
    var cardID: String
    var variant: String
    var quantity: Int
    var isFeatured: Bool
    var setID: String
    var name: String
    var functionalKey: String?
    var addedAt: Date
}

nonisolated struct BackupBinder: Codable, Sendable, Equatable {
    var uuid: UUID
    var name: String
    var coverCardIDs: [String]
    var sortOrder: Int
    var createdAt: Date
    var updatedAt: Date
    var cards: [BackupBinderCard]
}

nonisolated struct BackupBinderCard: Codable, Sendable, Equatable {
    var cardID: String
    var name: String
    var setID: String
    var position: Int
    var addedAt: Date
}

nonisolated struct BackupCustomArchetype: Codable, Sendable, Equatable {
    var archetypeID: String
    var name: String
    var iconCardID: String?
    var createdAt: Date
}

nonisolated struct BackupDeck: Codable, Sendable, Equatable {
    var uuid: UUID
    var name: String
    var format: String
    var archetypeID: String?
    var heroCardID: String?
    var backgroundCardID: String?
    var createdAt: Date
    var updatedAt: Date
    var lastPlayedAt: Date?
    var isArchived: Bool
    /// Added after format 1 shipped: nil in older files.
    var isFavorite: Bool?
    var versions: [BackupDeckVersion]
}

nonisolated struct BackupDeckVersion: Codable, Sendable, Equatable {
    var number: Int
    var createdAt: Date
    var cards: [BackupDeckCard]
}

nonisolated struct BackupDeckCard: Codable, Sendable, Equatable {
    var cardID: String
    var name: String
    var functionalKey: String?
    var section: String?
    var count: Int
    var position: Int
}

/// A deck version is named by its deck and number: versions have no id of their own.
nonisolated struct BackupVersionReference: Codable, Sendable, Hashable {
    var deckID: UUID
    var number: Int
}

nonisolated struct BackupTournament: Codable, Sendable, Equatable {
    var uuid: UUID
    var name: String
    var date: Date
    var category: String
    var venueName: String?
    var city: String?
    var latitude: Double?
    var longitude: Double?
    var playerCount: Int?
    var placing: Int?
    var notes: String
    var isFinished: Bool
    var createdAt: Date
    var deckID: UUID?
    var deckName: String
    var version: BackupVersionReference?
}

nonisolated struct BackupTestingSession: Codable, Sendable, Equatable {
    var uuid: UUID
    var name: String
    var date: Date
    var notes: String
    var isFinished: Bool
    var createdAt: Date
    var deckID: UUID?
    var deckName: String
}

nonisolated struct BackupMatch: Codable, Sendable, Equatable {
    var uuid: UUID
    var date: Date
    var result: String
    var games: [GameRecord]
    var opponentArchetypeID: String?
    var opponentArchetypeName: String?
    var notes: String
    var createdAt: Date
    var deckID: UUID?
    var deckName: String
    var version: BackupVersionReference?
    var tournamentID: UUID?
    var round: Int?
    var testingSessionID: UUID?
}
