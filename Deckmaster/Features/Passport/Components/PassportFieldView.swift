import SwiftUI

/// A passport field: a small tracked caption over its value.
struct PassportFieldView<Value: View>: View {
    let label: LocalizedStringResource
    @ViewBuilder let value: Value

    var body: some View {
        VStack(alignment: .leading, spacing: PassportFieldConstants.spacing) {
            Text(label)
                .font(.caption2.weight(.semibold))
                .tracking(PassportFieldConstants.tracking)
                .textCase(.uppercase)
                .foregroundStyle(.secondary)
            value
                .font(.body.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(PassportFieldConstants.minimumScale)
        }
    }
}

/// Generic types cannot hold static stored properties.
private enum PassportFieldConstants {
    static let spacing: CGFloat = 1
    static let tracking: CGFloat = 1.2
    static let minimumScale: CGFloat = 0.7
}
