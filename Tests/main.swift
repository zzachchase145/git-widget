import Foundation

// Standalone offline tests. Never use the app group or live transport.
let suite = "GitTrackerTests.\(UUID().uuidString)"
let defaults = UserDefaults(suiteName: suite)!
defer { defaults.removePersistentDomain(forName: suite) }

func window(_ timestamp: String, zone: String = "Europe/London") -> ContributionWindow {
    ContributionWindow(date: ISO8601DateFormatter().date(from: timestamp)!,
                       timeZone: TimeZone(identifier: zone)!)
}

let january = window("2027-01-01T12:00:00Z")
let december = window("2026-12-31T12:00:00Z")
let monday = window("2027-01-04T10:00:00Z")
let sunday = window("2027-01-03T10:00:00Z")
let leap = window("2024-03-01T09:00:00Z")
precondition(january.variables == ["yearStart": "2027-01-01T00:00:00Z",
                                   "gridStart": "2026-07-20T00:00:00Z",
                                   "end": "2027-01-01T23:59:59Z"])
precondition(december.variables["yearStart"] == "2026-01-01T00:00:00Z")
precondition(december.variables["gridStart"] == "2026-07-20T00:00:00Z")
precondition(monday.currentRow == 0 && sunday.currentRow == 6)
precondition(monday.key(monday.dateForSquare(row: 6, column: 22)) == "2027-01-03")
precondition(leap.key(leap.dateForSquare(row: 3, column: 23)) == "2024-02-29")
let west = window("2027-01-01T03:00:00Z", zone: "America/Los_Angeles")
precondition(west.variables["end"] == "2026-12-31T23:59:59Z")
precondition(ContributionLevel.allCases.map(\.opacity) == [0.2, 0.3, 0.5, 0.75, 1])

typealias Object = [String: Any]
func response(_ days: [Object], total: Int, errors: Bool = false) throws -> Data {
    let viewer: Object = [
        "annual": ["contributionCalendar": ["totalContributions": total]],
        "rolling": ["contributionCalendar": ["weeks": [["contributionDays": days]]]]
    ]
    var root: Object = ["data": ["viewer": viewer]]
    if errors { root["errors"] = [["message": "synthetic"]] }
    return try JSONSerialization.data(withJSONObject: root)
}

func decode(_ data: Data, _ range: ContributionWindow) throws -> ContributionSnapshot {
    try ContributionSnapshot.decodeAndCache(data, window: range, defaults: defaults)
}

let levels = ["NONE", "FIRST_QUARTILE", "SECOND_QUARTILE", "THIRD_QUARTILE", "FOURTH_QUARTILE"]
let fixtures: [Object] = (0...4).reversed().map { index in
    ["date": ["2026-12-28", "2026-12-29", "2026-12-30", "2026-12-31", "2027-01-01"][index],
     "contributionCount": index, "contributionLevel": levels[index]]
}
let old = try decode(response(fixtures, total: 508), december)
precondition(old.total == 508 && old.days.count == 4)
precondition(old.annualTotal(in: january) == nil)
precondition(old.day(row: 3, column: 23, in: january)?.contributionCount == 3)
precondition(old.day(row: 4, column: 23, in: december) == nil)
let fresh = try decode(response(fixtures, total: 4), january)
precondition(fresh.annualTotal(in: january) == 4)
for row in 0...4 {
    let day = fresh.day(row: row, column: 23, in: january)
    precondition(day?.contributionCount == row && day?.contributionLevel.rawValue == levels[row])
}
precondition(fresh.day(row: 6, column: 22, in: january) == nil)
precondition(fresh.day(row: 3, column: 22, in: monday)?.contributionCount == 3)

