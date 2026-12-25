import SwiftUI

extension View {
    /// Lays a grouped List or Form over the theme's backdrop. Rows keep the
    /// system color unless they also get `themedRowBackground()`. On the Mac a
    /// Form is grouped too, as System Settings draws them, rather than bare columns.
    func themedGroupedList() -> some View {
        scrollContentBackground(.hidden)
            .themeBackdrop(.quiet)
            #if os(macOS)
            .formStyle(.grouped)
            #endif
    }

    /// A glass button filled with the main colour. The app's text colour
    /// would otherwise replace the label's usual white, and the accent can be
    /// too light under it in dark mode, so it takes the theme's fill.
    func themedProminentButtonStyle() -> some View {
        buttonStyle(.glassProminent)
            .tint(ThemeColor.themeFill)
            .foregroundStyle(.themeOnAccent)
    }

    /// A button on a pane of glass: pressed into it, as glass can't sit on glass.
    func insetButtonStyle() -> some View {
        buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            .tint(InsetButtonTint())
            .foregroundStyle(.themeText)
    }

    /// A glass button, or on a pane of glass one pressed into it.
    func glassButtonStyle() -> some View {
        modifier(GlassButtonModifier())
    }

    /// The theme's surface behind list rows, letting the backdrop through. Not
    /// glass: a form's rows would each blur the page on their own.
    func themedRowBackground() -> some View {
        listRowBackground(Rectangle().fill(.themeSurface.opacity(ThemedRow.opacity)))
    }
}

private struct GlassButtonModifier: ViewModifier {
    @Environment(\.isOnGlass) private var isOnGlass

    func body(content: Content) -> some View {
        if isOnGlass {
            content.insetButtonStyle()
        } else {
            content.buttonStyle(.glass)
        }
    }
}

private enum ThemedRow {
    static let opacity = 0.55
}

/// The system mixes some of a button's tint into what's behind it: white
/// lifts the button off dark glass, and grey presses it gently into light.
private struct InsetButtonTint: ShapeStyle {
    func resolve(in environment: EnvironmentValues) -> Color {
        environment.colorScheme == .dark ? .white : .gray
    }
}
