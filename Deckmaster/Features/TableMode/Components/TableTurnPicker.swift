import SwiftUI

/// Who goes first in the next game, or not noted when neither is chosen.
struct TableTurnPicker: View {
    private enum Constants {
        static let width: CGFloat = 200
    }

    @Binding var wentFirst: Bool?

    var body: some View {
        Picker(.tableModeTurnLabel, selection: $wentFirst) {
            Text(.tableModeFirstOption).tag(Bool?.some(true))
            Text(.tableModeSecondOption).tag(Bool?.some(false))
        }
        .pickerStyle(.segmented)
        .controlSize(.extraLarge)
        .frame(width: Constants.width)
    }
}
