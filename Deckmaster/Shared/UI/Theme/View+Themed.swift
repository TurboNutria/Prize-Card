import SwiftUI

extension View {
    /// Replaces a grouped List's or Form's page color. Rows keep the system
    /// color unless they also get `themedRowBackground()`. On the Mac a Form is
    /// grouped too, as System Settings draws them, rather than bare columns.
    func themedGroupedList() -> some View {
        scrollContentBackground(.hidden)
            .background(.themeGroupedBackground)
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

    /// The theme's surface behind list rows.
    func themedRowBackground() -> some View {
        listRowBackground(Rectangle().fill(.themeSurface))
    }
}
