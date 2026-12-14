import SwiftUI

/// The setup, then one section per turn.
struct GameLogTurnsView: View {
    let log: LiveGameLog
    let art: [String: LiveCardArt]

    var body: some View {
        section(Text(.gameLogSetupHeader), events: log.setup)
        ForEach(log.turns, id: \.number) { turn in
            section(
                Text(turn.side == .you ? .gameLogTurnYouHeader(turn.number) : .gameLogTurnOpponentHeader(turn.number)),
                events: turn.events
            )
        }
    }

    private func section(_ title: Text, events: [LiveLogEvent]) -> some View {
        GlassSection(title: title, titleStyle: .secondary) {
            ForEach(Array(events.enumerated()), id: \.offset) { _, event in
                GameLogEventRow(event: event, language: log.language, art: art)
            }
        }
    }
}
