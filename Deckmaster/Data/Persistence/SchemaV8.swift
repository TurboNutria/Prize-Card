import SwiftData

/// The trainer passport. `TrainerProfile` gains the Player ID and the
/// signature deck, so it moves here and SchemaV1 keeps a frozen copy; the
/// stage from V7 is lightweight.
nonisolated enum SchemaV8: VersionedSchema {
    static let versionIdentifier = Schema.Version(8, 0, 0)

    static var models: [any PersistentModel.Type] {
        catalogModels + userDataModels
    }

    static let catalogModels = SchemaV7.catalogModels

    static let userDataModels: [any PersistentModel.Type] = [
        TrainerProfile.self, SchemaV1.OwnedCard.self, SchemaV7.Deck.self, SchemaV7.DeckVersion.self,
        SchemaV7.DeckCard.self, SchemaV2.CustomArchetype.self, SchemaV7.Match.self, SchemaV7.Tournament.self,
        SchemaV7.TestingSession.self, SchemaV6.Binder.self, SchemaV6.BinderCard.self,
    ]
}
