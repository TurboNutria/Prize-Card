import SwiftData
import SwiftUI

/// A community list as the deck page would show it, with what the collection
/// covers. "Use This List" goes on to the import review.
struct CommunityListPreviewView: View {
    private enum Constants {
        static let failedSymbol = "exclamationmark.triangle"
    }

    @State private var viewModel: CommunityListPreviewViewModel
    @State private var review: ImportReviewViewModel?
    private let onCreated: (UUID) -> Void

    @Query private var owned: [OwnedCard]

    init(viewModel: CommunityListPreviewViewModel, onCreated: @escaping (UUID) -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onCreated = onCreated
    }

    var body: some View {
        GlassPage {
            GlassSection {
                CommunityListSourceRows(summary: viewModel.summary, format: viewModel.format)
            }
            if viewModel.state == .loaded {
                loaded
            }
        }
        .themeBackdrop(.quiet)
        .scrollLocked(when: viewModel.state != .loaded)
        .overlay { overlay }
        .navigationTitle(.communityPreviewTitle)
        .inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(.communityPreviewUseButton) { review = viewModel.makeReview() }
                    .disabled(viewModel.state != .loaded)
            }
        }
        .task { await viewModel.load() }
        .navigationDestination(isPresented: isReviewing) {
            if let review {
                ImportReviewView(viewModel: review, onCreated: onCreated)
            }
        }
    }

    @ViewBuilder
    private var loaded: some View {
        let data = CommunityListPreviewData(
            lines: viewModel.lines,
            owned: owned.map(\.copies),
            format: viewModel.format
        )
        GlassSection(title: Text(.deckDetailRulesHeader)) {
            DeckValidationRows(validation: data.validation)
        }
        GlassSection(title: Text(.deckDetailCollectionHeader)) {
            DeckCollectionRow(cardCount: data.cardCount, missingCount: data.missingCount)
        } footer: {
            if data.notFoundCount > .zero {
                Text(.communityPreviewNotFoundFooter(data.notFoundCount))
            }
        }
        ForEach(data.sections) { section in
            CommunityListGridSection(section: section)
        }
    }

    @ViewBuilder
    private var overlay: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView(.importReviewLoadingLabel)
        case .failed(let message):
            ContentUnavailableView {
                EmptyStateLabel(.importReviewFailedLabel, symbol: Constants.failedSymbol, tone: .danger)
            } description: {
                Text(message)
                    .foregroundStyle(.themeSecondaryText)
            } actions: {
                Button(.commonTryAgainButton) {
                    Task { await viewModel.load() }
                }
            }
        case .loaded:
            EmptyView()
        }
    }

    private var isReviewing: Binding<Bool> {
        Binding { review != nil } set: { if !$0 { review = nil } }
    }
}
