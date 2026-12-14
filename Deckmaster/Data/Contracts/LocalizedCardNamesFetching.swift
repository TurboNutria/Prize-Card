/// Card names in the languages Live can be set to. TCGdex gives a card the
/// same id in every language, which links a name back to the catalog.
nonisolated protocol LocalizedCardNamesFetching: Sendable {
    func cardNames(language: LiveLogLanguage) async throws -> [TCGdexCardBrief]
}
