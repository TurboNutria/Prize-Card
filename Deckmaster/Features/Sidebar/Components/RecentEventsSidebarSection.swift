import SwiftData
import SwiftUI

/// The tournaments in progress, then the last few finished, with their placing.
struct RecentEventsSidebarSection: View {
    private enum Constants {
        static let expandedKey = "sidebar.recentEvents.expanded"
        static let finishedCount = 3
    }

    @Query(filter: #Predicate<Tournament> { !$0.isFinished }, sort: \Tournament.date, order: .reverse)
    private var inProgress: [Tournament]
    @Query private var finished: [Tournament]
    @SceneStorage(Constants.expandedKey) private var isExpanded = true

    init() {
        var descriptor = FetchDescriptor<Tournament>(
            predicate: #Predicate { $0.isFinished },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = Constants.finishedCount
        _finished = Query(descriptor)
    }

    var body: some View {
        if !inProgress.isEmpty || !finished.isEmpty {
            SidebarSection(title: .sidebarRecentEventsHeader, isExpanded: $isExpanded) {
                ForEach(inProgress + finished) { tournament in
                    TournamentSidebarRow(tournament: tournament)
                        .sidebarRow(.tournament(id: tournament.uuid))
                }
            }
        }
    }
}
