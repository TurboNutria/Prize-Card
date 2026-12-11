import SwiftUI

struct VariantStepperRow: View {
    private enum Constants {
        static let quantityRange = 0...999
        static let spacing: CGFloat = 12
    }

    let variant: CardVariant
    let quantity: Int
    let onChange: @MainActor (Int) -> Void

    var body: some View {
        LabeledContent {
            HStack(spacing: Constants.spacing) {
                Text(quantity, format: .number)
                    .monospacedDigit()
                    .rollingNumber(quantity)
                Stepper(value: Binding(get: { quantity }, set: { onChange($0) }), in: Constants.quantityRange) {
                    Text(variant.displayName)
                }
                .labelsHidden()
            }
            .sensoryFeedback(trigger: quantity) { old, new in new > old ? .increase : .decrease }
        } label: {
            Text(variant.displayName)
        }
    }
}
