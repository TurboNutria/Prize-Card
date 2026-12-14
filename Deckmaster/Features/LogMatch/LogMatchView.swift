import SwiftData
import SwiftUI

/// Logs or edits a match. Shared by Play, the deck page, tournaments and
/// testing sessions.
struct LogMatchView: View {
    private enum Constants {
        static let addGameSymbol = "plus"
    }

    @State private var viewModel: LogMatchViewModel
    @Query private var decks: [Deck]
    @Environment(\.dependencies) private var dependencies
    @Environment(\.dismiss) private var dismiss
    @State private var savedCount = 0

    init(viewModel: LogMatchViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    resultSection
                    gamesSection
                    Section {
                        NavigationLink {
                            ArchetypePickerView(
                                title: .logMatchOpponentLabel,
                                format: deck?.format ?? .standard,
                                selectedID: viewModel.draft.opponentArchetypeID,
                                noneTitle: .logMatchNoOpponentOption,
                                showsRecent: true,
                                viewModel: ArchetypePickerViewModel(dependencies: dependencies),
                                onPick: viewModel.chooseOpponent
                            )
                        } label: {
                            LabeledContent(.logMatchOpponentLabel) {
                                if let name = viewModel.draft.opponentArchetypeName {
                                    Text(name)
                                } else {
                                    Text(.logMatchNoOpponentOption)
                                }
                            }
                        }
                    } footer: {
                        if !viewModel.opponentPokemonSeen.isEmpty {
                            Text(.logMatchLiveOpponentSeenFooter(viewModel.opponentPokemonSeen.formatted(.list(type: .and))))
                        }
                    }
                    deckSection
                    Section {
                        TextField(.logMatchNotesPlaceholder, text: $viewModel.draft.notes, axis: .vertical)
                    } footer: {
                        if let saveError = viewModel.saveError {
                            Text(saveError).foregroundStyle(.red)
                        }
                    }
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .navigationTitle(title)
            .inlineNavigationTitle()
            .keyboardDoneButton()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(.logMatchSaveButton) {
                        if viewModel.save() {
                            savedCount += 1
                            dismiss()
                        }
                    }
                    .disabled(!viewModel.canSave)
                }
            }
        }
        .sensoryFeedback(.success, trigger: savedCount)
        .sheetFrame()
    }

    private var resultSection: some View {
        Section {
            MatchResultSelector(selection: $viewModel.result)
                .disabled(!viewModel.games.isEmpty)
        } header: {
            Text(.logMatchResultHeader)
        } footer: {
            if viewModel.resultFromGames != nil {
                Text(.logMatchResultFromGamesFooter(viewModel.gamesScore.scoreText))
            } else if !viewModel.games.isEmpty {
                Text(.logMatchCompleteGamesFooter)
            }
        }
    }

    private var gamesSection: some View {
        Section {
            ForEach(viewModel.games.indices, id: \.self) { index in
                LogMatchGameRow(number: index + 1, game: game(at: index))
            }
            .onDelete(perform: viewModel.removeGames)
            if viewModel.canAddGame {
                Button(.logMatchAddGameButton, systemImage: Constants.addGameSymbol, action: viewModel.addGame)
                LiveGamePasteRow(onPaste: viewModel.pasteLiveGame)
            }
        } header: {
            Text(.logMatchGamesHeader)
        } footer: {
            if let liveGameError = viewModel.liveGameError {
                Text(liveGameError).foregroundStyle(.red)
            } else {
                Text(.logMatchGamesFooter)
            }
        }
    }

    private var deckSection: some View {
        Section {
            if let tournamentID = viewModel.draft.tournamentID {
                TournamentDeckRow(tournamentID: tournamentID)
            } else if let sessionID = viewModel.draft.testingSessionID {
                TestingDeckRows(sessionID: sessionID, versionNumber: $viewModel.draft.versionNumber)
            } else {
                MatchDeckPicker(
                    decks: offeredDecks,
                    deckID: viewModel.draft.deckID,
                    versionNumber: $viewModel.draft.versionNumber,
                    onChooseDeck: viewModel.chooseDeck
                )
            }
            DatePicker(.logMatchDateLabel, selection: $viewModel.draft.date)
        } footer: {
            if viewModel.isRound {
                Text(.logMatchDeckLockedFooter)
            } else if viewModel.isTesting {
                Text(.logMatchTestingDeckFooter)
            }
        }
    }

    /// Checked, since a deleted row may still be drawn once with its old index.
    private func game(at index: Int) -> Binding<LogMatchViewModel.GameInput> {
        Binding {
            viewModel.games.indices.contains(index) ? viewModel.games[index] : LogMatchViewModel.GameInput()
        } set: { game in
            if viewModel.games.indices.contains(index) { viewModel.games[index] = game }
        }
    }

    private var title: LocalizedStringResource {
        if viewModel.matchID != nil { return .logMatchEditTitle }
        if let round = viewModel.draft.round, viewModel.isRound { return .logMatchRoundTitle(round) }
        return .logMatchTitle
    }

    private var deck: Deck? {
        decks.first { $0.uuid == viewModel.draft.deckID }
    }

    /// Unarchived decks, most recently played first, plus the chosen one if archived.
    private var offeredDecks: [Deck] {
        decks
            .filter { !$0.isArchived || $0.uuid == viewModel.draft.deckID }
            .sorted { lhs, rhs in
                switch (lhs.lastPlayedAt, rhs.lastPlayedAt) {
                case let (left?, right?): left > right
                case (.some, nil): true
                case (nil, .some): false
                case (nil, nil): lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
                }
            }
    }
}
