/// Play! Pokémon Player IDs are numbers. People paste them with spaces or
/// dashes, so only the digits are kept.
nonisolated enum PlayerIDFormat {
    /// The digits typed, or nil when there are none.
    static func normalized(_ text: String) -> String? {
        let digits = String(text.filter(\.isASCIIDigit))
        return digits.isEmpty ? nil : digits
    }
}

private extension Character {
    nonisolated var isASCIIDigit: Bool {
        isASCII && isNumber
    }
}
