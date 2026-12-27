# GitTracker — Technical Design

## 1. Overview

GitTracker is a native macOS application and desktop widget designed to display GitHub contribution activity.

The initial release should provide a simple, reliable and secure way to view GitHub contributions directly from the macOS desktop.

## 2. Technology Stack

- Swift
- SwiftUI
- WidgetKit
- Foundation
- Security / Keychain Services
- Network framework
- GitHub REST API
- GitHub GraphQL API
- App Groups
- Shared UserDefaults

## 3. Design Principles

- Native macOS experience.
- Minimal complexity.
- Read-only GitHub access.
- Secure credential storage.
- Direct GitHub access without an external backend.
- Reliable offline behaviour.
- Maintainable architecture.

## 4. Application Architecture

GitTracker consists of two primary components.

### Main Application

Responsible for:

- GitHub token entry.
- Token validation.
- Secure token storage.
- Authentication state management.
- GitHub contribution fetching.
- Contribution caching.
- Connection management.
- Account disconnection.

### Widget Extension

Responsible for:

- Loading cached contribution data.
- Retrieving the GitHub token from shared Keychain storage.
- Fetching updated contribution data.
- Creating WidgetKit timeline entries.
- Rendering contribution totals and the contribution calendar.

### Permanent requirement — Independent widget operation

After initial authentication in the main app, the widget must continue updating when the app has quit completely and after a Mac restart and login without reopening GitTracker. On refresh, the extension must retrieve the token from the shared Keychain and fetch contributions directly from GitHub.

WidgetKit timelines must schedule refreshes independently of the app's refresh task. No background daemon, persistent helper process or external backend may be introduced.

During temporary network failures, the widget must retain and display the connected account's last successful contribution data. Disconnecting in the app must invalidate the widget's authentication, clear that account's cached data and prevent outstanding requests from restoring it.

## 5. Authentication

### Current Approach

Manual GitHub personal access token entry.

The original OAuth and PKCE approach was explored but abandoned in favour of a simpler authentication implementation.

OAuth and PKCE are excluded from the initial release. The app uses no client secret, callback or environment file. The obsolete shared scheme variable and environment template were removed during recovery.

### Authentication Flow

1. User generates a compatible GitHub token.
2. User pastes the token into GitTracker.
3. GitTracker validates the token using the GitHub REST API.
4. A valid token is saved securely in Keychain.
5. The application enters its authenticated state.
6. GitHub contribution data is fetched.
7. The widget accesses the shared credential and contribution data.

The exact minimum token type and permissions must be verified before release.

### Token Validation

Endpoint:

GET https://api.github.com/user

Current response handling:

- HTTP 200: Valid token.
- HTTP 401: Invalid or revoked token.
- Other responses: Unexpected API or connection error.

Successful token validation does not independently guarantee access to all required contribution data.

## 6. Secure Token Storage

KeychainHelper provides:

- saveToken()
- loadToken()
- deleteToken()

### Phase 2A — Owner confirmed retrieval in Debug, deletion pending

The app and widget each read their own signed `keychain-access-groups` entitlement using SecTask. The helper requires exactly one group ending in `.com.zachchase.GitTracker.SharedKeychain` and uses the complete signed value. The prefix is neither hardcoded nor inferred from the team ID. Missing or ambiguous configuration prevents any item operation.

