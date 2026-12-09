import Foundation
import Observation

/// Edits the profile in place: every change is saved as it happens, as in Settings.
@Observable
final class ProfileViewModel {
    var name: String
    /// As typed; saved as digits when the field is left.
    var playerID: String
    private(set) var avatar: TrainerAvatar
    private(set) var signatureDeckID: UUID?
    private(set) var isProcessingPhoto = false
    private(set) var saveError: LocalizedStringResource?

    private let saveProfile: SaveProfileUseCase
    private let prepareAvatarPhoto: PrepareAvatarPhotoUseCase
    private let savePlayerID: SavePlayerIDUseCase
    private let setSignatureDeck: SetSignatureDeckUseCase
    private var savedName: String

    init(
        saveProfile: SaveProfileUseCase,
        prepareAvatarPhoto: PrepareAvatarPhotoUseCase = PrepareAvatarPhotoUseCase(),
        savePlayerID: SavePlayerIDUseCase,
        setSignatureDeck: SetSignatureDeckUseCase,
        name: String,
        avatar: TrainerAvatar,
        playerID: String? = nil,
        signatureDeckID: UUID? = nil
    ) {
        self.saveProfile = saveProfile
        self.prepareAvatarPhoto = prepareAvatarPhoto
        self.savePlayerID = savePlayerID
        self.setSignatureDeck = setSignatureDeck
        self.name = name
        self.savedName = name
        self.avatar = avatar
        self.playerID = playerID ?? ""
        self.signatureDeckID = signatureDeckID
    }

    convenience init(dependencies: AppDependencies, profile: TrainerProfile?) {
        self.init(
            saveProfile: SaveProfileUseCase(profiles: dependencies.profiles),
            savePlayerID: SavePlayerIDUseCase(profiles: dependencies.profiles),
            setSignatureDeck: SetSignatureDeckUseCase(profiles: dependencies.profiles),
            name: profile?.name ?? "",
            avatar: profile?.avatar ?? .none,
            playerID: profile?.playerID,
            signatureDeckID: profile?.signatureDeckID
        )
    }

    /// An empty name is not saved; the field goes back to the last one.
    func commitName() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            name = savedName
            return
        }
        name = trimmed
        guard trimmed != savedName else { return }
        if save(name: trimmed, avatar: avatar) {
            savedName = trimmed
        }
    }

    /// Keeps only the digits; an empty field clears the ID.
    func commitPlayerID() {
        do {
            playerID = try savePlayerID.execute(playerID) ?? ""
            saveError = nil
        } catch {
            saveError = userMessage(for: error)
        }
    }

    /// `nil` shows no deck.
    func chooseSignatureDeck(id: UUID?) {
        do {
            try setSignatureDeck.execute(deckID: id)
            signatureDeckID = id
            saveError = nil
        } catch {
            saveError = userMessage(for: error)
        }
    }

    /// `nil` removes the avatar.
    func setPhoto(_ data: Data?) async {
        guard let data else {
            setAvatar(.none)
            return
        }
        isProcessingPhoto = true
        defer { isProcessingPhoto = false }
        guard let prepared = await prepareAvatarPhoto.execute(data) else {
            saveError = .profilePhotoUnusableMessage
            return
        }
        setAvatar(.photo(prepared))
    }

    func chooseCard(id: String) {
        setAvatar(.card(id: id))
    }

    private func setAvatar(_ newAvatar: TrainerAvatar) {
        if save(name: savedName, avatar: newAvatar) {
            avatar = newAvatar
        }
    }

    private func save(name: String, avatar: TrainerAvatar) -> Bool {
        do {
            try saveProfile.execute(name: name, avatar: avatar)
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }
}
