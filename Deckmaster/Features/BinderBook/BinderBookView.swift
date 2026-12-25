#if os(iOS)
import SwiftData
import SwiftUI

/// A binder opened like a real one, with the Duo held as a book: two pages
/// of nine pockets, the fold as the spine.
struct BinderBookView: View {
    private enum Constants {
        static let notFoundSymbol = "book.closed"
    }

    @Query private var binders: [Binder]

    init(binderID: UUID) {
        var descriptor = FetchDescriptor<Binder>(predicate: #Predicate { $0.uuid == binderID })
        descriptor.fetchLimit = 1
        _binders = Query(descriptor)
    }

    var body: some View {
        if let binder = binders.first, binder.isAlive {
            BinderBookContentView(binder: binder)
        } else {
            ContentUnavailableView { EmptyStateLabel(.binderDetailNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
                .themeBackdrop(.quiet)
        }
    }
}
#endif
