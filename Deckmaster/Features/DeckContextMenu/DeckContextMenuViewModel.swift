import Foundation
import Observation
import OSLog

/// Saves what a deck's long press changes. A menu has nowhere to show an
/// error, so a failed save leaves the deck as it was and is logged.
@Observable
final class DeckContextMenuViewModel {
    let deckID: UUID

    private let setDeckFavorite: SetDeckFavoriteUseCase

    init(deckID: UUID, setDeckFavorite: SetDeckFavoriteUseCase) {
        self.deckID = deckID
        self.setDeckFavorite = setDeckFavorite
    }

    convenience init(deckID: UUID, dependencies: AppDependencies) {
        self.init(deckID: deckID, setDeckFavorite: SetDeckFavoriteUseCase(decks: dependencies.decks))
    }

    func setFavorite(_ isFavorite: Bool) {
        do {
            try setDeckFavorite.execute(isFavorite, deckID: deckID)
        } catch {
            Logger.data.error("Favorite deck failed: \(String(describing: error), privacy: .public)")
        }
    }
}
