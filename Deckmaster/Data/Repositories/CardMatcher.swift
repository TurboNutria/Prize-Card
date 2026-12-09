import Foundation
import SwiftData

/// Finds the printing in the local index that the camera is looking at.
actor CardMatcher: ModelActor, CardMatching {
    enum Constants {
        /// Older promos print only a prefixed number ("SWSH001"); the prefix
        /// names the TCGdex set.
        static let promoSetIDsByNumberPrefix = ["SWSH": "swshp", "SM": "smp", "XY": "xyp", "BW": "bwp", "DP": "dpp", "HGSS": "hgssp"]
    }

    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor

    private var setIDsByCode: [String: [String]] = [:]
    private var setIDsByOfficialCount: [Int: [String]] = [:]
    private var releaseDates: [String: Date] = [:]
    private var hasLoadedSets = false

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelExecutor = QueueModelExecutor(modelContainer: modelContainer, label: String(describing: Self.self))
    }

    func match(_ clues: PrintedCardClues) throws -> ScanMatch? {
        guard let number = clues.number else { return nil }
        try loadSetsIfNeeded()

        for code in clues.setCodes {
            guard let setIDs = setIDsByCode[code] else { continue }
            let cards = try cards(in: setIDs, numberKey: number.key)
            if cards.count == 1, let card = cards.first {
                return ScanMatch(card: card.collectible, isExact: true)
            }
        }

        // A prefixed promo number names its set by itself. A misread digit
        // lands on another real promo, so a second reading has to agree.
        if clues.officialCount == nil, let promoSetID = Constants.promoSetIDsByNumberPrefix[number.prefix] {
            let cards = try cards(in: [promoSetID], numberKey: number.key)
            return cards.count == 1 ? cards.first.map { ScanMatch(card: $0.collectible, isExact: false) } : nil
        }

        // No code, or one the camera misread: the official count narrows the
        // sets down, and the name printed on the card picks the printing.
        guard let official = clues.officialCount, let setIDs = setIDsByOfficialCount[official] else { return nil }
        let candidates = try cards(in: setIDs, numberKey: number.key)
        let named = candidates.filter { card in
            clues.normalizedLines.contains { $0.contains(card.normalizedName) }
        }
        // The catalog's names are English, so a card printed in another
        // language rarely shows one. Number and count alone are enough when
        // only one printing has them; a second reading still has to agree.
        let pool = named.isEmpty && candidates.count == 1 ? candidates : named
        let newest = pool.max { (releaseDates[$0.setID] ?? .distantPast) < (releaseDates[$1.setID] ?? .distantPast) }
        return newest.map { ScanMatch(card: $0.collectible, isExact: false) }
    }

    private func cards(in setIDs: [String], numberKey: String) throws -> [CatalogCard] {
        try modelContext.fetch(FetchDescriptor<CatalogCard>(
            predicate: #Predicate { setIDs.contains($0.setID) && $0.numberKey == numberKey }
        ))
    }

    private func loadSetsIfNeeded() throws {
        guard !hasLoadedSets else { return }
        for set in try modelContext.fetch(FetchDescriptor<CatalogSet>()) {
            if let code = set.ptcglCode { setIDsByCode[code, default: []].append(set.setID) }
            setIDsByOfficialCount[set.officialCardCount, default: []].append(set.setID)
            releaseDates[set.setID] = set.releaseDate
        }
        hasLoadedSets = true
    }
}
