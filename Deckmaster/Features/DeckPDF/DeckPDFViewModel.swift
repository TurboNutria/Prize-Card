import Foundation
import Observation

/// A snapshot of the deck and editable player details for this export only.
@Observable
final class DeckPDFViewModel {
    let deckName: String
    let listText: String
    let cardCount: Int
    var fullName = ""
    var playerID: String
    var birthYear = ""
    var preview: DeckPDFFile?
    var failedToRender = false

    init(deckName: String, list: DeckList, playerID: String?) {
        self.deckName = deckName
        listText = PTCGLCodec.encode(list)
        cardCount = list.cardCount
        self.playerID = playerID ?? ""
    }

    private var playerName: String {
        fullName.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    var validPlayerID: String? {
        guard playerID.allSatisfy({ ($0.isASCII && $0.isNumber) || $0.isWhitespace || $0 == "-" }) else { return nil }
        return PlayerIDFormat.normalized(playerID)
    }

    var validBirthYear: String? {
        let year = birthYear.trimmingCharacters(in: .whitespacesAndNewlines)
        let currentYear = Calendar(identifier: .gregorian).component(.year, from: .now)
        guard year.count == 4, let number = Int(year), (1900...currentYear).contains(number) else { return nil }
        return year
    }

    var canPreview: Bool {
        cardCount > 0 && !playerName.isEmpty && validPlayerID != nil && validBirthYear != nil
    }

    func makePreview() {
        guard cardCount > 0, !playerName.isEmpty, let validPlayerID, let validBirthYear else { return }
        guard let data = DeckPDFRenderer.render(
            deckName: deckName, listText: listText, playerName: playerName,
            playerID: validPlayerID, birthYear: validBirthYear
        ) else {
            failedToRender = true
            return
        }
        preview = DeckPDFFile(data: data, deckName: deckName)
    }
}
