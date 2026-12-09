import SwiftUI

/// The deck's testing session in progress, or casual.
struct DeckDestinationPicker: View {
    @Bindable var viewModel: DeckViewModel

    var body: some View {
        Picker(selection: $viewModel.destination) {
            ForEach(viewModel.destinations, id: \.self) { destination in
                Text(title(for: destination)).tag(destination)
            }
        } label: {
            Text(.deckDestinationLabel)
        }
    }

    private func title(for destination: WatchDestination) -> LocalizedStringResource {
        switch destination {
        case .casual: .deckCasualOption
        case .testing, .tournament: .deckTestingOption(viewModel.event(for: destination)?.name ?? "")
        }
    }
}
