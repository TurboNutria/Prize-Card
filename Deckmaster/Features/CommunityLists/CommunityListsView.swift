import SwiftData
import SwiftUI

/// The archetypes with recent top lists in the deck's format, most played first.
/// Pushed inside the New deck sheet.
struct CommunityListsView: View {
    private enum Constants {
        static let emptySymbol = "person.2.slash"
        static let failedSymbol = "exclamationmark.triangle"
    }

    @State private var viewModel: CommunityListsViewModel
    let onCreated: (UUID) -> Void

    @Query private var lists: [CachedDeckList]
    @Query private var archetypes: [CachedArchetype]

    init(viewModel: CommunityListsViewModel, onCreated: @escaping (UUID) -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onCreated = onCreated
    }

    var body: some View {
        let groups = groups
        List {
            if !groups.isEmpty {
                Section {
                    ForEach(groups) { group in
                        NavigationLink {
                            CommunityArchetypeListsView(group: group, viewModel: viewModel, onCreated: onCreated)
                        } label: {
                            CommunityArchetypeRow(group: group)
                        }
                    }
                } footer: {
                    footer
                }
                .themedRowBackground()
            }
        }
        .themedGroupedList()
        .overlay {
            if groups.isEmpty { emptyState }
        }
        .refreshable { await viewModel.refresh() }
        .task { await viewModel.loadIfNeeded(hasAnyLists: !lists.isEmpty) }
        .navigationTitle(.communityListsTitle)
        .inlineNavigationTitle()
    }

    private var groups: [CommunityArchetypeGroup] {
        CommunityArchetypeGroup.groups(lists: lists, archetypes: archetypes, format: viewModel.format)
    }

    @ViewBuilder
    private var footer: some View {
        if let lastUpdated = viewModel.lastUpdated {
            Text(.communityListsFooter(lastUpdated.formatted(.relative(presentation: .named))))
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        switch viewModel.refreshState {
        case .updating:
            ProgressView(.communityListsLoadingLabel)
        case .failed(let message):
            ContentUnavailableView {
                EmptyStateLabel(.communityListsFailedLabel, symbol: Constants.failedSymbol, tone: .danger)
            } description: {
                Text(message)
                    .foregroundStyle(.themeSecondaryText)
            } actions: {
                Button(.commonTryAgainButton) {
                    Task { await viewModel.refresh() }
                }
            }
        case .idle:
            ContentUnavailableView {
                EmptyStateLabel(.communityListsEmptyLabel, symbol: Constants.emptySymbol, tone: .decks)
            } description: {
                Text(.communityListsEmptyDescription(String(localized: viewModel.format.title)))
                    .foregroundStyle(.themeSecondaryText)
            } actions: {
                Button(.commonTryAgainButton) {
                    Task { await viewModel.refresh() }
                }
            }
        }
    }
}
