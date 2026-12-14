import Foundation

nonisolated enum DeckFixError: Error, Equatable {
    /// The catalog has no printing of the card to add.
    case cardNotFound
    case listChanged
}

/// Saves the addition and its cuts as one new version, even before the first match.
struct ApplyDeckFixUseCase {
    private let resolveDeckList: ResolveDeckListUseCase
    private let saveDeckList: SaveDeckListUseCase

    init(resolveDeckList: ResolveDeckListUseCase, saveDeckList: SaveDeckListUseCase) {
        self.resolveDeckList = resolveDeckList
        self.saveDeckList = saveDeckList
    }

    struct Applied: Equatable {
        let version: Int
        let cardID: String
    }

    func execute(_ fix: DeckFix, to entries: [DeckEntry], deckID: UUID, format: GameFormat) async throws -> Applied? {
        let resolved = try await resolveDeckList.execute(DeckList(entries: [fix.line]), format: format)
        try Task.checkCancellation()
        guard let entry = resolved.first?.entryForStorage else { throw DeckFixError.cardNotFound }
        var draft = DeckListDraft(entries)
        draft.add(entry, copies: fix.copies)
        for cut in fix.cuts {
            draft.cut(cut.count, named: cut.name)
        }
        let action = try saveDeckList.execute(draft, deckID: deckID, suggestionBase: entries)
        guard case .createVersion(let number) = action else { return nil }
        return Applied(version: number, cardID: entry.cardID)
    }
}
