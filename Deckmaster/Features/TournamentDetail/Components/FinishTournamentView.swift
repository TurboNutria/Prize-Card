import SwiftUI

/// Ends a tournament, with its placing and players if known.
struct FinishTournamentView: View {
    let onFinish: (_ placing: Int?, _ playerCount: Int?) -> Bool

    @State private var placing: Int?
    @State private var playerCount: Int?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TournamentResultFields(placing: $placing, playerCount: $playerCount)
                } footer: {
                    if isPossible {
                        Text(.finishTournamentFooter)
                    } else {
                        Text(.tournamentPlacingImpossibleFooter).foregroundStyle(.red)
                    }
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .navigationTitle(.finishTournamentTitle)
            .inlineNavigationTitle()
            .keyboardDoneButton()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(.finishTournamentButton) {
                        if onFinish(placing, playerCount) { dismiss() }
                    }
                    .disabled(!isPossible)
                }
            }
        }
        .sheetFrame()
        .partialHeightSheet(.medium)
    }

    private var isPossible: Bool {
        TournamentRules.isPlacingPossible(placing, playerCount: playerCount)
    }
}
