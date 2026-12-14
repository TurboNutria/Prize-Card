/// The Prize cards each side has left after a turn. Turn zero is the setup.
nonisolated struct LivePrizeCount: Hashable, Sendable {
    nonisolated enum Constants {
        static let startingPrizes = 6
    }

    var turn: Int
    var you: Int
    var opponent: Int

    mutating func apply(_ events: [LiveLogEvent]) {
        for event in events.flatMap({ [$0] + $0.details }) {
            guard case .tookPrizes(let count) = event.action, let side = event.side else { continue }
            switch side {
            case .you: you = max(0, you - count)
            case .opponent: opponent = max(0, opponent - count)
            }
        }
    }
}
