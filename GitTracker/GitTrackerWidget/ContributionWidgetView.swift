import SwiftUI

struct ContributionWidgetView: View {
    enum State { case loading, disconnected, connected }
    enum Sizing { case fixed, fitted }

    let window: ContributionWindow
    let snapshot: ContributionSnapshot?
    let state: State
    let sizing: Sizing
    var appearance: WidgetAppearance = .baseline

    @Environment(\.displayScale) private var displayScale

    private func dateForSquare(row: Int, column: Int) -> Date {
        window.dateForSquare(row: row, column: column)
    }

    // FIRST FULL WEEK IDENTIFIER HELPER
    // -----------------------------------
    private func monthLabel(for column: Int) -> String? {
        let calendar = window.calendar
        let monday = dateForSquare(row: 0, column: column)

        let day = calendar.component(.day, from: monday)
        let columnsRemaining = 24 - column

        if day <= 7 && columnsRemaining >= 2 {
            return monday.formatted(.dateTime.month(.abbreviated))
        }
        return nil
    }


    // LEFT EDGE MONTH INDENTIFIER HELPER
    // -------------------------------------
    private func leftEdgeMonthLabel() -> String {
        let leftEdgeDate = dateForSquare(row: 0, column: 0)

        return leftEdgeDate.formatted(.dateTime.month(.abbreviated))
    }


    // NEXT MONTH COLUMN IDENTIFIER HELPER
    // -----------------------------------------
    private func nextMonthLabelColumn() -> Int? {
        for column in 1..<24 {
            if monthLabel(for: column) != nil {
                return column
            }
        }

        return nil
    }


    var body: some View {
        content.foregroundStyle(appearance.text)
    }

    @ViewBuilder private var content: some View {
        if let snapshot {
            switch sizing {
            case .fitted:
                GeometryReader { bounds in
                    calendar(snapshot, layout: .fitting(bounds.size, scale: displayScale, appearance: appearance))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            case .fixed:
                calendar(snapshot, layout: .fixed(appearance))
                    .padding(.trailing, appearance.desktopTrailingPadding)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        } else {
            VStack(spacing: appearance.stateSpacing) {
                Text("This Year's Contributions")
                    .font(appearance.regular.title)
                    .lineLimit(1)
                    .minimumScaleFactor(appearance.stateTitleScale)
                switch state {
                case .loading:
                    Text("Loading contributions…")
                case .disconnected:
                    Text("Open GitTracker to connect GitHub.")
                case .connected:
                    Text("Contributions are temporarily unavailable.")
                }
            }
            .multilineTextAlignment(appearance.stateAlignment)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func calendar(_ snapshot: ContributionSnapshot, layout: ContributionGridLayout) -> some View {
        VStack(spacing: layout.metrics.spacing) {
            HStack(alignment: appearance.headerAlignment, spacing: appearance.headerGap) {
                Text("This Year's Contributions")
                    .font(layout.metrics.title)
                Spacer(minLength: 0)
                if let total = snapshot.annualTotal(in: window) {
                    Text(total, format: .number)
                        .font(layout.metrics.total)
                        .monospacedDigit()
                        .layoutPriority(1)
                } else {
                    Text("Unavailable").font(appearance.unavailableFont)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(appearance.minimumScale)
            .frame(width: layout.width, height: layout.metrics.headerHeight)

            monthLabels(layout)
            calendarGrid(snapshot, layout: layout)
        }
        .fixedSize()
    }

    private func monthLabels(_ layout: ContributionGridLayout) -> some View {
        let side = layout.side
        let gap = layout.gap
        return HStack(spacing: gap) {
            ForEach(0..<24, id: \.self) { column in
                let normalLabel = monthLabel(for: column)
                let label = if column == 0,
                               let nextColumn = nextMonthLabelColumn(),
                               nextColumn >= 2 {
                    normalLabel ?? leftEdgeMonthLabel()
                } else {
                    normalLabel ?? ""
                }

                Color.clear
                    .frame(width: side, height: layout.metrics.labelHeight)
                    .overlay(alignment: appearance.labelAlignment) {
                        Text(label)
                            .font(layout.metrics.month)
                            .lineLimit(1)
                            .minimumScaleFactor(appearance.minimumScale)
                            .frame(width: 2 * side + gap, alignment: appearance.labelAlignment)
                    }
            }
        }
    }

    private func calendarGrid(_ snapshot: ContributionSnapshot, layout: ContributionGridLayout) -> some View {
        let side = layout.side
        let gap = layout.gap
        return VStack(alignment: appearance.gridAlignment, spacing: gap) {
            ForEach(0..<7, id: \.self) { row in
                let cells = HStack(spacing: gap) {
                    ForEach(0..<24, id: \.self) { column in
                        if column != 23 || row <= window.currentRow {
                            let day = snapshot.day(row: row, column: column, in: window)
                            let square = RoundedRectangle(cornerRadius: side * appearance.cornerFraction)
                            Group {
                                if let level = day?.contributionLevel {
                                    square.fill(appearance.color(for: level))
                                } else {
                                    square.strokeBorder(appearance.missingDay, lineWidth: appearance.missingLineWidth)
                                }
                            }
                            .frame(width: side, height: side)
                        }
                    }
                }
                if sizing == .fitted {
                    cells.frame(width: layout.width, alignment: Alignment(horizontal: appearance.gridAlignment, vertical: .center))
                } else {
                    cells
                }
            }
        }
    }
}
