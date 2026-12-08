import Foundation
import Testing
@testable import Deckmaster

struct LimitlessClientTests {
    @Test func listsTournamentsWithItsQuery() async throws {
        let urls = LockedBox<[URL]>([])
        let client = LimitlessClient(network: NetworkClient(baseURL: LimitlessClient.baseURL, transport: { request in
            urls.update { $0.append(request.url!) }
            return (try Fixture.data("limitless-tournaments-expanded"), HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!)
        }))

        let tournaments = try await client.tournaments(format: .expanded, limit: 50)

        #expect(tournaments.count == 3)
        #expect(urls.value.first?.absoluteString == "https://play.limitlesstcg.com/api/tournaments?game=PTCG&format=EXPANDED&limit=50")
    }

    @Test func standingsHaveAPath() {
        #expect(LimitlessEndpoint.standings(tournamentID: "abc").pathComponents == ["tournaments", "abc", "standings"])
        #expect(LimitlessEndpoint.standings(tournamentID: "abc").queryItems.isEmpty)
    }

    @Test func decodesTheRecordedResponses() throws {
        let tournaments: [LimitlessTournament] = try Fixture.decode("limitless-tournaments-standard")
        #expect(tournaments.allSatisfy { $0.players != nil })

        let standings: [LimitlessStanding] = try Fixture.decode("limitless-standings")
        #expect(standings.first?.deck?.id == "rockets-honchkrow")
        #expect(standings.contains { $0.deck == nil })
    }
}
