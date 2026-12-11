import SwiftData
import SwiftUI

/// "All matches": the map of venues, tournaments and testing sessions in
/// progress, then everything played by month. + logs a match, or starts a
/// tournament or a testing session. On a wide page the map gets the full
/// height beside the list.
struct PlayView: View {
    private enum Constants {
        static let addSymbol = "plus"
        static let logMatchSymbol = "plus.circle"
        static let tournamentSymbol = "trophy"
        static let testingSymbol = "testtube.2"
        static let emptySymbol = "trophy"
        static let controlsSpacing: CGFloat = 12
        static let listFraction: CGFloat = 0.55
        static let mapPadding: CGFloat = 16
        static let mapBottomPadding: CGFloat = 24
        static let mapPieceID = "map"
    }

    @Query(sort: \Tournament.date, order: .reverse) private var tournaments: [Tournament]
    @Query(sort: \TestingSession.date, order: .reverse) private var testingSessions: [TestingSession]
    @Query(filter: #Predicate<Match> { $0.tournament == nil && $0.testingSession == nil }, sort: \Match.date, order: .reverse)
    private var casualMatches: [Match]
    @State private var filter = PlayFilter.all
    @State private var sheet: PlaySheet?
    @Environment(\.dependencies) private var dependencies

    var body: some View {
        let data = PlayViewData(tournaments: tournaments, testingSessions: testingSessions, casualMatches: casualMatches, filter: filter)
        WideLayoutReader { isWide in
            // One list either way: on a wide page it narrows to make room
            // for the map's column, and the map moves over into it.
            let showsMapColumn = isWide && !data.venues.isEmpty
            TwoColumnLayout(leadingFraction: showsMapColumn ? Constants.listFraction : 1, spacing: .zero) {
                GlassPage { list(data, showsMap: !showsMapColumn) }
                if showsMapColumn {
                    map(data, fillsHeight: true)
                        .padding([.top, .trailing], Constants.mapPadding)
                        .padding(.bottom, Constants.mapBottomPadding)
                }
            }
            .background(.themeGroupedBackground)
        }
        .scrollLocked(when: data.isEmpty || (data.months.isEmpty && data.inProgress.isEmpty && data.testingInProgress.isEmpty))
        .overlay {
            if data.isEmpty {
                ContentUnavailableView {
                    EmptyStateLabel(.playEmptyLabel, symbol: Constants.emptySymbol, tone: .play)
                } description: {
                    Text(.playEmptyDescription)
                } actions: {
                    GlassEffectContainer {
                        VStack {
                            Button(.logMatchTitle) { sheet = .logMatch(tournamentID: nil) }
                                .themedProminentButtonStyle()
                            Button(.playAddTournamentButton) { sheet = .newTournament }
                                .buttonStyle(.glass)
                        }
                    }
                }
            } else if data.months.isEmpty && data.inProgress.isEmpty && data.testingInProgress.isEmpty {
                ContentUnavailableView { EmptyStateLabel(.playFilterEmptyLabel, symbol: Constants.emptySymbol, tone: .play) }
            }
        }
        .navigationTitle(.playRootTitle)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu(.playAddButton, systemImage: Constants.addSymbol) {
                    Button(.logMatchTitle, systemImage: Constants.logMatchSymbol) { sheet = .logMatch(tournamentID: nil) }
                    Button(.tournamentEditorNewTitle, systemImage: Constants.tournamentSymbol) { sheet = .newTournament }
                    Button(.playStartTestingButton, systemImage: Constants.testingSymbol) { sheet = .newTestingSession }
                }
            }
        }
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .logMatch(let tournamentID):
                LogMatchView(viewModel: .new(dependencies: dependencies, tournamentID: tournamentID))
            case .logTestingMatch(let sessionID):
                LogMatchView(viewModel: .new(dependencies: dependencies, testingSessionID: sessionID))
            case .newTournament:
                TournamentEditorView(viewModel: .new(dependencies: dependencies))
            case .newTestingSession:
                TestingSessionEditorView(viewModel: .new(dependencies: dependencies))
            }
        }
    }

    /// The filter, what's in progress and every month; the map above them
    /// unless it has its own column.
    @ViewBuilder
    private func list(_ data: PlayViewData, showsMap: Bool) -> some View {
        if !data.isEmpty {
            VStack(spacing: Constants.controlsSpacing) {
                if showsMap, !data.venues.isEmpty {
                    map(data, fillsHeight: false)
                }
                Picker(.playFilterLabel, selection: $filter) {
                    ForEach(PlayFilter.allCases, id: \.self) { filter in
                        Text(filter.title).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
            }
            if !data.inProgress.isEmpty || !data.testingInProgress.isEmpty {
                GlassSection(title: Text(.playInProgressHeader), titleStyle: .secondary) {
                    ForEach(data.inProgress) { tournament in
                        InProgressTournamentRows(tournament: tournament) {
                            sheet = .logMatch(tournamentID: tournament.uuid)
                        }
                    }
                    ForEach(data.testingInProgress) { session in
                        InProgressTestingRows(session: session) {
                            sheet = .logTestingMatch(sessionID: session.uuid)
                        }
                    }
                }
            }
            ForEach(data.months) { month in
                GlassSection(title: Text(monthTitle(month.id)), titleStyle: .secondary) {
                    ForEach(month.items) { item in
                        row(item)
                    }
                }
            }
        }
    }

    private func map(_ data: PlayViewData, fillsHeight: Bool) -> some View {
        PlayMapView(venues: data.venues, fillsHeight: fillsHeight)
            .movesBetweenWideLayouts(Constants.mapPieceID, resizes: true)
    }

    /// "November 2026", "Noviembre de 2026": Spanish writes months lowercase,
    /// which looks wrong as a header.
    private func monthTitle(_ month: Date) -> String {
        let title = month.formatted(.dateTime.month(.wide).year())
        return title.prefix(1).localizedUppercase + title.dropFirst()
    }

    @ViewBuilder
    private func row(_ item: PlayViewData.Item) -> some View {
        switch item {
        case .tournament(let tournament):
            GlassNavigationRow(value: .tournament(id: tournament.uuid)) {
                TournamentRow(tournament: tournament)
            }
        case .testingSession(let session):
            GlassNavigationRow(value: .testingSession(id: session.uuid)) {
                TestingSessionRow(session: session)
            }
        case .match(let match):
            GlassNavigationRow(value: .match(id: match.uuid)) {
                MatchRow(match: match, title: match.opponentTitle, detail: match.dateAndDeckText)
            }
        }
    }
}
