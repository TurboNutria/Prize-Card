import Foundation

/// Sends GET requests and decodes JSON, retrying when the server is briefly unavailable.
nonisolated struct NetworkClient: Sendable {
    typealias Transport = @Sendable (URLRequest) async throws -> (Data, URLResponse)

    private nonisolated enum Constants {
        /// One delay per retry.
        static let retryDelays: [Duration] = [.milliseconds(500), .seconds(1), .seconds(2)]
        static let transientURLErrors: Set<URLError.Code> = [.timedOut, .networkConnectionLost, .cannotConnectToHost]
        static let relativeSegments: Set<String> = ["", ".", ".."]
    }

    var baseURL: URL
    var transport: Transport = { try await URLSession.shared.data(for: $0) }
    var retryDelays: [Duration] = Constants.retryDelays

    @concurrent
    func get<Response: Decodable & Sendable>(_ endpoint: some Endpoint) async throws -> Response {
        var url = baseURL
        for component in endpoint.pathComponents {
            // Escaping keeps "/" inside a segment, but "." and ".." would still
            // be resolved as relative steps.
            guard !Constants.relativeSegments.contains(component) else { throw NetworkError.notFound }
            url.append(component: component)
        }
        if !endpoint.queryItems.isEmpty {
            url.append(queryItems: endpoint.queryItems)
        }
        let request = URLRequest(url: url)
        var attempt = 0
        while true {
            do {
                return try await fetchOnce(request)
            } catch where attempt < retryDelays.count && Self.isTransient(error) {
                try await Task.sleep(for: retryDelays[attempt])
                attempt += 1
            }
        }
    }

    private func fetchOnce<Response: Decodable>(_ request: URLRequest) async throws -> Response {
        let (data, response) = try await transport(request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? HTTPStatus.assumedForNonHTTP
        switch status {
        case HTTPStatus.success: return try JSONDecoder().decode(Response.self, from: data)
        case HTTPStatus.notFound: throw NetworkError.notFound
        default: throw NetworkError.httpStatus(status)
        }
    }

    private static func isTransient(_ error: any Error) -> Bool {
        if let error = error as? NetworkError { return error.isTransient }
        guard let error = error as? URLError else { return false }
        return Constants.transientURLErrors.contains(error.code)
    }
}
