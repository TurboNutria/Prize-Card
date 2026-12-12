import SwiftData
import SwiftUI

/// Active events and match history, with venues on demand in a single column
/// or beside the list when there is room.
struct PlayView: View {
    private enum Constants {
        static let addSymbol = "plus"
        static let venueSymbol = "map"
        static let tournamentSymbol = "trophy"
        static let testingSymbol = "testtube.2"
        static let emptySymbol = "trophy"
        static let mapDisclosureSpacing: CGFloat = 12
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
    @State private var showsVenues = false
    @State private var sheet: PlaySheet?
    @State private var washScrollTop = ScrollTop()
    @Environment(\.dependencies) private var dependencies

    var body: some View {
        let data = PlayViewData(tournaments: tournaments, testingSessions: testingSessions, casualMatches: casualMatches, filter: filter)
        WideLayoutReader { isWide in
            // One list either way: on a wide page it narrows to make room
            // for the map's column, and the map moves over into it.
            let showsMapColumn = isWide && !data.venues.isEmpty
            TwoColumnLayout(leadingFraction: showsMapColumn ? Constants.listFraction : 1, spacing: .zero) {
                GlassPage {
                    list(data, offersVenueMap: !showsMapColumn)
                } backdrop: {
                    ThemeWashView(scrollTop: washScrollTop)
                }
                .tracksScrollTop(washScrollTop)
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
                    EmptyStateLabel(.playEmptyLabel) { FirstUseIllustration(.playmat) }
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
            if !data.isEmpty {
                ToolbarItem(placement: .primaryAction) {
                    Button(.logMatchTitle) { sheet = .logMatch(tournamentID: nil) }
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Menu(.playAddButton, systemImage: Constants.addSymbol) {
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

    @ViewBuilder
    private func list(_ data: PlayViewData, offersVenueMap: Bool) -> some View {
        if !data.isEmpty {
            FilterBar<PlayFilter>(
                options: PlayFilter.allCases.map { .init(filter: $0, title: String(localized: $0.title)) },
                selection: $filter
            )
            .accessibilityElement(children: .contain)
            .accessibilityLabel(Text(.playFilterLabel))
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
            if offersVenueMap, !data.venues.isEmpty {
                DisclosureGroup(isExpanded: $showsVenues) {
                    if showsVenues {
                        map(data, fillsHeight: false)
                            .padding(.top, Constants.mapDisclosureSpacing)
                    }
                } label: {
                    Label(.playVenueMapLabel, systemImage: Constants.venueSymbol)
                        .frame(minHeight: 44)
                }
            }
            ForEach(data.months) { month in
                LazyVStack(alignment: .leading, spacing: 0) {
                    Text(monthTitle(month.id))
                        .font(.sectionTitle)
                        .foregroundStyle(.themeInk)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.bottom, 4)
                    ForEach(month.items) { item in
                        if item.id != month.items.first?.id { Divider() }
                        NavigationLink(value: item.route) {
                            PlayLogRow(item: item)
                                .padding(.vertical, 12)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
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
}