var complete: [Object] = []
for column in 0..<24 {
    for row in 0..<7 where column < 23 || row <= january.currentRow {
        complete.append(["date": january.key(january.dateForSquare(row: row, column: column)),
                         "contributionCount": 0, "contributionLevel": "NONE"])
    }
}
let zero = try decode(response(complete, total: 0), january)
precondition(zero.total == 0 && zero.days.count == 166)
_ = try decode(response(fixtures, total: 4), january)
let failures = try [
    Data("invalid".utf8), Data(#"{"data":null,"errors":[{}]}"#.utf8),
    response(complete, total: 9, errors: true), response([], total: 1),
    response(complete + complete, total: 9), response(complete, total: -1),
    response([["date": "2027-01-01", "contributionCount": 2, "contributionLevel": "UNKNOWN"]], total: 2)
]
for data in failures {
    do {
        _ = try decode(data, january)
        fatalError("Accepted an invalid response")
    } catch {
        let cached = ContributionSnapshot.cached(from: defaults)
        precondition(cached?.total == 0 && cached?.days.count == 166)
    }
}
print("Passed calendar mapping, ranges, intensity, decoding and cache tests including 7 failures")

// A refresh runs at the end of December, then a new one crosses midnight.
let now = ISO8601DateFormatter().date(from: "2026-12-31T23:55:00Z")!
func http(_ code: Int, _ headers: [String: String] = [:]) -> HTTPURLResponse {
    HTTPURLResponse(url: URL(string: "https://example.invalid")!, statusCode: code,
                    httpVersion: nil, headerFields: headers)!
}
func refresh(_ data: Data, _ response: HTTPURLResponse, at date: Date) throws -> ContributionSnapshot {
    try ContributionRefresh.accept(data, response: response,
        window: ContributionWindow(date: date, timeZone: TimeZone.gmt), now: date, defaults: defaults)
}
let next = ContributionRefresh.next(after: now, defaults: defaults)
precondition(next == now.addingTimeInterval(900))
let before = try refresh(response(complete, total: 508), http(200), at: now)
precondition(before.fetchedAt == now && before.annualTotal(in: january) == nil)
let after = try refresh(response(complete, total: 0), http(200), at: next)
precondition(after.year == 2027 && after.total == 0 && after.fetchedAt == next)
func expectFailure(_ data: Data, _ response: HTTPURLResponse) {
    do {
        _ = try refresh(data, response, at: next)
        fatalError("Expected refresh failure")
    } catch {
        let saved = ContributionSnapshot.cached(from: defaults)
        precondition(saved?.fetchedAt == next && saved?.total == 0 && saved?.days.count == 166)
    }
}
expectFailure(Data(), http(503))
precondition(ContributionRefresh.retryDate(defaults) == .distantPast)
expectFailure(Data(#"{"errors":[{"type":"RATE_LIMITED"}]}"#.utf8), http(200))
precondition(ContributionRefresh.retryDate(defaults) == next.addingTimeInterval(900))
expectFailure(Data(), http(429, ["Retry-After": "1800"]))
precondition(ContributionRefresh.next(after: next, defaults: defaults) == next.addingTimeInterval(1800))
let reset = next.addingTimeInterval(3600)
expectFailure(Data(), http(403, ["X-RateLimit-Remaining": "0",
                                 "X-RateLimit-Reset": String(Int(reset.timeIntervalSince1970))]))
expectFailure(Data(), http(429, ["Retry-After": "60"]))
precondition(ContributionRefresh.next(after: next, defaults: defaults) == reset)
precondition(ContributionRefresh.next(after: reset, defaults: defaults) == reset.addingTimeInterval(900))
print("Passed refresh scheduling, timestamps, rollover, failure preservation and rate limits")
precondition(after.isRecent(at: next.addingTimeInterval(10)))
precondition(!after.isRecent(at: next.addingTimeInterval(60)))
defaults.set("replacement", forKey: ContributionRefresh.sessionKey)
precondition(ContributionSnapshot.cached(from: defaults) == nil)
print("Passed recent snapshot reuse and session isolation checks")
do {
    _ = try refresh(response(complete, total: 123), http(200), at: reset)
    fatalError("Old session wrote a new snapshot")
} catch is CancellationError {}
let replacement = try ContributionRefresh.accept(response(complete, total: 1), response: http(200),
    window: january, now: reset, defaults: defaults, session: "replacement")
precondition(ContributionSnapshot.cached(from: defaults)?.total == replacement.total)
