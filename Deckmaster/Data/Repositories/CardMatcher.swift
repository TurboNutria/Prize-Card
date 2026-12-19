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
    private var releaseYears: [String: Int] = [:]
    private var hasLoadedSets = false

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelExecutor = QueueModelExecutor(modelContainer: modelContainer, label: String(describing: Self.self))
    }

    func match(_ clues: PrintedCardClues) throws -> ScanMatch? {
        guard let number = clues.number else {
            return try promoByName(clues)
        }
        try loadSetsIfNeeded()

        for code in clues.setCodes {
            guard var setIDs = setIDsByCode[code] else { continue }
            // A neighbouring card can supply a real code. For ordinary numbers
            // it must agree with the printed total. Subsets have their own total.
            if number.prefix.isEmpty, let count = clues.officialCount,
               let matchingSets = setIDsByOfficialCount[count] {
                setIDs = setIDs.filter(matchingSets.contains)
                guard !setIDs.isEmpty else { continue }
            }
            let cards = try cards(in: setIDs, numberKey: number.key)
            if cards.count == 1, let card = cards.first {
                return ScanMatch(card: card.collectible, isExact: !clues.isInferred)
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
        // The catalog's names are English, so a card printed in another
        // language rarely shows one. Number and count alone are enough when
        // only one printing has them; a second reading still has to agree.
        guard candidates.count > 1 else {
            return candidates.first.map { ScanMatch(card: $0.collectible, isExact: false) }
        }
        // A title on its own line is stronger than an "Evolves from" mention.
        // The copyright year can distinguish printings even with only the
        // bottom edge visible. Never guess the newest one in a tie.
        let lines = clues.normalizedLines
        let titles = candidates.filter { lines.contains($0.normalizedName) }
        var pool = titles.isEmpty ? candidates : titles
        if pool.count > 1, let year = clues.copyrightYear {
            let dated = pool.filter { releaseYears[$0.setID] == year }
            if !dated.isEmpty { pool = dated }
        }
        if pool.count > 1 {
            pool = pool.filter { card in lines.contains { $0.contains(card.normalizedName) } }
        }
        guard pool.count == 1, let card = pool.first else { return nil }
        return ScanMatch(card: card.collectible, isExact: false)
    }

    /// With no readable number, only trust a complete name on its own line
    /// that identifies exactly one printing within the visible promo set.
    private func promoByName(_ clues: PrintedCardClues) throws -> ScanMatch? {
        guard let code = clues.setCode, code == "SVP" || code == "MEP" else { return nil }
        try loadSetsIfNeeded()
        guard let setIDs = setIDsByCode[code] else { return nil }
        let names = clues.normalizedLines
        var request = FetchDescriptor<CatalogCard>(
            predicate: #Predicate { setIDs.contains($0.setID) && names.contains($0.normalizedName) }
        )
        request.fetchLimit = 2
        let cards = try modelContext.fetch(request)
        guard cards.count == 1, let card = cards.first else { return nil }
        return ScanMatch(card: card.collectible, isExact: false)
    }

    private func cards(in setIDs: [String], numberKey: String) throws -> [CatalogCard] {
        try modelContext.fetch(FetchDescriptor<CatalogCard>(
            predicate: #Predicate { setIDs.contains($0.setID) && $0.numberKey == numberKey }
        ))
    }

    private func loadSetsIfNeeded() throws {
        guard !hasLoadedSets else { return }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        for set in try modelContext.fetch(FetchDescriptor<CatalogSet>()) {
            if let code = set.ptcglCode { setIDsByCode[code, default: []].append(set.setID) }
            setIDsByOfficialCount[set.officialCardCount, default: []].append(set.setID)
            releaseYears[set.setID] = set.releaseDate.map { calendar.component(.year, from: $0) }
        }
        hasLoadedSets = true
    }
}
