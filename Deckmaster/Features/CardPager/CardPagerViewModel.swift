import Foundation
import Observation

/// The cards a card page swipes through, and which one is showing.
///
/// The order is the list's when the card was opened: a card that stops
/// matching the list's filter doesn't vanish while it's being looked at.
@Observable
final class CardPagerViewModel {
    let cardIDs: [String]
    /// The card taking up most of the screen, updated mid-swipe.
    var currentID: String
    /// The last card a swipe came to rest on.
    private(set) var settledID: String

    @ObservationIgnored private var pages: [String: CardDetailViewModel] = [:]
    @ObservationIgnored private let makePage: (String) -> CardDetailViewModel

    init(cardID: String, siblings: [String], makePage: @escaping (String) -> CardDetailViewModel) {
        var seen = Set<String>()
        let ids = siblings.filter { seen.insert($0).inserted }
        cardIDs = seen.contains(cardID) ? ids : [cardID]
        currentID = cardID
        settledID = cardID
        self.makePage = makePage
    }

    convenience init(cardID: String, siblings: [String], dependencies: AppDependencies) {
        self.init(cardID: cardID, siblings: siblings) {
            CardDetailViewModel(cardID: $0, dependencies: dependencies)
        }
    }

    /// The same view model each time, so the toolbar and the page share one.
    func page(for cardID: String) -> CardDetailViewModel {
        if let page = pages[cardID] { return page }
        let page = makePage(cardID)
        pages[cardID] = page
        return page
    }

    func settle() {
        guard settledID != currentID else { return }
        settledID = currentID
    }
}
