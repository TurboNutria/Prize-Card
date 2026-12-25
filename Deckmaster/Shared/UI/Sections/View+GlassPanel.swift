import SwiftUI

extension EnvironmentValues {
    /// Whether a view is already on a pane of glass, where another can't sit.
    @Entry var isOnGlass = false
}

extension View {
    /// A pane of glass over a page's graphic. In dark mode it takes on some of
    /// the page's colour, so text on it stays readable over the graphic's
    /// brightest light. On another pane it's a plain translucent one with a
    /// border, as glass can't sit on glass.
    func glassPanel(_ shape: some InsettableShape, isInteractive: Bool = false) -> some View {
        modifier(GlassPanel(shape: shape, isInteractive: isInteractive, isOverCamera: false))
    }

    /// A pane over the live camera, which can show any colour at all: it
    /// carries much more of the surface's, so text on it stays readable.
    func cameraGlassPanel(_ shape: some InsettableShape) -> some View {
        modifier(GlassPanel(shape: shape, isInteractive: false, isOverCamera: true))
    }

    /// A page's opening pane: its name and what matters most about it.
    func glassPlate() -> some View {
        // The glass goes on the content, not in its background: inside a
        // `GlassEffectContainer` that would draw it over the content.
        padding(GlassPanelConstants.platePadding)
            .glassPanel(.containerRect)
            .headerDepth(.containerRect)
    }

    /// A plate that what comes first on it, such as a binder's cover, stands
    /// proud of by `overhang`. This glass does go in the background, or its
    /// lit rim would cross the cover. So keep it out of any
    /// `GlassEffectContainer`.
    func glassPlate(overhang: CGFloat) -> some View {
        padding(GlassPanelConstants.platePadding)
            .environment(\.isOnGlass, true)
            .background {
                let shape = OverhungShape(base: .containerRect, overhang: overhang)
                Color.clear.glassPanel(shape).headerDepth(shape)
            }
    }

    /// Only the opening panel casts a shadow. Keep it on the plate's
    /// silhouette, behind the glass, so text and artwork don't cast it too.
    func headerDepth(_ shape: some Shape) -> some View {
        background {
            shape.fill(.black.opacity(GlassPanelConstants.headerShade))
                .blur(radius: GlassPanelConstants.shadowRadius)
                .offset(y: GlassPanelConstants.shadowOffset)
                .allowsHitTesting(false)
        }
    }

    /// Content lets a little of the page colour through without a glass rim.
    func contentPanel(_ shape: some Shape) -> some View {
        background(ContentSurface(), in: shape)
    }
}

private struct ContentSurface: ShapeStyle {
    func resolve(in environment: EnvironmentValues) -> Color {
        let solid = environment.accessibilityReduceTransparency || environment.colorSchemeContrast == .increased
        let opacity = environment.colorScheme == .dark ? 0.88 : 0.76
        return ThemeColor(role: .surface).resolve(in: environment).opacity(solid ? 1 : opacity)
    }
}

/// Generic types cannot hold static stored properties.
private enum GlassPanelConstants {
    static let darkTint = 0.22
    static let cameraTint = 0.65
    static let nestedOpacity = 0.5
    static let platePadding: CGFloat = 16
    static let headerShade = 0.095
    static let shadowRadius: CGFloat = 12
    static let shadowOffset: CGFloat = 7
}

private struct GlassPanel<S: InsettableShape>: ViewModifier {
    let shape: S
    let isInteractive: Bool
    let isOverCamera: Bool

    @Environment(\.self) private var environment

    func body(content: Content) -> some View {
        if environment.isOnGlass {
            content
                .background(.themeSurface.opacity(GlassPanelConstants.nestedOpacity), in: shape)
                .tintedBorder(shape)
        } else {
            // It needs no border: glass lights its own rim, in the colours
            // around it.
            content
                .environment(\.isOnGlass, true)
                .glassEffect(glass.interactive(isInteractive), in: shape)
        }
    }

    private var glass: Glass {
        if isOverCamera {
            .regular.tint(ThemeColor.themeSurface.resolve(in: environment).opacity(GlassPanelConstants.cameraTint))
        } else if environment.colorScheme == .dark {
            .regular.tint(ThemeColor.themeGroupedBackground.resolve(in: environment).opacity(GlassPanelConstants.darkTint))
        } else {
            .regular
        }
    }
}
