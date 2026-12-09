import Foundation

/// The deck the trainer page and the passport show as theirs.
struct SetSignatureDeckUseCase {
    private let profiles: any ProfileRepository

    init(profiles: any ProfileRepository) {
        self.profiles = profiles
    }

    func execute(deckID: UUID?) throws {
        try profiles.saveSignatureDeck(id: deckID)
    }
}
