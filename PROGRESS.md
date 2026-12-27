# GitTracker — Development Progress

## Project Status

- Development started: 15 September 2026.
- Development paused: October 2026.
- Development resumed: 25 December 2026.
- Current phase: Repository recovery and MVP completion.
- Development approach: AI-assisted implementation.

GitTracker remains an unfinished development project and is not yet ready for public distribution.

## 1. Previously Completed and Tested

### Initial Project Setup

- [x] Created the native macOS project.
- [x] Created the GitHub repository.
- [x] Created the widget extension.
- [x] Created the initial contribution total display.
- [x] Created the contribution calendar grid.
- [x] Added contribution colour shades.

### Calendar and Month Logic

Completed and historically tested on 26 September 2026.

- [x] Dynamic dates for contribution squares.
- [x] Rolling 24-week contribution calendar.
- [x] Monday-first weekday ordering.
- [x] Current-week future-day exclusion.
- [x] Dynamic month labels.
- [x] Month labels attached to the first full week.
- [x] Incoming month label spacing.
- [x] Outgoing month label clamping.
- [x] Temporary future-date testing.
- [x] Restored normal live calendar behaviour.

These features should be regression-tested before release.

## 2. Existing Implementation — Requires Runtime Verification

The following functionality exists in the supplied source code. Its presence does not guarantee successful runtime behaviour.

### Authentication

- [x] Manual GitHub token input.
- [x] SecureField token entry.
- [x] GitHub REST API token validation.
- [x] Authentication screen routing.
- [x] Startup authentication checks.
- [x] Keychain token save operation.
- [x] Keychain token load operation.
- [x] Keychain token deletion.
- [x] Account disconnection interface.
- [ ] Verify the complete authentication lifecycle.

### Shared Storage

- [x] Application App Group entitlement.
- [x] Widget App Group entitlement.
- [x] Application Keychain access group entitlement.
- [x] Widget Keychain access group entitlement.
- [x] Shared UserDefaults contribution total storage.
- [x] Verify effective signed entitlements.
- [ ] Verify shared Keychain access.
- [ ] Verify shared contribution cache access.

### GitHub Contributions

- [x] GraphQL contribution total query.
- [x] GraphQL HTTP request implementation.
- [x] Swift response decoding models.
- [x] Application contribution state.
- [x] Contribution total display.
- [x] Contribution total caching.
- [ ] Verify end-to-end contribution fetching.
- [x] Confirm independent widget reporting periods for the total and calendar.
- [x] Implement the widget total from 1 January of the current year through today, inclusive.
- [x] Retrieve daily data covering the current week through today and the previous 23 weeks, including prior-year dates where applicable.
- [x] Retrieve individual daily contributions.
- [x] Replace hardcoded contribution colours with live data.

### Network and Refresh

- [x] Network monitoring implementation.
- [x] Authentication retry following network recovery.
- [x] Application refresh task with a 300-second interval.
- [x] Widget timeline provider.
- [x] Widget contribution-fetching implementation.
- [ ] Verify application refresh behaviour.
- [x] Verify widget timeline execution.
- [ ] Finalise widget refresh policy.
- [ ] Verify offline and cached-data behaviour.

## 3. Historical blocker and investigation

### Widget Execution and Shared Keychain Access

The historical investigation below predates Phase 2B. Shared retrieval and API Success were observed in Debug. The owner subsequently demonstrated autonomous desktop refresh.

The previous development session focused on establishing whether the widget extension could access the GitHub token stored by the main application.

Observed during historical debugging:

- KeychainHelper debug statements were not appearing in the Xcode console.
- A breakpoint was not being hit.
- Running the widget extension scheme did not resolve the debugging issue.
- The project was building successfully.

It was not established whether the widget timeline code was executing, whether the debugger was attached to the correct process, or whether Keychain access itself was failing.

### Potential Issue Identified During Recovery

Both entitlement files declare the shared Keychain access group with an AppIdentifierPrefix.

Before Phase 2A, KeychainHelper used the corresponding unprefixed access group string.

Phase 2A replaced that literal with the full signed group. See the 26 December owner observations below.

It is a suspected issue, not a confirmed root cause.

### Required Investigation

