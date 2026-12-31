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
    typealias State = ContributionWidgetView.State
    let state: State
}

struct GitTrackerWidgetEntryView: View {
    let entry: SimpleEntry
    var appearance: WidgetAppearance = .baseline

    #if os(iOS)
    private let sizing = ContributionWidgetView.Sizing.fitted
    #else
    private let sizing = ContributionWidgetView.Sizing.fixed
    #endif

    var body: some View {
        ContributionWidgetView(window: ContributionWindow(date: entry.date),
                               snapshot: entry.snapshot, state: entry.state,
                               sizing: sizing, appearance: appearance)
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
            
            let appearance = WidgetAppearance.baseline
            if #available(macOS 14.0, *) {
                GitTrackerWidgetEntryView(entry: entry, appearance: appearance)
                    .containerBackground(appearance.background, for: .widget)
            } else {
                GitTrackerWidgetEntryView(entry: entry, appearance: appearance)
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
