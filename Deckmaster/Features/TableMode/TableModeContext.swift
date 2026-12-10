import Foundation

/// The screen Table mode opens from, which picks the deck and where its
/// matches go. Only Play, a deck and an event open it.
enum TableModeContext: Hashable, Identifiable {
    case play
    case deck(UUID)
    case tournament(UUID)
    case testingSession(UUID)

    var id: Self { self }

    /// The screen on top: the last pushed page, else the sidebar's choice.
    init?(selection: SidebarItem, path: [Route]) {
        if let route = path.last {
            switch route {
            case .deck(let id), .deckStats(let id): self = .deck(id)
            case .tournament(let id): self = .tournament(id)
            case .testingSession(let id): self = .testingSession(id)
            default: return nil
            }
            return
        }
        switch selection {
        case .section(.play): self = .play
        case .deck(let id): self = .deck(id)
        case .tournament(let id): self = .tournament(id)
        default: return nil
        }
    }
}
