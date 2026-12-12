import SwiftUI

/// The match-level choice uses the same result marks as the Play history.
struct MatchResultSelector: View {
    @Binding var selection: MatchResult?
    @ScaledMetric(relativeTo: .body) private var badgeSize: CGFloat = 30

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { choices(stacked: true) }
            VStack(spacing: 8) { choices(stacked: false) }
        }
        .buttonStyle(.plain)
    }

    private func choices(stacked: Bool) -> some View {
        ForEach(MatchResult.allCases, id: \.self) { result in
            let selected = selection == result
            let layout = stacked ? AnyLayout(VStackLayout(spacing: 6)) : AnyLayout(HStackLayout(spacing: 10))
            Button {
                selection = result
            } label: {
                layout {
                    MatchResultBadge(result: result)
                        .frame(width: badgeSize, height: badgeSize)
                        .accessibilityHidden(true)
                    Text(result.title)
                        .font(.subheadline.weight(.semibold))
                        .fixedSize(horizontal: stacked, vertical: true)
                    if !stacked { Spacer(minLength: 0) }
                }
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(.themeHighlight.opacity(selected ? 0.1 : 0), in: .rect(cornerRadius: 14))
                .overlay {
                    if selected {
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(.themeHighlight, lineWidth: 2)
                    }
                }
                .contentShape(Rectangle())
            }
            .accessibilityAddTraits(selected ? .isSelected : [])
        }
    }
}
