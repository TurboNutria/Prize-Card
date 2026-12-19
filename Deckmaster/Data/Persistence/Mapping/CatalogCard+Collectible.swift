
extension CatalogCard {
    nonisolated var collectible: CollectibleCard {
        CollectibleCard(cardID: cardID, setID: setID, name: name, functionalKey: functionalKey.map(FunctionalKey.init(rawValue:)))
    }

    /// Promo set sizes are catalog totals and don't appear on the card.
    nonisolated func printedNumber(officialCount: Int) -> String {
        guard setID != "svp", setID != "mep", CardNumber(localID).prefix.isEmpty, officialCount > 0 else { return localID }
        return "\(localID)/\(officialCount)"
    }
}
