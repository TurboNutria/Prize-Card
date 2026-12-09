import Foundation

/// TCGdex image URLs come without quality or extension.
nonisolated enum TCGdexAssets {
    private nonisolated enum Constants {
        static let imageExtension = "webp"
        static let lowQualityName = "low"
        static let highQualityName = "high"
    }

    static func cardImage(_ base: URL, quality: CardImageQuality = .high) -> URL {
        base.appending(path: name(for: quality)).appendingPathExtension(Constants.imageExtension)
    }

    /// Set logos and symbols.
    static func setImage(_ base: URL) -> URL {
        base.appendingPathExtension(Constants.imageExtension)
    }

    private static func name(for quality: CardImageQuality) -> String {
        switch quality {
        case .low: Constants.lowQualityName
        case .high: Constants.highQualityName
        }
    }
}
