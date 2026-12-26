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
        SimpleEntry(date: Date(),
                    snapshot: nil,
                    tokenFound: false,
                    apiSuccess: false
                    )
    }
    
    // WIDGET SNAPSHOT
    // --------------------------
    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let entry = SimpleEntry(date: Date(),
                                snapshot: nil,
                                tokenFound: false,
                                apiSuccess: false
                                )
        completion(entry)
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
            var apiSuccess = false
            if let token {
                do {
                    snapshot = try await fetchGitHubContributions(token: token, session: session)
                    apiSuccess = true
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
                tokenFound: unchanged && token != nil,
                apiSuccess: unchanged && apiSuccess,
                deferred: !apiSuccess && token != nil && ContributionRefresh.retryDate(defaults) > now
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
    // Temp keychain test___temp
    let tokenFound: Bool
    // TEMP API SUCCESS TEST___temp
    let apiSuccess: Bool
    var deferred = false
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
    
    
    // WIDGET LABELING LOGIC
    // -------------------------------
    var body: some View {
        VStack (spacing: 4) {
            let total = entry.snapshot?.annualTotal(in: window)
            Text("Total Contributions: \(total.map(String.init) ?? "—")")
                .font(.headline)
            
            // Temp keychain test____temp
            Text(entry.tokenFound ? "Token Found" : "Token Not Found")
                .font(.caption)
            
            // Temp API success test_______temp
            let status = entry.deferred ? "API Deferred" : "API Failed"
            let source = entry.apiSuccess ? "API Success" : (entry.snapshot == nil ? status : status + " · Cached")
            let lastFetch = entry.snapshot?.fetchedAt?.formatted(date: .numeric, time: .standard) ?? "—"
            Text("\(source) · \(lastFetch)")
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .font(.caption)
            
            
            // MONTH LABELS
            HStack(spacing: 3) {
                ForEach(0..<24, id: \.self) { column in
                    let normalLabel = monthLabel(for: column)
                    
                    let label = if column == 0,
                                   let nextColumn = nextMonthLabelColumn(),
                                   nextColumn >= 2 {
                        normalLabel ?? leftEdgeMonthLabel()
                    } else {
                        normalLabel ?? ""
                    }
                                     
                    Text(label)
                        .fixedSize()
                        .frame(width: 10, alignment: .leading)
                }
            }
            .padding(.top, 2)
            
            
            // WIDGET COMMIT GRID LOGIC
            VStack(spacing: 3) {
                ForEach(0..<7, id: \.self) { row in
                
                    HStack(spacing: 3) {
                        ForEach(0..<24, id: \.self) { column in

                            if column != 23 || row <= window.currentRow {
                                let day = entry.snapshot?.day(row: row, column: column, in: window)
                                let square = RoundedRectangle(cornerRadius: 2)
                                Group {
                                    if let level = day?.contributionLevel {
                                        square.fill((level == .none ? Color.gray : Color.green).opacity(level.opacity))
                                    } else {
                                        square.strokeBorder(Color.secondary.opacity(0.45), lineWidth: 1)
                                    }
                                }
                                .frame(width: 10, height: 10)
                            }
                        }
                    } .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.top, 5)
        }
        
        Spacer()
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
        .configurationDisplayName("My Widget")
        .description("This is an example widget.")
        
        // SUPPORTED WIDGET SIZES
        .supportedFamilies([.systemMedium])
    }
}

// WIDGET PREVIEW
// --------------------------------
#Preview(as: .systemMedium) {
    GitTrackerWidget()
} timeline: {
    SimpleEntry(date: .now,
                snapshot: nil,
                tokenFound: false,
                apiSuccess: false
                )
}


