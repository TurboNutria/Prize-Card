import SwiftData
import SwiftUI

/// Finds the deck and the destination for the screen Table mode opened
/// from: an event plays its own deck, Play the last one played.
struct TableModeHost: View {
    let context: TableModeContext

    @Query private var tournaments: [Tournament]
    @Query private var testingSessions: [TestingSession]
    @Environment(\.dependencies) private var dependencies

    init(context: TableModeContext) {
        self.context = context
        var tournament = FetchDescriptor<Tournament>(predicate: #Predicate { _ in false })
        var testingSession = FetchDescriptor<TestingSession>(predicate: #Predicate { _ in false })
        switch context {
        case .tournament(let id):
            tournament = FetchDescriptor(predicate: #Predicate { $0.uuid == id })
        case .testingSession(let id):
            testingSession = FetchDescriptor(predicate: #Predicate { $0.uuid == id })
        case .play, .deck:
            break
        }
        tournament.fetchLimit = 1
        testingSession.fetchLimit = 1
        _tournaments = Query(tournament)
        _testingSessions = Query(testingSession)
    }

    var body: some View {
        TableModeView(viewModel: TableModeViewModel(deckID: deckID, preferred: preferred, dependencies: dependencies))
    }

    private var deckID: UUID? {
        switch context {
        case .play: nil
        case .deck(let id): id
        case .tournament: tournaments.first?.deckID
        case .testingSession: testingSessions.first?.deckID
        }
    }

    private var preferred: QuickLogDestination? {
        if let tournament = tournaments.first {
            return .tournament(TournamentReference(id: tournament.uuid, name: tournament.name))
        }
        if let session = testingSessions.first {
            return .testing(TestingSessionReference(id: session.uuid, name: session.name))
        }
        return nil
    }
}
