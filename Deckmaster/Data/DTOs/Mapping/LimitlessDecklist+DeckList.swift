extension LimitlessDecklist {
    /// No line of a legal deck holds more; anything above is a bad response.
    private nonisolated static let maxCopies = 60

    /// The same lines a PTCGL export gives, so the usual resolver reads them.
    nonisolated var deckList: DeckList {
        let sections: [(CardCategory, [LimitlessDecklistCard]?)] = [(.pokemon, pokemon), (.trainer, trainer), (.energy, energy)]
        return DeckList(entries: sections.flatMap { category, cards in
            (cards ?? []).filter { (1...Self.maxCopies).contains($0.count) }.map { card in
                let reference = card.set.flatMap { set in
                    card.number.map { PrintingReference(setCode: set, number: $0) }
                }
                return DeckListEntry(count: card.count, name: card.name, reference: reference, section: category)
            }
        })
    }
}
