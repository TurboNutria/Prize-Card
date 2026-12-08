import Foundation

/// A backup can be edited by hand, or put together from two exports, so its
/// records aren't trusted to follow the app's own rules. Importing reads the
/// sanitized file: each id once, counts the app could have saved, and an
/// avatar no larger than the app makes.
nonisolated extension BackupFile {
    enum Limits {
        /// Bigger than any real export, smaller than what would stall the import.
        static let fileBytes = 100 << 20
        /// The scanner's upper bound for one card.
        static let ownedCopies = 999
        /// A deck has 60 cards, so no line holds more.
        static let deckCopies = 60
        /// `AvatarPhoto` makes a 512-pixel JPEG of about 100 KB.
        static let avatarBytes = 1 << 20
    }

    var sanitized: BackupFile {
        var file = self
        if let photo = file.profile?.avatarPhoto, photo.count > Limits.avatarBytes {
            file.profile?.avatarPhoto = nil
        }
        file.ownedCards = Self.mergedOwnedCards(ownedCards)
        file.customArchetypes = customArchetypes.uniqued(by: \.archetypeID)
        file.decks = decks.uniqued(by: \.uuid).map(Self.sanitized)
        file.tournaments = tournaments.uniqued(by: \.uuid)
        file.testingSessions = testingSessions.uniqued(by: \.uuid)
        file.matches = matches.uniqued(by: \.uuid)
        file.binders = binders?.uniqued(by: \.uuid)
        return file
    }

    /// One record per card and variant: the most copies, featured if any copy is.
    private static func mergedOwnedCards(_ cards: [BackupOwnedCard]) -> [BackupOwnedCard] {
        var merged: [String: BackupOwnedCard] = [:]
        var order: [String] = []
        for var card in cards where card.quantity > 0 {
            card.quantity = min(card.quantity, Limits.ownedCopies)
            let key = "\(card.cardID)|\(card.variant)"
            if var existing = merged[key] {
                existing.quantity = max(existing.quantity, card.quantity)
                existing.isFeatured = existing.isFeatured || card.isFeatured
                merged[key] = existing
            } else {
                merged[key] = card
                order.append(key)
            }
        }
        return order.compactMap { merged[$0] }
    }

    /// Versions are all kept, even two with one number: two devices that edit a
    /// deck offline each save the next version, and iCloud brings both.
    private static func sanitized(_ deck: BackupDeck) -> BackupDeck {
        var deck = deck
        deck.versions = deck.versions.map { version in
            var version = version
            version.cards = version.cards.compactMap { card in
                guard card.count > 0 else { return nil }
                var card = card
                card.count = min(card.count, Limits.deckCopies)
                return card
            }
            return version
        }
        return deck
    }
}

private extension Array {
    /// The first element for each key, in order.
    nonisolated func uniqued<Key: Hashable>(by key: (Element) -> Key) -> [Element] {
        var seen = Set<Key>()
        return filter { seen.insert(key($0)).inserted }
    }
}
