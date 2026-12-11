import Foundation
import Observation

/// The Log match sheet, for a new match or an existing one. Only the result
/// is needed; games, once entered, set it.
@Observable
final class LogMatchViewModel {
    nonisolated enum Constants {
        /// Best of three.
        static let maxGames = 3
    }

    struct GameInput {
        var result: MatchResult?
        var wentFirst: Bool?
    }

    var draft: MatchDraft
    var games: [GameInput]
    private var selectedResult: MatchResult?
    private(set) var saveError: LocalizedStringResource?
    /// Nil for a new match.
    let matchID: UUID?

    private let logMatch: LogMatchUseCase

    init(draft: MatchDraft, matchID: UUID? = nil, logMatch: LogMatchUseCase) {
        self.draft = draft
        self.games = draft.games.map { GameInput(result: $0.result, wentFirst: $0.wentFirst) }
        self.selectedResult = matchID == nil ? nil : draft.result
        self.matchID = matchID
        self.logMatch = logMatch
    }

    /// A new match. When the defaults can't be read, it starts plain rather than failing.
    static func new(
        dependencies: AppDependencies,
        deckID: UUID? = nil,
        tournamentID: UUID? = nil,
        testingSessionID: UUID? = nil,
        now: Date = .now
    ) -> LogMatchViewModel {
        let prepare = PrepareMatchUseCase(play: dependencies.play)
        let draft = (try? prepare.execute(deckID: deckID, tournamentID: tournamentID, testingSessionID: testingSessionID, now: now))
            ?? MatchDraft(date: now, result: .win, deckID: deckID, tournamentID: tournamentID, testingSessionID: testingSessionID)
        return LogMatchViewModel(draft: draft, logMatch: LogMatchUseCase(play: dependencies.play))
    }

    static func edit(_ match: Match, dependencies: AppDependencies) -> LogMatchViewModel {
        LogMatchViewModel(draft: match.draft, matchID: match.uuid, logMatch: LogMatchUseCase(play: dependencies.play))
    }

    var isRound: Bool { draft.tournamentID != nil }
    var isTesting: Bool { draft.testingSessionID != nil }
    private var completedGames: [GameRecord] {
        games.compactMap { game in
            game.result.map { GameRecord($0, wentFirst: game.wentFirst) }
        }
    }

    private var hasIncompleteGames: Bool { games.contains { $0.result == nil } }
    var resultFromGames: MatchResult? { hasIncompleteGames ? nil : MatchResultRule.result(from: completedGames) }
    var gamesScore: WinLossRecord { WinLossRecord(completedGames.map(\.result)) }
    var canAddGame: Bool { games.count < Constants.maxGames }
    var canSave: Bool { result != nil }

    var result: MatchResult? {
        get { games.isEmpty ? selectedResult : resultFromGames }
        set { selectedResult = newValue }
    }

    /// The loser of a game usually chooses to go first in the next, so a new
    /// game guesses from the last result. The first game isn't guessed.
    func addGame() {
        guard canAddGame else { return }
        let wentFirst: Bool? = switch games.last?.result {
        case .loss?: true
        case .win?: false
        case .tie?, nil: nil
        }
        games.append(GameInput(wentFirst: wentFirst))
    }

    func removeGames(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) where games.indices.contains(index) {
            games.remove(at: index)
        }
    }

    func chooseOpponent(_ choice: ArchetypeChoice?) {
        draft.opponentArchetypeID = choice?.id
        draft.opponentArchetypeName = choice?.name
    }

    func chooseDeck(_ deckID: UUID?) {
        guard deckID != draft.deckID else { return }
        draft.deckID = deckID
        draft.versionNumber = nil
    }

    /// Keeps the sheet open until the result is complete and the match is saved.
    func save() -> Bool {
        guard let result else { return false }
        var draft = draft
        draft.result = result
        draft.games = completedGames
        do {
            try logMatch.execute(draft, matchID: matchID)
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }
}
