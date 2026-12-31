import SwiftUI

// Standalone offline checks for the widget's content area after system margins.
@main
struct WidgetLayoutTests {
    static func main() {
        let mac = ContributionGridLayout.desktop
        precondition(mac.width == 309 && mac.side == 10 && mac.gap == 3)
        precondition(7 * mac.side + 6 * mac.gap == 88 && mac.textHeight == 46)

        for width in [269.0, 270.0] {
            for height in [119.0, 120.0] {
                let grid = ContributionGridLayout.fitting(CGSize(width: width, height: height), scale: 3)
                precondition(grid.textHeight == (width < 270 || height < 120 ? 38 : 46))
            }
        }
        var variant = WidgetAppearance.baseline
        variant.levelColors[.first] = .blue
        precondition(variant.color(for: .first) == .blue)
        precondition(variant.color(for: .second) == WidgetAppearance.baseline.color(for: .second))
        precondition(ContributionGridLayout.fixed(variant).width == mac.width)
        variant.regular.spacing += 1
        let fitted = ContributionGridLayout.fitting(CGSize(width: 306, height: 126), scale: 3, appearance: variant)
        precondition(fitted.textHeight == 48 && ContributionGridLayout.fixed(variant).textHeight == 48)
        precondition(ContributionGridLayout.desktop.textHeight == 46)

        var count = 0
        for scale: CGFloat in [2, 3] {
            for width in 240...360 {
                for height in 100...150 {
                    let size = CGSize(width: width, height: height)
                    let grid = ContributionGridLayout.fitting(size, scale: scale)
                    precondition(grid.side > 0 && grid.gap > 0)
                    precondition(grid.width <= size.width + 0.0001)
                    precondition(grid.textHeight + 7 * grid.side + 6 * grid.gap <= size.height + 0.0001)
                    for value in [grid.side, grid.gap] {
                        precondition(abs(value * scale - (value * scale).rounded()) < 0.0001)
                    }
                    count += 1
                }
            }
        }
        print("Passed desktop geometry and", count, "phone layout checks")
    }
}
