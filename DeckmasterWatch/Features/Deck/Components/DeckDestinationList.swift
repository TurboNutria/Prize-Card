import SwiftUI

/// The deck's testing session in progress, or casual.
struct DeckDestinationList: View {
    @Environment(\.dismiss) private var dismiss
    let viewModel: DeckViewModel

    var body: some View {
        List(viewModel.destinations, id: \.self) { destination in
            Button {
                viewModel.destination = destination
                dismiss()
            } label: {
                HStack {
                    Text(viewModel.title(for: destination))
                    Spacer(minLength: 0)
                    if destination == viewModel.destination {
                        Image(systemName: "checkmark")
                            .foregroundStyle(.tint)
                    }
                }
            }
        }
    }
}
