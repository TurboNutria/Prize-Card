import SwiftUI

/// Shown instead of the app when its data won't open: what happened, and the
/// ways out, from the gentlest to the one that sets the data file aside.
struct StoreRecoveryView: View {
    private enum Constants {
        static let symbol = "externaldrive.badge.exclamationmark"
        static let rebuildSymbol = "arrow.clockwise.icloud"
        static let restoreSymbol = "icloud.and.arrow.down"
        static let maxWidth: CGFloat = 600
    }

    @State private var viewModel: StoreRecoveryViewModel
    @State private var isConfirmingRestore = false

    init(viewModel: StoreRecoveryViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Form {
            Group {
                Section {
                    ContentUnavailableView {
                        EmptyStateLabel(.storeRecoveryTitle, symbol: Constants.symbol, tone: .warning)
                    } description: {
                        Text(.storeRecoveryMessage)
                            .foregroundStyle(.themeSecondaryText)
                    } actions: {
                        Button(.commonTryAgainButton) { viewModel.perform(.retry) }
                            .themedProminentButtonStyle()
                    }
                    if viewModel.isStillFailing {
                        Text(.storeRecoveryStillFailingMessage).foregroundStyle(.red)
                    }
                    if let actionError = viewModel.actionError {
                        Text(actionError).foregroundStyle(.red)
                    }
                }
                Section {
                    Button(.storeRecoveryRebuildCatalogButton, systemImage: Constants.rebuildSymbol) {
                        viewModel.perform(.rebuildCatalog)
                    }
                } footer: {
                    Text(.storeRecoveryRebuildCatalogFooter)
                }
                Section {
                    Button(.storeRecoveryRestoreButton, systemImage: Constants.restoreSymbol, role: .destructive) {
                        isConfirmingRestore = true
                    }
                    .confirmationDialog(.storeRecoveryRestoreConfirmTitle, isPresented: $isConfirmingRestore, titleVisibility: .visible) {
                        Button(.storeRecoveryRestoreButton, role: .destructive) { viewModel.perform(.restoreFromICloud) }
                    } message: {
                        Text(.storeRecoveryRestoreConfirmMessage)
                    }
                } footer: {
                    Text(.storeRecoveryRestoreFooter)
                }
                Section {
                    DisclosureGroup {
                        Text(verbatim: viewModel.errorDetails)
                            .font(.footnote.monospaced())
                            .textSelection(.enabled)
                    } label: {
                        Text(.storeRecoveryDetailsLabel)
                    }
                }
            }
            .themedRowBackground()
        }
        .formStyle(.grouped)
        .scrollContentBackground(.hidden)
        .frame(maxWidth: Constants.maxWidth)
        .frame(maxWidth: .infinity)
        .themeBackdrop(.quiet)
    }
}

#Preview {
    StoreRecoveryView(viewModel: StoreRecoveryViewModel(stores: AppStores { throw CocoaError(.fileReadCorruptFile) }))
}
