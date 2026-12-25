/// A binder's cards laid out as real binder pages: nine pockets a page, in
/// the binder's order, two pages to a spread.
nonisolated enum BinderPages {
    nonisolated enum Constants {
        static let pocketsPerPage = 9
        static let pagesPerSpread = 2
    }

    /// Each page as its nine pockets, empty ones nil. Always whole spreads,
    /// so the last right-hand page may be blank, and at least one spread.
    static func pages<Card>(of cards: [Card]) -> [[Card?]] {
        let perPage = Constants.pocketsPerPage
        let perSpread = perPage * Constants.pagesPerSpread
        let spreads = max(1, (cards.count + perSpread - 1) / perSpread)
        let pocketCount = spreads * perSpread
        let pockets: [Card?] = cards.map(Optional.some) + Array(repeating: nil, count: pocketCount - cards.count)
        return stride(from: 0, to: pocketCount, by: perPage).map { Array(pockets[$0..<($0 + perPage)]) }
    }

    /// The spread showing the card at `index` in the binder's order.
    static func spread(ofCardAt index: Int) -> Int {
        index / (Constants.pocketsPerPage * Constants.pagesPerSpread)
    }
}
