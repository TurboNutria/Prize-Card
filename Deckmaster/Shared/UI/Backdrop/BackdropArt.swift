import Foundation

/// The art a page's backdrop takes its colours from.
nonisolated enum BackdropArt: Hashable, Sendable {
    /// Cards by their images, read together, such as those on a binder's cover.
    case cards([URL])
    case setLogo(URL)
    case photo(Data)
}
