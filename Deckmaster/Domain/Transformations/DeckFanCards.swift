/// The cards fanned behind a deck's hero: its other leading Pokémon, the
/// most copies first, one printing per name and never the hero's own name.
nonisolated enum DeckFanCards {
    static let count = 2

    static func pick(heroCardID: String?, from entries: [DeckEntry]) -> [String] {
        let heroName = entries.first { $0.cardID == heroCardID }.map { NameNormalizer.normalize($0.name) }
        var seenNames: Set<String> = heroName.map { [$0] } ?? []
        let pokemon = entries.enumerated()
            .filter { $0.element.category == .pokemon && $0.element.cardID != heroCardID }
            .sorted { lhs, rhs in
                lhs.element.count != rhs.element.count
                    ? lhs.element.count > rhs.element.count
                    : lhs.offset < rhs.offset
            }
        var picked: [String] = []
        for (_, entry) in pokemon where picked.count < count {
            if seenNames.insert(NameNormalizer.normalize(entry.name)).inserted {
                picked.append(entry.cardID)
            }
        }
        return picked
    }
}
