import FoundationModels

/// What the model fills in when explaining suggestions.
@Generable
nonisolated struct SuggestionExplanationsOutput {
    @Generable
    nonisolated struct Item {
        @Guide(description: "Copy the exact suggestion id without the label or quotes")
        var id: String
        @Guide(description: "One short sentence on why it matters for this deck, without numbers or percentages")
        var sentence: String
    }

    @Guide(description: "Every suggestion given, most important first")
    var items: [Item]
}

/// What the model fills in when advising on matchups.
@Generable
nonisolated struct MatchupAdviceOutput {
    @Generable
    nonisolated struct Tech {
        @Guide(description: "A card name copied exactly from the tech candidates")
        var name: String
        @Guide(description: "One short practice question about when to try the printed effect")
        var reason: String
    }

    @Guide(description: "Two short sentences naming the recorded matchups and a practice goal")
    var summary: String
    @Guide(description: "Up to three tech candidates worth trying", .maximumCount(3))
    var techs: [Tech]
}
