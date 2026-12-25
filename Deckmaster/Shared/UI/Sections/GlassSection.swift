import SwiftUI

/// Generic types cannot hold static stored properties.
private enum GlassSectionConstants {
    static let rowHorizontalPadding: CGFloat = 16
    static let rowVerticalPadding: CGFloat = 12
    static let rowMinHeight: CGFloat = 52
    static let titleTopPadding: CGFloat = 16
    static let titleBottomPadding: CGFloat = 4
}

/// Related rows share one lightly tinted surface with hairlines between them.
struct GlassSection<Content: View, Footer: View>: View {
    let title: Text?
    let titleStyle: AnyShapeStyle
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    /// Titles take the theme's ink, unless the page has colours of its own.
    init(
        title: Text? = nil,
        titleStyle: some ShapeStyle = .themeInk,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer
    ) {
        self.title = title
        self.titleStyle = AnyShapeStyle(titleStyle)
        self.content = content()
        self.footer = footer()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            if let title {
                title
                    .font(.headline)
                    .foregroundStyle(titleStyle)
                    .padding(.horizontal, GlassSectionConstants.rowHorizontalPadding)
                    .padding(.top, GlassSectionConstants.titleTopPadding)
                    .padding(.bottom, GlassSectionConstants.titleBottomPadding)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(spacing: .zero) {
                Group(subviews: content) { rows in
                    ForEach(rows) { row in
                        if row.id != rows.first?.id {
                            Divider()
                                .padding(.leading, GlassSectionConstants.rowHorizontalPadding)
                        }
                        row
                            .padding(.horizontal, GlassSectionConstants.rowHorizontalPadding)
                            .padding(.vertical, GlassSectionConstants.rowVerticalPadding)
                            .frame(maxWidth: .infinity, minHeight: GlassSectionConstants.rowMinHeight, alignment: .leading)
                    }
                }
            }
            footer
                .font(.footnote)
                .foregroundStyle(.themeSecondaryText)
                .padding(.horizontal, GlassSectionConstants.rowHorizontalPadding)
                .padding(.bottom, GlassSectionConstants.rowVerticalPadding)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentPanel(.rect(cornerRadius: CornerRadius.section))
    }
}

extension GlassSection where Footer == EmptyView {
    init(title: Text? = nil, titleStyle: some ShapeStyle = .themeInk, @ViewBuilder content: () -> Content) {
        self.init(title: title, titleStyle: titleStyle, content: content) { EmptyView() }
    }
}

extension View {
    /// Runs a section's sideways-scrolling row out to the glass's edges, where
    /// it's cut. What it scrolls still starts in line with the other rows, and
    /// may stand `headroom` taller than the row.
    func glassRowScroll(headroom: CGFloat = .zero) -> some View {
        contentMargins(.horizontal, GlassSectionConstants.rowHorizontalPadding, for: .scrollContent)
            .scrollClipDisabled()
            .padding(.horizontal, -GlassSectionConstants.rowHorizontalPadding)
            .mask {
                Rectangle()
                    .padding(.horizontal, -GlassSectionConstants.rowHorizontalPadding)
                    .padding(.vertical, -headroom)
            }
    }
}
