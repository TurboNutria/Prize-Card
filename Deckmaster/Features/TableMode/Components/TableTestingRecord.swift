import SwiftData
import SwiftUI

/// The testing session's record so far.
struct TableTestingRecord: View {
    @Query private var sessions: [TestingSession]

    init(sessionID: UUID) {
        var descriptor = FetchDescriptor<TestingSession>(predicate: #Predicate { $0.uuid == sessionID })
        descriptor.fetchLimit = 1
        _sessions = Query(descriptor)
    }

    var body: some View {
        TableBigScore(text: (sessions.first?.record ?? WinLossRecord()).scoreText)
    }
}