- [x] Inspect Xcode target memberships.
- [x] Inspect application and extension build settings.
- [x] Inspect code-signing configuration.
- [x] Verify effective signed entitlements.
- [x] Verify widget timeline execution independently of preview rendering.
- [ ] Capture Keychain operation status codes without exposing credentials.
- [ ] Verify token storage in the application.
- [x] Owner observed Token Found in a fresh Debug widget timeline.
- [x] Verify authenticated widget API requests.
- [ ] Document the confirmed root cause and resolution.

## 4. Additional Issues Identified During Source Review

The following are source-level observations and require investigation.

- [ ] Sign-in changes authentication state but does not explicitly trigger an immediate contribution fetch.
- [x] Clear the shared snapshot and request reload after successful disconnect.
- [ ] The UI still receives nil for all lookup failures. Debug diagnostics now distinguish statuses.
- [x] Reject GraphQL errors before updating the cache.
- [x] Remove raw GraphQL response logging.
- [x] Request the next timeline after 15 minutes subject to rate limits.
- [ ] Widget placeholder and snapshot values are not fully representative of actual runtime state.
- [x] Use GitHub intensity levels for widget colours.
- [x] Remove temporary authentication, API and timestamp labels.
- [x] Replace generic widget gallery copy.
- [ ] Calendar date calculations contain force-unwrapped values.
- [ ] Minimum GitHub token permissions remain unverified.

### Additional repository audit findings — 25 December 2026

Historical inspection findings at the time of the audit. See the development log for subsequent changes to caching, timelines and authentication.

- The widget Run action uses WidgetKit Simulator with an empty debugger identifier, an empty widget kind and a medium timeline view. Verify extension process attachment and timeline execution separately. The app scheme uses LLDB. Phase 2A added Debug operation status diagnostics.
- Phase 2A explicitly selects the data protection Keychain. Older file-based items are untouched.
- Both targets are sandboxed. At the original baseline only the signed Debug app had the outgoing network entitlement. The embedded widget lacked it until Phase 2B. Review the app's incoming network permission, since no listener was identified.
- The widget now reads the token once per timeline request and waits for the network before returning cached data. Its single current entry has no explicit future date. The snapshot claims API success without a request, the preview uses fixed data and the timeline reports failure even when no request ran. No app action requests a widget reload.
- Sign-in can overlap or save an edited value after validating an earlier input. The periodic task sleeps before fetching and may run per window. A new session may display zero or an earlier account's total.
- Disconnect leaves in-memory and shared totals intact. In-flight requests from either process can repopulate stale data. Test account switching and prevent cross-account display.
- Startup rejection leaves the credential stored. Later API failures can leave the app showing a connected state. Distinguish revocation, permissions, rate limits, partial GraphQL errors and network failures.
- The app does not restore cached totals. The widget treats absent data as zero. The cache has no account association or freshness metadata. Review duplicate requests and writes from both processes.
- Recovery depends on a satisfied network-path callback after authentication failure. GitHub outages can persist without a path change. Contribution failures lack equivalent recovery. Review monitor cancellation and multiple windows.
- Calendar calculations repeatedly use the system clock instead of the entry date. The per-square date call is commented out. Test midnight, year boundaries, daylight saving, localised labels and medium-widget spacing while preserving layout.
- See STRUCTURE.md for target and deployment findings. No signed products were found in the locations checked during the audit. Command-line tools were selected despite a full Xcode installation. The signed baseline below supersedes that initial result. Focused tests remain outstanding.

## 5. Prioritised Development Roadmap

### Phase 0 — Security and repository recovery

- [x] Remove obsolete OAuth configuration from the working tree and inspect for PKCE remnants.
- [x] Owner reviewed and approved the OAuth cleanup report on 25 December 2026.
- [x] On 25 December 2026, the owner confirmed permanent deletion of the obsolete GitTracker Contributions GitHub App registration through GitHub Developer Settings.
- [ ] Review any history remediation separately with owner approval.
- [ ] Review Git staging before committing. The five new project documents had empty staged versions during recovery. The five historical files in Personal-Docs matched the previous docs files byte for byte but the move was unrecorded. Two tracked .DS_Store files also had local changes.

### Phase 1 — Establish the development baseline

- [x] Audit the repository by inspection.
- [x] Review relevant local Git history.
- [x] Verify current build configuration.
- [x] Compare existing documentation against the source.
- [x] Identify abandoned OAuth-related files or configuration.
- [x] Reproduce the Debug build attempt and verify the Xcode build plan and independent Swift compilation.
- [x] Complete a signed Debug build for both targets using the owner-configured environment.
- [x] Inspect the embedded widget and compare both products' effective signed entitlements.

