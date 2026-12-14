import Foundation

/// A decklist line and the printing it was matched to.
nonisolated struct ResolvedDeckLine: Hashable, Sendable {
    enum Match: Hashable, Sendable {
        /// The set code and number point at this printing.
        case exact
        /// The line gave no usable reference, so a printing with the same name was chosen.
        case byName
        case notFound
    }

    let line: DeckListEntry
    let match: Match
    /// Nil when not found. The name is the catalog's, the count the line's.
    let entry: DeckEntry?
    /// Keep the suggested or imported section until the catalog has details.
    /// The validator still reads the actual category from the catalog.
    var entryForStorage: DeckEntry? {
        entry.map { $0.with(count: $0.count, fallbackCategory: line.section) }
    }

    /// The chosen printing's code and number, to show what was picked.
    var printing: PrintingReference?
    var imageBaseURL: URL?
    /// Legal reprints whose text decides whether a rotated Trainer or Energy
    /// still plays in the format, so their details can be downloaded.
    var reprintsNeedingDetails: [String] = []
}