One generic-password query supplies the access group, service, account and `kSecUseDataProtectionKeychain = true` for add, duplicate-item update, lookup and deletion. Add and update retain the same device-only accessibility after first unlock. Explicit scoping avoids searching or deleting in unrelated groups. See [Apple TN3137](https://developer.apple.com/documentation/technotes/tn3137-on-mac-keychains).

There is no fallback, migration or cleanup of legacy file-based items. A previous sign-in may require manual re-entry. Disconnect targets only the new shared item. Debug diagnostics use fixed messages and operation status codes. The existing Bool and optional return types still limit UI error distinctions.

## 7. GitHub Contribution Data

GitHub contribution data is retrieved through:

POST https://api.github.com/graphql

Each app or widget fetch sends one read-only operation with two aliases on viewer.contributionsCollection. The annual alias requests totalContributions. The rolling alias requests weeks and contributionDays with date, contributionCount and contributionLevel. See [GitHub's user schema](https://docs.github.com/en/graphql/reference/users).

Local Gregorian dates determine today and Monday alignment. Variables express those date labels as UTC day bounds through 23:59:59Z. GitHub date strings are matched directly without timezone conversion. Compare against a live account around midnight before release.

### Confirmed Widget Reporting Periods

- The total above the calendar counts GitHub contributions from 1 January of the current calendar year through today, inclusive.
- The calendar shows the current Monday-first week through today and the preceding 23 full weeks. It continues across 1 January without dropping dates from the previous year.

The two periods are independent. On 1 January, only that day's contributions count towards the new total, while the grid still shows prior-year activity. Later in the year, contributions from weeks that have scrolled off the grid still count towards the total.

Both ranges are implemented and tested with synthetic data. Live agreement remains pending.

## 8. Shared Contribution Storage

The application and widget are configured to use the following App Group:

group.com.zachchase.GitTracker

A single shared UserDefaults value under contributionSnapshot.v1 contains the year, annual count and visible days indexed by date. The old undated integer cannot establish a reporting year and is ignored. Credentials never enter the snapshot.

The widget reads the cache when a token exists and still requests an update. HTTP failures, GraphQL errors, invalid decoding and empty grids leave the previous snapshot intact. Sparse results display missing dates and only populate an absent cache. A prior-year snapshot can supply December squares but its total is unavailable in January. Snapshots include the successful fetch time and a random local session ID. Successful token save or deletion rotates the ID, removes the cached snapshot and requests a GitTrackerWidget reload. The session check rejects obsolete results. Cross-process propagation, disconnect and the CFPrefsPlistSource warning still need runtime verification.

## 9. Contribution Refresh

### Main Application

The application currently attempts to refresh contribution data every 300 seconds while its refresh task remains active and the user is authenticated.

The app avoids overlapping contribution loads and reuses same-day snapshots under one minute old. NWPathMonitor remains responsible for connection monitoring.

### Widget

Every getTimeline call loads the shared credential independently. With a credential and no enforced cooldown, one GraphQL operation updates both the annual total and daily grid. On failure the widget reads the matching cached snapshot. The widget presents the same calendar for valid live and cached data. Fetch timestamps stay in the snapshot for internal use. Fixed Debug messages and numeric error codes remain available for troubleshooting.

One entry requests .after at completion plus 15 minutes or a later shared retry deadline. HTTP 403 and 429, exhausted quota, numeric Retry-After and GraphQL RATE_LIMITED trigger backoff. A valid final response with zero remaining can still update the display. There is no retry loop. See [GitHub rate limits](https://docs.github.com/en/graphql/overview/rate-limits-and-query-limits-for-the-graphql-api).

The same request applies in Debug and on the desktop. The former single current .atEnd entry provided no fixed cadence. [Apple’s budget guidance](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date) describes roughly 40–70 daily reloads for a frequently viewed widget. Fifteen minutes would imply 96 per day if always granted. It gives the system opportunities to meet the 30-minute goal. Neither time is guaranteed. [Apple’s TimelineProvider guidance](https://developer.apple.com/documentation/widgetkit/timelineprovider) explains why debugger timing is unsuitable for measuring desktop budgets.

## 10. Contribution Calendar

The current widget uses:

- 24 week columns.
- 7 weekday rows.
- Monday-first weekday ordering.
- Dynamic calendar date mapping.
- Dynamic month labels.
- Left-edge month label clamping.
- Current-week future-day exclusion.
- Green contribution intensity shades.

Calendar positioning and month movement were previously tested using temporary dates.

The entry date anchors the grid and month labels. GitHub NONE uses gray at 20% opacity. The four quartiles use green at 30%, 50%, 75% and 100%. Missing days use an outline. Future squares remain omitted. The header pairs “This Year's Contributions” with a bold annual count.

### Approved medium widget geometry — 27 December 2026

The owner approved this design for the current milestone. The 24 × 7 grid measures **309 × 88 points**. Each square measures 10 × 10 points with a 2-point corner radius. Horizontal and vertical gaps are both 3 points.

The final audit verified uniform squares in six offscreen SwiftUI renders across three frame sizes. Squares measured 10 × 10 pixels at 1× and 20 × 20 pixels at 2×. The full stack had balanced vertical padding, with no clipping or overflow in the tested frames.

**Temporarily accepted limitation.** Custom padding centres a 310 × 134 point stack including one trailing point. This keeps the 309-point header and grid on whole-point origins in the tested even-width frames. The right margin is 1 point wider than the left, placing the grid 0.5 points left of mathematical centre. The owner accepts this offset for now to preserve consistent whole-pixel rendering.

### Pre-release visual quality assurance

Before App Store release, evaluate alternative whole-point square sizes and grid geometry across supported devices. For each candidate, verify equal outer margins mathematically in physical pixels. The frame width minus the grid width must be nonnegative and even for equal whole-pixel margins. With 24 columns and 23 gaps of 3 points, the width is `24 × square side + 69` points. This is odd for every whole-point side, so changing square size alone cannot solve centring in an even-width frame at 1×.

Confirm each proposed layout in renders and on supported devices. Preserve identical square dimensions, uniform gaps, consistent pixel alignment, balanced outer padding and all existing calendar date-handling logic. No geometry change is approved by this future task.

### Typography and data availability

The 15-point semibold title and 12-point month labels can scale down in compact layouts. The annual count retains its 19-point bold monospaced digits and trailing alignment. With a prior-year grid but no current total the header says “Unavailable”. Without a snapshot it shows a loading message, a prompt to open GitTracker or a temporary availability message. Only a known total can display zero. The annual figure is independent of the visible counts.

## 11. Error Handling

The completed application should handle:

- Missing authentication tokens.
- Invalid or revoked tokens.
- Keychain access failures.
- Network failures.
- GitHub API failures.
- GraphQL response errors.
- Rate limits.
- Missing or outdated cached data.

The widget should distinguish unavailable data from a genuine contribution count of zero.

## 12. Initial Release Scope

The initial release should include:

- Manual GitHub token authentication.
- Secure credential storage.
- Working application and widget integration.
- Accurate contribution totals.
- Accurate daily contribution calendar.
- Automatic contribution refresh.
- Offline caching.
- Account disconnection.
- Basic production-ready error handling.
- Installation and configuration documentation.

## 13. Future Considerations

The following are outside the immediate completion scope unless approved:

- OAuth authentication.
- iOS compatibility.
- Additional widget sizes.
- Additional colour schemes.
- Advanced contribution analytics.
- Additional GitHub account support.

## 14. Outstanding Design Decisions

- Minimum required GitHub token permissions.
- Evaluate refresh reliability across longer periods under WidgetKit scheduling.
- Distribution and code-signing approach.

## 15. Verification Status

This document is based on the supplied source files and historical project documentation.

The 25 December 2026 macOS Debug build verified both signatures, extension embedding and compiled target membership. Both signed bundles enable sandboxing and declare `group.com.zachchase.GitTracker`. The app has client and server network entitlements. The widget originally had neither permission.

On 26 December, Phase 2B enabled outgoing connections for the widget. Its signed Debug sandbox now has client access only. The owner observed shared token retrieval before this change. Independent desktop requests were pending at that stage.

Debug builds log HTTP status on rejected responses. The widget logs numeric URL errors, fixed decoding or generic failures and a completion marker after a successful timeline fetch. HTTP rejection also produces URL error -1011. Snapshot status and cached totals cannot establish a successful request.

The owner subsequently confirmed Phase 2B API Success in a fresh widget timeline and desktop visibility after quitting. The live calendar build passed signed Debug checks and offline tests. Exhaustive calendar accuracy, restart and disconnect remain pending.

On 26 December 2026 the owner demonstrated autonomous desktop refresh following a qualifying contribution. The successful API observations were 508 at 20:23:42 and 509 at 20:55:43. No manual refresh was needed. The 32 minutes and 1 second between observations may include intermediate refreshes and does not establish the actual cadence or contribution propagation latency. The 15-minute request is unchanged.
