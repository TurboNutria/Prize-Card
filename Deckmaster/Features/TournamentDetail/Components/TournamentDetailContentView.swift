import SwiftUI

/// The header, record and deck, the rounds with Add round, notes, Finish and
/// Delete; the toolbar shares the result as an image. On a wide page the
/// rounds get their own column beside the rest.
struct TournamentDetailContentView: View {
    private enum Constants {
        static let addSymbol = "plus.circle.fill"
        static let finishSymbol = "flag.checkered"
        static let deleteSymbol = "trash"
        static let shareSymbol = "square.and.arrow.up"
    }

    let tournament: Tournament
    let viewModel: TournamentDetailViewModel

    @State private var sheet: TournamentDetailSheet?
    @State private var isConfirmingDelete = false
    @Environment(ReviewPromptManager.self) private var reviewPrompt: ReviewPromptManager?
    @Environment(\.dependencies) private var dependencies
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let rounds = sortedRounds
        WideLayoutReader { isWide in
            if isWide {
                GlassColumnsPage {
                    TournamentDetailHeaderView(tournament: tournament)
                    summary
                    notes
                    actions
                } trailing: {
                    roundsSection(rounds)
                }
            } else {
                GlassPage {
                    TournamentDetailHeaderView(tournament: tournament)
                    summary
                    roundsSection(rounds)
                    notes
                    actions
                }
            }
        }
        .themeBackdrop()
        .labeledContentStyle(RowLabeledContentStyle())
        .navigationTitle(tournament.name)
        .inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(.deckImageTitle, systemImage: Constants.shareSymbol) { sheet = .shareImage }
            }
            ToolbarItem(placement: .primaryAction) {
                Button(.matchDetailEditButton) { sheet = .edit }
            }
        }
        .cancelPendingReview(when: sheet != nil || isConfirmingDelete)
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .addRound:
                LogMatchView(viewModel: .new(dependencies: dependencies, tournamentID: tournament.uuid))
            case .edit:
                TournamentEditorView(viewModel: .edit(tournament, dependencies: dependencies))
            case .finish:
                FinishTournamentView { placing, playerCount in
                    guard viewModel.finish(placing: placing, playerCount: playerCount) else { return false }
                    if !rounds.isEmpty { reviewPrompt?.completedTask() }
                    return true
                }
            case .shareImage:
                PlayShareView(tournament: tournament)
            }
        }
        .confirmationDialog(.tournamentDeleteConfirmTitle, isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button(.tournamentDeleteConfirmButton, role: .destructive) {
                if viewModel.delete() { dismiss() }
            }
        } message: {
            Text(.tournamentDeleteConfirmMessage)
        }
    }

    private var summary: some View {
        GlassSection {
            LabeledContent {
                Text(tournament.record.recordText)
                    .monospaced()
                    .rollingNumbers(tournament.record.recordText)
            } label: {
                Text(.tournamentRecordLabel)
            }
            deckRow
            LabeledContent(.tournamentEditorCategoryLabel) { Text(tournament.category.title) }
        }
    }

    private func roundsSection(_ rounds: [Match]) -> some View {
        GlassSection(title: Text(.tournamentRoundsHeader)) {
            ForEach(rounds) { match in
                GlassNavigationRow(value: .match(id: match.uuid)) {
                    MatchRow(match: match, title: roundTitle(match), detail: match.opponentArchetypeName.map { String(localized: .playVersusLabel($0)) })
                }
            }
            Button(.tournamentAddRoundButton(nextRound(after: rounds)), systemImage: Constants.addSymbol) {
                sheet = .addRound
            }
        }
    }

    @ViewBuilder
    private var notes: some View {
        if !tournament.notes.isEmpty {
            GlassSection(title: Text(.matchDetailNotesHeader)) {
                Text(tournament.notes)
            }
        }
    }

    private var actions: some View {
        GlassSection {
            if !tournament.isFinished {
                Button(.tournamentFinishButton, systemImage: Constants.finishSymbol) { sheet = .finish }
            }
            Button(.tournamentDeleteButton, systemImage: Constants.deleteSymbol, role: .destructive) {
                isConfirmingDelete = true
            }
            .foregroundStyle(.red)
        } footer: {
            if let actionError = viewModel.actionError {
                Text(actionError).foregroundStyle(.red)
            }
        }
    }

    @ViewBuilder
    private var deckRow: some View {
        if let deckID = tournament.deckID, tournament.version != nil {
            GlassNavigationRow(value: .deck(id: deckID)) {
                LabeledContent(.logMatchDeckLabel, value: deckText)
            }
        } else {
            LabeledContent(.logMatchDeckLabel, value: deckText)
        }
    }

    private var deckText: String {
        guard !tournament.deckName.isEmpty else { return String(localized: .logMatchNoDeckOption) }
        guard let number = tournament.version?.number else { return tournament.deckName }
        return [tournament.deckName, String(localized: .deckDetailVersionLabel(number))].joined(separator: TextSeparator.middleDot)
    }

    /// By round, then by date for rounds without a number.
    private var sortedRounds: [Match] {
        (tournament.matches ?? []).sorted { lhs, rhs in
            switch (lhs.round, rhs.round) {
            case let (left?, right?) where left != right: left < right
            case (.some, nil): true
            case (nil, .some): false
            default: lhs.date < rhs.date
            }
        }
    }

    private func roundTitle(_ match: Match) -> String {
        guard let round = match.round else { return String(localized: match.result.title) }
        return String(localized: .logMatchRoundTitle(round))
    }

    private func nextRound(after rounds: [Match]) -> Int {
        TournamentRules.nextRound(after: rounds.map(\.round))
    }
}
