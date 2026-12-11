import SwiftUI

/// A preview of the image, a switch for the deck's record or, for a tournament
/// or session, its list, and the share sheet.
struct DeckImageView: View {
    private enum Constants {
        static let previewPadding: CGFloat = 16
        static let previewBorderWidth: CGFloat = 1
        static let failedSymbol = "photo.badge.exclamationmark"
    }

    @State private var viewModel: DeckImageViewModel
    /// Rendered once loaded and again when a switch changes, not on every redraw.
    @State private var rendered: PlatformImage?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    init(viewModel: DeckImageViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Constants.previewPadding) {
                    if viewModel.content.event == nil {
                        Toggle(.deckImageRecordToggle, isOn: $viewModel.includesRecord)
                            .padding(.horizontal)
                    } else if !viewModel.content.sections.isEmpty {
                        Toggle(.deckImageListToggle, isOn: $viewModel.includesList)
                            .padding(.horizontal)
                    }
                    if let rendered {
                        Image(platformImage: rendered)
                            .resizable()
                            .scaledToFit()
                            .clipShape(.containerRect)
                            // The image is painted in the page's own colours, so its edge needs a line.
                            .overlay {
                                RoundedRectangle.containerRect
                                    .strokeBorder(.separator, lineWidth: Constants.previewBorderWidth)
                            }
                            .accessibilityLabel(Text(.deckImageTitle))
                    }
                }
                .padding(Constants.previewPadding)
            }
            .background(.themeGroupedBackground)
            .overlay {
                if rendered == nil {
                    if viewModel.state == .loaded {
                        ContentUnavailableView { EmptyStateLabel(.deckImageFailedLabel, symbol: Constants.failedSymbol, tone: .danger) }
                    } else {
                        ProgressView(.deckImageLoadingLabel)
                    }
                }
            }
            .navigationTitle(.deckImageTitle)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonDoneButton) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if let rendered {
                        let title = viewModel.content.title
                        ShareLink(item: DeckImageFile(image: rendered, name: title), preview: SharePreview(title, image: Image(platformImage: rendered)))
                    }
                }
            }
            .task {
                await viewModel.load()
                render()
            }
            .onChange(of: viewModel.includesRecord) { render() }
            .onChange(of: viewModel.includesList) { render() }
            .onChange(of: theme) { render() }
            .onChange(of: colorScheme) { render() }
        }
        .sheetFrame()
    }

    private func render() {
        guard viewModel.state == .loaded else { return }
        rendered = DeckImageRenderer.render(
            content: viewModel.content,
            images: viewModel.images,
            includesRecord: viewModel.includesRecord,
            includesList: viewModel.includesList,
            theme: theme,
            colorScheme: colorScheme
        )
    }
}