### Phase 2 — Authentication and Widget Integration

- [ ] Resolve widget execution and debugging issues.
- [x] Implement shared group resolution and data protection queries for all four operations.
- [ ] Confirm cross-process access and deletion with owner-run tests.
- [ ] Verify token validation and storage.
- [x] Enable outgoing widget access and verify the signed Debug entitlement.
- [x] Verify authenticated widget requests.
- [ ] Verify account disconnection and cache clearing.
- [ ] Establish minimum token permissions.

#### Independent widget acceptance criteria — partially verified

Widget independence is a permanent requirement. These owner-run checks span the existing integration, reliability and release phases. Phase 2A remains limited to shared Keychain work.

- [x] Authenticate through the main app, add the desktop widget and record the displayed contribution data.
- [ ] Quit GitTracker with **Command + Q** and confirm the main app process has exited. Keep it closed for the following refresh checks.
- [x] Owner demonstrated automatic desktop refresh and a live contribution update from 508 to 509.
- [ ] Restart the Mac, log in and leave GitTracker closed. Confirm the main app has not relaunched and verify another independent GitHub fetch and display update.
- [ ] During a temporary network failure, confirm the last successful data remains visible. Restore connectivity and confirm a later WidgetKit refresh updates it while the app remains closed.
- [ ] Reopen GitTracker and disconnect. Confirm the widget loses authentication, clears the account's cached data and stays signed out across subsequent timelines, including after any outstanding request completes.
- [x] Verify the refresh path uses native WidgetKit timelines without a background daemon, persistent helper process or external backend.

Allow for WidgetKit scheduling. If no fresh timeline or changed data can be observed, record the check as inconclusive.

### Phase 3 — Live Contribution Calendar

- [ ] Verify that the total resets on 1 January while the rolling 24-week grid retains prior-year dates.
- [ ] Verify that earlier contributions from the current year still count after they leave the grid.
- [ ] Regression-test the existing layout, dynamic month rotation and label positioning across the year boundary.
- [x] Extend the GraphQL query.
- [x] Implement daily contribution models.
- [x] Match contribution dates to calendar squares.
- [x] Implement live contribution intensity colours.
- [ ] Verify calendar accuracy.

### Phase 4 — Caching and Reliability

- [ ] Extend contribution caching.
- [ ] Add last-successful-update tracking.
- [ ] Finalise refresh behaviour.
- [ ] Handle offline operation.
- [ ] Handle revoked credentials.
- [ ] Handle API failures and rate limits.
- [ ] Distinguish missing data from zero contributions.

### Phase 5 — Production Polish

- [x] Remove temporary debugging UI.
- [ ] Remove unnecessary debug logging.
- [ ] Review code readability.
- [ ] Finalise widget wording.
- [ ] Finalise application interface.
- [ ] Create application icon.
- [ ] Add token generation instructions.
- [ ] Finalise README.md.

### Phase 6 — Testing and Distribution

