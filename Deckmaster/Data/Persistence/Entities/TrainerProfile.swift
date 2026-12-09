import Foundation
import SwiftData

extension SchemaV8 {
    /// There is one profile. If iCloud brings a second, the oldest one wins.
    @Model nonisolated final class TrainerProfile {
        var name: String = ""
        /// A card from the catalog used as avatar, or nil when a photo is used.
        var avatarCardID: String?
        @Attribute(.externalStorage) var avatarPhoto: Data?
        var createdAt: Date = Date.now
        /// The Play! Pokémon Player ID, digits only. Nil when not given.
        var playerID: String?
        /// The `Deck.uuid` the passport shows. Nil when none was chosen, and
        /// left pointing at nothing when that deck is deleted.
        var signatureDeckID: UUID?

        init(name: String) {
            self.name = name
        }
    }
}
