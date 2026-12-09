import Foundation
import Observation

/// Which decks go in one proxy PDF.
@Observable
final class ProxyDeckPickerViewModel {
    private(set) var selected: Set<UUID> = []

    func toggle(_ deckID: UUID) {
        if selected.remove(deckID) == nil {
            selected.insert(deckID)
        }
    }

    /// The chosen decks in the list's order, leaving out any deleted or
    /// archived since they were ticked.
    func chosen(in deckIDs: [UUID]) -> [UUID] {
        deckIDs.filter(selected.contains)
    }
}
