import Foundation

// Treat GitHub's date-only keys as Gregorian day labels, without converting
// midnight UTC to the previous local day.
struct ContributionWindow {
    var calendar = Calendar(identifier: .gregorian)
    let today: Date

    init(date: Date, timeZone: TimeZone = .current) {
        calendar.timeZone = timeZone
        today = calendar.startOfDay(for: date)
    }

    var currentRow: Int { (calendar.component(.weekday, from: today) + 5) % 7 }

    func dateForSquare(row: Int, column: Int) -> Date {
        let offset = (column - 23) * 7 + row - currentRow
        return calendar.date(byAdding: .day, value: offset, to: today)!
    }

    func key(_ date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year!, parts.month!, parts.day!)
    }

    var year: Int { calendar.component(.year, from: today) }

    var variables: [String: String] {
        [
            "yearStart": "\(year)-01-01T00:00:00Z",
            "gridStart": key(dateForSquare(row: 0, column: 0)) + "T00:00:00Z",
            "end": key(today) + "T23:59:59Z"
        ]
    }
}

private let contributionsQuery = """
    query($yearStart: DateTime!, $gridStart: DateTime!, $end: DateTime!) {
        viewer {
            annual: contributionsCollection(from: $yearStart, to: $end) {
                contributionCalendar { totalContributions }
            }
            rolling: contributionsCollection(from: $gridStart, to: $end) {
                contributionCalendar {
                    weeks { contributionDays { date contributionCount contributionLevel } }
                }
            }
        }
    }
    """

enum ContributionLevel: String, Codable, CaseIterable {
    case none = "NONE"
    case first = "FIRST_QUARTILE"
    case second = "SECOND_QUARTILE"
    case third = "THIRD_QUARTILE"
    case fourth = "FOURTH_QUARTILE"

    var opacity: Double {
        switch self {
        case .none: 0.20
        case .first: 0.30
        case .second: 0.50
        case .third: 0.75
        case .fourth: 1
        }
    }
}

struct ContributionDay: Codable {
    let date: String
    let contributionCount: Int
    let contributionLevel: ContributionLevel
}

private struct ContributionsResponse: Decodable {
    struct GraphQLError: Decodable { let type: String? }
    struct Payload: Decodable { let viewer: Viewer }
    struct Viewer: Decodable {
        let annual: Annual
        let rolling: Rolling
    }
    struct Annual: Decodable { let contributionCalendar: Total }
    struct Total: Decodable { let totalContributions: Int }
    struct Rolling: Decodable { let contributionCalendar: Grid }
    struct Grid: Decodable { let weeks: [Week] }
    struct Week: Decodable { let contributionDays: [ContributionDay] }

    let errors: [GraphQLError]?
    let data: Payload?
}

struct ContributionSnapshot: Codable {
    let fetchedAt: Date?
    let sessionID: String?
    let year: Int
    let total: Int
    let days: [String: ContributionDay]

    func isRecent(at date: Date) -> Bool {
        guard let fetchedAt else { return false }
        let age = date.timeIntervalSince(fetchedAt)
        return age >= 0 && age < 60 && Calendar.current.isDate(fetchedAt, inSameDayAs: date)
    }

    func annualTotal(in window: ContributionWindow) -> Int? {
        year == window.year ? total : nil
    }

    func day(row: Int, column: Int, in window: ContributionWindow) -> ContributionDay? {
        let date = window.dateForSquare(row: row, column: column)
        return date <= window.today ? days[window.key(date)] : nil
    }

    private static let cacheKey = "contributionSnapshot.v1"
    static var shared: UserDefaults? {
        UserDefaults(suiteName: "group.com.zachchase.GitTracker")
    }

    static func resetSession() {
        shared?.set(UUID().uuidString, forKey: ContributionRefresh.sessionKey)
        shared?.removeObject(forKey: cacheKey)
    }

    static func cached(from defaults: UserDefaults? = shared) -> Self? {
        guard let data = defaults?.data(forKey: cacheKey) else { return nil }
        guard let snapshot = try? JSONDecoder().decode(Self.self, from: data),
              snapshot.sessionID == defaults?.string(forKey: ContributionRefresh.sessionKey) else { return nil }
        return snapshot
    }

