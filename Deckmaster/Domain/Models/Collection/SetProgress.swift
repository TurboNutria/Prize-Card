import Foundation

/// How much of a set is owned, counted like the printed "042/103": distinct
/// cards (any variant) numbered within the set's official count. Secret rares
/// above that number do not count, so 100% means the main set is complete.
nonisolated struct SetProgress: Hashable, Sendable {
    let setID: String
    let ownedCards: Int
    let officialCards: Int
    let lastAdded: Date

    var fraction: Double {
        officialCards == 0 ? 0 : min(1, Double(ownedCards) / Double(officialCards))
    }

    /// Every official card owned. A set with no official count is never complete.
    var isComplete: Bool {
        officialCards > 0 && ownedCards >= officialCards
    }

    /// One owned row, reduced to what progress needs.
    struct Entry: Sendable {
        let cardID: String
        let setID: String
        let number: String
        let addedAt: Date

        init(cardID: String, setID: String, number: String, addedAt: Date) {
            self.cardID = cardID
            self.setID = setID
            self.number = number
            self.addedAt = addedAt
        }
    }

    /// Within the printed numbering. Promo numbers like "SWSH001" count by their digits.
    static func isInMainSet(number: String, officialCount: Int) -> Bool {
        guard let value = CardNumber(number).value else { return false }
        return value >= 1 && value <= officialCount
    }

    /// Progress for every set with at least one owned card that is in the catalog.
    static func compute(owned: [Entry], officialCounts: [String: Int]) -> [String: SetProgress] {
        var result: [String: SetProgress] = [:]
        for (setID, entries) in Dictionary(grouping: owned, by: \.setID) {
            guard let official = officialCounts[setID], let lastAdded = entries.map(\.addedAt).max() else { continue }
            let mainSet = Set(entries.filter { isInMainSet(number: $0.number, officialCount: official) }.map(\.cardID))
            result[setID] = SetProgress(setID: setID, ownedCards: mainSet.count, officialCards: official, lastAdded: lastAdded)
        }
        return result
    }
}
