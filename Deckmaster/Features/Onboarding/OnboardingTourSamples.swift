import Foundation

/// What the tour's scenes show: real cards and sets, from TCGdex's image
/// server, so the scenes look like the app before the index is downloaded.
/// Names are the cards' own, which stay in English in every language.
enum OnboardingTourSamples {
    private enum Constants {
        static let assets = "https://assets.tcgdex.net"
        static let daySeconds: TimeInterval = 86_400
    }

    struct SampleSet {
        let id: String
        let series: String
        let name: String
        let code: String
        let officialCount: Int
        let owned: Int

        var logoURL: URL? { URL(string: "\(Constants.assets)/en/\(series)/\(id)/logo") }
        var symbolURL: URL? { URL(string: "\(Constants.assets)/univ/\(series)/\(id)/symbol") }
    }

    /// The welcome page's fan: two cards either side of a holo.
    static let heroCards = [card("me", "me01", "179"), card("sv", "sv06", "130"), card("me", "me02", "125")]

    static let binders: [(name: String, cards: [URL?])] = [
        ("Chase", [card("me", "me01", "179"), card("me", "me02", "125")]),
        ("Trades", [card("sv", "sv06.5", "092"), card("me", "me02", "129"), card("sv", "sv10", "231"), card("me", "me01", "184")]),
    ]

    static let sets = [
        SampleSet(id: "me01", series: "me", name: "Mega Evolution", code: "MEG", officialCount: 132, owned: 113),
        SampleSet(id: "me02", series: "me", name: "Phantasmal Flames", code: "PFL", officialCount: 94, owned: 94),
    ]

    static let deckName = "Dragapult Dusknoir"

    /// One complete, one short of copies and one missing, so the greying shows.
    static let deckCells = [
        DeckDetailViewData.Cell(id: "sv06-128", name: "Dreepy", count: 4, owned: 4, imageBaseURL: card("sv", "sv06", "128"), isNotLegal: false),
        DeckDetailViewData.Cell(id: "sv06-130", name: "Dragapult ex", count: 3, owned: 1, imageBaseURL: card("sv", "sv06", "130"), isNotLegal: false),
        DeckDetailViewData.Cell(id: "sv06-165", name: "Unfair Stamp", count: 1, owned: 0, imageBaseURL: card("sv", "sv06", "165"), isNotLegal: false),
    ]

    static let suggestionCut = "Counter Catcher"
    static let suggestionAdd = "Night Stretcher"

    static let tournamentRecord = "2–0–0"

    static let matches: [(result: MatchResult, opponent: String, score: String)] = [
        (.win, "Mega Lucario ex", "2–0"),
        (.loss, "Gardevoir ex", "1–2"),
    ]

    /// A season of matches, climbing.
    static let trend: [DeckStats.TrendPoint] = [0.5, 0.33, 0.5, 0.4, 0.5, 0.57, 0.5, 0.56, 0.6, 0.58]
        .enumerated()
        .map { index, rate in
            DeckStats.TrendPoint(date: Date(timeIntervalSinceReferenceDate: Double(index) * Constants.daySeconds), winRate: rate, versionNumber: nil)
        }

    static let goingFirst = 0.64
    static let goingSecond = 0.51

    private static func card(_ series: String, _ set: String, _ number: String) -> URL? {
        URL(string: "\(Constants.assets)/en/\(series)/\(set)/\(number)")
    }
}
