import SwiftUI

/// Logs a casual or testing match with one tap, as the Mac's quick log does.
struct DeckView: View {
    @State private var viewModel: DeckViewModel

    init(deckID: UUID, destination: WatchDestination?, session: WatchSession) {
        _viewModel = State(initialValue: DeckViewModel(deckID: deckID, destination: destination, session: session))
    }

    var body: some View {
        List {
            if viewModel.destinations.count > 1 {
                DeckDestinationPicker(viewModel: viewModel)
            }
            if let deck = viewModel.deck {
                NavigationLink {
                    OpponentPickerView(deck: deck, snapshot: viewModel.snapshot, selection: $viewModel.opponent)
                } label: {
                    DeckOpponentRow(opponent: viewModel.opponent, matchup: viewModel.matchup)
                }
            }
            DeckTurnPicker(wentFirst: $viewModel.wentFirst)
            Section {
                DeckResultButtons { viewModel.log($0) }
            }
        }
        .navigationTitle(Text(verbatim: viewModel.deck?.name ?? ""))
        .overlay(alignment: .bottom) {
            if let logged = viewModel.logged {
                DeckLoggedBanner(logged: logged) { viewModel.undo() }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.snappy, value: viewModel.logged)
    }
}
