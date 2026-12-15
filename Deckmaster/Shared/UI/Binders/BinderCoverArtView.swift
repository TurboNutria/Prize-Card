import SwiftUI

/// A binder's cover at card proportions: one card fills it, two sit side by
/// side, three or four make a 2 × 2 grid. Empty covers use the binder’s initials.
struct BinderCoverArtView: View {
    private enum Constants {
        static let emptySymbol = "book.closed"
        static let spineRatio: CGFloat = 0.09
        static let spacingRatio: CGFloat = 0.03
        static let columns = 2
    }

    /// In cover order; nil for a card whose art isn't known yet.
    let imageURLs: [URL?]
    var name = ""

    @Environment(\.self) private var environment

    var body: some View {
        Color.clear
            .aspectRatio(CardImageView.Constants.aspectRatio, contentMode: .fit)
            .overlay {
                GeometryReader { proxy in
                    content(in: proxy.size)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                }
            }
            .background {
                DimensionalSurface(color: tone, shape: shape, prominence: .tinted)
            }
            .dimensionalFinish(in: shape)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }

    private var tone: Color {
        SymbolTone.collection.color(in: environment)
    }

    @ViewBuilder
    private func content(in size: CGSize) -> some View {
        let urls = imageURLs
        let spacing = size.width * Constants.spacingRatio
        switch urls.count {
        case 0:
            emptyCover(width: size.width)
        case 1:
            CardImageView(imageBaseURL: urls[0])
        case 2:
            HStack(spacing: spacing) {
                ForEach(urls.indices, id: \.self) { CardImageView(imageBaseURL: urls[$0]) }
            }
            .padding(spacing)
        default:
            Grid(horizontalSpacing: spacing, verticalSpacing: spacing) {
                ForEach(Array(stride(from: 0, to: urls.count, by: Constants.columns)), id: \.self) { start in
                    GridRow {
                        ForEach(start..<min(start + Constants.columns, urls.count), id: \.self) {
                            CardImageView(imageBaseURL: urls[$0])
                        }
                    }
                }
            }
            .padding(spacing)
        }
    }

    private func emptyCover(width: CGFloat) -> some View {
        let initials = name.split(whereSeparator: \.isWhitespace).prefix(2)
            .compactMap(\.first).map { String($0).uppercased() }.joined()
        let spine = width * Constants.spineRatio
        return HStack(spacing: 0) {
            Rectangle()
                .fill(tone.opacity(0.18))
                .frame(width: spine)
                .overlay(alignment: .trailing) { Divider() }
            ZStack {
                SecurityPrintView()
                if initials.isEmpty {
                    Image(systemName: Constants.emptySymbol)
                        .font(.system(size: width * 0.34))
                } else {
                    Text(verbatim: initials)
                        .font(.system(size: width * 0.36, weight: .bold, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.45)
                        .padding(.horizontal, spine)
                }
            }
            .foregroundStyle(tone.mix(with: .primary, by: 0.35))
        }
        .clipShape(shape)
    }

    private var cornerRadius: CGFloat {
        CardImageView.Constants.smallCornerRadius
    }
}
