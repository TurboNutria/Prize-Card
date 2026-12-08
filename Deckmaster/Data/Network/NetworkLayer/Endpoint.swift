import Foundation

/// A request a `NetworkRepository` can make, relative to its client's base URL.
nonisolated protocol Endpoint: Sendable {
    /// One entry per path segment. Ids come from API responses and backups,
    /// so the client escapes each one: a "/" or ".." in an id can't reach
    /// another path on the server.
    var pathComponents: [String] { get }
    var queryItems: [URLQueryItem] { get }
}

nonisolated extension Endpoint {
    var queryItems: [URLQueryItem] { [] }
}
