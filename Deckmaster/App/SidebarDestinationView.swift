import SwiftUI

/// The first page of a section, or of a binder, deck or event in the sidebar.
struct SidebarDestinationView: View {
    let item: SidebarItem

    @Environment(\.dependencies) private var dependencies

    var body: some View {
        Group {
            switch item {
            case .section(.collection):
                CollectionView()
            case .section(.decks):
                DecksView()
            case .section(.play):
                PlayView()
            case .section(.trainer):
                TrainerView()
            case .section(.search):
                CardSearchView()
            case .binder(let id):
                BinderDetailView(viewModel: BinderDetailViewModel(binderID: id, dependencies: dependencies))
            case .deck(let id):
                DeckDetailView(viewModel: DeckDetailViewModel(deckID: id, dependencies: dependencies))
            case .tournament(let id):
                TournamentDetailView(viewModel: TournamentDetailViewModel(tournamentID: id, dependencies: dependencies))
            }
        }
        // A detail page keeps its view model in @State, so moving from one
        // binder, deck or tournament to another must build a new page;
        // otherwise its actions keep going to the first one.
        .id(item)
        .navigationBackground(.themeBackground)
    }
}
