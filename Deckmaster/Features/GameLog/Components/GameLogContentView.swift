import SwiftData
import SwiftUI

/// The summary, the Prize race and the opponent's cards, then every turn.
/// On a wide page the turns get their own column.
struct GameLogContentView: View {
    private enum Constants {
        static let unreadableSymbol = "exclamationmark.triangle"
    }

    let gameLog: GameLog
    let viewModel: GameLogViewModel

    @Query private var matches: [Match]

    init(gameLog: GameLog, viewModel: GameLogViewModel) {
        self.gameLog = gameLog
        self.viewModel = viewModel
        let matchID = gameLog.matchID
        var descriptor = FetchDescriptor<Match>(predicate: #Predicate { $0.uuid == matchID })
        descriptor.fetchLimit = 1
        _matches = Query(descriptor)
    }

    var body: some View {
        Group {
            if let log = viewModel.log {
                page(log)
            } else if viewModel.isUnreadable {
                ContentUnavailableView { EmptyStateLabel(.gameLogUnreadableLabel, symbol: Constants.unreadableSymbol, tone: .neutral) }
            } else {
                Color.clear
            }
        }
        .themeBackdrop()
        .navigationTitle(title)
        .inlineNavigationTitle()
        .task(id: gameLog.text) {
            let version = matches.first?.version
            await viewModel.load(
                text: gameLog.text,
                deckCardIDs: version?.cards?.map(\.cardID) ?? [],
                format: version?.deck?.format ?? .standard
            )
        }
    }

    private func page(_ log: LiveGameLog) -> some View {
        WideLayoutReader { isWide in
            if isWide {
                GlassColumnsPage {
                    overview(log)
                } trailing: {
                    GameLogTurnsView(log: log, art: viewModel.art)
                }
            } else {
                GlassPage {
                    overview(log)
                    GameLogTurnsView(log: log, art: viewModel.art)
                }
            }
        }
    }

    @ViewBuilder
    private func overview(_ log: LiveGameLog) -> some View {
        GameLogSummarySection(log: log)
        GameLogPrizeRaceSection(race: log.prizeRace)
        if !viewModel.opponentCards.isEmpty {
            GameLogCardsSection(names: viewModel.opponentCards, art: viewModel.art)
        }
    }

    /// "Game 2" when the game is still on its match.
    private var title: LocalizedStringResource {
        guard let index = matches.first?.games.firstIndex(where: { $0.logID == gameLog.uuid }) else { return .gameLogTitle }
        return .logMatchGameLabel(index + 1)
    }
}
