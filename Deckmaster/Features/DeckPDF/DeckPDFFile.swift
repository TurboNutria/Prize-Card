import CoreTransferable
import Foundation
import UniformTypeIdentifiers

/// Share the same bytes as the preview without storing player details in a temporary file.
nonisolated struct DeckPDFFile: Transferable, Hashable {
    let data: Data
    let deckName: String

    var filename: String {
        let name = deckName.replacing("/", with: "-").replacing(":", with: "-")
        return "\(name) - Decklist.pdf"
    }

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .pdf) { $0.data }
            .suggestedFileName { $0.filename }
    }
}
