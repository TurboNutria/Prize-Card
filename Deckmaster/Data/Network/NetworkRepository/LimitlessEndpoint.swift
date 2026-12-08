import Foundation

/// Every Limitless request the app makes. None needs an API key.
nonisolated enum LimitlessEndpoint: Endpoint {
    /// The most recent tournaments of the Pokémon TCG in a format, newest first.
    case tournaments(format: GameFormat, limit: Int)
    case standings(tournamentID: String)

    private nonisolated enum Constants {
        static let game = "PTCG"
    }

    var pathComponents: [String] {
        switch self {
        case .tournaments: ["tournaments"]
        case .standings(let id): ["tournaments", id, "standings"]
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .tournaments(let format, let limit):
            [
                URLQueryItem(name: "game", value: Constants.game),
                URLQueryItem(name: "format", value: format.limitlessCode),
                URLQueryItem(name: "limit", value: String(limit)),
            ]
        case .standings:
            []
        }
    }
}

extension GameFormat {
    nonisolated var limitlessCode: String {
        switch self {
        case .standard: "STANDARD"
        case .expanded: "EXPANDED"
        }
    }
}
