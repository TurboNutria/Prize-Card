import SwiftData

/// Games imported from Pokémon TCG Live. `GameLog` is new and nothing else
/// changes, so the stage from V8 is lightweight.
nonisolated enum SchemaV9: VersionedSchema {
    static let versionIdentifier = Schema.Version(9, 0, 0)

    static var models: [any PersistentModel.Type] {
        catalogModels + userDataModels
    }

    static let catalogModels = SchemaV8.catalogModels

    static let userDataModels: [any PersistentModel.Type] = SchemaV8.userDataModels + [GameLog.self]
}
