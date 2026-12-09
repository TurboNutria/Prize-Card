extension Tournament {
    /// What the trainer page and the passport stamp need, as a plain value.
    var stamp: TournamentStamp {
        TournamentStamp(
            id: uuid,
            name: name,
            date: date,
            category: category,
            city: category.hasVenue ? city : nil,
            placing: placing,
            playerCount: playerCount,
            record: record,
            isFinished: isFinished
        )
    }
}
