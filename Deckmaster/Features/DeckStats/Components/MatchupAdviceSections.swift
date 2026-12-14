import SwiftData
import SwiftUI

/// Advice: the hardest and best matchups, and on request the model's reading
/// of them. Tech ideas: cards some community lists of the archetype play and
/// this deck doesn't, with the model's reason once it has one.
struct MatchupAdviceSections: View {
    private enum Constants {
        static let adviceSymbol = "lightbulb"
    }

    let deck: Deck
    let stats: DeckStats
    let filter: DeckStatsFilter
    let viewModel: DeckStatsViewModel

    @Query private var communityLists: [CachedDeckList]
    @Query private var archetypes: [CachedArchetype]

    init(deck: Deck, stats: DeckStats, filter: DeckStatsFilter, viewModel: DeckStatsViewModel) {
        self.deck = deck
        self.stats = stats
        self.filter = filter
        self.viewModel = viewModel
        let archetypeID = deck.archetypeID ?? ""
        let formatRaw = deck.formatRaw
        _communityLists = Query(filter: #Predicate<CachedDeckList> { $0.archetypeID == archetypeID && $0.formatRaw == formatRaw })
        _archetypes = Query(filter: #Predicate<CachedArchetype> { $0.archetypeID == archetypeID })
    }

    /// All-versions stats compare today's list. A missing historical list
    /// must never make every community card appear to be missing.
    static func facts(deck: Deck, archetypeName: String?, stats: DeckStats, filter: DeckStatsFilter, lists: [DeckList]) -> MatchupAdviceFacts {
        let version = if let number = filter.versionNumber {
            deck.versions?.first { $0.number == number }
        } else {
            deck.currentVersion
        }
        return MatchupAdviceFactsBuilder.facts(
            deckName: deck.name,
            archetypeName: archetypeName,
            stats: stats,
            deckCardNames: version?.sortedCards.map(\.name) ?? [],
            communityLists: version == nil ? [] : lists,
            format: deck.format,
            filter: filter
        )
    }

    var body: some View {
        let facts = Self.facts(
            deck: deck,
            archetypeName: archetypes.first?.name,
            stats: stats,
            filter: filter,
            lists: communityLists.map { PTCGLCodec.decode($0.listText).list }
        )
        let state = viewModel.adviceState(for: facts)
        let advice: MatchupAdvice? = if case .loaded(let advice) = state { advice } else { nil }

        GlassSection(title: Text(.deckStatsAdviceHeader), titleStyle: .secondary) {
            if facts.isEnough {
                ForEach(facts.hardest, id: \.self) { matchup in
                    LabeledContent { Text(matchupText(matchup)) } label: { Text(.deckStatsAdviceHardestLabel) }
                }
                if let best = facts.best {
                    LabeledContent { Text(matchupText(best)) } label: { Text(.deckStatsAdviceBestLabel) }
                }
                adviceRow(state: state, facts: facts)
            } else {
                Text(.deckStatsAdviceNotEnoughLabel)
                    .foregroundStyle(.secondary)
            }
        } footer: {
            availabilityFooter(showsCredit: advice != nil)
        }

        if !facts.techCandidates.isEmpty {
            GlassSection(title: Text(.deckStatsTechsHeader), titleStyle: .secondary) {
                ForEach(facts.techCandidates) { candidate in
                    if let tech = advice?.techs.first(where: { $0.id == candidate.id }),
                       let evidence = tech.candidate.evidence {
                        GlassNavigationRow(value: .card(id: evidence.cardID)) {
                            MatchupTechRow(candidate: tech.candidate, reason: tech.reason)
                        }
                    } else {
                        MatchupTechRow(candidate: candidate, reason: nil)
                    }
                }
            } footer: {
                Text(.deckStatsTechsFooter)
            }
        }
    }

    @ViewBuilder
    private func adviceRow(state: DeckStatsViewModel.AdviceState, facts: MatchupAdviceFacts) -> some View {
        switch state {
        case .loaded(let advice):
            Text(advice.summary)
                .fixedSize(horizontal: false, vertical: true)
        case .loading:
            ProgressView(.deckStatsAdviceLoadingLabel)
        case .failed:
            // What went wrong, and the retry as its own button.
            LabeledContent {
                Button(.commonTryAgainButton) {
                    Task { await viewModel.advise(facts) }
                }
                // The row style greys its value; a button keeps the tint.
                .foregroundStyle(.tint)
            } label: {
                Text(.deckStatsAdviceFailedLabel)
            }
        case .idle:
            if viewModel.availability.isAvailable {
                Button(.deckStatsAdviceGetButton, systemImage: Constants.adviceSymbol) {
                    Task { await viewModel.advise(facts) }
                }
            }
        }
    }

    @ViewBuilder
    private func availabilityFooter(showsCredit: Bool) -> some View {
        switch viewModel.availability {
        case .available:
            if showsCredit { Text(.deckStatsAdviceCreditFooter) }
        case .deviceNotEligible:
            Text(.deckStatsAdviceDeviceFooter)
        case .appleIntelligenceOff:
            Text(.deckStatsAdviceOffFooter)
        case .modelNotReady:
            Text(.deckStatsAdviceNotReadyFooter)
        case .languageNotSupported:
            Text(.deckStatsAdviceLanguageFooter)
        }
    }

    /// "Gardevoir · 29%". The record is in the matchups just above.
    private func matchupText(_ matchup: MatchupAdviceFacts.Matchup) -> String {
        [matchup.name, matchup.record.winRate?.formatted(.wholePercent)]
            .compactMap(\.self)
            .joined(separator: TextSeparator.middleDot)
    }
}
