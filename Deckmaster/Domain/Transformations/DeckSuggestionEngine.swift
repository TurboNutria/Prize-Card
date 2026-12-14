import Foundation

/// The deck's suggestions, from rules and from the community lists of its
/// archetype. Our code decides what to suggest; a model may only order and
/// explain it later. Broken evolution lines first, then the opening hand,
/// then staples by how many lists play them.
nonisolated enum DeckSuggestionEngine {
    enum Constants {
        static let handSize = 7
        /// Above this, a missing-Basic hand is common enough to mention.
        static let mulliganThreshold = 0.3
        /// Fewer lists say little about the archetype.
        static let minimumLists = 3
        /// Share of lists that makes a card a staple.
        static let stapleShare = 0.7
        /// Below this share, a card is the deck's own choice and the first to cut.
        static let backedShare = 0.5
        static let maxStaples = 5
        static let maxCopies = 4
        static let rareCandy = "rare candy"
        static let stageTwo = "Stage2"
    }

    static func suggestions(for cards: [SuggestionCard], communityLists: [DeckList]) -> [DeckSuggestion] {
        guard !cards.isEmpty else { return [] }
        return missingPreEvolutions(in: cards)
            + [mulliganRisk(in: cards)].compactMap(\.self)
            + staples(for: cards, from: communityLists)
    }

    // MARK: Evolution lines

    /// A card whose pre-evolution isn't played. A Stage 2 is fine without its
    /// Stage 1 when the deck plays Rare Candy. One suggestion per missing name,
    /// for as many copies as the cards evolving from it (up to four).
    static func missingPreEvolutions(in cards: [SuggestionCard]) -> [DeckSuggestion] {
        let played = Set(cards.map { NameNormalizer.normalize($0.name) })
        let hasRareCandy = played.contains(Constants.rareCandy)
        var copiesByMissing: [String: (card: String, evolvesFrom: String, copies: Int)] = [:]
        var order: [String] = []
        for card in cards {
            guard let evolvesFrom = card.evolvesFrom else { continue }
            let key = NameNormalizer.normalize(evolvesFrom)
            guard !played.contains(key), !(card.stage == Constants.stageTwo && hasRareCandy) else { continue }
            if copiesByMissing[key] == nil { order.append(key) }
            let copies = (copiesByMissing[key]?.copies ?? .zero) + card.count
            copiesByMissing[key] = (copiesByMissing[key]?.card ?? card.name, evolvesFrom, copies)
        }
        return order.compactMap { key in
            copiesByMissing[key].map { missing in
                .missingPreEvolution(
                    card: missing.card,
                    evolvesFrom: missing.evolvesFrom,
                    fix: DeckFix(line: DeckListEntry(
                        count: min(missing.copies, Constants.maxCopies),
                        name: missing.evolvesFrom,
                        reference: nil,
                        section: .pokemon
                    ))
                )
            }
        }
    }

    // MARK: Opening hand

    /// Only when every card's details are known: an unknown card might be a Basic.
    static func mulliganRisk(in cards: [SuggestionCard]) -> DeckSuggestion? {
        guard cards.allSatisfy({ $0.category != nil }) else { return nil }
        let total = cards.reduce(0) { $0 + $1.count }
        let basics = cards.filter { $0.traits.contains(.basicPokemon) }.reduce(0) { $0 + $1.count }
        let chance = chanceOfNoBasic(basics: basics, deckSize: total)
        guard basics > .zero, chance > Constants.mulliganThreshold else { return nil }
        return .mulliganRisk(basicCount: basics, chance: chance)
    }

    /// Hypergeometric: drawing `handSize` cards, none of them among `basics`.
    static func chanceOfNoBasic(basics: Int, deckSize: Int) -> Double {
        guard deckSize >= Constants.handSize else { return basics > .zero ? .zero : 1 }
        var chance = 1.0
        for drawn in 0..<Constants.handSize {
            chance *= Double(deckSize - basics - drawn) / Double(deckSize - drawn)
        }
        return max(chance, .zero)
    }

    // MARK: Staples

    /// What the community lists play of one card.
    struct Usage {
        var name: String
        /// One count per list that plays it.
        var counts: [Int] = []
        var references: [PrintingReference: Int] = [:]
        var section: CardCategory?

        /// The lower median among the lists that play it.
        var typicalCount: Int {
            let sorted = counts.sorted()
            return sorted.isEmpty ? .zero : sorted[(sorted.count - 1) / 2]
        }

        /// The printing those lists use most.
        var reference: PrintingReference? {
            references.max { lhs, rhs in
                lhs.value != rhs.value ? lhs.value < rhs.value : "\(lhs.key.setCode) \(lhs.key.number)" > "\(rhs.key.setCode) \(rhs.key.number)"
            }?.key
        }
    }

    /// Cards most lists play more copies of than the deck does. When adding
    /// them would take the deck past 60, the fix also cuts the copies the
    /// lists back least: cards few of them play first, then copies above
    /// what they usually play. Staples never cut each other.
    static func staples(for cards: [SuggestionCard], from lists: [DeckList]) -> [DeckSuggestion] {
        guard lists.count >= Constants.minimumLists else { return [] }
        var deckCounts: [String: Int] = [:]
        var deckNames: [String: String] = [:]
        var basicEnergy: Set<String> = []
        for card in cards {
            let key = NameNormalizer.normalize(card.name)
            deckCounts[key, default: .zero] += card.count
            deckNames[key] = deckNames[key] ?? card.name
            if card.traits.contains(.basicEnergy) { basicEnergy.insert(key) }
        }
        let usage = usage(in: lists)

        let found: [(key: String, share: Double, usage: Usage)] = usage.compactMap { key, usage in
            let share = Double(usage.counts.count) / Double(lists.count)
            guard share >= Constants.stapleShare, (deckCounts[key] ?? .zero) < usage.typicalCount else { return nil }
            return (key, share, usage)
        }
        let staples = found
            .sorted { lhs, rhs in lhs.share != rhs.share ? lhs.share > rhs.share : lhs.key < rhs.key }
            .prefix(Constants.maxStaples)

        var spare = spareCopies(
            deckCounts: deckCounts,
            usage: usage,
            listCount: lists.count,
            keeping: Set(staples.map(\.key)),
            basicEnergy: basicEnergy
        )
        var deckSize = deckCounts.values.reduce(0, +)
        return staples.map { staple in
            let deckCount = deckCounts[staple.key] ?? .zero
            let copies = staple.usage.typicalCount - deckCount
            var toCut = max(deckSize + copies - DeckValidator.Constants.deckSize, .zero)
            var cuts: [DeckFix.Cut] = []
            while toCut > .zero, let index = spare.indices.first(where: { spare[$0].copies > .zero }) {
                let taken = min(toCut, spare[index].copies)
                cuts.append(DeckFix.Cut(name: deckNames[spare[index].key] ?? spare[index].key, count: taken))
                spare[index].copies -= taken
                toCut -= taken
            }
            deckSize += copies - cuts.reduce(0) { $0 + $1.count }
            return .staple(
                name: staple.usage.name,
                listsPlaying: staple.usage.counts.count,
                listCount: lists.count,
                typicalCount: staple.usage.typicalCount,
                deckCount: deckCount,
                fix: DeckFix(
                    line: DeckListEntry(count: copies, name: staple.usage.name, reference: staple.usage.reference, section: staple.usage.section),
                    cuts: cuts
                )
            )
        }
    }

    static func usage(in lists: [DeckList]) -> [String: Usage] {
        var usage: [String: Usage] = [:]
        for list in lists {
            var countsInList: [String: Int] = [:]
            for entry in list.entries {
                let key = NameNormalizer.normalize(entry.name)
                countsInList[key, default: .zero] += entry.count
                if usage[key] == nil { usage[key] = Usage(name: entry.name, section: entry.section) }
                if let reference = entry.reference { usage[key]?.references[reference, default: .zero] += 1 }
            }
            for (key, count) in countsInList {
                usage[key]?.counts.append(count)
            }
        }
        return usage
    }

    /// The deck's copies the lists don't back, least backed first: all of a
    /// card fewer than half the lists play, else what's above their usual count.
    /// Basic Energy goes last, since its count feeds the deck's attackers.
    private static func spareCopies(
        deckCounts: [String: Int],
        usage: [String: Usage],
        listCount: Int,
        keeping: Set<String>,
        basicEnergy: Set<String>
    ) -> [(key: String, copies: Int)] {
        deckCounts
            .compactMap { key, count -> (key: String, share: Double, copies: Int)? in
                guard !keeping.contains(key) else { return nil }
                let usage = usage[key]
                let share = Double(usage?.counts.count ?? .zero) / Double(listCount)
                let backed = share < Constants.backedShare ? .zero : usage?.typicalCount ?? .zero
                let copies = count - backed
                return copies > .zero ? (key, share, copies) : nil
            }
            .sorted { lhs, rhs in
                let (lhsEnergy, rhsEnergy) = (basicEnergy.contains(lhs.key), basicEnergy.contains(rhs.key))
                if lhsEnergy != rhsEnergy { return rhsEnergy }
                if lhs.share != rhs.share { return lhs.share < rhs.share }
                if lhs.copies != rhs.copies { return lhs.copies > rhs.copies }
                return lhs.key < rhs.key
            }
            .map { ($0.key, $0.copies) }
    }
}
