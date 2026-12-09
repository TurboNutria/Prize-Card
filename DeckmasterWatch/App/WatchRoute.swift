import Foundation

/// Where Home's rows lead.
enum WatchRoute: Hashable {
    /// A deck's log screen, aimed at a destination when one was tapped.
    case deck(UUID, destination: WatchDestination?)
}
