import Foundation

/// TCGdex in other languages. The catalog itself is in English; this is only
/// read to match names in a Live log written in another language.
nonisolated struct TCGdexLocalizedClient: LocalizedCardNamesFetching {
    static let baseURL = URL(string: "https://api.tcgdex.net/v2")!

    var network = NetworkClient(baseURL: Self.baseURL)

    func cardNames(language: LiveLogLanguage) async throws -> [TCGdexCardBrief] {
        try await network.get(TCGdexLocalizedEndpoint.cards(language: language.rawValue))
    }
}