    static func decodeAndCache(_ data: Data, window: ContributionWindow,
                               defaults: UserDefaults? = shared, now: Date = Date(),
                               session: String? = nil) throws -> Self {
        let response = try JSONDecoder().decode(ContributionsResponse.self, from: data)
        if response.errors?.contains(where: { $0.type == "RATE_LIMITED" }) == true {
            throw ContributionRefresh.deferRequests(until: now.addingTimeInterval(ContributionRefresh.interval), defaults: defaults)
        }
        guard response.errors?.isEmpty != false, let viewer = response.data?.viewer else {
            #if DEBUG
            print("Contribution GraphQL response failed")
            #endif
            throw URLError(.cannotParseResponse)
        }
        let total = viewer.annual.contributionCalendar.totalContributions
        var days: [String: ContributionDay] = [:]
        for week in viewer.rolling.contributionCalendar.weeks {
            for day in week.contributionDays {
                guard day.contributionCount >= 0, days[day.date] == nil else {
                    throw URLError(.cannotParseResponse)
                }
                days[day.date] = day
            }
        }
        // Ignore padding outside the requested range and reject unusable calendars.
        var visible: [String: ContributionDay] = [:]
        for column in 0..<24 {
            for row in 0..<7 where column < 23 || row <= window.currentRow {
                let key = window.key(window.dateForSquare(row: row, column: column))
                visible[key] = days[key]
            }
        }
        guard total >= 0, !visible.isEmpty else { throw URLError(.cannotParseResponse) }
        guard defaults?.string(forKey: ContributionRefresh.sessionKey) == session else {
            throw CancellationError()
        }
        let snapshot = Self(fetchedAt: now, sessionID: session,
                            year: window.year, total: total, days: visible)
        // A sparse response can be displayed, but must not evict a complete grid.
        if visible.count == 23 * 7 + window.currentRow + 1 || cached(from: defaults) == nil {
            defaults?.set(try JSONEncoder().encode(snapshot), forKey: cacheKey)
        }
        return snapshot
    }
}

enum ContributionRefresh: Error {
    case rateLimited
    static let interval: TimeInterval = 15 * 60
    static let sessionKey = "contributionSession"
    private static let retryKey = "contributionRetryAfter"

    static func retryDate(_ defaults: UserDefaults?) -> Date {
        defaults?.object(forKey: retryKey) as? Date ?? .distantPast
    }

    static func next(after now: Date, defaults: UserDefaults?) -> Date {
        max(now.addingTimeInterval(interval), retryDate(defaults))
    }

    static func deferRequests(until date: Date, defaults: UserDefaults?) -> Self {
        defaults?.set(max(date, retryDate(defaults)), forKey: retryKey)
        return .rateLimited
    }

    static func accept(_ data: Data, response: HTTPURLResponse, window: ContributionWindow,
                       now: Date, defaults: UserDefaults?, session: String? = nil) throws -> ContributionSnapshot {
        let remaining = response.value(forHTTPHeaderField: "X-RateLimit-Remaining")
        let retry = response.value(forHTTPHeaderField: "Retry-After").flatMap(TimeInterval.init)
        let reset = response.value(forHTTPHeaderField: "X-RateLimit-Reset").flatMap(TimeInterval.init)
        let exhausted = remaining == "0"
        let limited = response.statusCode == 429 || response.statusCode == 403 || retry != nil || exhausted
        if limited {
            let delay = now.addingTimeInterval(max(interval, retry ?? 0))
            let deadline = exhausted ? max(delay, Date(timeIntervalSince1970: reset ?? 0)) : delay
            let error = deferRequests(until: deadline, defaults: defaults)
            // The last available request may still have returned a valid snapshot.
            if response.statusCode == 429 || response.statusCode == 403 { throw error }
        }
        guard (200...299).contains(response.statusCode) else {
            #if DEBUG
            print("Contribution request failed: HTTP \(response.statusCode)")
            #endif
            throw URLError(.badServerResponse)
        }
        return try ContributionSnapshot.decodeAndCache(data, window: window, defaults: defaults, now: now, session: session)
    }
}

func fetchGitHubContributions(token: String, session: String?) async throws -> ContributionSnapshot {
    let defaults = ContributionSnapshot.shared
    guard defaults?.string(forKey: ContributionRefresh.sessionKey) == session else {
        throw CancellationError()
    }
    guard ContributionRefresh.retryDate(defaults) <= Date() else { throw ContributionRefresh.rateLimited }
    let window = ContributionWindow(date: Date())
    let url = URL(string: "https://api.github.com/graphql")!
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    let body: [String: Any] = ["query": contributionsQuery, "variables": window.variables]
    request.httpBody = try JSONSerialization.data(withJSONObject: body)
    let (data, response) = try await URLSession.shared.data(for: request)
    guard defaults?.string(forKey: ContributionRefresh.sessionKey) == session else {
        throw CancellationError()
    }
    guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
    return try ContributionRefresh.accept(data, response: http, window: window, now: Date(), defaults: defaults, session: session)
}
