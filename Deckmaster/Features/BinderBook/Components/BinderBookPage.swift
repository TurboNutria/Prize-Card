import SwiftUI

/// A binder page: three rows of three pockets, sized to the page, with its
/// number at the outer corner.
struct BinderBookPage: View {
    private enum Constants {
        static let columns = 3
        static let spacing: CGFloat = 10
        static let padding: CGFloat = 20
        static let numberSpacing: CGFloat = 8
    }

    let pockets: [BinderDetailViewData.Item?]
    /// From 1.
    let number: Int
    let isLeft: Bool
    let onOpen: (String) -> Void

    var body: some View {
        VStack(spacing: Constants.numberSpacing) {
            VStack(spacing: Constants.spacing) {
                ForEach(rows, id: \.self) { row in
                    HStack(spacing: Constants.spacing) {
                        ForEach(row, id: \.self) { index in
                            BinderPocket(item: pockets[index], onOpen: onOpen)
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

    /// The pocket indices, a row at a time.
    private var rows: [[Int]] {
        stride(from: 0, to: pockets.count, by: Constants.columns).map { Array($0..<min($0 + Constants.columns, pockets.count)) }
    }
}
