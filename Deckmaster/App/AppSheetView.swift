import SwiftUI

/// What each `AppSheet` shows. The same screens the pages open themselves.
struct AppSheetView: View {
    let sheet: AppSheet
    let navigation: NavigationModel

    @Environment(\.dependencies) private var dependencies

    var body: some View {
        switch sheet {
        case .newDeck:
            NewDeckView(viewModel: NewDeckViewModel(dependencies: dependencies)) { showDeck($0) }
        case .newDeckFromList(let list):
            NewDeckView(viewModel: NewDeckViewModel(dependencies: dependencies), pastedList: list) { showDeck($0) }
        case .pasteDeck:
            NewDeckView(viewModel: NewDeckViewModel(dependencies: dependencies), opensOnPaste: true) { showDeck($0) }
        case .logMatch:
            LogMatchView(viewModel: .new(dependencies: dependencies, tournamentID: nil))
        case .newTournament:
            TournamentEditorView(viewModel: .new(dependencies: dependencies))
        case .newTestingSession:
            TestingSessionEditorView(viewModel: .new(dependencies: dependencies))
        case .backup:
            NavigationStack {
                BackupSettingsView(viewModel: BackupSettingsViewModel(dependencies: dependencies))
                    .navigationTitle(.backupTitle)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(.commonDoneButton) { navigation.sheet = nil }
                        }
                    }
            }
            .sheetFrame()
        }
    }

    private func showDeck(_ id: UUID) {
        navigation.sheet = nil
        navigation.show(.deck(id: id))
    }
}
