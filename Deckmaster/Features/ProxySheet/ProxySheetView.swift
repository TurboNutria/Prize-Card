import PDFKit
import SwiftUI
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

/// Real-size proxies to print: which cards, which paper, a preview, and
/// Print or Share. It goes inside a navigation stack: its own in a sheet, or
/// the deck picker's.
struct ProxySheetView: View {
    private enum Constants {
        static let printSymbol = "printer"
        static let completeSymbol = "checkmark.seal"
        static let spacing: CGFloat = 8
    }

    @State private var viewModel: ProxySheetViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.closeProxySheet) private var closeProxySheet

    init(viewModel: ProxySheetViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: .zero) {
            options
            preview
        }
        .background(.themeGroupedBackground)
        .navigationTitle(.proxiesTitle)
        .inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(.commonDoneButton) { (closeProxySheet ?? dismiss)() }
            }
            ToolbarItemGroup(placement: .confirmationAction) {
                if let pdf = viewModel.pdf, !viewModel.isRendering {
                    Button(.proxiesPrintButton, systemImage: Constants.printSymbol) { print(pdf) }
                }
                if let fileURL = viewModel.fileURL, !viewModel.isRendering {
                    ShareLink(item: fileURL)
                }
            }
        }
        .task { await viewModel.load() }
    }

    private var options: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            Picker(.proxiesCardsLabel, selection: $viewModel.onlyMissing) {
                Text(.proxiesMissingOption).tag(true)
                Text(viewModel.source.everythingOption).tag(false)
            }
            .pickerStyle(.segmented)
            HStack {
                Text(summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                Spacer()
                Picker(.proxiesPaperLabel, selection: $viewModel.paper) {
                    Text(.proxiesA4Option).tag(PaperSize.a4)
                    Text(.proxiesLetterOption).tag(PaperSize.letter)
                }
                .pickerStyle(.menu)
            }
            Text(.proxiesFooter)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
    }

    @ViewBuilder
    private var preview: some View {
        if let pdf = viewModel.pdf {
            PDFPreview(data: pdf)
        } else if viewModel.state == .loaded {
            ContentUnavailableView {
                EmptyStateLabel(.proxiesCompleteLabel, symbol: Constants.completeSymbol, tone: .success)
            } description: {
                Text(viewModel.source.completeDescription)
            }
        } else {
            ProgressView(.proxiesLoadingLabel)
                .frame(maxHeight: .infinity)
        }
    }

    /// "12 cards · 2 pages".
    private var summary: String {
        [String(localized: .deckCardCountLabel(viewModel.copies.count)), String(localized: .proxiesPageCountLabel(viewModel.pageCount))]
            .joined(separator: TextSeparator.middleDot)
    }

    private func print(_ pdf: Data) {
        let jobName = viewModel.source.fileName
        #if canImport(UIKit)
        let controller = UIPrintInteractionController.shared
        let info = UIPrintInfo.printInfo()
        // A document, not a photo: photo paper would scale the cards off their real size.
        info.outputType = .general
        info.jobName = jobName
        controller.printInfo = info
        controller.printingItem = pdf
        controller.present(animated: true)
        #else
        // No scaling, so the cards print at their real size.
        guard let operation = PDFDocument(data: pdf)?.printOperation(for: .shared, scalingMode: .pageScaleNone, autoRotate: false) else { return }
        operation.jobTitle = jobName
        if let window = NSApp.keyWindow {
            operation.runModal(for: window, delegate: nil, didRun: nil, contextInfo: nil)
        } else {
            operation.run()
        }
        #endif
    }
}

extension EnvironmentValues {
    /// Closes the sheet the proxies are in when they're pushed inside it,
    /// where `dismiss` would only go back.
    @Entry var closeProxySheet: DismissAction?
}
