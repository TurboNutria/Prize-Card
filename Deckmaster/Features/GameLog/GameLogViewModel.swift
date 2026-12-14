import Foundation
import Observation
import OSLog

/// One game imported from Live, read back from its stored log.
@Observable
final class GameLogViewModel {
    let logID: UUID
    private(set) var log: LiveGameLog?
    private(set) var isUnreadable = false
    /// Filled once the cards are matched; until then rows show placeholders.
    private(set) var art: [String: LiveCardArt] = [:]

    private let readLiveGame: ReadLiveGameUseCase
    private let resolveArt: ResolveLiveLogArtUseCase

    init(logID: UUID, readLiveGame: ReadLiveGameUseCase = ReadLiveGameUseCase(), resolveArt: ResolveLiveLogArtUseCase) {
        self.logID = logID
        self.readLiveGame = readLiveGame
        self.resolveArt = resolveArt
    }

    convenience init(logID: UUID, dependencies: AppDependencies) {
        self.init(logID: logID, resolveArt: ResolveLiveLogArtUseCase(reader: dependencies.liveLogCards, resolver: dependencies.resolver))
    }

    /// The deck's own printings are shown for the trainer's cards.
    func load(text: String, deckCardIDs: [String], format: GameFormat) async {
        guard let log = try? readLiveGame.stored(text) else {
            isUnreadable = true
            return
        }
        self.log = log
        isUnreadable = false
        let names = log.cardsSeen(of: .you) + log.cardsSeen(of: .opponent)
        do {
            art = try await resolveArt.execute(names: names, language: log.language, deckCardIDs: deckCardIDs, format: format)
        } catch {
            // The log reads fine without art; offline, a Spanish log can't be matched yet.
            Logger.data.error("Couldn't match a Live log's cards: \(error.localizedDescription, privacy: .public)")
        }
    }

    var opponentCards: [String] {
        log?.cardsSeen(of: .opponent) ?? []
    }
}
