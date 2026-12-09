import Foundation

/// The two lines at the foot of the passport, in the style of a real
/// passport's machine-readable zone: capitals, digits and "<" as filler.
/// They're decoration; nothing reads them.
nonisolated enum PassportMachineLines {
    nonisolated enum Constants {
        static let width = 32
        static let filler: Character = "<"
        static let prefix = "P<PRZ<"
        static let separator = "<<"
        static let recordDigits = 3
    }

    /// "P<PRZ<ALEX<ROMERO<<<<<<<<<<<<<<<" and "2847193<<142W088L009T<<260822<<<".
    static func lines(name: String, playerID: String?, record: WinLossRecord?, since: Date?, calendar: Calendar = .current) -> [String] {
        let nameField = machineText(name)
        var second: [String] = []
        if let playerID { second.append(playerID) }
        if let record {
            second.append("\(padded(record.wins))W\(padded(record.losses))L\(padded(record.ties))T")
        }
        if let since {
            let parts = calendar.dateComponents([.year, .month, .day], from: since)
            second.append(String(format: "%02d%02d%02d", (parts.year ?? 0) % 100, parts.month ?? 0, parts.day ?? 0))
        }
        return [
            filled(Constants.prefix + nameField),
            filled(second.joined(separator: Constants.separator)),
        ]
    }

    /// "Àlex  Romero-Gil" becomes "ALEX<ROMERO<GIL": letters and digits without
    /// accents, anything else as one filler.
    static func machineText(_ text: String) -> String {
        let folded = text.folding(options: [.diacriticInsensitive, .widthInsensitive], locale: Locale(identifier: "en_US_POSIX")).uppercased()
        var result = ""
        for character in folded {
            if character.isASCII && (character.isLetter || character.isNumber) {
                result.append(character)
            } else if result.last != Constants.filler, !result.isEmpty {
                result.append(Constants.filler)
            }
        }
        while result.last == Constants.filler { result.removeLast() }
        return result
    }

    private static func padded(_ value: Int) -> String {
        let digits = String(min(value, 999))
        return String(repeating: "0", count: max(0, Constants.recordDigits - digits.count)) + digits
    }

    /// Cut or filled with "<" to the line's width.
    private static func filled(_ line: String) -> String {
        let cut = String(line.prefix(Constants.width))
        return cut + String(repeating: Constants.filler, count: Constants.width - cut.count)
    }
}
