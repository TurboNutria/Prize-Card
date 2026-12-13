import SwiftUI

/// The Deck menu's items, greyed out until a deck page is in front.
struct DeckMenuContent: View {
    private enum Constants {
        static let editListShortcut: KeyEquivalent = "e"
        static let copyListShortcut: KeyEquivalent = "c"
    }

    let deck: DeckCommands?

    var body: some View {
        Group {
            Button(.commandsEditListButton) { deck?.perform(.editList) }
                .keyboardShortcut(Constants.editListShortcut)
            Button(.commandsDeckSettingsButton) { deck?.perform(.settings) }
            Divider()
            Button(.commandsCopyListButton) { deck?.perform(.copyList) }
                .keyboardShortcut(Constants.copyListShortcut, modifiers: [.command, .shift])
            Button(.deckPdfTitle) { deck?.perform(.exportPDF) }
            Button(.commandsShareImageButton) { deck?.perform(.shareImage) }
            Button(.commandsPrintProxiesButton) { deck?.perform(.printProxies) }
            Divider()
            Button(.deckStatsTitle) { deck?.perform(.stats) }
            Button(.deckVersionsTitle) { deck?.perform(.versions) }
            Divider()
            Button(deck?.isFavorite == true ? .commandsUnfavoriteButton : .commandsFavoriteButton) {
                deck?.perform(.toggleFavorite)
            }
            Button(deck?.isArchived == true ? .deckDetailUnarchiveButton : .deckDetailArchiveButton) {
                deck?.perform(.toggleArchived)
            }
            Button(.commandsDeleteDeckButton) { deck?.perform(.delete) }
        }
        .disabled(deck == nil)
    }
}
