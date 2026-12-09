import Foundation

extension OwnedCard {
    /// What `MissingCards` needs from the collection.
    var copies: OwnedCopies {
        OwnedCopies(cardID: cardID, functionalKey: functionalKey.map(FunctionalKey.init(rawValue:)), quantity: quantity)
    }
}
