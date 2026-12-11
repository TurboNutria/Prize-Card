import SwiftUI

extension View {
    /// The digits in this text roll to the new number, upwards when it grows,
    /// whenever `value` changes, even when the change comes from the store.
    func rollingNumber(_ value: Int) -> some View {
        contentTransition(.numericText(value: Double(value)))
            .animation(Motion.number, value: value)
    }

    /// The digits in this text roll whenever `value` changes, for text holding
    /// several numbers, such as a "3-1-0" record.
    func rollingNumbers(_ value: some Equatable) -> some View {
        contentTransition(.numericText())
            .animation(Motion.number, value: value)
    }
}
