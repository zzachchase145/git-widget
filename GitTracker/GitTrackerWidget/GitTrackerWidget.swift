//
//  GitTrackerWidget.swift
//  GitTrackerWidget
//
//  Created by Zach Chase on 15/09/2026.
//

// IMPORTS
// ---------------
import WidgetKit
import SwiftUI


// WIDGET TIMELINE PROVIDER
// ------------------------------------
struct Provider: TimelineProvider {
    
    // WIDGET PLACEHOLDER
    // -------------------------
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), snapshot: nil, state: .loading)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        completion(placeholder(in: context))
    }

    // WIDGET TIMELINE
    // -----------------------------------
    func getTimeline(
        in context: Context,
        completion: @escaping @Sendable (Timeline<SimpleEntry>) -> Void
    ) {
        
        Task {
            let defaults = ContributionSnapshot.shared
            let session = defaults?.string(forKey: ContributionRefresh.sessionKey)
            let token = KeychainHelper.loadToken()
            var snapshot: ContributionSnapshot?
            if let token {
                do {
                    snapshot = try await fetchGitHubContributions(token: token, session: session)
                    #if DEBUG
                    print("Widget timeline fetched contributions")
                    #endif
                } catch {
                    snapshot = ContributionSnapshot.cached(from: defaults)
                    #if DEBUG
                    let failure = error as NSError
                    if error is ContributionRefresh {
                        print("Widget contribution request deferred by rate limit")
                    } else if failure.domain == NSURLErrorDomain {
                        print("Widget contribution URL error: \(failure.code)")
                    } else if error is DecodingError {
                        print("Widget contribution response decoding failed")
                    } else {
                        print("Widget contribution fetch failed")
                    }
                    #endif
                }
            }
            let unchanged = session == defaults?.string(forKey: ContributionRefresh.sessionKey)
            let now = Date()
            let entry = SimpleEntry(
                date: now,
                snapshot: unchanged ? snapshot : nil,
                state: unchanged && token != nil ? .connected : .disconnected
            )
            let next = ContributionRefresh.next(after: now, defaults: defaults)
            completion(Timeline(entries: [entry], policy: .after(next)))
        }
    }
}

// WIDGET TIMELINE ENTRY
// ---------------------------------
struct SimpleEntry: TimelineEntry {
    let date: Date
    let snapshot: ContributionSnapshot?
    enum State { case loading, disconnected, connected }
    let state: State
}

struct ContributionGridLayout {
    private(set) var side: CGFloat = 10
    private(set) var gap: CGFloat = 3
    let compact: Bool
    var width: CGFloat { 24 * side + 23 * gap }
    var headerHeight: CGFloat { compact ? 20 : 24 }
    var labelHeight: CGFloat { compact ? 12 : 14 }
    var spacing: CGFloat { compact ? 3 : 4 }
    var textHeight: CGFloat { headerHeight + labelHeight + 2 * spacing }

    static let desktop = ContributionGridLayout(compact: false)

    static func fitting(_ size: CGSize, scale: CGFloat) -> ContributionGridLayout {
        // WidgetKit already removed system margins. Reserve the header, labels and two gaps.
        var layout = ContributionGridLayout(compact: size.height < 120 || size.width < 270)
        let height = max(0, size.height - layout.textHeight)
        // Start with the approved spacing ratio, then snap both dimensions to pixels.
        let ratio = min(size.width / desktop.width, height / (7 * desktop.side + 6 * desktop.gap))
        layout.gap = (desktop.gap * ratio * scale).rounded(.down) / scale
        let side = min((size.width - 23 * layout.gap) / 24, (height - 6 * layout.gap) / 7)
        layout.side = (side * scale).rounded(.down) / scale
        return layout
    }
}

// WIDGET ENTRY VIEW
// --------------------------------------
struct GitTrackerWidgetEntryView : View {
    let entry: Provider.Entry
    private let window: ContributionWindow

    init(entry: Provider.Entry) {
        self.entry = entry
        window = ContributionWindow(date: entry.date)
    }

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
    
    
    #if os(iOS)
    @Environment(\.displayScale) private var displayScale
    #endif

