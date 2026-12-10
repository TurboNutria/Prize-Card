import SwiftUI

/// "Game 3 · you go first" in a round; "You go first" for a one-tap match.
struct TableTurnLine: View {
    /// Nil outside a round.
    let gameNumber: Int?
    let wentFirst: Bool?

    var body: some View {
        if let text {
            Text(text)
                .font(.title3.weight(.semibold))
        }
    }

    private var text: LocalizedStringResource? {
        switch (gameNumber, wentFirst) {
        case (let game?, true): .tableModeGameFirstLabel(game)
        case (let game?, false): .tableModeGameSecondLabel(game)
        case (let game?, nil): .tableModeGameLabel(game)
        case (nil, true): .tableModeGoFirstLabel
        case (nil, false): .tableModeGoSecondLabel
        case (nil, nil): nil
        }
    }
}
