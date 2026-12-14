import SwiftData

/// The schema the app opens. The rest of the app uses the names below;
/// a new schema version only moves them.
typealias CurrentSchema = SchemaV9

typealias CatalogSeries = SchemaV1.CatalogSeries
typealias CatalogSet = SchemaV1.CatalogSet
typealias CatalogCard = SchemaV1.CatalogCard
typealias CachedArchetype = SchemaV3.CachedArchetype
typealias CachedDeckList = SchemaV5.CachedDeckList
typealias TrainerProfile = SchemaV8.TrainerProfile
typealias OwnedCard = SchemaV1.OwnedCard
typealias Deck = SchemaV7.Deck
typealias DeckVersion = SchemaV7.DeckVersion
typealias DeckCard = SchemaV7.DeckCard
typealias CustomArchetype = SchemaV2.CustomArchetype
typealias Match = SchemaV7.Match
typealias Tournament = SchemaV7.Tournament
typealias TestingSession = SchemaV7.TestingSession
typealias GameLog = SchemaV9.GameLog
typealias Binder = SchemaV6.Binder
typealias BinderCard = SchemaV6.BinderCard
