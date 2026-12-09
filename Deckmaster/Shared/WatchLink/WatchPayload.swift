import Foundation

/// How snapshots and matches travel between the iPhone and the watch: JSON
/// inside the dictionaries WatchConnectivity carries.
nonisolated enum WatchPayload {
    /// Raised when a change would confuse an older build on the other side,
    /// which then ignores what it can't read instead of misreading it.
    static let formatVersion = 1

    nonisolated enum Key {
        static let snapshot = "snapshot"
        static let match = "match"
        static let snapshotRequest = "snapshotRequest"
        /// The hero cards whose thumbnails the watch already has.
        static let thumbnailCardIDs = "thumbnailCardIDs"
        /// On a thumbnail file's metadata.
        static let cardID = "cardID"
        /// The iPhone's answer to a match: it's kept, so the watch can drop it.
        static let received = "received"
    }

    private nonisolated struct Header: Decodable {
        let formatVersion: Int
    }

    /// Sorted keys, so the same content always gives the same bytes.
    static func encode(_ value: some Encodable) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        return try encoder.encode(value)
    }

    /// Nil for anything unreadable, or written by a newer format.
    static func decode<Value: Decodable>(_ type: Value.Type, from data: Data) -> Value? {
        let decoder = JSONDecoder()
        guard let header = try? decoder.decode(Header.self, from: data), header.formatVersion <= formatVersion else { return nil }
        return try? decoder.decode(type, from: data)
    }
}
