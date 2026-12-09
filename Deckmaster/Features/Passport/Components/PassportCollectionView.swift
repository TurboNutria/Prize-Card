import SwiftUI

/// Four counts in a row under a dashed line: cards, complete sets, binders, decks.
struct PassportCollectionView: View {
    private enum Constants {
        static let spacing: CGFloat = 10
        static let dash: [CGFloat] = [3, 3]
        static let lineWidth: CGFloat = 1
        static let minimumScale: CGFloat = 0.7
    }

    let collection: TrainerStats.Collection
    let deckCount: Int

    var body: some View {
        VStack(spacing: Constants.spacing) {
            Line()
                .stroke(.separator, style: StrokeStyle(lineWidth: Constants.lineWidth, dash: Constants.dash))
                .frame(height: Constants.lineWidth)
            HStack(alignment: .top) {
                count(collection.uniqueCards, .trainerUniqueCardsLabel)
                count(collection.completeSets, .trainerCompleteSetsLabel)
                count(collection.binders, .trainerBindersLabel)
                count(deckCount, .trainerDecksLabel)
            }
        }
    }

    private func count(_ value: Int, _ caption: LocalizedStringResource) -> some View {
        VStack(alignment: .leading) {
            Text(value, format: .number)
                .font(.headline)
                .monospacedDigit()
            Text(caption)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(Constants.minimumScale)
        }
        // Equal columns, so the counts line up whatever their captions' lengths.
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A horizontal line across its frame.
private nonisolated struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
    }
}
