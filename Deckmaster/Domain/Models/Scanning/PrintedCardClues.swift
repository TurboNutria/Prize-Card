import Foundation

/// What the camera read from a card, reduced to what identifies it.
///
/// Modern cards print a strip at the bottom: regulation mark, set code with
/// language and number over the official count ("J DLR EN 003/103",
/// "G SVI ES 003/198"). Older cards only print the number ("185/193"),
/// so the name helps. Promos have no official count: newer ones print the
/// code with a bare number ("G SVP EN 085"), older ones a prefixed number
/// ("SWSH001", "SM217").
nonisolated struct PrintedCardClues: Equatable, Sendable {
    /// Every code that looks like the strip's, most likely first.
    /// Text in the card's own language can look like a code too ("POR EN"),
    /// so the matcher keeps the first one the catalog knows.
    var setCodes: [String]
    var number: CardNumber?
    var officialCount: Int?
    var regulationMark: String?
    /// Every line, normalized like card names, to look for the name in.
    var normalizedLines: [String]

    init(setCodes: [String] = [], number: CardNumber? = nil, officialCount: Int? = nil, regulationMark: String? = nil, normalizedLines: [String] = []) {
        self.setCodes = setCodes
        self.number = number
        self.officialCount = officialCount
        self.regulationMark = regulationMark
        self.normalizedLines = normalizedLines
    }

    var setCode: String? {
        setCodes.first
    }

    var isEmpty: Bool {
        setCodes.isEmpty && number == nil && normalizedLines.isEmpty
    }

    static func parse(_ lines: [String]) -> PrintedCardClues {
        var clues = PrintedCardClues(normalizedLines: lines.map(NameNormalizer.normalize).filter { !$0.isEmpty })
        var otherCodes: [String] = []
        for line in lines {
            let text = line.uppercased()
            let numberMatch = text.firstMatch(of: numberPattern)
            if clues.number == nil, let numberMatch {
                clues.number = CardNumber(fixingDigits(String(numberMatch.1)))
                clues.officialCount = Int(fixingDigits(String(numberMatch.2)).filter(\.isNumber))
            }
            // A code counts beside a number, or alone on its line: never inside rules text.
            let isStrip = numberMatch != nil
            let codeMatch = isStrip ? text.firstMatch(of: codePattern) : text.trimmingCharacters(in: .whitespaces).wholeMatch(of: codePattern)
            guard let codeMatch else { continue }
            let code = String(codeMatch.2)
            if isStrip {
                if !clues.setCodes.contains(code) { clues.setCodes.append(code) }
            } else if !otherCodes.contains(code) {
                otherCodes.append(code)
            }
            if clues.regulationMark == nil, let mark = codeMatch.1 { clues.regulationMark = String(mark) }
        }
        clues.setCodes += otherCodes.filter { !clues.setCodes.contains($0) }
        if clues.number == nil { clues.readPromoNumber(in: lines) }
        return clues
    }

    /// "003/103", "TG01/TG30", "185 / 193"; OCR may read zeros as O.
    nonisolated(unsafe) private static let numberPattern = /\b([A-Z]{0,4}[0-9O]{1,3}[A-Z]?)\s*\/\s*([A-Z]{0,4}[0-9O]{1,3})\b/

    /// Only when no "number/count" was read, so a figure in rules text never
    /// beats the real strip.
    private mutating func readPromoNumber(in lines: [String]) {
        for line in lines {
            let text = line.uppercased()
            if let strip = text.firstMatch(of: Self.promoStripPattern) {
                number = CardNumber(Self.fixingDigits(String(strip.3)))
                let code = String(strip.2)
                setCodes.removeAll { $0 == code }
                setCodes.insert(code, at: setCodes.startIndex)
                if regulationMark == nil, let mark = strip.1 { regulationMark = String(mark) }
                return
            }
            if let promo = text.firstMatch(of: Self.promoNumberPattern) {
                number = CardNumber(String(promo.1) + Self.fixingDigits(String(promo.2)))
                return
            }
        }
    }

    /// "G SVP EN 085", "MEP EN 001": the strip's code, then a number with no count.
    nonisolated(unsafe) private static let promoStripPattern = /(?:\b([D-Z])\s+)?\b([A-Z][A-Z0-9]{1,3})\s?(?:EN|ES|FR|DE|IT|PT)(?:-BR)?\s+([0-9O]{1,3})\b/

    /// "SWSH001", "SM217", "XY01", "BW01", "DP01", "HGSS01": the black star
    /// promos from Diamond & Pearl to Sword & Shield.
    nonisolated(unsafe) private static let promoNumberPattern = /\b(SWSH|HGSS|SM|XY|BW|DP)\s?([0-9O]{1,3})\b/

    /// "J DLR EN" or "DLREN": an optional regulation mark, the code, then the
    /// language the card was printed in. Set codes are the same in every language.
    nonisolated(unsafe) private static let codePattern = /(?:\b([D-Z])\s+)?\b([A-Z][A-Z0-9]{1,3})\s?(?:EN|ES|FR|DE|IT|PT)(?:-BR)?\b/

    private static func fixingDigits(_ token: String) -> String {
        // Only the digit run is fixed, so prefixes like "TG" keep their letters.
        guard let range = token.firstRange(of: /[0-9O]+/) else { return token }
        return token.replacingCharacters(in: range, with: token[range].replacing("O", with: "0"))
    }
}
