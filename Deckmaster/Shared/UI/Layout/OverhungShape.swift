import SwiftUI

/// A shape whose top edge starts `overhang` below its frame's, for a pane
/// that what comes first on it stands proud of.
nonisolated struct OverhungShape<Base: InsettableShape>: InsettableShape {
    var base: Base
    var overhang: CGFloat

    var animatableData: CGFloat {
        get { overhang }
        set { overhang = newValue }
    }

    func path(in rect: CGRect) -> Path {
        base.path(in: rect.divided(atDistance: overhang, from: .minYEdge).remainder)
    }

    func inset(by amount: CGFloat) -> OverhungShape<Base.InsetShape> {
        OverhungShape<Base.InsetShape>(base: base.inset(by: amount), overhang: overhang)
    }
}
