import Foundation

/// A collector number as printed or listed: "001", "SM217", "TG01", "55a", "FOUR".
///
/// Two numbers are equal when their `key` is equal, so "001" equals "1" and
/// "TG01" equals "TG1". `prefix` and `value` let a resolver fall back to the
/// numeric part when one side omits the prefix (PTCGL lists "SMP 217",
/// TCGdex stores "SM217").
nonisolated struct CardNumber: Hashable, Sendable, CustomStringConvertible {
    let prefix: String
    let value: Int?
    let suffix: String
    let key: String

    init(_ raw: String) {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if let parts = Self.split(text) {
            let digits = parts.digits.drop { $0 == "0" }
            let number = digits.isEmpty ? "0" : String(digits)
            prefix = String(parts.prefix)
            value = Int(number)
            suffix = String(parts.suffix)
            key = prefix + number + suffix
        } else {
            prefix = text
            value = nil
            suffix = ""
            key = text
        }
    }

    /// Capital letters, at least one digit, then the rest of the line: what
    /// `/([A-Z]*)([0-9]+)(.*)/` matches whole. Scanned by hand because the set
    /// page numbers every card on each update, and the regex cost it frames.
    private static func split(_ text: String) -> (prefix: Substring, digits: Substring, suffix: Substring)? {
        let prefix = text.prefix { $0.isASCII && $0.isUppercase }
        let rest = text[prefix.endIndex...]
        let digits = rest.prefix { $0.isASCII && $0.isWholeNumber }
        let suffix = rest[digits.endIndex...]
        guard !digits.isEmpty, !suffix.contains(where: \.isNewline) else { return nil }
        return (prefix, digits, suffix)
    }

    var description: String { key }

    static func == (lhs: CardNumber, rhs: CardNumber) -> Bool { lhs.key == rhs.key }
    func hash(into hasher: inout Hasher) { hasher.combine(key) }
}
