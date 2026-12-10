import SwiftUI

/// A binder page: three rows of three pockets, sized to the page, with its
/// number at the outer corner.
struct BinderBookPage: View {
    private enum Constants {
        static let columns = 3
        static let spacing: CGFloat = 10
        static let padding: CGFloat = 20
        static let numberSpacing: CGFloat = 8
        static let horizontalLightStep: CGFloat = 0.12
        static let verticalLightStep: CGFloat = 0.07
        static let spineLightOffset: CGFloat = 0.07
    }

    let pockets: [BinderDetailViewData.Item?]
    /// From 1.
    let number: Int
    let isLeft: Bool
    let lighting: BinderSleeveLighting
    let onOpen: (String) -> Void

    var body: some View {
        VStack(spacing: Constants.numberSpacing) {
            VStack(spacing: Constants.spacing) {
                ForEach(rows, id: \.self) { row in
                    HStack(spacing: Constants.spacing) {
                        ForEach(row, id: \.self) { index in
                            BinderPocket(
                                item: pockets[index],
                                lighting: lighting,
                                reflectionOffset: reflectionOffset(at: index),
                                onOpen: onOpen
                            )
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            Text(number, format: .number)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: isLeft ? .leading : .trailing)
        }
        .padding(Constants.padding)
        .background(.themeBackground)
    }

    private func reflectionOffset(at index: Int) -> CGFloat {
        let column = CGFloat(index % Constants.columns - 1)
        let row = CGFloat(index / Constants.columns - 1)
        let pageOffset = isLeft ? -Constants.spineLightOffset : Constants.spineLightOffset
        return column * Constants.horizontalLightStep + row * Constants.verticalLightStep + pageOffset
    }

    /// The pocket indices, a row at a time.
    private var rows: [[Int]] {
        stride(from: 0, to: pockets.count, by: Constants.columns).map { Array($0..<min($0 + Constants.columns, pockets.count)) }
    }
}
