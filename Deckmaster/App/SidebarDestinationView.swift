import SwiftUI

struct SidebarDestinationView: View {
    private enum Constants {
        static let chooseSectionSymbol = "sidebar.left"
    }

    let item: SidebarItem?

    @Environment(\.dependencies) private var dependencies

    var body: some View {
        Group {
            switch item {
            case .allSets:
                CollectionView()
            case .binder(let id):
                BinderDetailView(viewModel: BinderDetailViewModel(binderID: id, dependencies: dependencies))
            case .allDecks:
                DecksView()
            case .deck(let id):
                DeckDetailView(viewModel: DeckDetailViewModel(deckID: id, dependencies: dependencies))
            case .allMatches:
                PlayView()
            case .tournament(let id):
                TournamentDetailView(viewModel: TournamentDetailViewModel(tournamentID: id, dependencies: dependencies))
            case .trainer:
                TrainerView()
            case nil:
                ContentUnavailableView(.rootChooseSectionLabel, systemImage: Constants.chooseSectionSymbol)
            }
        }
        // A detail page keeps its view model in @State, so moving from one
        // binder, deck or tournament to another must build a new page;
        // otherwise its actions keep going to the first one.
        .id(item)
        .navigationBackground(.themeBackground)
    }
}
