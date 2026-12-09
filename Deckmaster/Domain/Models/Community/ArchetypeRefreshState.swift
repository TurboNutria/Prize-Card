import Foundation

enum ArchetypeRefreshState: Equatable {
    case idle
    case updating
    case failed(LocalizedStringResource)

    static func == (lhs: ArchetypeRefreshState, rhs: ArchetypeRefreshState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.updating, .updating): true
        case let (.failed(left), .failed(right)): left.key == right.key
        default: false
        }
    }
}
