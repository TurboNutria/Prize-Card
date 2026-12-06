import Foundation

/// What the shared image shows, taken from the deck page so both agree.
struct DeckImageContent: Equatable {
    struct Card: Identifiable, Equatable {
        let id: String
        let name: String
        let count: Int
        let imageBaseURL: URL?
    }

    struct Section: Identifiable, Equatable {
        let category: CardCategory?
        let cards: [Card]

        var id: String {
            category?.rawValue ?? ""
        }

        var cardCount: Int {
            cards.reduce(0) { $0 + $1.count }
        }
    }

    /// The tournament or testing session the list was played at, when the
    /// image shares its result.
    struct Event: Equatable {
        let name: String
        /// "3rd of 200", or nil while there's no placing to show and for a session.
        let placing: String?
        /// "Card Hub, Madrid"; nil for a session.
        let venue: String?
        let date: Date
    }

    /// Empty for an event played without a deck.
    let name: String
    let format: GameFormat?
    let archetypeName: String?
    let cardCount: Int
    let record: WinLossRecord
    let heroImageBaseURL: URL?
    let sections: [Section]
    /// Its record is the event's, not the deck's.
    let event: Event?

    init(
        name: String,
        format: GameFormat?,
        archetypeName: String?,
        record: WinLossRecord,
        heroImageBaseURL: URL?,
        sections: [DeckDetailViewData.Section],
        event: Event? = nil
    ) {
        self.name = name
        self.format = format
        self.archetypeName = archetypeName
        self.record = record
        self.heroImageBaseURL = heroImageBaseURL
        self.event = event
        self.sections = sections.map { section in
            Section(category: section.category, cards: section.cells.map {
                Card(id: $0.id, name: $0.name, count: $0.count, imageBaseURL: $0.imageBaseURL)
            })
        }
        cardCount = self.sections.reduce(0) { $0 + $1.cardCount }
    }

    /// What the shared file is called.
    var title: String {
        event?.name ?? name
    }

    /// The hero first, so the header shows as soon as possible; no repeats.
    var imageBaseURLs: [URL] {
        var seen: Set<URL> = []
        return ([heroImageBaseURL] + sections.flatMap { $0.cards.map(\.imageBaseURL) })
            .compactMap(\.self)
            .filter { seen.insert($0).inserted }
    }
}
