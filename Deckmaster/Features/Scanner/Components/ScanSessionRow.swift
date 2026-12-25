// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import SwiftData
import SwiftUI

/// "[art] Iono · Reverse   2  − +". Stepping to zero takes the line out.
/// A binder's line is just the card: it holds one, in no variant.
struct ScanSessionRow: View {
    private enum Constants {
        static let artWidth: CGFloat = 36
        static let spacing: CGFloat = 12
        static let titleSpacing: CGFloat = 2
        static let maxCopies = 999
    }

    let entry: ScannerViewModel.SessionEntry
    let showsCopies: Bool
    let onAddCopy: () -> Void
    let onRemoveCopy: () -> Void
    let onUndo: () -> Void

    @Query private var cards: [CatalogCard]

    @ScaledMetric(relativeTo: .body) private var artWidth = Constants.artWidth

    init(
        entry: ScannerViewModel.SessionEntry,
        showsCopies: Bool,
        onAddCopy: @escaping () -> Void,
        onRemoveCopy: @escaping () -> Void,
        onUndo: @escaping () -> Void
    ) {
        self.entry = entry
        self.showsCopies = showsCopies
        self.onAddCopy = onAddCopy
        self.onRemoveCopy = onRemoveCopy
        self.onUndo = onUndo
        let cardID = entry.card.cardID
        _cards = Query(filter: #Predicate<CatalogCard> { $0.cardID == cardID })
    }

    var body: some View {
        LabeledContent {
            if showsCopies {
                HStack(spacing: Constants.spacing) {
                    Text(entry.count, format: .number)
                        .monospacedDigit()
                        .contentTransition(.numericText(value: Double(entry.count)))
                        .animation(.default, value: entry.count)
                    Stepper(value: count, in: .zero...Constants.maxCopies) {
                        Text(entry.card.name)
                    }
                    .labelsHidden()
                }
            } else {
                Button(.scannerUndoButton, action: onUndo)
                    .buttonStyle(.borderless)
                    .foregroundStyle(.themeInk)
                    .frame(minHeight: 44)
            }
        } label: {
            HStack(spacing: Constants.spacing) {
                CardImageView(imageBaseURL: cards.first?.imageBaseURL, cardName: entry.card.name)
                    .frame(width: artWidth)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Constants.titleSpacing) {
                    Text(entry.card.name)
                    if showsCopies {
                        Text(entry.variant.displayName)
                            .font(.subheadline)
                            .foregroundStyle(.themeSecondaryText)
                    }
                }
            }
        }
        .swipeActions {
            Button(.scannerUndoButton, role: .destructive, action: onUndo)
        }
    }

    /// The stepper moves one copy at a time, so only the direction matters.
    private var count: Binding<Int> {
        Binding {
            entry.count
        } set: { newValue in
            if newValue > entry.count { onAddCopy() } else if newValue < entry.count { onRemoveCopy() }
        }
    }
}
#endif
