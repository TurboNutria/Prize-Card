import SwiftUI

struct OpponentPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selection: WatchArchetype?
    @State private var viewModel: OpponentPickerViewModel

    init(deck: WatchDeck, snapshot: WatchSnapshot?, selection: Binding<WatchArchetype?>) {
        _selection = selection
        _viewModel = State(initialValue: OpponentPickerViewModel(deck: deck, snapshot: snapshot))
    }

    var body: some View {
        List {
            if selection != nil {
                Button(.opponentNoneButton) { pick(nil) }
            }
            if !viewModel.recentShown.isEmpty {
                Section(.opponentRecentHeader) {
                    rows(viewModel.recentShown)
                }
            }
            if !viewModel.othersShown.isEmpty {
                Section(.opponentAllHeader) {
                    rows(viewModel.othersShown)
                }
            }
        }
        .searchable(text: $viewModel.searchText, prompt: Text(.opponentSearchPrompt))
        .navigationTitle(Text(.opponentTitle))
    }

    private func rows(_ archetypes: [WatchArchetype]) -> some View {
        ForEach(archetypes) { archetype in
            Button { pick(archetype) } label: {
                OpponentRow(archetype: archetype, matchup: viewModel.matchup(against: archetype), isSelected: archetype == selection)
            }
        }
    }

    private func pick(_ archetype: WatchArchetype?) {
        selection = archetype
        dismiss()
    }
}
