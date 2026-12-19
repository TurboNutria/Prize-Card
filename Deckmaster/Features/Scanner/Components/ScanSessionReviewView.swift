// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import SwiftUI

/// Everything added since the scanner opened, adjustable one copy at a time.
struct ScanSessionReviewView: View {
    private enum Constants {
        static let emptySymbol = "camera.viewfinder"
    }

    let viewModel: ScannerViewModel

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if let error = viewModel.actionError {
                    Label {
                        Text(error)
                    } icon: {
                        Image(systemName: "exclamationmark.triangle.fill").symbolTone(.danger)
                    }
                    .themedRowBackground()
                }
                ForEach(viewModel.session) { entry in
                    ScanSessionRow(
                        entry: entry,
                        showsCopies: viewModel.addsCopies,
                        onAddCopy: { viewModel.addCopy(of: entry) },
                        onRemoveCopy: { viewModel.removeCopy(of: entry) },
                        onUndo: { viewModel.undo(entry) }
                    )
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .scrollLocked(when: viewModel.session.isEmpty)
            .overlay {
                if viewModel.session.isEmpty {
                    ContentUnavailableView { EmptyStateLabel(.scannerReviewEmptyLabel, symbol: Constants.emptySymbol, tone: .collection) }
                }
            }
            .navigationTitle(.scannerReviewTitle(viewModel.addedCount))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(.commonDoneButton) { dismiss() }
                }
            }
        }
    }
}
#endif
