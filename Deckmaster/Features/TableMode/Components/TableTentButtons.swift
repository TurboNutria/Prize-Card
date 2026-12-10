import SwiftUI

/// The tent's button side: Win and Loss share the height, with Tie, time
/// called and Undo in a row below.
struct TableTentButtons: View {
    private enum Constants {
        static let spacing: CGFloat = 12
        static let rowHeight: CGFloat = 56
        static let undoWidth: CGFloat = 64
        /// Narrower beside Time called, which needs the room for its words.
        static let tieWidth: CGFloat = 96
        static let minimumScale = 0.7
        static let undoSymbol = "arrow.uturn.backward"
    }

    let viewModel: TableModeViewModel

    var body: some View {
        VStack(spacing: Constants.spacing) {
            result(.win, isLarge: true)
            result(.loss, isLarge: true)
            HStack(spacing: Constants.spacing) {
                result(.tie, isLarge: false)
                    .frame(width: viewModel.round == nil ? nil : Constants.tieWidth)
                if viewModel.round != nil {
                    Button { viewModel.callTime() } label: {
                        Text(.tableModeTimeCalledButton)
                            .font(.callout.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(Constants.minimumScale)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .buttonStyle(.glass)
                }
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
        }
    }

    private func result(_ result: MatchResult, isLarge: Bool) -> some View {
        Button(result.title) { viewModel.log(result) }
            .buttonStyle(TableResultButtonStyle(tint: result.tint, isLarge: isLarge))
    }
}
