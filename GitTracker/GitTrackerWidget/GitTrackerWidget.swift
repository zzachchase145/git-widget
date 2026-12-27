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
    
    
    private let side: CGFloat = 10
    private let gap: CGFloat = 3

    var body: some View {
        if let snapshot = entry.snapshot {
            VStack(spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("This Year's Contributions")
                        .font(.system(size: 15, weight: .semibold))
                    Spacer(minLength: 0)
                    if let total = snapshot.annualTotal(in: window) {
                        Text(total, format: .number)
                            .font(.system(size: 19, weight: .bold))
                            .monospacedDigit()
                            .layoutPriority(1)
                    } else {
                        Text("Unavailable").font(.caption)
                    }
                }
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: 309, height: 24)

                monthLabels
                calendarGrid(snapshot)
            }
            .fixedSize()
            // Center the 309-point grid on a whole-point origin in even-width widgets.
            .padding(.trailing, 1)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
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

    private var monthLabels: some View {
        HStack(spacing: gap) {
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
                    .frame(width: side, height: 14)
                    .overlay(alignment: .leading) {
                        Text(label)
                            .font(.system(size: 12))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .frame(width: 2 * side + gap, alignment: .leading)
                    }
            }
        }
    }

    private func calendarGrid(_ snapshot: ContributionSnapshot) -> some View {
        VStack(alignment: .leading, spacing: gap) {
            ForEach(0..<7, id: \.self) { row in
                HStack(spacing: gap) {
                    ForEach(0..<24, id: \.self) { column in
                        if column != 23 || row <= window.currentRow {
                            let day = snapshot.day(row: row, column: column, in: window)
                            let square = RoundedRectangle(cornerRadius: 2)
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
        .contentMarginsDisabled()
    }
}

// WIDGET PREVIEW
// --------------------------------
#Preview(as: .systemMedium) {
    GitTrackerWidget()
} timeline: {
    SimpleEntry(date: .now, snapshot: nil, state: .loading)
}
