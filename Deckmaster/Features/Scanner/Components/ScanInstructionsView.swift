#if os(iOS)
import SwiftUI

/// Show the location and both number formats without covering the camera target.
struct ScanInstructionsView: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 16) {
            if !typeSize.isAccessibilitySize {
                cardDiagram.accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(.scannerGuideTitle)
                    .font(.objectTitle)
                    .foregroundStyle(.themeInk)
                Text(.scannerGuideDetail)
                    .font(.subheadline)
                Text(verbatim: "30/114  ·  SVP 085")
                    .font(.footnote.monospaced().weight(.semibold))
                    .foregroundStyle(.themeAccent)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var cardDiagram: some View {
        VStack(alignment: .leading, spacing: 5) {
            Capsule().fill(.themeInk).frame(width: 28, height: 3)
            Image(systemName: "mountain.2.fill")
                .foregroundStyle(.themeAccent)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.themeAccent.opacity(0.12), in: .rect(cornerRadius: 4))
            Capsule().fill(.themeInk.opacity(0.45)).frame(height: 3)
            Capsule().fill(.themeInk.opacity(0.45)).frame(width: 32, height: 3)
            HStack(spacing: 3) {
                Capsule().frame(width: 9, height: 3)
                Capsule().frame(width: 15, height: 3)
            }
            .padding(4)
            .foregroundStyle(.themeOnHighlight)
            .background(.themeHighlight, in: .rect(cornerRadius: 3))
        }
        .padding(7)
        .frame(width: 62, height: 86)
        .background(.themeGroupedBackground, in: .rect(cornerRadius: 9))
        .tintedBorder(.rect(cornerRadius: 9))
        .rotationEffect(.degrees(-6))
    }
}
#endif
