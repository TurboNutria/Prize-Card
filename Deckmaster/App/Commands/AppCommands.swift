import SwiftUI

/// The menu bar: File opens what the pages' + buttons open, Edit finds
/// cards, and Deck and Card act on the deck or card page in front.
struct AppCommands: Commands {
    private enum Constants {
        static let newDeckShortcut: KeyEquivalent = "n"
        static let pasteListShortcut: KeyEquivalent = "v"
        static let logMatchShortcut: KeyEquivalent = "l"
        static let printShortcut: KeyEquivalent = "p"
        static let searchShortcut: KeyEquivalent = "f"
    }

    let navigation: NavigationModel

    @FocusedValue(\.deckCommands) private var deck
    @FocusedValue(\.cardCommands) private var card

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button(.commandsNewDeckButton) { navigation.sheet = .newDeck }
                .keyboardShortcut(Constants.newDeckShortcut)
            Button(.commandsNewDeckFromClipboardButton) { navigation.newDeck(fromClipboard: Pasteboard.string) }
                .keyboardShortcut(Constants.pasteListShortcut, modifiers: [.command, .shift])
            Button(.commandsLogMatchButton) { logMatch() }
                .keyboardShortcut(Constants.logMatchShortcut)
            Button(.commandsAddTournamentButton) { navigation.sheet = .newTournament }
            Button(.commandsStartTestingButton) { navigation.sheet = .newTestingSession }
        }
        CommandGroup(replacing: .importExport) {
            Button(.commandsBackupButton) { navigation.sheet = .backup }
        }
        CommandGroup(replacing: .printItem) {
            Button(.commandsPrintProxiesButton) { deck?.perform(.printProxies) }
                .keyboardShortcut(Constants.printShortcut)
                .disabled(deck == nil)
        }
        CommandGroup(after: .textEditing) {
            Button(.commandsSearchCardsButton) { navigation.searchCards() }
                .keyboardShortcut(Constants.searchShortcut)
        }
        CommandMenu(Text(.commandsDeckMenu)) {
            DeckMenuContent(deck: deck)
        }
        CommandMenu(Text(.commandsCardMenu)) {
            CardMenuContent(card: card)
        }
    }

    /// For the deck in front when there is one, so it comes filled in.
    private func logMatch() {
        if let deck {
            deck.perform(.logMatch)
        } else {
            navigation.sheet = .logMatch
        }
    }
}
