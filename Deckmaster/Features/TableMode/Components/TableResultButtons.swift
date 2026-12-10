import SwiftUI

/// Win and Loss fill the half; Tie is rarer, so it gets less room.
struct TableResultButtons: View {
    private enum Constants {
        static let spacing: CGFloat = 12
        static let tieWidth: CGFloat = 104
    }

    let onLog: (MatchResult) -> Void

    var body: some View {
        HStack(spacing: Constants.spacing) {
            button(.win)
            button(.loss)
            button(.tie)
                .frame(width: Constants.tieWidth)
        }
    }

    private func button(_ result: MatchResult) -> some View {
        Button(result.title) { onLog(result) }
            .buttonStyle(TableResultButtonStyle(tint: result.tint, isLarge: result != .tie))
    }
}
