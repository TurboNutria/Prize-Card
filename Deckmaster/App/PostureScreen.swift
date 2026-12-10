import Foundation

/// What a foldable's posture opens over the screen you're on: Table mode
/// when it stands like a laptop or a tent on Play, a deck or an event, and
/// the binder as a book when held open on one.
enum PostureScreen: Hashable, Identifiable {
    case table(TableModeContext)
    case binder(UUID)

    var id: Self { self }

    init?(posture: HingePosture, selection: SidebarItem?, path: [Route]) {
        switch posture {
        case .laptop, .tent:
            guard let context = TableModeContext(selection: selection, path: path) else { return nil }
            self = .table(context)
        case .book:
            switch path.last {
            case .binder(let id): self = .binder(id)
            case nil:
                guard case .binder(let id) = selection else { return nil }
                self = .binder(id)
            default: return nil
            }
        case .none, .closed, .flat:
            return nil
        }
    }

    /// Whether the posture still suits this screen, so a change between
    /// laptop and tent keeps Table mode open in its other layout.
    func fits(_ posture: HingePosture) -> Bool {
        switch self {
        case .table: posture == .laptop || posture == .tent
        case .binder: posture == .book
        }
    }
}
