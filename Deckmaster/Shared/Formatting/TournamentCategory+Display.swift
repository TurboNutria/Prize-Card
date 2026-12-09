import Foundation

nonisolated extension TournamentCategory {
    var title: LocalizedStringResource {
        switch self {
        case .leagueChallenge: .tournamentCategoryLeagueChallengeLabel
        case .leagueCup: .tournamentCategoryLeagueCupLabel
        case .regional: .tournamentCategoryRegionalLabel
        case .international: .tournamentCategoryInternationalLabel
        case .worlds: .tournamentCategoryWorldsLabel
        case .online: .tournamentCategoryOnlineLabel
        }
    }

    /// The few letters a passport stamp has room for: "LC", "CUP".
    var stampTitle: LocalizedStringResource {
        switch self {
        case .leagueChallenge: .tournamentCategoryLeagueChallengeStamp
        case .leagueCup: .tournamentCategoryLeagueCupStamp
        case .regional: .tournamentCategoryRegionalStamp
        case .international: .tournamentCategoryInternationalStamp
        case .worlds: .tournamentCategoryWorldsStamp
        case .online: .tournamentCategoryOnlineStamp
        }
    }
}
