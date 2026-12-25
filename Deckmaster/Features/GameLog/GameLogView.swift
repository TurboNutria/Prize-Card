import SwiftData
import SwiftUI

/// A game imported from Pokémon TCG Live, turn by turn.
struct GameLogView: View {
    private enum Constants {
        static let notFoundSymbol = "list.bullet.rectangle"
    }

    @State private var viewModel: GameLogViewModel
    @Query private var logs: [GameLog]

    init(viewModel: GameLogViewModel) {
        _viewModel = State(initialValue: viewModel)
        let logID = viewModel.logID
        var descriptor = FetchDescriptor<GameLog>(predicate: #Predicate { $0.uuid == logID })
        descriptor.fetchLimit = 1
        _logs = Query(descriptor)
    }

    var body: some View {
        if let log = logs.first {
            GameLogContentView(gameLog: log, viewModel: viewModel)
        } else {
            ContentUnavailableView { EmptyStateLabel(.gameLogNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
                .themeBackdrop(.quiet)
        }
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    @Previewable @Query var logs: [GameLog]
    @Previewable @Environment(\.dependencies) var dependencies
    NavigationStack {
        if let log = logs.first {
            GameLogView(viewModel: GameLogViewModel(logID: log.uuid, dependencies: dependencies))
        }
    }
}
#endif
