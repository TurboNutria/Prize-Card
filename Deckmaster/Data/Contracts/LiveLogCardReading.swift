import Foundation

/// The catalog side of showing a Live log's cards.
nonisolated protocol LiveLogCardReading: Sendable {
    /// The catalog's English name for each name in another language, keyed
    /// by the name as the log writes it. Names it can't match are left out.
    func englishNames(for names: [String], language: LiveLogLanguage) async throws -> [String: String]
    /// The art of these printings, keyed by normalized name: a deck's own
    /// printings, shown instead of the newest one.
    func art(forCardIDs cardIDs: [String]) async throws -> [String: URL]
}
