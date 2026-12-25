import SwiftData
import SwiftUI

struct TestingSessionDetailView: View {
    private enum Constants {
        static let notFoundSymbol = "testtube.2"
    }

    @State private var viewModel: TestingSessionDetailViewModel
    @Query private var sessions: [TestingSession]

    init(viewModel: TestingSessionDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
        let sessionID = viewModel.sessionID
        var descriptor = FetchDescriptor<TestingSession>(predicate: #Predicate { $0.uuid == sessionID })
        descriptor.fetchLimit = 1
        _sessions = Query(descriptor)
    }

    var body: some View {
        if let session = sessions.first {
            TestingSessionDetailContentView(session: session, viewModel: viewModel)
        } else {
            ContentUnavailableView { EmptyStateLabel(.testingSessionNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
                .themeBackdrop(.quiet)
        }
    }
}
