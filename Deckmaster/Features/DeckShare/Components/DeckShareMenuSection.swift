import SwiftUI

/// The deck page's share options, also shown when a deck in the Decks grid
/// is long-pressed.
struct DeckShareMenuSection: View {
    private enum Constants {
        static let copySymbol = "doc.on.doc"
        static let shareSymbol = "square.and.arrow.up"
        static let pdfSymbol = "doc.text"
        static let imageSymbol = "photo"
        static let proxiesSymbol = "printer"
    }

    let deckName: String
    /// The PTCGL list.
    let exportText: String
    let onShare: (DeckShareKind) -> Void

    var body: some View {
        Section {
            Button(.deckDetailCopyListButton, systemImage: Constants.copySymbol) {
                Pasteboard.copy(exportText)
            }
            ShareLink(item: exportText, subject: Text(deckName)) {
                Label(.deckDetailShareListButton, systemImage: Constants.shareSymbol)
            }
            Button(.deckPdfTitle, systemImage: Constants.pdfSymbol) { onShare(.pdf) }
            Button(.deckImageTitle, systemImage: Constants.imageSymbol) { onShare(.image) }
            Button(.proxiesTitle, systemImage: Constants.proxiesSymbol) { onShare(.proxies) }
        }
    }
}
