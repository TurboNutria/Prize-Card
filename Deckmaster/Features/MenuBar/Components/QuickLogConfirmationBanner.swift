#if os(macOS)
import SwiftUI

/// "Win logged · Dragapult ex 7–3–0", with Undo for a few seconds.
struct QuickLogConfirmationBanner: View {
    private enum Constants {
        static let symbol = "checkmark.circle.fill"
    }

    let result: MatchResult
    let deck: Deck?
    let onUndo: () -> Void

    var body: some View {
        HStack {
            Label {
                Text(message)
            } icon: {
                Image(systemName: Constants.symbol).symbolTone(.success).drawsOnAppear()
            }
            .font(.callout)
            Spacer()
            Button(.quickLogUndoButton, action: onUndo)
        }
        .transition(.opacity)
    }

    private var message: LocalizedStringResource {
        let name = deck?.name ?? ""
        let record = deck?.record.recordText ?? ""
        return switch result {
        case .win: .quickLogLoggedWinLabel(name, record)
        case .loss: .quickLogLoggedLossLabel(name, record)
        case .tie: .quickLogLoggedTieLabel(name, record)
        }
    }
}
#endif
