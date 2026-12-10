import SwiftUI

/// How a foldable is being held. The hinge only says how far it's open, so
/// the window's shape tells laptop from book: the Duo's fold runs across the
/// inner screen's short side.
nonisolated enum HingePosture: Equatable, Sendable {
    /// No hinge, or the system isn't reporting one.
    case none
    case closed
    case flat
    /// Half open with the fold across the screen: the top half stands up,
    /// the bottom half lies on the table.
    case laptop
    /// Half open with the fold down the middle, held like a book.
    case book

    init(fold: HingeFold, isTall: Bool) {
        self = switch fold {
        case .none: .none
        case .closed: .closed
        case .open: .flat
        case .halfOpen: isTall ? .laptop : .book
        }
    }
}

/// What the hinge reports, before the window's shape is known.
nonisolated enum HingeFold: Equatable, Sendable {
    case none
    case closed
    case halfOpen
    case open
}

extension EnvironmentValues {
    /// Set at the window's root by `readsHingePosture()`.
    @Entry var hingePosture: HingePosture = .none
}
