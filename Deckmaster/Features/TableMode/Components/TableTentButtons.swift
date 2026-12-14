import SwiftUI

/// The tent's button side: Win and Loss share the height, with Tie and Undo in
/// a row below, and Time called on a row of its own during a round, so its
/// words fit on the narrow cover screen.
struct TableTentButtons: View {
    private enum Constants {
        static let spacing: CGFloat = 12
        static let rowHeight: CGFloat = 56
        static let undoWidth: CGFloat = 64
        static let minimumScale = 0.8
        static let undoSymbol = "arrow.uturn.backward"
        static let timeCalledSymbol = "stopwatch"
    }

    let viewModel: TableModeViewModel

    var body: some View {
        VStack(spacing: Constants.spacing) {
            result(.win, isLarge: true)
            result(.loss, isLarge: true)
            HStack(spacing: Constants.spacing) {
                result(.tie, isLarge: false)
                Button { viewModel.undo() } label: {
                    Image(systemName: Constants.undoSymbol)
                        .frame(width: Constants.undoWidth)
                        .frame(maxHeight: .infinity)
                }
                .buttonStyle(.glass)
                .accessibilityLabel(Text(.tableModeUndoButton))
                .disabled(!viewModel.canUndo)
            }
            .frame(height: Constants.rowHeight)
            if viewModel.round != nil {
                Button { viewModel.callTime() } label: {
                    Label(.tableModeTimeCalledButton, systemImage: Constants.timeCalledSymbol)
                        .font(.callout.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(Constants.minimumScale)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .buttonStyle(.glass)
                .frame(height: Constants.rowHeight)
            }
        }
    }

    private func result(_ result: MatchResult, isLarge: Bool) -> some View {
        Button(result.title) { viewModel.log(result) }
            .buttonStyle(TableResultButtonStyle(tint: result.tint, isLarge: isLarge))
    }
}
