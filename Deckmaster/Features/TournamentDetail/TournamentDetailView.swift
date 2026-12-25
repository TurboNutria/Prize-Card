import SwiftData
import SwiftUI

struct TournamentDetailView: View {
    private enum Constants {
        static let notFoundSymbol = "trophy"
    }

    @State private var viewModel: TournamentDetailViewModel
    @Query private var tournaments: [Tournament]

    init(viewModel: TournamentDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
        let tournamentID = viewModel.tournamentID
        var descriptor = FetchDescriptor<Tournament>(predicate: #Predicate { $0.uuid == tournamentID })
        descriptor.fetchLimit = 1
        _tournaments = Query(descriptor)
    }

    var body: some View {
        if let tournament = tournaments.first {
            TournamentDetailContentView(tournament: tournament, viewModel: viewModel)
        } else {
            ContentUnavailableView { EmptyStateLabel(.tournamentDetailNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
                .themeBackdrop(.quiet)
        }
    }
}
