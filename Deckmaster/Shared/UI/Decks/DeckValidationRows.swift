import SwiftUI

/// The rules a deck breaks, one row each, or a single row when it breaks none.
struct DeckValidationRows: View {
    private enum Constants {
        static let issueSymbol = "exclamationmark.triangle.fill"
        static let validSymbol = "checkmark.seal.fill"
        static let pendingSymbol = "icloud.and.arrow.down"
    }

    let validation: DeckValidation
    var showsSuccess = true

    var body: some View {
        if showsSuccess && validation.isValid {
            Label {
                Text(.deckRulesMetLabel)
                    .foregroundStyle(.green)
            } icon: {
                Image(systemName: Constants.validSymbol).symbolTone(.success).drawsOnAppear()
            }
        }
        ForEach(validation.issues, id: \.self) { issue in
            Label {
                Text(issue.message)
            } icon: {
                Image(systemName: Constants.issueSymbol).symbolTone(.warning)
            }
        }
        if validation.hasCardsWithoutDetails {
            Label(.deckRulesDetailsPendingLabel, systemImage: Constants.pendingSymbol)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
