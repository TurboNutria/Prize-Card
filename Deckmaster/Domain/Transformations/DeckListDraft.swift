/// A deck list being edited: one entry per printing, in list order.
/// Nothing is saved until the whole list is handed to the repository.
nonisolated struct DeckListDraft: Hashable, Sendable {
    private(set) var entries: [DeckEntry]

    init(_ entries: [DeckEntry]) {
        // Repeated printings become one entry, as they are stored.
        var merged: [DeckEntry] = []
        for entry in entries where entry.count > 0 {
            if let index = merged.firstIndex(where: { $0.cardID == entry.cardID }) {
                merged[index] = merged[index].with(count: merged[index].count + entry.count)
            } else {
                merged.append(entry)
            }
        }
        self.entries = merged
    }

    var cardCount: Int {
        entries.reduce(0) { $0 + $1.count }
    }

    func count(of cardID: String) -> Int {
        entries.first { $0.cardID == cardID }?.count ?? .zero
    }

    /// One more copy, or the card at the end of its section when it's new.
    mutating func add(_ entry: DeckEntry, copies: Int = 1) {
        if let index = entries.firstIndex(where: { $0.cardID == entry.cardID }) {
            entries[index] = entries[index].with(count: entries[index].count + copies, fallbackCategory: entry.category)
            return
        }
        let new = entry.with(count: copies)
        let lastOfSection = entries.lastIndex { $0.category == entry.category && entry.category != nil }
        entries.insert(new, at: lastOfSection.map { $0 + 1 } ?? entries.endIndex)
    }

    /// Zero removes the card.
    mutating func setCount(_ count: Int, of cardID: String) {
        guard let index = entries.firstIndex(where: { $0.cardID == cardID }) else { return }
        if count > 0 {
            entries[index] = entries[index].with(count: count)
        } else {
            entries.remove(at: index)
        }
    }

    mutating func remove(_ cardID: String) {
        setCount(.zero, of: cardID)
    }

    /// Takes copies of a name out, whatever their printing, from the last
    /// printing listed back.
    mutating func cut(_ copies: Int, named name: String) {
        let key = NameNormalizer.normalize(name)
        var left = copies
        for index in entries.indices.reversed() where left > .zero && NameNormalizer.normalize(entries[index].name) == key {
            let taken = min(left, entries[index].count)
            left -= taken
            entries[index] = entries[index].with(count: entries[index].count - taken)
        }
        entries.removeAll { $0.count <= .zero }
    }

    /// Another printing or another card takes this one's place and copies.
    /// When it's already in the list, the copies join it there.
    mutating func replace(_ cardID: String, with replacement: DeckEntry) {
        guard cardID != replacement.cardID, let index = entries.firstIndex(where: { $0.cardID == cardID }) else { return }
        let copies = entries[index].count
        if let existing = entries.firstIndex(where: { $0.cardID == replacement.cardID }) {
            entries[existing] = entries[existing].with(count: entries[existing].count + copies)
            entries.remove(at: index)
        } else {
            entries[index] = replacement.with(count: copies)
        }
    }
}

nonisolated extension DeckEntry {
    func with(count: Int, fallbackCategory: CardCategory? = nil) -> DeckEntry {
        DeckEntry(
            cardID: cardID, name: name, count: count, category: category ?? fallbackCategory, functionalKey: functionalKey,
            traits: traits, standardLegality: standardLegality, expandedLegality: expandedLegality
        )
    }
}
