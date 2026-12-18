import StoreKit

enum TipJar {
    static let ids = ["deckmaster.tip.coffee", "deckmaster.tip.lunch", "deckmaster.tip.generous", "deckmaster.tip.super"]

    static func products() async throws -> [Product] {
        let products = try await Product.products(for: ids)
        return ids.compactMap { id in products.first { $0.id == id } }
    }

    // Pending approvals and interrupted purchases can arrive after the sheet closes.
    static func observeTransactions() async {
        for await result in Transaction.updates {
            await finish(result)
        }
    }

    @discardableResult
    static func finish(_ result: VerificationResult<Transaction>) async -> Bool {
        guard case .verified(let transaction) = result,
              ids.contains(transaction.productID),
              transaction.productType == .consumable,
              transaction.revocationDate == nil else { return false }
        await transaction.finish()
        return true
    }
}
