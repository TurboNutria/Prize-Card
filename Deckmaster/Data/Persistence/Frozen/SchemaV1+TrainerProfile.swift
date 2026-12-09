import Foundation
import SwiftData

extension SchemaV1 {
    /// Frozen: the profile as V1 to V7 stored it, for migrating to V8. Never
    /// edit; the live model is `SchemaV8.TrainerProfile`.
    @Model nonisolated final class TrainerProfile {
        var name: String = ""
        var avatarCardID: String?
        @Attribute(.externalStorage) var avatarPhoto: Data?
        var createdAt: Date = Date.now

        init(name: String) {
            self.name = name
        }
    }
}
