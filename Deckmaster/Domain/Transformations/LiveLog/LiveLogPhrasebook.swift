import Foundation

/// How Live words each line, per language. The word order changes too much
/// between languages to translate one table into another.
///
/// In the patterns, `{P}` is the player the line is about (for a Knock Out,
/// the Pokémon's owner) and `{Q}` is the other player the line names.
nonisolated struct LiveLogPhrasebook: Sendable {
    typealias Build = @Sendable (LiveLogCaptures) -> LiveLogAction?

    struct Phrase: Sendable {
        let pattern: String
        let build: Build

        init(_ pattern: String, _ build: @escaping Build) {
            self.pattern = pattern
            self.build = build
        }
    }

    let language: LiveLogLanguage
    let setupHeader: String
    /// Finds the player names before they are known.
    let openingHand: String
    let turnHeader: String
    /// `reason` is the sentence before the winner's.
    let ending: String
    /// Words in the ending's first sentence, checked in this order.
    let endingReasons: [(LiveGameEnding.Reason, [String])]
    let phrases: [Phrase]

    static func book(for language: LiveLogLanguage) -> LiveLogPhrasebook {
        switch language {
        case .english: english
        case .spanish: spanish
        }
    }

    static let english = LiveLogPhrasebook(
        language: .english,
        setupHeader: "Setup",
        openingHand: #"^(?<player>\S+) drew \d+ cards for the opening hand\.$"#,
        turnHeader: #"^{P}'s Turn$"#,
        ending: #"^(?<reason>.+?)\. {P} wins\.$"#,
        endingReasons: [
            (.concede, ["conceded"]),
            (.prizes, ["Prize"]),
            (.deckOut, ["deck", "draw"]),
            (.noPokemon, ["Pokémon"]),
        ],
        phrases: [
            Phrase(#"^{P} drew (?<count>\d+) cards for the opening hand\.$"#) { .drewOpeningHand(count: $0.int("count") ?? 0) },
            Phrase(#"^{P} took a mulligan\.$"#) { _ in .mulligan(count: 1) },
            Phrase(#"^{P} took (?<count>\d+) mulligans\.$"#) { .mulligan(count: $0.int("count") ?? 1) },
            Phrase(#"^(?i)cards (?:revealed|shown) .*mulligan.*$"#) { _ in .mulliganReveal },
            Phrase(#"^{P} played (?<card>.+) to the Active Spot\.$"#) { .playedPokemon(card: $0["card"], toActive: true) },
            Phrase(#"^{P} played (?<card>.+) to the Bench\.$"#) { .playedPokemon(card: $0["card"], toActive: false) },
            Phrase(#"^{P} played (?<card>.+) to the Stadium spot\.$"#) { .playedStadium(card: $0["card"]) },
            Phrase(#"^{P} played (?<card>.+)\.$"#) { .playedTrainer(card: $0["card"]) },
            Phrase(#"^{P} evolved (?<from>.+?) to (?<to>.+) (?:in the Active Spot|on the Bench)\.$"#) {
                .evolved(from: $0["from"], to: $0["to"])
            },
            Phrase(#"^{P} attached (?<card>.+?) to (?<to>.+) (?:in the Active Spot|on the Bench)\.$"#) {
                .attached(card: $0["card"], to: $0["to"])
            },
            // Live adds the Weakness sentence after the first one.
            Phrase(#"^{P}'s (?<pokemon>.+?) used (?<move>.+) on {Q}'s (?<target>.+?) for (?<damage>\d+) damage\."#) {
                .attacked(pokemon: $0["pokemon"], move: $0["move"], target: $0["target"], damage: $0.int("damage") ?? 0)
            },
            Phrase(#"^{P}'s (?<pokemon>.+?) used (?<move>.+)\.$"#) { .used(pokemon: $0["pokemon"], move: $0["move"]) },
            Phrase(#"^{P}'s (?<pokemon>.+) was Knocked Out!$"#) { .knockedOut(pokemon: $0["pokemon"]) },
            Phrase(#"^{P} took a Prize card\.$"#) { _ in .tookPrizes(count: 1) },
            Phrase(#"^{P} took (?<count>\d+) Prize cards\.$"#) { .tookPrizes(count: $0.int("count") ?? 1) },
            Phrase(#"^A card was added to {P}'s hand\.$"#) { _ in .addedToHand(card: nil) },
            Phrase(#"^(?<card>.+) was added to {P}'s hand\.$"#) { .addedToHand(card: $0["card"]) },
            Phrase(#"^{P} retreated (?<pokemon>.+) to the Bench\.$"#) { .retreated(pokemon: $0["pokemon"]) },
            Phrase(#"^{P}'s (?<pokemon>.+) is now in the Active Spot\.$"#) { .becameActive(pokemon: $0["pokemon"]) },
            Phrase(#"^{P} drew a card\.$"#) { _ in .drew(card: nil) },
            Phrase(#"^{P} drew (?<count>\d+) cards\.$"#) { .drewCards(count: $0.int("count") ?? 0) },
            Phrase(#"^{P} drew (?<card>.+)\.$"#) { $0.cardName("card").map { .drew(card: $0) } },
            Phrase(#"^{P} discarded (?<count>\d+) cards\.$"#) { .discardedCards(count: $0.int("count") ?? 0) },
            Phrase(#"^{P} discarded (?<card>.+)\.$"#) { $0.cardName("card").map { .discarded(card: $0) } },
            Phrase(#"^(?<count>\d+) cards were discarded from {P}'s (?<pokemon>.+)\.$"#) {
                .discardedFrom(pokemon: $0["pokemon"], count: $0.int("count") ?? 0)
            },
            Phrase(#"^(?<card>.+) was discarded from {P}'s (?<pokemon>.+)\.$"#) { .discarded(card: $0["card"]) },
            Phrase(#"^{P} ended their turn\.$"#) { _ in .endedTurn },
            Phrase(#"^Damage breakdown:$"#) { _ in .damageBreakdown },
        ]
    )

    static let spanish = LiveLogPhrasebook(
        language: .spanish,
        setupHeader: "Preparación",
        openingHand: #"^(?<player>\S+) ha robado \d+ cartas de la mano inicial\.$"#,
        turnHeader: #"^Turno de {P}$"#,
        ending: #"^(?<reason>.+?)\. {P} ha ganado\.$"#,
        endingReasons: [
            (.concede, ["rendido"]),
            (.prizes, ["Premio"]),
            (.deckOut, ["baraja", "robar"]),
            (.noPokemon, ["Pokémon"]),
        ],
        phrases: [
            Phrase(#"^{P} ha robado (?<count>\d+) cartas de la mano inicial\.$"#) { .drewOpeningHand(count: $0.int("count") ?? 0) },
            Phrase(#"^{P} ha declarado un mulligan\.$"#) { _ in .mulligan(count: 1) },
            Phrase(#"^{P} ha declarado (?<count>\d+) mulligans\.$"#) { .mulligan(count: $0.int("count") ?? 1) },
            Phrase(#"^Cartas mostradas por el mulligan.*$"#) { _ in .mulliganReveal },
            Phrase(#"^{P} ha puesto en juego a (?<card>.+) en el Puesto Activo\.$"#) { .playedPokemon(card: $0["card"], toActive: true) },
            Phrase(#"^{P} ha puesto en juego a (?<card>.+) en la Banca\.$"#) { .playedPokemon(card: $0["card"], toActive: false) },
            Phrase(#"^{P} ha puesto en juego la carta de Estadio (?<card>.+)\.$"#) { .playedStadium(card: $0["card"]) },
            Phrase(#"^{P} ha jugado (?<card>.+)\.$"#) { .playedTrainer(card: $0["card"]) },
            Phrase(#"^{P} ha hecho que (?:el|la) (?<from>.+?) (?:del Puesto Activo|en Banca|en la Banca) evolucione a (?<to>.+)\.$"#) {
                .evolved(from: $0["from"], to: $0["to"])
            },
            Phrase(#"^{P} ha unido (?<card>.+?) al? (?<to>.+?) en (?:el Puesto Activo|la Banca)\.$"#) {
                .attached(card: $0["card"], to: $0["to"])
            },
            Phrase(#"^{P} ha unido (?<card>.+?) al? (?<to>.+)\.$"#) { .attached(card: $0["card"], to: $0["to"]) },
            Phrase(#"^(?:El|La) (?<pokemon>.+) de {P} ha infligido (?<damage>\d+) puntos de daño usando (?<move>.+) contra (?:el|la) (?<target>.+) de {Q}\."#) {
                .attacked(pokemon: $0["pokemon"], move: $0["move"], target: $0["target"], damage: $0.int("damage") ?? 0)
            },
            Phrase(#"^(?:El|La) (?<pokemon>.+) de {P} ha usado (?<move>.+)\.$"#) { .used(pokemon: $0["pokemon"], move: $0["move"]) },
            Phrase(#"^¡(?:El|La) (?<pokemon>.+) de {P} ha quedado Fuera de Combate!$"#) { .knockedOut(pokemon: $0["pokemon"]) },
            Phrase(#"^{P} ha cogido una carta de Premio\.$"#) { _ in .tookPrizes(count: 1) },
            Phrase(#"^{P} ha cogido (?<count>\d+) cartas de Premio\.$"#) { .tookPrizes(count: $0.int("count") ?? 1) },
            Phrase(#"^Se ha añadido (?i:una carta) a la mano de {P}\.$"#) { _ in .addedToHand(card: nil) },
            Phrase(#"^Se ha añadido (?<card>.+) a la mano de {P}\.$"#) { .addedToHand(card: $0["card"]) },
            Phrase(#"^{P} ha retirado a (?<pokemon>.+) a la Banca\.$"#) { .retreated(pokemon: $0["pokemon"]) },
            Phrase(#"^(?:El|La) (?<pokemon>.+) de {P} pasa a estar en el Puesto Activo\.$"#) { .becameActive(pokemon: $0["pokemon"]) },
            Phrase(#"^{P} ha robado una carta\.$"#) { _ in .drew(card: nil) },
            Phrase(#"^{P} ha robado (?<count>\d+) cartas\.$"#) { .drewCards(count: $0.int("count") ?? 0) },
            Phrase(#"^{P} ha robado (?<card>.+)\.$"#) { $0.cardName("card").map { .drew(card: $0) } },
            Phrase(#"^{P} ha descartado (?<count>\d+) cartas\.$"#) { .discardedCards(count: $0.int("count") ?? 0) },
            Phrase(#"^{P} ha descartado (?<card>.+)\.$"#) { $0.cardName("card").map { .discarded(card: $0) } },
            Phrase(#"^Se han descartado (?<count>\d+) cartas del? (?<pokemon>.+) de {P}\.$"#) {
                .discardedFrom(pokemon: $0["pokemon"], count: $0.int("count") ?? 0)
            },
            Phrase(#"^Se ha descartado (?<card>.+?) del? (?<pokemon>.+) de {P}\.$"#) { .discarded(card: $0["card"]) },
            Phrase(#"^{P} ha terminado su turno\.$"#) { _ in .endedTurn },
            Phrase(#"^Resumen del daño:$"#) { _ in .damageBreakdown },
        ]
    )
}

/// The named groups of one matched line.
nonisolated struct LiveLogCaptures {
    let match: NSTextCheckingResult
    let line: String

    /// Empty when the group didn't take part, which the patterns rule out
    /// for the groups they read this way.
    subscript(name: String) -> String {
        value(name) ?? ""
    }

    func value(_ name: String) -> String? {
        let range = match.range(withName: name)
        guard range.location != NSNotFound, let swiftRange = Range(range, in: line) else { return nil }
        return String(line[swiftRange])
    }

    func int(_ name: String) -> Int? {
        value(name).flatMap { Int($0) }
    }

    /// Nil for "3 cards and played them…": a count where a name would go
    /// means the line is one the phrasebook doesn't know.
    func cardName(_ name: String) -> String? {
        guard let card = value(name), let first = card.first, !first.isNumber else { return nil }
        return card
    }
}
