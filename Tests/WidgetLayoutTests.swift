import Foundation

// Standalone offline checks for the widget's content area after system margins.
@main
struct WidgetLayoutTests {
    static func main() {
        let mac = ContributionGridLayout.desktop
        precondition(mac.width == 309 && mac.side == 10 && mac.gap == 3)
        precondition(7 * mac.side + 6 * mac.gap == 88 && mac.textHeight == 46)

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
