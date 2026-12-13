import SwiftUI
import UniformTypeIdentifiers

struct DeckPDFPreview: View {
    let file: DeckPDFFile
    let close: DismissAction

    @State private var isSaving = false
    @State private var saveFailed = false

    var body: some View {
        PDFPreview(data: file.data)
            .background(.themeGroupedBackground)
            .navigationTitle(file.deckName)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItemGroup(placement: .primaryAction) {
                    Button(.commonSaveButton, systemImage: "square.and.arrow.down") { isSaving = true }
                    Button(.proxiesPrintButton, systemImage: "printer") {
                        PDFPrinter.present(file.data, jobName: file.filename, actualSize: false)
                    }
                    ShareLink(item: file, preview: SharePreview(file.filename))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(.commonDoneButton) { close() }
                }
            }
            .fileExporter(isPresented: $isSaving, item: file, contentTypes: [.pdf], defaultFilename: file.filename) { result in
                if case .failure = result { saveFailed = true }
            }
            .alert(.deckPdfSaveFailedTitle, isPresented: $saveFailed) {}
    }
}
