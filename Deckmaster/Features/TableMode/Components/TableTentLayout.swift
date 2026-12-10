import SwiftUI

/// Table mode on the outer screen, with the Duo standing as a tent: the score
/// beside two big buttons when the screen lies on its side, above them when
/// it stands upright.
struct TableTentLayout: View {
    private enum Constants {
        static let spacing: CGFloat = 24
        static let padding: CGFloat = 24
        static let scoreWidth: CGFloat = 270
        /// Keeps the score clear of the close button above it.
        static let closeRoom: CGFloat = 56
    }

    let viewModel: TableModeViewModel
    let onPickOpponent: () -> Void

    @State private var isWide = true

    var body: some View {
        let layout = isWide ? AnyLayout(HStackLayout(spacing: Constants.spacing)) : AnyLayout(VStackLayout(spacing: Constants.spacing))
        layout {
            TableTentScore(viewModel: viewModel, onPickOpponent: onPickOpponent)
                .frame(maxWidth: isWide ? Constants.scoreWidth : .infinity)
                .padding(.top, Constants.closeRoom)
            Group {
                if viewModel.isBetweenRounds, let confirmation = viewModel.confirmation {
                    TableTentRoundSaved(
                        confirmation: confirmation,
                        destination: viewModel.destination,
                        nextRound: viewModel.roundNumber,
                        onNextRound: viewModel.startNextRound,
                        onUndo: viewModel.undo
                    )
                    .transition(.blurReplace)
                } else {
                    TableTentButtons(viewModel: viewModel)
                        .transition(.blurReplace)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(Constants.padding)
        .onGeometryChange(for: Bool.self) { $0.size.width > $0.size.height } action: { isWide = $0 }
    }
}
