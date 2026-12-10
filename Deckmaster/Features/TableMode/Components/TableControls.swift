import SwiftUI

/// The bottom half, lying on the table: the opponent and who goes first,
/// then targets big enough to hit without looking away from the game.
struct TableControls: View {
    private enum Constants {
        static let spacing: CGFloat = 16
        static let rowSpacing: CGFloat = 12
        static let horizontalPadding: CGFloat = 28
        static let topPadding: CGFloat = 24
        static let bottomPadding: CGFloat = 32
    }

    @Bindable var viewModel: TableModeViewModel
    let onPickOpponent: () -> Void

    var body: some View {
        VStack(spacing: Constants.spacing) {
            HStack(spacing: Constants.rowSpacing) {
                TableOpponentButton(name: viewModel.opponent?.name, action: onPickOpponent)
                TableTurnPicker(wentFirst: $viewModel.wentFirst)
            }
            TableResultButtons { viewModel.log($0) }
                .frame(maxHeight: .infinity)
            TableFooter(viewModel: viewModel)
        }
        .padding(.horizontal, Constants.horizontalPadding)
        .padding(.top, Constants.topPadding)
        .padding(.bottom, Constants.bottomPadding)
    }
}
