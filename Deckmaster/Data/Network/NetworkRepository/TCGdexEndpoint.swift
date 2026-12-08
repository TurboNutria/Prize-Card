/// Every TCGdex request the app makes.
nonisolated enum TCGdexEndpoint: Endpoint {
    case seriesList
    case series(id: String)
    case set(id: String)
    case card(id: String)

    var pathComponents: [String] {
        switch self {
        case .seriesList: ["series"]
        case .series(let id): ["series", id]
        case .set(let id): ["sets", id]
        case .card(let id): ["cards", id]
        }
    }
}
