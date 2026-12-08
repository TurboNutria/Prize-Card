import Foundation
import Observation
import OSLog

/// The app's stores, open, or the error that kept them closed.
///
/// A store that won't open (a migration that failed, a damaged file) used to
/// stop the app at every launch. Now the app shows the recovery screen,
/// which can fix the files and open them again without a relaunch.
@Observable
final class AppStores {
    enum State {
        case open(AppDependencies)
        case failed(any Error)
    }

    private(set) var state: State
    private let open: () throws -> AppDependencies

    init(open: @escaping () throws -> AppDependencies) {
        self.open = open
        state = Self.state(opening: open)
    }

    var dependencies: AppDependencies? {
        if case .open(let dependencies) = state { dependencies } else { nil }
    }

    var error: (any Error)? {
        if case .failed(let error) = state { error } else { nil }
    }

    /// Tries again, after `repair` when given. A repair that fails keeps the
    /// first error on screen and throws its own.
    func reopen(after repair: (() throws -> Void)? = nil) throws {
        try repair?()
        state = Self.state(opening: open)
    }

    /// For App Intents: Siri and Shortcuts can't use a store that didn't open.
    func requireDependencies() throws -> AppDependencies {
        guard let dependencies else { throw ShortcutsError.storesUnavailable }
        return dependencies
    }

    private static func state(opening open: () throws -> AppDependencies) -> State {
        do {
            return .open(try open())
        } catch {
            Logger.data.fault("Could not open the stores: \(String(describing: error), privacy: .public)")
            return .failed(error)
        }
    }
}
