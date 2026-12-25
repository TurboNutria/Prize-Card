import SwiftUI

extension View {
    /// The theme's graphic behind a page. It fills the window: under the bars,
    /// and under the sidebar, whose glass floats over it.
    func themeBackdrop(_ mood: BackdropMood = .lively) -> some View {
        modifier(BackdropModifier(backdrop: BackdropView(mood: mood)))
    }

    /// The same graphic in the colours of the page's art. Until those are
    /// read it takes `placeholder`'s, or the theme's.
    func artBackdrop(_ art: BackdropArt?, placeholder: DominantColors? = nil, mood: BackdropMood = .lively) -> some View {
        modifier(BackdropModifier(backdrop: ArtBackdropView(art: art, placeholder: placeholder, mood: mood)))
    }

    /// Opens a sheet over a backdrop at part of the screen's height. The
    /// system makes those of glass, and any glass on it comes out as a flat
    /// grey fill, so this gives the sheet a plain background instead.
    func partialHeightSheet(_ detent: PresentationDetent) -> some View {
        presentationDetents([detent])
            .presentationBackground(.themeGroupedBackground)
    }
}

private struct BackdropModifier<Backdrop: View>: ViewModifier {
    let backdrop: Backdrop

    func body(content: Content) -> some View {
        content
            // What scrolls under the bar fades into the graphic, rather than
            // behind a plain slab laid over it.
            .scrollEdgeEffectStyle(.soft, for: .top)
            .background { backdrop.ignoresSafeArea() }
    }
}
