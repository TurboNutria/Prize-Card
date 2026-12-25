/// How a theme prints its backdrop, so themes differ in more than colour.
nonisolated enum ThemePattern {
    /// Classic stays smooth.
    case none
    /// A printed halftone screen.
    case dots
    /// A handheld's ordered dither.
    case dither
    /// Soft spots of light.
    case glow

    /// The shader's switch.
    var kind: Float {
        switch self {
        case .none: 0
        case .dots: 1
        case .dither: 2
        case .glow: 3
        }
    }
}

nonisolated extension AppTheme {
    var pattern: ThemePattern {
        switch self {
        case .classic: .none
        case .pokedex: .dots
        case .green: .dither
        case .pastelPink, .pastelBlue: .glow
        }
    }
}
