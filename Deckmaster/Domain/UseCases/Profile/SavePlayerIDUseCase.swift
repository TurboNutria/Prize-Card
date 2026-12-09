/// Saves what was typed as the Player ID, digits only; nothing clears it.
struct SavePlayerIDUseCase {
    private let profiles: any ProfileRepository

    init(profiles: any ProfileRepository) {
        self.profiles = profiles
    }

    /// Returns what was saved, so the field can show it.
    @discardableResult
    func execute(_ text: String) throws -> String? {
        let playerID = PlayerIDFormat.normalized(text)
        try profiles.savePlayerID(playerID)
        return playerID
    }
}
