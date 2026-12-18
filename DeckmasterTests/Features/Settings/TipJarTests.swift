import Foundation
import StoreKit
import StoreKitTest
import Testing
@testable import Deckmaster

@MainActor
final class TipJarTests {
    @Test func tipsAreRepeatableConsumables() async throws {
        let url = try #require(Bundle(for: Self.self).url(forResource: "Tips", withExtension: "storekit"))
        let session = try SKTestSession(contentsOf: url)
        session.disableDialogs = true
        session.clearTransactions()
        defer { session.clearTransactions() }

        let products = try await TipJar.products()
        #expect(products.map(\.id) == TipJar.ids)
        #expect(products.allSatisfy { $0.type == .consumable })
        let tip = try #require(products.first)
        for _ in 0..<2 {
            let purchase = try await session.buyProduct(identifier: tip.id)
            let result = try #require(await Transaction.latest(for: tip.id))
            #expect(result.unsafePayloadValue.id == purchase.id)
            #expect(await TipJar.finish(result))
        }
    }
}
