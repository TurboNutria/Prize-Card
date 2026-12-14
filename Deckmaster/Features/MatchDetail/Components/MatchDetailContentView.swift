import SwiftData
import SwiftUI

/// The result, the deck and event, the games and notes. Edit reopens Log match.
struct MatchDetailContentView: View {
    private enum Constants {
        static let deleteSymbol = "trash"
    }

    let match: Match
    let viewModel: MatchDetailViewModel

    @State private var isEditing = false
    @State private var isConfirmingDelete = false
    @Environment(\.dependencies) private var dependencies
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if isGone {
                Color.clear
            } else {
                page
            }
        }
        .navigationTitle(.matchDetailTitle)
        .inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(.matchDetailEditButton) { isEditing = true }
            }
        }
        .sheet(isPresented: $isEditing) {
            LogMatchView(viewModel: .edit(match, dependencies: dependencies))
        }
        .confirmationDialog(.matchDetailDeleteConfirmTitle, isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button(.matchDetailDeleteConfirmButton, role: .destructive) {
                if viewModel.delete() { dismiss() }
            }
        } message: {
            Text(.matchDetailDeleteConfirmMessage)
        }
    }

    /// Deleting the match redraws this page once more before it closes, and
    /// reading a deleted match's properties traps.
    private var isGone: Bool {
        match.isDeleted || match.modelContext == nil
    }

    private var page: some View {
        GlassPage {
            MatchDetailHeaderView(match: match)
            GlassSection {
                deckRow
                LabeledContent(.matchDetailEventLabel, value: eventText)
            }
            if !match.games.isEmpty {
                GlassSection(title: Text(.logMatchGamesHeader), titleStyle: .secondary) {
                    ForEach(Array(match.games.enumerated()), id: \.offset) { index, game in
                        if let logID = game.logID {
                            GlassNavigationRow(value: .gameLog(id: logID)) {
                                MatchGameRow(number: index + 1, game: game)
                            }
                            .accessibilityHint(Text(.matchDetailGameLogHint))
                        } else {
                            MatchGameRow(number: index + 1, game: game)
                        }
                    }
                }
            }
            if !match.notes.isEmpty {
                GlassSection(title: Text(.matchDetailNotesHeader), titleStyle: .secondary) {
                    Text(match.notes)
                }
            }
            GlassSection {
                Button(.matchDetailDeleteButton, systemImage: Constants.deleteSymbol, role: .destructive) {
                    isConfirmingDelete = true
                }
                .foregroundStyle(.red)
            } footer: {
                if let deleteError = viewModel.deleteError {
                    Text(deleteError).foregroundStyle(.red)
                }
            }
        }
        .labeledContentStyle(RowLabeledContentStyle())
    }

    @ViewBuilder
    private var deckRow: some View {
        if let deckID = match.deckID, match.version != nil {
            GlassNavigationRow(value: .deck(id: deckID)) {
                LabeledContent(.logMatchDeckLabel, value: deckText)
            }
        } else {
            LabeledContent(.logMatchDeckLabel, value: deckText)
        }
    }

    /// "Zekrom · v3", the copied name once the deck is gone, or "No deck".
    private var deckText: String {
        guard !match.deckName.isEmpty else { return String(localized: .logMatchNoDeckOption) }
        guard let number = match.version?.number else { return match.deckName }
        return [match.deckName, String(localized: .deckDetailVersionLabel(number))].joined(separator: TextSeparator.middleDot)
    }

    private var eventText: String {
        if let session = match.testingSession { return session.name }
        guard let tournament = match.tournament else { return String(localized: .matchDetailCasualValue) }
        guard let round = match.round else { return tournament.name }
        return String(localized: .matchDetailRoundValue(tournament.name, round))
    }
}
