import Foundation

/// Local to this installation. Keep a count and the last day, never a log of
/// what the trainer did or how a match went.
struct ReviewPromptStorage {
    private static let minimumDays = 3

    private enum Key {
        static let firstUse = "review.firstUse"
        static let lastCompletion = "review.lastCompletion"
        static let days = "review.completionDays"
        static let lastRequest = "review.lastRequest"
        static let versions = "review.requestedVersions"
    }

    private let defaults: UserDefaults
    private let version: String?
    private let calendar: Calendar

    init(
        defaults: UserDefaults,
        version: String? = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
        calendar: Calendar = .autoupdatingCurrent
    ) {
        self.defaults = defaults
        self.version = version
        self.calendar = calendar
    }

    func recordFirstUse(at now: Date) {
        if defaults.object(forKey: Key.firstUse) == nil {
            defaults.set(now, forKey: Key.firstUse)
        }
    }

    func recordCompletion(at now: Date) {
        let days = defaults.integer(forKey: Key.days)
        guard days < Self.minimumDays else { return }
        if let last = defaults.object(forKey: Key.lastCompletion) as? Date,
           calendar.compare(now, to: last, toGranularity: .day) != .orderedDescending { return }
        defaults.set(now, forKey: Key.lastCompletion)
        defaults.set(days + 1, forKey: Key.days)
    }

    private var requestedVersions: [String] {
        defaults.stringArray(forKey: Key.versions) ?? []
    }

    func isEligible(at now: Date) -> Bool {
        guard let version, !version.isEmpty, !requestedVersions.contains(version),
              defaults.integer(forKey: Key.days) >= Self.minimumDays,
              let firstUse = defaults.object(forKey: Key.firstUse) as? Date,
              now.timeIntervalSince(firstUse) >= .days(7) else { return false }
        guard let last = defaults.object(forKey: Key.lastRequest) as? Date else { return true }
        return now.timeIntervalSince(last) >= .days(180)
    }

    /// StoreKit doesn't say whether it displayed a prompt. Count the attempt
    /// even if the system suppressed it or the person chose to dismiss it.
    func recordRequest(at now: Date) {
        defaults.set(now, forKey: Key.lastRequest)
        if let version, !requestedVersions.contains(version) {
            defaults.set(requestedVersions + [version], forKey: Key.versions)
        }
    }
}
