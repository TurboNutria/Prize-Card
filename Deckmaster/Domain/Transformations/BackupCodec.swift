import Foundation

/// Reads and writes `.deckmaster` files: JSON, ISO 8601 dates, sorted keys
/// so two exports of the same data compare equal. Decoding hands back the
/// sanitized file, since a backup may have been edited by hand.
nonisolated enum BackupCodec {
    static func encode(_ file: BackupFile) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(file)
    }

    static func decode(_ data: Data) throws -> BackupFile {
        guard data.count <= BackupFile.Limits.fileBytes else { throw BackupError.unreadable }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        struct Header: Decodable {
            let format: String
            let formatVersion: Int
        }
        guard let header = try? decoder.decode(Header.self, from: data), header.format == BackupFile.formatName else {
            throw BackupError.unreadable
        }
        guard header.formatVersion <= BackupFile.currentFormatVersion else { throw BackupError.newerFormat }
        do {
            return try decoder.decode(BackupFile.self, from: data).sanitized
        } catch {
            throw BackupError.unreadable
        }
    }
}
