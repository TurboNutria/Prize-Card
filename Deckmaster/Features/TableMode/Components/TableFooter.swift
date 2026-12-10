import SwiftUI

/// Where the match goes, time called for a round, and Undo.
struct TableFooter: View {
    private enum Constants {
        static let timeCalledSymbol = "stopwatch"
        static let undoSymbol = "arrow.uturn.backward"
    }

    @Bindable var viewModel: TableModeViewModel

    var body: some View {
        HStack {
            if viewModel.destinations.count > 1 {
                TableDestinationMenu(destinations: viewModel.destinations, selection: $viewModel.destination)
            }
            if viewModel.round != nil {
                Button(.tableModeTimeCalledButton, systemImage: Constants.timeCalledSymbol) { viewModel.callTime() }
            }
            Spacer()
            Button(.tableModeUndoButton, systemImage: Constants.undoSymbol) { viewModel.undo() }
                .disabled(!viewModel.canUndo)
        }
        .font(.callout.weight(.semibold))
        .buttonStyle(.glass)
        .controlSize(.large)
    }
}
