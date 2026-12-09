import Foundation
import SwiftData

/// Matches the lines of a pasted decklist to printings in the local index.
///
/// The set code and number pick the printing; the name settles a code that
/// two sets share ("30C") and catches a reference that points at the wrong
/// card. A line with no usable reference gets the newest printing of its
/// name that is legal in the deck's format.
actor CardResolver: ModelActor {
    private enum Constants {
        /// How PTCGL and PTCGO write the promo sets, as TCGdex codes them.
        static let setCodeAliases = ["PR-SV": "SVP", "PR-SW": "SP", "PR-SM": "SMP", "PR-XY": "XYP", "PR-BLW": "BWP"]
        /// Old exports write basic energy with this instead of a set code.
        static let energyCode = "Energy"
    }

    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor
    private let now: @Sendable () -> Date

    init(modelContainer: ModelContainer, now: @escaping @Sendable () -> Date = { .now }) {
        self.modelContainer = modelContainer
        self.modelExecutor = QueueModelExecutor(modelContainer: modelContainer, label: String(describing: Self.self))
        self.now = now
    }

    func resolve(_ lines: [DeckListEntry], format: GameFormat) throws -> [ResolvedDeckLine] {
        // Read on every call: a catalog refresh can add sets.
        let sets = try modelContext.fetch(FetchDescriptor<CatalogSet>())
        var lookup = Lookup(sets: sets, format: format)
        let now = now()
        let found = try lines.map { try printing(for: $0, in: &lookup) }
        let reprints = try legalReprints(of: found.compactMap { $0?.0 }, sets: sets)
        return zip(lines, found).map { line, found in
            guard let (card, match) = found else {
                return ResolvedDeckLine(line: line, match: .notFound, entry: nil)
            }
            let set = lookup.sets[card.setID]
            return ResolvedDeckLine(
                line: line,
                match: match,
                entry: card.deckEntry(count: line.count, setReleaseDate: set?.releaseDate, now: now, reprints: reprints),
                printing: PrintingReference(setCode: set?.ptcglCode ?? card.setID, number: card.localID),
                imageBaseURL: card.imageBaseURL,
                reprintsNeedingDetails: card.reprintsNeedingDetails(in: format, setReleaseDate: set?.releaseDate, now: now, reprints: reprints)
            )
        }
    }

    /// From the other printings of the matched Trainers and Energy.
    private func legalReprints(of cards: [CatalogCard], sets: [CatalogSet]) throws -> LegalReprints {
        let names = Array(Set(cards.filter { $0.category != .pokemon }.map(\.normalizedName)))
        guard !names.isEmpty else { return .none }
        let sameName = try modelContext.fetch(FetchDescriptor<CatalogCard>(predicate: #Predicate { names.contains($0.normalizedName) }))
        return LegalReprints(catalog: sameName, sets: sets)
    }

    private func printing(for line: DeckListEntry, in lookup: inout Lookup) throws -> (CatalogCard, ResolvedDeckLine.Match)? {
        let name = NameNormalizer.normalize(line.name)
        var setIDs: [String] = []
        var numbered: [CatalogCard] = []
        if let reference = line.reference, reference.setCode != Constants.energyCode {
            setIDs = lookup.setIDs(forCode: Constants.setCodeAliases[reference.setCode] ?? reference.setCode)
            numbered = try lookup.cards(in: setIDs, context: modelContext).withNumber(reference.cardNumber)
            if let card = numbered.first(where: { $0.normalizedName == name }) {
                return (card, .exact)
            }
        }

        let named = try modelContext.fetch(FetchDescriptor<CatalogCard>(predicate: #Predicate { $0.normalizedName == name }))
        if let card = named.min(by: { lookup.isPreferred($0, over: $1, inSets: setIDs) }) {
            return (card, .byName)
        }
        // The name is spelled in a way the normalizer doesn't know, but the
        // reference leaves no doubt.
        if numbered.count == 1, let card = numbered.first {
            return (card, .exact)
        }
        return nil
    }
}

private extension CardResolver {
    /// Sets by code, and each set's cards once they are needed.
    struct Lookup {
        let sets: [String: CatalogSet]
        private let setIDsByCode: [String: [String]]
        private let format: GameFormat
        private var cardsBySet: [String: [CatalogCard]] = [:]

        init(sets: [CatalogSet], format: GameFormat) {
            self.sets = Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
            self.setIDsByCode = sets.reduce(into: [:]) { result, set in
                if let code = set.ptcglCode { result[code, default: []].append(set.setID) }
            }
            self.format = format
        }

        func setIDs(forCode code: String) -> [String] {
            setIDsByCode[code] ?? []
        }

        mutating func cards(in setIDs: [String], context: ModelContext) throws -> [CatalogCard] {
            let missing = setIDs.filter { cardsBySet[$0] == nil }
            if !missing.isEmpty {
                let fetched = try context.fetch(FetchDescriptor<CatalogCard>(predicate: #Predicate { missing.contains($0.setID) }))
                let grouped = Dictionary(grouping: fetched, by: \.setID)
                for setID in missing { cardsBySet[setID] = grouped[setID] ?? [] }
            }
            return setIDs.flatMap { cardsBySet[$0] ?? [] }
        }

        /// A printing in the line's own set first, then one legal in the
        /// format, then the newest.
        func isPreferred(_ lhs: CatalogCard, over rhs: CatalogCard, inSets setIDs: [String]) -> Bool {
            let rank = { (card: CatalogCard) in
                (setIDs.contains(card.setID), sets[card.setID]?.isLegal(in: format) ?? false, sets[card.setID]?.releaseDate ?? .distantPast)
            }
            let (left, right) = (rank(lhs), rank(rhs))
            if left.0 != right.0 { return left.0 }
            if left.1 != right.1 { return left.1 }
            if left.2 != right.2 { return left.2 > right.2 }
            return lhs.cardID < rhs.cardID
        }
    }
}

private extension [CatalogCard] {
    /// The same number, or the same digits when one side has a prefix the
    /// other lacks: PTCGL writes "SMP 217" and "PR-SW 204" where TCGdex
    /// stores "SM217" and "SWSH204", and "30C CC15" where it stores "015".
    nonisolated func withNumber(_ number: CardNumber) -> [CatalogCard] {
        let same = filter { $0.numberKey == number.key }
        guard same.isEmpty, let value = number.value else { return same }
        return filter { card in
            let stored = CardNumber(card.localID)
            return stored.value == value && stored.suffix == number.suffix
        }
    }
}
