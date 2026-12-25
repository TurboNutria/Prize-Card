
extension CardHue {
    /// Close to the colours printed on the cards, softened to sit beside the slate theme.
    nonisolated var color: PlatformColor {
        switch self {
        case .grass: PlatformColor(hex: 0x5FA343)
        case .fire: PlatformColor(hex: 0xE4572E)
        case .water: PlatformColor(hex: 0x2F8FD8)
        case .lightning: PlatformColor(hex: 0xE8B923)
        case .psychic: PlatformColor(hex: 0x9B5BB5)
        case .fighting: PlatformColor(hex: 0xB5651D)
        case .darkness: PlatformColor(hex: 0x2F4F5A)
        case .metal: PlatformColor(hex: 0x8A9AA6)
        case .dragon: PlatformColor(hex: 0xB8952B)
        case .fairy: PlatformColor(hex: 0xE07AA8)
        case .colorless: PlatformColor(hex: 0xB8B4A8)
        case .item: PlatformColor(hex: 0x3C7DC4)
        case .supporter: PlatformColor(hex: 0xE0812F)
        case .stadium: PlatformColor(hex: 0x4E9E5C)
        case .tool: PlatformColor(hex: 0x8A5BB5)
        }
    }
}

nonisolated extension DominantColors {
    /// A card type's colour, until the card's art has been read.
    init(hue: CardHue) {
        self.init(main: OKLab(hue.color))
    }
}
