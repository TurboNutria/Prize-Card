import SwiftUI

/// Searches MapKit for the venue as you type. Pushed from the tournament editor.
struct VenueSearchView: View {
    private enum Constants {
        static let typingPause: Duration = .milliseconds(300)
        static let promptSymbol = "mappin.and.ellipse"
    }

    let onPick: (TournamentVenue) -> Void

    @State private var viewModel: VenueSearchViewModel
    @State private var query = ""
    @Environment(\.dismiss) private var dismiss

    init(viewModel: VenueSearchViewModel, onPick: @escaping (TournamentVenue) -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onPick = onPick
    }

    var body: some View {
        List {
            Section {
                ForEach(viewModel.results, id: \.self) { venue in
                    Button {
                        onPick(venue)
                        dismiss()
                    } label: {
                        VenueRow(venue: venue)
                    }
                }
            } footer: {
                if let searchError = viewModel.searchError {
                    Text(searchError).foregroundStyle(.red)
                }
            }
            .themedRowBackground()
        }
        .themedGroupedList()
        .overlay {
            if query.isEmpty {
                ContentUnavailableView {
                    EmptyStateLabel(.venueSearchPromptLabel, symbol: Constants.promptSymbol, tone: .play)
                } description: {
                    Text(.venueSearchPromptDescription)
                        .foregroundStyle(.themeSecondaryText)
                }
            }
        }
        .searchableAlwaysVisible(text: $query, prompt: Text(.venueSearchFieldPrompt))
        .navigationTitle(.tournamentEditorVenueLabel)
        .inlineNavigationTitle()
        .task(id: query) {
            try? await Task.sleep(for: Constants.typingPause)
            guard !Task.isCancelled else { return }
            await viewModel.search(query)
        }
    }
}
