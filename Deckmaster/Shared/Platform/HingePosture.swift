import SwiftUI

/// How a foldable is being held. The hinge only says how far it's open, so
/// the window's shape tells laptop from book: the Duo's fold runs across the
/// inner screen's short side.
nonisolated enum HingePosture: Equatable, Sendable {
    /// No hinge, or the system isn't reporting one.
    case none
    case closed
    case flat
    /// Half open with the fold across the inner screen: the top half stands
    /// up, the bottom half lies on the table.
    case laptop
    /// Half open with the fold down the middle of the inner screen, held like a book.
    case book
    /// Standing on its edges, barely open, with the outer screen lit.
    case tent

    /// - Parameter coverSize: The window while the phone was last closed.
    ///   Opening past the outer screen's angle reports half open a moment
    ///   before the app moves to the inner screen, and the outer screen is
    ///   wide in landscape, so until the window changes it's still closed.
    init(fold: HingeFold, windowSize: CGSize, coverSize: CGSize? = nil) {
        self = switch fold {
        case .none: .none
        case .closed: .closed
        case .ajar: .tent
        case .open: .flat
        case .halfOpen where windowSize == coverSize: .closed
        case .halfOpen: windowSize.height > windowSize.width ? .laptop : .book
        }
    }
}

/// What the hinge reports, before the window's shape is known.
nonisolated enum HingeFold: Equatable, Sendable {
    case none
    case closed
    /// Open some way while the system still keeps the outer screen lit, which
    /// it reports as closed with an angle.
    case ajar
    case halfOpen
    case open
}

extension EnvironmentValues {
    /// Set at the window's root by `readsHingePosture()`.
    @Entry var hingePosture: HingePosture = .none
    /// The hinge's angle in radians, set at the window's root by
    /// `readsHingePosture()`. It only changes once the hinge has moved a few
    /// degrees, so it tells a phone being opened from one held still.
    @Entry var hingeAngle: CGFloat = 0
}
