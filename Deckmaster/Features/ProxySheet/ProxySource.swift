import Foundation

/// What the proxies are printed from. It names the PDF and the option that
/// prints everything.
enum ProxySource: Hashable {
    case deck(name: String)
    case decks(count: Int)
    case binder(name: String)

    var fileName: String {
        switch self {
        case .deck(let name), .binder(let name): String(localized: .proxiesFileName(name))
        case .decks(let count): String(localized: .proxiesDecksFileName(count))
        }
    }

    var everythingOption: LocalizedStringResource {
        switch self {
        case .deck: .proxiesWholeDeckOption
        case .decks: .proxiesAllDecksOption
        case .binder: .proxiesWholeBinderOption
        }
    }

    /// Shown when nothing is missing.
    var completeDescription: LocalizedStringResource {
        switch self {
        case .deck: .proxiesCompleteDescription
        case .decks: .proxiesCompleteDecksDescription
        case .binder: .proxiesCompleteBinderDescription
        }
    }
}
