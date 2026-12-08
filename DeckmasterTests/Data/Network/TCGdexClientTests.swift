import Foundation
import Testing
@testable import Deckmaster

struct TCGdexClientTests {
    @Test func retriesWhenTheServerIsBrieflyDown() async throws {
        let stub = TransportStub(statuses: [503, 503, 200])
        let set = try await client(stub).set(id: "sv02")

        #expect(set.id == "sv02")
        #expect(stub.urls.value.count == 3)
        #expect(stub.urls.value.first?.absoluteString == "https://api.tcgdex.net/v2/en/sets/sv02")
    }

    @Test func givesUpAfterTheLastRetry() async throws {
        let stub = TransportStub(statuses: [503, 503, 503, 503])
        await #expect(throws: NetworkError.httpStatus(503)) {
            try await client(stub).set(id: "sv02")
        }
        #expect(stub.urls.value.count == 4)
    }

    @Test func doesNotRetryAMissingCard() async throws {
        let stub = TransportStub(statuses: [404])
        await #expect(throws: NetworkError.notFound) {
            try await client(stub).card(id: "nope-001")
        }
        #expect(stub.urls.value.count == 1)
    }

    @Test func anIdStaysInsideItsOwnPathSegment() async throws {
        let stub = TransportStub(statuses: [200])
        _ = try await client(stub).set(id: "../cards/sv02?x#y")
        #expect(stub.urls.value.first?.absoluteString == "https://api.tcgdex.net/v2/en/sets/..%2Fcards%2Fsv02%3Fx%23y")
    }

    @Test func aRelativeIdIsNeverRequested() async throws {
        let stub = TransportStub(statuses: [])
        for id in ["..", ".", ""] {
            await #expect(throws: NetworkError.notFound) {
                try await client(stub).card(id: id)
            }
        }
        #expect(stub.urls.value.isEmpty)
    }

    private func client(_ stub: TransportStub) -> TCGdexClient {
        TCGdexClient(network: NetworkClient(baseURL: TCGdexClient.baseURL, transport: stub.respond, retryDelays: [.zero, .zero, .zero]))
    }
}

/// Answers with the given statuses in order, using the sv02 fixture as body.
private nonisolated final class TransportStub: Sendable {
    let urls = LockedBox<[URL]>([])
    private let statuses: LockedBox<[Int]>

    init(statuses: [Int]) {
        self.statuses = LockedBox(statuses)
    }

    func respond(_ request: URLRequest) async throws -> (Data, URLResponse) {
        let url = try #require(request.url)
        urls.update { $0.append(url) }
        var status = 200
        statuses.update { status = $0.isEmpty ? 200 : $0.removeFirst() }
        let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)!
        let body = status == 200 ? try Fixture.data("tcgdex-set-sv02") : Data("No available server".utf8)
        return (body, response)
    }
}
