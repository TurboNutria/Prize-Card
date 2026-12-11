import SwiftUI

extension EnvironmentValues {
    /// Set by `WideLayoutReader` for the sections its layouts share.
    @Entry var wideLayoutNamespace: Namespace.ID?
}

extension View {
    /// The same section in two layouts of a page that are different views,
    /// such as one scroll view against two: when the page switches, it moves
    /// into its new place instead of fading out in one and in at the other.
    /// Where a section stays the same view, a `Layout` moving it is smoother.
    ///
    /// - Parameter resizes: Whether it also grows or shrinks on the way.
    ///   Leave it off for text, which would rewrap at every width between;
    ///   then each copy keeps its size, pinned at `anchor`, and they crossfade.
    func movesBetweenWideLayouts(_ id: some Hashable, resizes: Bool = false, anchor: UnitPoint = .topLeading) -> some View {
        modifier(WideLayoutPieceModifier(id: AnyHashable(id), resizes: resizes, anchor: anchor))
    }
}

private struct WideLayoutPieceModifier: ViewModifier {
    let id: AnyHashable
    let resizes: Bool
    let anchor: UnitPoint

    @Environment(\.wideLayoutNamespace) private var namespace

    func body(content: Content) -> some View {
        if let namespace {
            content.matchedGeometryEffect(id: id, in: namespace, properties: resizes ? .frame : .position, anchor: anchor)
        } else {
            content
        }
    }
}
