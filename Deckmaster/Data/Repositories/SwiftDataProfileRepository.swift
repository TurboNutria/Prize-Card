import Foundation
import SwiftData

final class SwiftDataProfileRepository: ProfileRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func saveProfile(name: String, avatar: TrainerAvatar) throws {
        let profiles = try oldestFirst()
        let profile = profiles.first ?? TrainerProfile(name: name)
        if profiles.isEmpty {
            context.insert(profile)
        }
        for duplicate in profiles.dropFirst() {
            context.delete(duplicate)
        }
        profile.name = name
        profile.avatarPhoto = avatar.photo
        profile.avatarCardID = avatar.cardID
        try context.save()
    }

    func createProfileIfMissing(name: String, avatar: TrainerAvatar) throws {
        guard try context.fetchCount(FetchDescriptor<TrainerProfile>()) == 0 else { return }
        try saveProfile(name: name, avatar: avatar)
    }

    func savePlayerID(_ playerID: String?) throws {
        guard let profile = try oldestFirst().first, profile.playerID != playerID else { return }
        profile.playerID = playerID
        try context.save()
    }

    func saveSignatureDeck(id: UUID?) throws {
        guard let profile = try oldestFirst().first, profile.signatureDeckID != id else { return }
        profile.signatureDeckID = id
        try context.save()
    }

    func mergeDuplicates() throws {
        let duplicates = try oldestFirst().dropFirst()
        guard !duplicates.isEmpty else { return }
        for duplicate in duplicates {
            context.delete(duplicate)
        }
        try context.save()
    }

    private func oldestFirst() throws -> [TrainerProfile] {
        try context.fetch(FetchDescriptor<TrainerProfile>(sortBy: [SortDescriptor(\.createdAt)]))
    }
}
