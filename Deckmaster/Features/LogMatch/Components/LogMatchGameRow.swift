import SwiftUI

/// One game: its result, and who went first.
struct LogMatchGameRow: View {
    let number: Int
    @Binding var game: LogMatchViewModel.GameInput

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(.logMatchGameLabel(number))
                Spacer()
                Picker(.logMatchTurnLabel, selection: $game.wentFirst) {
                    Text(.logMatchWentFirstOption).tag(Bool?.some(true))
                    Text(.logMatchWentSecondOption).tag(Bool?.some(false))
                    Text(.logMatchTurnUnknownOption).tag(Bool?.none)
                }
                .pickerStyle(.menu)
                .labelsHidden()
            }
            Picker(.logMatchGameLabel(number), selection: $game.result) {
                ForEach(MatchResult.allCases, id: \.self) { result in
                    Text(result.title).tag(Optional(result))
                }
            }
            .pickerStyle(.segmented)
        }
    }
}
