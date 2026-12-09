import Foundation

enum CatalogRefreshState: Equatable {
    case idle
    case updating(fraction: Double)
    case failed(LocalizedStringResource)

    static func == (lhs: CatalogRefreshState, rhs: CatalogRefreshState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle): true
        case let (.updating(left), .updating(right)): left == right
        case let (.failed(left), .failed(right)): left.key == right.key
        default: false
        }
    }
}
