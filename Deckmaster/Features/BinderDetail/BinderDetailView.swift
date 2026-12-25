import SwiftData
import SwiftUI

struct BinderDetailView: View {
    private enum Constants {
        static let notFoundSymbol = "book.closed"
    }

    @State private var viewModel: BinderDetailViewModel
    @Query private var binders: [Binder]

    init(viewModel: BinderDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
        let binderID = viewModel.binderID
        var descriptor = FetchDescriptor<Binder>(predicate: #Predicate { $0.uuid == binderID })
        descriptor.fetchLimit = 1
        _binders = Query(descriptor)
    }

    var body: some View {
        if let binder = binders.first, binder.isAlive {
            BinderDetailContentView(binder: binder, viewModel: viewModel)
        } else {
            ContentUnavailableView { EmptyStateLabel(.binderDetailNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
                .themeBackdrop(.quiet)
        }
    }
}
