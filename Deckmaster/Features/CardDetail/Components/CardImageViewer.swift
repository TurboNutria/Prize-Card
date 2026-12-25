import SwiftUI

/// The card's high-resolution art filling the screen, to pinch and pan, over
/// a backdrop in its colours.
struct CardImageViewer: View {
    private enum Constants {
        /// A card's corners are rounded about 3 mm on its 63 mm width.
        static let cornerRatio: CGFloat = 3 / 63
        /// A sheet on the Mac opens at its content's size, which is nothing until the art loads.
        static let macMinSize = CGSize(width: 480, height: 640)
        static let unavailableSymbol = "photo.badge.exclamationmark"
    }

    let cardName: String
    let imageBaseURL: URL?
    let variant: CardVariant

    @Environment(\.artwork) private var artwork
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var image: PlatformImage?
    @State private var failed = false

    var body: some View {
        NavigationStack {
            Group {
                if let image {
                    ZoomableImageView(
                        image: image,
                        cornerRatio: Constants.cornerRatio,
                        variant: variant,
                        allowsTilt: !reduceMotion && scenePhase == .active
                    )
                        .ignoresSafeArea()
                        .accessibilityLabel(Text(cardName))
                        .accessibilityAddTraits(.isImage)
                } else if failed || imageBaseURL == nil {
                    ContentUnavailableView { EmptyStateLabel(.cardImageViewerUnavailableLabel, symbol: Constants.unavailableSymbol, tone: .neutral) }
                } else {
                    ProgressView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            #if os(macOS)
            .frame(minWidth: Constants.macMinSize.width, minHeight: Constants.macMinSize.height)
            #endif
            .artBackdrop(imageBaseURL.map { .cards([$0]) })
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
            }
        }
        .sheetFrame()
        .task(id: imageBaseURL) {
            guard let imageBaseURL else { return }
            image = artwork.cachedCard(imageBaseURL, quality: .high)
            guard image == nil else { return }
            failed = false
            do {
                image = try await artwork.card(imageBaseURL, quality: .high)
            } catch {
                failed = true
            }
        }
    }
}
