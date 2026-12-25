import SwiftUI

/// The browsing cache's size and a way to clear it. The art kept for the
/// trainer's own cards is shown apart, since clearing leaves it alone.
struct ImageCacheRow: View {
    private enum Constants {
        static let spacing: CGFloat = 4
        static let symbol = "photo.stack"
        static let emptySize = 0
    }

    let usage: ImageDiskUsage?
    let onClear: () -> Void

    @State private var isConfirming = false

    var body: some View {
        LabeledContent {
            Button(.settingsClearImagesButton, role: .destructive) {
                isConfirming = true
            }
            .buttonStyle(.borderless)
            .disabled(usage?.browsing == Constants.emptySize)
        } label: {
            Label {
                VStack(alignment: .leading, spacing: Constants.spacing) {
                    Text(.settingsCardImagesLabel)
                    if let usage {
                        Group {
                            Text(Int64(usage.browsing), format: .byteCount(style: .file))
                            if usage.kept > Constants.emptySize {
                                Text(.settingsKeptImagesLabel(Int64(usage.kept).formatted(.byteCount(style: .file))))
                            }
                        }
                        .font(.footnote)
                        .foregroundStyle(.themeSecondaryText)
                        .monospacedDigit()
                    }
                }
            } icon: {
                SymbolTileView(symbol: Constants.symbol, tone: .images)
            }
        }
        .confirmationDialog(.settingsClearImagesTitle, isPresented: $isConfirming, titleVisibility: .visible) {
            Button(.settingsClearImagesConfirmButton, role: .destructive, action: onClear)
        } message: {
            Text(.settingsClearImagesMessage)
        }
    }
}
