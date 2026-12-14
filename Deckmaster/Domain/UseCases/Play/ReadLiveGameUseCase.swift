import Foundation

/// Reads a game pasted from Pokémon TCG Live: what the Log match sheet
/// fills in, and the text to store, without either player's name.
struct ReadLiveGameUseCase {
    struct LiveGame {
        let log: LiveGameLog
        let storedText: String
    }

    func execute(_ text: String) throws -> LiveGame {
        let log = try LiveLogParser.parse(text)
        return LiveGame(log: log, storedText: try LiveLogParser.anonymized(text))
    }
}

extension ReadLiveGameUseCase {
    /// A stored log, read again for showing.
    func stored(_ text: String) throws -> LiveGameLog {
        try LiveLogParser.parse(text)
    }
}
