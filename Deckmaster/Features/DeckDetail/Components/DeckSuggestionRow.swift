import SwiftUI

/// "Drakloak" over why, with "Add 4" (or "Swap", when it also cuts) when
/// there is something to apply.
struct DeckSuggestionRow: View {
    private enum Constants {
        static let spacing: CGFloat = 12
    }

    let suggestion: DeckSuggestion
    /// The model's sentence; the facts stay below it, so its numbers can be checked.
    let explanation: String?
    let isApplying: Bool
    let onApply: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Constants.spacing))
            : AnyLayout(HStackLayout(spacing: Constants.spacing))
        layout {
            VStack(alignment: .leading) {
                Text(suggestion.title)
                if let explanation {
                    Text(explanation)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(suggestion.detail)
                    .font(explanation == nil ? .subheadline : .footnote)
                    .foregroundStyle(.themeSecondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            if !dynamicTypeSize.isAccessibilitySize { Spacer(minLength: .zero) }
            if let applyTitle = suggestion.applyTitle {
                Button(applyTitle, action: onApply)
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                    .disabled(isApplying)
            }
        }
    }
}
