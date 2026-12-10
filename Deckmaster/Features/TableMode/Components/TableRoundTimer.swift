import SwiftUI

/// The round's 50 minutes, started by hand when the round begins. Counting
/// down, it offers a reset from its menu.
struct TableRoundTimer: View {
    private enum Constants {
        static let symbol = "timer"
    }

    let endsAt: Date?
    let onStart: () -> Void
    let onReset: () -> Void

    var body: some View {
        if let endsAt {
            Menu {
                Button(.tableModeResetTimerButton, systemImage: Constants.symbol, action: onReset)
            } label: {
                Label {
                    Text(timerInterval: Date.now...max(endsAt, .now), countsDown: true)
                        .monospacedDigit()
                } icon: {
                    Image(systemName: Constants.symbol)
                }
                .font(.title3.weight(.semibold))
            }
            .buttonStyle(.glass)
        } else {
            Button(.tableModeStartTimerButton, systemImage: Constants.symbol, action: onStart)
                .font(.callout.weight(.semibold))
                .buttonStyle(.glass)
        }
    }
}
