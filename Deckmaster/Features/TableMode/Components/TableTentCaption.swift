import SwiftUI

/// The tent has no room for a footer, so where the match goes is also the
/// menu that changes it, when the deck has more than one place to log to.
struct TableTentCaption: View {
    private enum Constants {
        static let symbol = "chevron.up.chevron.down"
    }

    @Bindable var viewModel: TableModeViewModel

    var body: some View {
        if viewModel.destinations.count > 1 {
            Menu {
                Picker(.tableModeDestinationLabel, selection: $viewModel.destination) {
                    ForEach(viewModel.destinations, id: \.self) { destination in
                        Text(TableDestinationMenu.title(of: destination)).tag(destination)
                    }
                }
                .pickerStyle(.inline)
            } label: {
                HStack {
                    caption
                    Image(systemName: Constants.symbol)
                        .font(.caption.bold())
                        .foregroundStyle(.themeSecondaryText)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(.tableModeDestinationLabel))
            .accessibilityValue(Text(TableDestinationMenu.title(of: viewModel.destination)))
        } else {
            caption
        }
    }

    private var caption: some View {
        TableEventCaption(destination: viewModel.destination, roundNumber: viewModel.roundNumber)
    }
}