- [ ] During pre-release visual QA for the App Store, revisit the medium calendar’s 0.5-point left offset across supported devices. Evaluate alternative whole-point square sizes and grid geometry using the calculation in [DESIGN.md](DESIGN.md#pre-release-visual-quality-assurance). Verify exact centring, balanced padding, identical squares, uniform gaps and pixel alignment at each supported scale. Regression-test the existing calendar date logic without changing it.

- [ ] Complete security review.
- [ ] Complete functional testing.
- [ ] Complete calendar regression testing.
- [ ] Test installation on a supported macOS environment.
- [ ] Determine code-signing and distribution requirements.
- [ ] Create the initial public release.

## 6. Future Considerations

Not required for the initial release:

- [ ] iOS compatibility.
- [ ] Additional colour schemes.
- [ ] Transparent-style appearance where supported.
- [ ] Additional widget sizes.
- [ ] Reconsider OAuth authentication.
- [ ] Additional contribution statistics.

## 7. Development Log

### 25 December 2026

Development resumed following an extended pause.

Decided to transition to an AI-assisted implementation workflow to complete the project while prioritising Python and backend development elsewhere.

Reviewed supplied historical documentation, Swift source files and entitlement configurations.

Established the initial project documentation and recovered the previous development blocker.

Identified a potential shared Keychain access group discrepancy and additional source-level issues.

No implementation changes or runtime tests were performed during this documentation review.

The subsequent repository audit is recorded above. Commit 22810fe reported shared totals before 6261cd6 introduced explicit Keychain group queries. This history does not establish current runtime behaviour.

### 25 December 2026 — OAuth cleanup

Removed the obsolete client-secret variable from the shared app scheme and removed the OAuth-only template. No local .env was present, correcting the earlier audit. No active OAuth or PKCE code was found. Manual token entry, Keychain operations, widget behaviour and signing settings remain unchanged.

The owner confirmed permanent deletion of the GitTracker Contributions GitHub App. This completes the registration remediation. Deletion is expected to invalidate the associated client secret. The secret was not tested. The old value remains in the Git index and earlier commits. No history was rewritten. The separate personal access token was left untouched.

### 25 December 2026 — Phase 1 partially verified

Xcode 27.3 on arm64 macOS 27.3.1 planned both targets. The Debug build exited 65 before compilation with two missing provisioning profile errors and no build warnings. Neither signed product was generated. Automatic signing is configured, but this invocation did not authorise provisioning updates.

Both sets of handwritten Swift sources compiled separately to arm64 objects without diagnostics. The Xcode build plan confirms shared source membership and the intended widget copy destination. See STRUCTURE.md for the command and target details.

Both targets request sandboxing and matching App Group and Keychain group templates. Resolved Debug networking is enabled in both directions for the app and disabled in both directions for the widget. The actual signed groups, network permissions, embedding and runtime behaviour remain unverified. No widget root cause has been established.

### 25 December 2026 — Provisioning preflight blocked

The owner approved obtaining development profiles but excluded certificate creation and revocation. The local code-signing search found zero identities, including zero valid identities. Xcode 27.3 can create certificates when using `-allowProvisioningUpdates` with these automatically signed targets. No profiles-only switch was listed, so the flagged build was not started. No Apple portal failure was observed.

The owner subsequently resolved signing manually. All future account, certificate and provisioning work is owner-only under AGENTS.md.

### 25 December 2026 — Phase 1 signed Debug baseline complete

The owner reported configuring Xcode and the existing Personal Team on the Mac mini, preserving the MacBook Air certificate and building My Mac successfully. A separate fresh command-line Debug build succeeded for both targets with zero build errors or warnings. No provisioning updates were requested. No new tracked Xcode configuration changes were evident.

Strict signature checks passed for the app and the physically embedded widget using normal macOS trust services. Both are sandboxed, share the same App Group and declare the same expanded Keychain group. The helper omits the prefix. The app has network client and server entitlements. The widget has neither.

Phase 2 remains open. Verify timeline execution, shared cache access, Keychain behaviour and network requests independently. No runtime tests or fixes were performed.

### 25 December 2026 — Phase 2A implementation

The owner approved Phase 1. Rechecked the baseline and rebuilt both Debug products with existing signing. Both signatures passed, with matching expanded groups and no build errors or warnings. The widget still lacks network client access.

The helper now resolves one matching signed group and uses the data protection Keychain consistently. Timeline lookup uses one result for diagnostics and fetching. Raw response and interpolated fetch error logging were removed. Temporary simulated tests passed for add, update, lookup, malformed data, deletion and missing, unrelated or ambiguous groups. No real Keychain items were accessed by the agent.

Owner tests are pending. Use a separate test environment and a disposable read-only credential. Verify app relaunch and a fresh widget timeline before and after disconnect. A legacy item may remain and require manual re-entry. No migration, network fix or calendar changes were made.

### 26 December 2026 — Phase 2B

Before the networking change the owner confirmed manual authentication, persistence after relaunch, Keychain load status 0 and an app fetch showing 508. A fresh Debug widget timeline showed Token Found, 508 and API Failed. Cache fallback is plausible. Investigate the app console CFPrefsPlistSource warning during cache testing. Its cause and impact are unknown.

Enabled outgoing connections in both widget configurations. The macOS Debug build passed strict signature checks for the app and embedded widget. The widget has network client access only. Five synthetic request and diagnostic checks passed. Keychain, cache and calendar behaviour are unchanged.

The owner confirmed that outgoing access resolved the observed failure. The app stayed authenticated and displayed 508. A fresh timeline showed Token Found and API Success. The desktop widget remained visible with the app closed. This does not establish a new autonomous refresh after quitting, persistence after restart or disconnect behaviour.

### 26 December 2026 — Live calendar

The owner approved calendar work ahead of the remaining lifecycle checks. One request now fetches the annual total and rolling daily data separately. The old 508 observation predates the explicit annual range. The calendar uses actual dates and GitHub intensity levels, preserves month positioning and excludes future days. A versioned shared snapshot replaces the undated integer for new reads and writes.

Standalone synthetic tests passed for date mapping, missing versus zero, intensity, annual independence, boundaries, decoding and cache preservation. Both signed Debug products passed strict verification with physical embedding. Live API agreement, visual layout, shared defaults across processes and the independent widget criteria above still require owner testing. The earlier audit describes pre-calendar behaviour.

### 26 December 2026 — Autonomous refresh

Owner confirmed Token Found, API Success, annual total 508 and live daily squares visually consistent with GitHub. Exhaustive date agreement remains open.

Implemented a requested 15-minute timeline interval, rate-limit cooldowns, snapshot timestamps, cached status and reload requests on successful sign-in and disconnect. Synthetic refresh and calendar tests and signed Debug verification passed. Actual desktop intervals, contribution latency with the app quit, restart, offline recovery and disconnect remain unverified. The 30-minute target is best effort.

### 26 December 2026 — Autonomous update demonstrated and widget cleaned up

The owner saw 508 contributions at the successful API timestamp 20:23:42, manually made a qualifying GitHub contribution and saw 509 at 20:55:43 without a manual refresh. This successfully demonstrates autonomous desktop refresh and a live contribution update. The observations are 32 minutes and 1 second apart. Intermediate refreshes may have occurred. Neither the actual refresh interval nor publication latency can be derived. WidgetKit controls scheduling and the requested interval remains 15 minutes.

Removed technical status rows, retained internal Debug diagnostics and fitted the header, labels and grid to the available space. The signed Debug build, strict signature checks, embedded widget checks and standalone regressions passed. The running extension mapped the rebuilt Xcode library. Synthetic SwiftUI renders fit at two tested sizes. Owner review of actual desktop appearance remains pending, along with restart persistence, disconnect, offline recovery and broader reliability testing.

### 26 December 2026 — Widget size refinements

The owner approved the cleaned-up design. Increased the title to 15 points, month labels to 12 points and square sides by 0.5 point. The annual count stayed pixel-identical in three synthetic before-and-after comparisons. Signed Debug verification and existing offline tests passed. The desktop extension loaded the final library and one registration remained. Owner visual review of these refinements is pending.

### 26 December 2026 — Calendar spacing correction

Restored fixed 3-point row and column gaps with one shared square side, retaining the 0.5-point increase and 2-point corners. Only the outer margins absorb the additional grid size. Six synthetic renders measured uniform 3-point gaps. Fractional square edges can still vary by one physical pixel. The signed build and offline tests passed, one registration remained and the running extension mapped the rebuilt library. Desktop visual review pending.

### 26 December 2026 — Fixed whole-point calendar

Restored the original fixed sizing approach with 11-point squares, one point larger than the original 10. Kept 3-point gaps, 2-point corners and approved typography. All 168 cells matched in each of six synthetic renders across 1× and 2×. The signed build and offline tests passed, one registration remained and the running extension mapped the updated library. Owner review of actual desktop fit remains pending.

### 27 December 2026 — Calendar geometry refinement

After owner review, restored 10-point squares and removed the extra bottom inset. The 309 × 88 point calendar now matches the header width. Fixed 3-point gaps and 2-point corners remain. A direct comparison with the pre-edit working copy confirmed no date logic changes. All 168 cells matched within each of six offscreen renders across 1× and 2×. Offline regressions, signed Debug build and embedding checks passed. Exactly one extension remained registered and the desktop process loaded the rebuilt library.

### 27 December 2026 — Medium widget approved for this milestone

The owner approved the 309 × 88 point calendar with 10 × 10 point squares, 3-point gaps on both axes and 2-point corners. The final audit confirmed uniform rendering at 1× and 2×, balanced vertical padding and no clipping or overflow in the tested frames. The owner temporarily accepts 1 point more padding on the right, leaving the grid 0.5 points left of centre to preserve whole-pixel rendering. Phase 6 tracks the App Store visual review.
