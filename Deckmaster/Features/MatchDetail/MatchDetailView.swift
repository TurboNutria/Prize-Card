import SwiftData
import SwiftUI

struct MatchDetailView: View {
    private enum Constants {
        static let notFoundSymbol = "trophy"
    }

    @State private var viewModel: MatchDetailViewModel
    @Query private var matches: [Match]

    init(viewModel: MatchDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
        let matchID = viewModel.matchID
        var descriptor = FetchDescriptor<Match>(predicate: #Predicate { $0.uuid == matchID })
        descriptor.fetchLimit = 1
        _matches = Query(descriptor)
    }

    var body: some View {
        if let match = matches.first {
            MatchDetailContentView(match: match, viewModel: viewModel)
        } else {
            ContentUnavailableView { EmptyStateLabel(.matchDetailNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
                .themeBackdrop(.quiet)
        }
    }
}
