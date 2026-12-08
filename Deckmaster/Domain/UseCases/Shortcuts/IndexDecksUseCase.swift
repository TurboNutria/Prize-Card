import OSLog

/// Puts the decks in Spotlight, archived ones left out.
struct IndexDecksUseCase {
    private let shortcuts: any ShortcutsReading
    private let indexer: any DeckIndexing

    init(shortcuts: any ShortcutsReading, indexer: any DeckIndexing) {
        self.shortcuts = shortcuts
        self.indexer = indexer
    }

    func execute() async {
        do {
            await indexer.reindex(try shortcuts.decks(matching: nil, limit: nil))
        } catch {
            // Spotlight keeps what it had; the next change to the decks tries again.
            Logger.shortcuts.error("Reading decks for Spotlight failed: \(String(describing: error), privacy: .public)")
        }
    }
}
