import SwiftUI

/// The colour a symbol is painted in. Areas follow the theme's main colour;
/// states keep the colours the text beside them already uses, as the match
/// results do. Each keeps its own name so it can be recoloured in one place.
nonisolated struct SymbolTone {
    /// A fixed colour, or `nil` for the theme's main colour.
    let fixed: Color?

    /// The tone's colour where it's drawn.
    func color(in environment: EnvironmentValues) -> Color {
        fixed ?? ThemeColor(role: .accent).resolve(in: environment)
    }

    /// The tone as a fill under `glyphColor`: deeper than the theme's main
    /// colour where that's too light to carry a white glyph.
    func fillColor(in environment: EnvironmentValues) -> Color {
        fixed ?? ThemeColor(role: .fill).resolve(in: environment)
    }

    /// What a glyph on `fillColor` is painted in.
    func glyphColor(in environment: EnvironmentValues) -> Color {
        fixed == nil ? ThemeColor(role: .onAccent).resolve(in: environment) : .white
    }
}

nonisolated extension SymbolTone {
    static var theme: SymbolTone { SymbolTone(fixed: nil) }

    static var collection: SymbolTone { .theme }
    static var decks: SymbolTone { .theme }
    static var play: SymbolTone { .theme }
    static var testing: SymbolTone { .theme }
    static var search: SymbolTone { .theme }
    static var archetypes: SymbolTone { .theme }
    static var appearance: SymbolTone { .theme }
    static var data: SymbolTone { .theme }
    static var images: SymbolTone { .theme }
    static var catalog: SymbolTone { .theme }
    static var neutral: SymbolTone { .theme }

    static var success: SymbolTone { SymbolTone(fixed: .green) }
    static var warning: SymbolTone { SymbolTone(fixed: .orange) }
    static var danger: SymbolTone { SymbolTone(fixed: .red) }
    static var favorite: SymbolTone { SymbolTone(fixed: .yellow) }
}
