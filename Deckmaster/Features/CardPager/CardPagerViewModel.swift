import Foundation
import Observation

/// The cards a card page swipes through, and which one is showing.
///
/// The order is the list's when the card was opened: a card that stops
/// matching the list's filter doesn't vanish while it's being looked at.
@Observable
final class CardPagerViewModel {
    enum Constants {
        /// Points per second from which a swipe is a flick, however short.
        static let flickVelocity: CGFloat = 200
    }

    let cardIDs: [String]
    /// The card taking up most of the screen, updated mid-swipe.
    var currentID: String
    /// The last card a swipe came to rest on.
    private(set) var settledID: String
    /// Where the arrow keys are taking the pager, until it gets there.
    private(set) var steppingIndex: Int?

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

    var currentIndex: Int {
        cardIDs.firstIndex(of: currentID) ?? 0
    }

    /// The card showing and the ones either side of it.
    var nearbyIndices: [Int] {
        let index = currentIndex
        return Array(max(index - 1, 0)...min(index + 1, cardIDs.count - 1))
    }

    /// The same view model each time, so the toolbar and the page share one.
    func page(for cardID: String) -> CardDetailViewModel {
        if let page = pages[cardID] { return page }
        let page = makePage(cardID)
        pages[cardID] = page
        return page
    }

    /// Where a swipe that began on `index` comes to rest: at most one card
    /// away. `pages` is how far it went, in cards. A flick back the other way
    /// before lifting returns to where it began.
    func swipeTarget(from index: Int, pages: CGFloat, velocity: CGFloat) -> Int {
        let step = if velocity > Constants.flickVelocity {
            pages >= 0 ? 1 : 0
        } else if velocity < -Constants.flickVelocity {
            pages <= 0 ? -1 : 0
        } else {
            Int(min(max(pages, -1), 1).rounded())
        }
        return min(max(index + step, 0), cardIDs.count - 1)
    }

    /// Presses add up: three quick ones move three cards.
    func step(by offset: Int) {
        let index = steppingIndex ?? currentIndex
        let target = min(max(index + offset, 0), cardIDs.count - 1)
        guard target != index else { return }
        steppingIndex = target
    }

    /// A swipe takes over from the arrow keys.
    func cancelStepping() {
        steppingIndex = nil
    }

    func settle() {
        if let steppingIndex {
            currentID = cardIDs[steppingIndex]
            self.steppingIndex = nil
        }
        guard settledID != currentID else { return }
        settledID = currentID
    }
}
