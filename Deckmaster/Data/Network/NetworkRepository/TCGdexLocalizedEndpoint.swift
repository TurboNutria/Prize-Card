/// Endpoints of TCGdex in a given language, relative to `/v2`.
nonisolated enum TCGdexLocalizedEndpoint: Endpoint {
    /// Every card's id, number, name and image, in one list.
    case cards(language: String)

    var pathComponents: [String] {
        switch self {
        case .cards(let language): [language, "cards"]
        }
    }
}
