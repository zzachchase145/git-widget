import SwiftUI

// Customise a copy of baseline so unmodified values follow the shared design.
struct WidgetAppearance {
    static let baseline = WidgetAppearance()

    var background = AnyShapeStyle(.fill.tertiary)
    var text = Color.primary
    var emptyDay = Color.gray
    var contribution = Color.green
    var levelColors: [ContributionLevel: Color] = [:]
    var missingDay = Color.secondary.opacity(0.45)
    var missingLineWidth: CGFloat = 1
    var cornerFraction: CGFloat = 0.2

    var side: CGFloat = 10
    var gap: CGFloat = 3
    var desktopTrailingPadding: CGFloat = 1
    var compactWidth: CGFloat = 270
    var compactHeight: CGFloat = 120
    var headerGap: CGFloat = 6
    var stateSpacing: CGFloat = 6
    var minimumScale: CGFloat = 0.7
    var stateTitleScale: CGFloat = 0.75
    var unavailableFont = Font.caption
    var headerAlignment = VerticalAlignment.firstTextBaseline
    var gridAlignment = HorizontalAlignment.leading
    var labelAlignment = Alignment.leading
    var stateAlignment = TextAlignment.center

    struct Metrics {
        var headerHeight: CGFloat
        var labelHeight: CGFloat
        var spacing: CGFloat
        var title: Font
        var total: Font
        var month: Font
        var textHeight: CGFloat { headerHeight + labelHeight + 2 * spacing }
    }

    var regular = Metrics(headerHeight: 24, labelHeight: 14, spacing: 4,
                          title: .system(size: 15, weight: .semibold),
                          total: .system(size: 19, weight: .bold), month: .system(size: 12))
    var compact = Metrics(headerHeight: 20, labelHeight: 12, spacing: 3,
                          title: .system(size: 13, weight: .semibold),
                          total: .system(size: 16, weight: .bold), month: .system(size: 10))

    func color(for level: ContributionLevel) -> Color {
        levelColors[level] ?? (level == .none ? emptyDay : contribution).opacity(level.opacity)
    }
}

struct ContributionGridLayout {
    let side: CGFloat
    let gap: CGFloat
    let metrics: WidgetAppearance.Metrics
    var width: CGFloat { 24 * side + 23 * gap }
    var height: CGFloat { 7 * side + 6 * gap }
    var textHeight: CGFloat { metrics.textHeight }

    static var desktop: Self { fixed(.baseline) }

    static func fixed(_ appearance: WidgetAppearance) -> Self {
        Self(side: appearance.side, gap: appearance.gap, metrics: appearance.regular)
    }

    // The host supplies bounds after system margins. Snap gaps before fitting cells.
    static func fitting(_ size: CGSize, scale: CGFloat, appearance: WidgetAppearance = .baseline) -> Self {
        let base = fixed(appearance)
        let compact = size.height < appearance.compactHeight || size.width < appearance.compactWidth
        let metrics = compact ? appearance.compact : appearance.regular
        let height = max(0, size.height - metrics.textHeight)
        let ratio = min(size.width / base.width, height / base.height)
        let gap = (base.gap * ratio * scale).rounded(.down) / scale
        let side = min((size.width - 23 * gap) / 24, (height - 6 * gap) / 7)
        return Self(side: (side * scale).rounded(.down) / scale, gap: gap, metrics: metrics)
    }
}
