import SwiftData
import SwiftUI

/// The Duo half open like a laptop: the scoreboard stands up on the top half,
/// the buttons lie on the table on the bottom half. Each half is exactly half
/// the window, so the fold falls between them. Standing as a tent, the outer
/// screen gets a smaller layout of the same controls.
struct TableModeView: View {
    private enum Constants {
        static let closePadding: CGFloat = 20
        static let closeSymbol = "xmark"
        static let emptySymbol = "rectangle.stack"
    }

    @State private var viewModel: TableModeViewModel
    @State private var isPickingOpponent = false
    @Query private var decks: [Deck]
    @Environment(\.dependencies) private var dependencies
    @Environment(\.dismiss) private var dismiss
    @Environment(\.hingePosture) private var hingePosture

    init(viewModel: TableModeViewModel) {
        _viewModel = State(initialValue: viewModel)
        var descriptor = FetchDescriptor<Deck>(predicate: #Predicate { _ in false })
        if let deckID = viewModel.deckID {
            descriptor = FetchDescriptor(predicate: #Predicate { $0.uuid == deckID })
        }
        descriptor.fetchLimit = 1
        _decks = Query(descriptor)
    }

    var body: some View {
        Group {
            if let deck = decks.first {
                Group {
                    if hingePosture == .tent {
                        TableTentLayout(viewModel: viewModel) { isPickingOpponent = true }
                    } else {
                        VStack(spacing: 0) {
                            TableScoreboard(viewModel: viewModel, deck: deck)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            TableControls(viewModel: viewModel) { isPickingOpponent = true }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .background(.themeSurface)
                        }
                        .ignoresSafeArea()
                    }
                }
                .sheet(isPresented: $isPickingOpponent) {
                    opponentPicker(format: deck.format)
                }
            } else {
                ContentUnavailableView { EmptyStateLabel(.tableModeNoDeckLabel, symbol: Constants.emptySymbol, tone: .decks) }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.themeBackground)
        .overlay(alignment: .topLeading) {
            Button(.commonDoneButton, systemImage: Constants.closeSymbol) { dismiss() }
                .labelStyle(.iconOnly)
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .controlSize(.large)
                .padding(Constants.closePadding)
        }
        .tableChrome()
        .animation(.snappy, value: viewModel.confirmation)
        .sensoryFeedback(.success, trigger: viewModel.confirmation?.matchID) { _, new in new != nil }
        .sensoryFeedback(.impact(weight: .light), trigger: viewModel.round?.progress.games.count) { old, new in (new ?? 0) > (old ?? 0) }
    }

    private func opponentPicker(format: GameFormat) -> some View {
        NavigationStack {
            ArchetypePickerView(
                title: .tableModeOpponentLabel,
                format: format,
                selectedID: viewModel.opponent?.id,
                noneTitle: .logMatchNoOpponentOption,
                showsRecent: true,
                viewModel: ArchetypePickerViewModel(dependencies: dependencies)
            ) { viewModel.opponent = $0 }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) { isPickingOpponent = false }
                }
            }
        }
    }
}