    var body: some View {
        if let snapshot = entry.snapshot {
            #if os(iOS)
            GeometryReader { bounds in
                calendar(snapshot, layout: .fitting(bounds.size, scale: displayScale))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            #else
            calendar(snapshot, layout: .desktop)
                .padding(.trailing, 1)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            #endif
        } else {
            VStack(spacing: 6) {
                Text("This Year's Contributions")
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                switch entry.state {
                case .loading:
                    Text("Loading contributions…")
                case .disconnected:
                    Text("Open GitTracker to connect GitHub.")
                case .connected:
                    Text("Contributions are temporarily unavailable.")
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func calendar(_ snapshot: ContributionSnapshot, layout: ContributionGridLayout) -> some View {
        VStack(spacing: layout.spacing) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("This Year's Contributions")
                    .font(.system(size: layout.compact ? 13 : 15, weight: .semibold))
                Spacer(minLength: 0)
                if let total = snapshot.annualTotal(in: window) {
                    Text(total, format: .number)
                        .font(.system(size: layout.compact ? 16 : 19, weight: .bold))
                        .monospacedDigit()
                        .layoutPriority(1)
                } else {
                    Text("Unavailable").font(.caption)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(width: layout.width, height: layout.headerHeight)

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
                    .frame(width: side, height: layout.labelHeight)
                    .overlay(alignment: .leading) {
                        Text(label)
                            .font(.system(size: layout.compact ? 10 : 12))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .frame(width: 2 * side + gap, alignment: .leading)
                    }
            }
        }
    }

    private func calendarGrid(_ snapshot: ContributionSnapshot, layout: ContributionGridLayout) -> some View {
        let side = layout.side
        let gap = layout.gap
        return VStack(alignment: .leading, spacing: gap) {
            ForEach(0..<7, id: \.self) { row in
                HStack(spacing: gap) {
                    ForEach(0..<24, id: \.self) { column in
                        if column != 23 || row <= window.currentRow {
                            let day = snapshot.day(row: row, column: column, in: window)
                            let square = RoundedRectangle(cornerRadius: side / 5)
                            Group {
                                if let level = day?.contributionLevel {
                                    square.fill((level == .none ? Color.gray : Color.green).opacity(level.opacity))
                                } else {
                                    square.strokeBorder(Color.secondary.opacity(0.45), lineWidth: 1)
                                }
                            }
                            .frame(width: side, height: side)
                        }
                    }
                }
                #if os(iOS)
                .frame(width: layout.width, alignment: .leading)
                #endif
            }
        }
    }
}

// WIDGET CONFIGURATION
// ----------------------------------
struct GitTrackerWidget: Widget {
    
    // WIDGET IDENTIFIER
    let kind: String = "GitTrackerWidget"
    
    // WIDGET CONFIGURATION BODY
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            
            // MACOS VERSION COMPATIBILITY
            if #available(macOS 14.0, *) {
                GitTrackerWidgetEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                GitTrackerWidgetEntryView(entry: entry)
                    .padding()
                    .background()
            }
        }
        // WIDGET GALLERY INFORMATION
        .configurationDisplayName("GitTracker")
        .description("View this year's GitHub contributions and the past 24 weeks.")
        
        // SUPPORTED WIDGET SIZES
        .supportedFamilies([.systemMedium])
        #if os(macOS)
        .contentMarginsDisabled()
        #endif
    }
}

// WIDGET PREVIEW
// --------------------------------
#Preview(as: .systemMedium) {
    GitTrackerWidget()
} timeline: {
    SimpleEntry(date: .now, snapshot: nil, state: .loading)
}

#if os(iOS) && DEBUG
#Preview("Contribution grid", as: .systemMedium) {
    GitTrackerWidget()
} timeline: {
    SimpleEntry.previewGrid
}

private extension SimpleEntry {
    static var previewGrid: SimpleEntry {
        let date = Date.now
        let window = ContributionWindow(date: date)
        let levels = ContributionLevel.allCases
        var days: [String: ContributionDay] = [:]
        for column in 0..<24 {
            for row in 0..<7 {
                let day = window.dateForSquare(row: row, column: column)
                guard day <= window.today else { continue }
                let key = window.key(day)
                let index = (column * 3 + row * 2) % levels.count
                days[key] = ContributionDay(date: key, contributionCount: index,
                                            contributionLevel: levels[index])
            }
        }
        let snapshot = ContributionSnapshot(fetchedAt: date, sessionID: nil,
                                            year: window.year, total: 426, days: days)
        return SimpleEntry(date: date, snapshot: snapshot, state: .connected)
    }
}
#endif
