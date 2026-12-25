import SwiftData
import SwiftUI

/// A deck's stats from its matches: win rate and its trend, going first or
/// second, matchups and tournaments. Filters by version and casual matches.
/// Testing sessions come last, on their own: they never count above.
struct DeckStatsView: View {
    private enum Constants {
        static let emptySymbol = "chart.xyaxis.line"
        static let summarySpacing: CGFloat = 4
        static let minimumTrendPoints = 2
    }

    @Query private var decks: [Deck]
    @Query private var tournaments: [Tournament]
    @Query private var testingSessions: [TestingSession]
    @State private var filter = DeckStatsFilter()
    @State private var viewModel: DeckStatsViewModel

    init(deckID: UUID, viewModel: DeckStatsViewModel) {
        _viewModel = State(initialValue: viewModel)
        var deck = FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == deckID })
        deck.fetchLimit = 1
        _decks = Query(deck)
        _tournaments = Query(filter: #Predicate<Tournament> { $0.deckID == deckID }, sort: \Tournament.date, order: .reverse)
        _testingSessions = Query(filter: #Predicate<TestingSession> { $0.deckID == deckID }, sort: \TestingSession.date, order: .reverse)
    }

    var body: some View {
        let deck = decks.first
        let summaries = (deck?.matches.map(\.summary) ?? []).filter { $0.kind != .testing }
        let stats = DeckStatsCalculator.stats(for: summaries, filter: filter)
        GlassPage {
            if !summaries.isEmpty {
                filterSection(versions: deck?.versions?.map(\.number).sorted(by: >) ?? [])
            }
            if stats.record.total > .zero {
                summarySection(stats)
                if stats.goingFirst.total + stats.goingSecond.total > .zero {
                    turnsSection(stats)
                }
                GlassSection(title: Text(.deckStatsMatchupsHeader)) {
                    ForEach(stats.matchups) { matchup in
                        MatchupRow(matchup: matchup)
                    }
                } footer: {
                    Text(.deckStatsMatchupsFooter)
                }
                if let deck {
                    MatchupAdviceSections(deck: deck, stats: stats, filter: filter, viewModel: viewModel)
                }
            }
            if !tournaments.isEmpty {
                GlassSection(title: Text(.deckStatsTournamentsHeader)) {
                    ForEach(tournaments) { tournament in
                        GlassNavigationRow(value: .tournament(id: tournament.uuid)) {
                            TournamentRow(tournament: tournament)
                        }
                    }
                }
            }
            if !testingSessions.isEmpty {
                TestingStatsSections(sessions: testingSessions)
            }
        }
        .themeBackdrop()
        .labeledContentStyle(RowLabeledContentStyle())
        .scrollLocked(when: stats.record.total == .zero && testingSessions.isEmpty)
        .overlay {
            if summaries.isEmpty && testingSessions.isEmpty {
                ContentUnavailableView {
                    EmptyStateLabel(.deckStatsEmptyLabel, symbol: Constants.emptySymbol, tone: .play)
                } description: {
                    Text(.deckStatsEmptyDescription)
                        .foregroundStyle(.themeSecondaryText)
                }
            } else if !summaries.isEmpty && stats.record.total == .zero && testingSessions.isEmpty {
                ContentUnavailableView { EmptyStateLabel(.deckStatsFilterEmptyLabel, symbol: Constants.emptySymbol, tone: .play) }
            }
        }
        .navigationTitle(.deckStatsTitle)
        .inlineNavigationTitle()
    }

    private func filterSection(versions: [Int]) -> some View {
        GlassSection {
            if versions.count > 1 {
                HStack {
                    Text(.logMatchVersionLabel)
                    Spacer()
                    Picker(.logMatchVersionLabel, selection: $filter.versionNumber) {
                        Text(.deckStatsAllVersionsOption).tag(Int?.none)
                        ForEach(versions, id: \.self) { number in
                            Text(.deckDetailVersionLabel(number)).tag(Optional(number))
                        }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                }
            }
            Toggle(.deckStatsCasualLabel, isOn: $filter.includesCasual)
        }
    }

    /// Only when some game noted who went first.
    private func turnsSection(_ stats: DeckStats) -> some View {
        GlassSection(title: Text(.deckStatsTurnsHeader)) {
            TurnRecordRow(title: .deckStatsGoingFirstLabel, record: stats.goingFirst)
            TurnRecordRow(title: .deckStatsGoingSecondLabel, record: stats.goingSecond)
        } footer: {
            Text(.deckStatsTurnsFooter)
        }
    }

    private func summarySection(_ stats: DeckStats) -> some View {
        GlassSection {
            VStack(alignment: .leading, spacing: Constants.summarySpacing) {
                if let winRate = stats.record.winRate {
                    Text(winRate, format: .wholePercent)
                        .font(.largeTitle.weight(.semibold))
                        .monospacedDigit()
                        .rollingNumbers(winRate)
                }
                Text([stats.record.recordText, String(localized: .commonMatchCountLabel(stats.record.total))].joined(separator: TextSeparator.middleDot))
                    .foregroundStyle(.themeSecondaryText)
                    .monospacedDigit()
                    .rollingNumbers(stats.record.recordText)
            }
            .accessibilityElement(children: .combine)
            if stats.trend.count >= Constants.minimumTrendPoints {
                WinRateChart(trend: stats.trend)
            }
        }
    }
}
