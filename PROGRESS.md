# GitTracker — Development Progress

## Project Status

- Development started: 15 September 2026.
- Development paused: October 2026.
- Development resumed: 25 December 2026.
- Current phase: Complete iOS Simulator verification and prepare owner-managed physical iPhone testing.
- Development approach: AI-assisted implementation.

GitTracker remains an unfinished development project and is not yet ready for public distribution.

### iPhone port — 27 December 2026 review checkpoint

- [x] Owner approved two shared targets and an initial iOS 17 minimum. Both targets retain macOS 27.0.
- [x] Configure the existing widget and app for iOS. Implement iOS group resolution without changing the manual sign-in flow, shared query or macOS signed-group selection.
- [x] Build unsigned Simulator Debug and generic iPhoneOS Release products with real sources. Verify one embedded widget in each, matching iOS minimum and matching group templates. Both unsigned builds lacked a signing prefix and cannot authenticate. Group validation rejected 12 invalid cases. Both Mac source sets type-checked and the offline suite passed.
- [x] Implement shared iPhone sign-in and welcome layouts, native Themes navigation and responsive medium-widget sizing after owner approval. Rebuilt unsigned Simulator Debug and iPhoneOS Release with one extension each.
- [x] Offline layout checks passed for 12,342 size and scale combinations. The Mac calendar fixture matched its original PNG byte for byte. Shared SwiftUI renders used synthetic data on macOS.

### Owner-confirmed Simulator observations — 27 December 2026

The owner built and launched GitTracker from Xcode on the iPhone 18 Pro Max Simulator running iOS 27.3. The approved green T appeared on the Home Screen and in the iOS Widget Gallery. The medium widget rendered the rolling 24-week calendar correctly on initial inspection and showed **510** for the year. The connected app displayed the standalone logo, familiar macOS styling, Themes and Disconnect. The owner liked the initial design as a foundation for polish. System light appearance rendered successfully on this configuration.

The app initially showed “Connected to GitHub” with a dash for the total, then displayed **510**, matching the widget. Agreement between the displays does not establish the data source, a fresh API response or exhaustive calendar accuracy.

### Owner-confirmed manual testing — 30 December 2026

- [x] Both the iPhone 18 Pro Max and iPhone 17e Simulators ran iOS 27.3. The application and medium widget worked on both and displayed **512** contributions. No obvious clipping or layout problems were visible on the smaller iPhone 17e.
- [x] Authentication persisted on the iPhone 18 Pro Max Simulator. Disconnect and reconnect worked there.
- [x] Themes opened and return navigation worked. The destination still displays “Coming Soon”.
- [x] Automatic system appearance switching worked on iOS and macOS. Explicit theme selection is planned.

These observations do not establish a fresh widget request, complete credential and cache removal, or resolution of the initial dash. No new automated tests accompanied this documentation update.

### Visual follow-up

- [ ] Review application button styling on both platforms.
- [ ] Compare the apparently smaller iOS squares with macOS at measured content sizes. Review and improve visual consistency before implementing theme previews. Preserve the approved geometry pending separate approval.
- [x] Extract the [shared renderer](DESIGN.md#shared-widget-rendering) and appearance configuration after owner approval at baseline a2619d5.
- [x] Verify the extracted desktop widget in macOS dark appearance.
- [x] Verify the iPhone 18 Pro Max widget in light and dark appearances and the iPhone 17e widget in light appearance on iOS 27.3 Simulators.
- [ ] Verify macOS light appearance and iPhone 17e widget dark appearance. Keep the planned physical device and minimum OS checks open.
- [ ] Use the shared view for future free themes and static catalogue previews.

### Shared rendering verification — 30 December 2026

Signed macOS Debug and unsigned Simulator Debug and generic iPhoneOS Release builds passed. Both targets compiled both shared files in each build. Mac signatures passed, both registration queries found one expected widget and the desktop extension executable path matched. Offline contribution, cache, refresh, session, Keychain group and layout checks passed, including 12,342 phone sizes and scales. All 64 synthetic before/after PNG pairs matched in macOS ImageRenderer, including simulated phone sizing. These comparisons exclude WidgetKit container treatment. The automated checks did not cover live authentication, device behaviour, gallery appearance or refresh.

### Owner-confirmed macOS verification after extraction — 30 December 2026

The owner built and launched the macOS app successfully. The initial test required reauthentication for an unknown reason. GitHub authentication worked and persisted across closing and reopening the app. The desktop widget displayed **513 contributions**. Dark appearance rendered correctly, with no noticeable visual differences after the shared rendering refactor.

The owner removed and re-added the existing desktop widget as a precaution against seeing an older timeline. This does not establish that a fresh API request occurred.

**Deferred to polishing.** After connecting, the app showed a dash until it was closed and reopened. The correct total then appeared with authentication intact. The cause remains unconfirmed. The macOS Widget Gallery still showed a placeholder instead of the GitTracker icon. Investigate and resolve both issues during polishing before release. Neither is established as a regression from the refactor.

### Owner-confirmed iOS Simulator verification — 31 December 2026

On both iOS 27.3 Simulators, the app launched in the connected state, the app and widget each displayed **513 contributions**, and the application icon appeared correctly. The owner saw no noticeable visual regressions after extraction. Calendar squares, spacing and month labels looked consistent with the previous implementation, with no visible clipping or overlap.

| Simulator | Widget light | Widget dark |
| --- | --- | --- |
| iPhone 18 Pro Max | Verified | Verified |
| iPhone 17e | Verified | Pending |

**Remaining visual checks** include macOS light appearance and iPhone 17e widget dark appearance. Matching totals do not establish a fresh request. Physical iPhone, iOS 17 runtime and reliability checks remain open.

### Future theme requirements

Use the same baseline layout and shared renderer for macOS widgets, iOS widgets and in-app catalogue previews. Plan for solid colours, gradients, patterns and images as backgrounds, plus custom typography and contribution palettes. Every catalogue preview must use the same deterministic sample data, independent of the current date and live GitHub account.

### Shared contribution-loading defect

**Open pre-release bug affecting macOS and iOS.** The owner saw “Connected to GitHub” alongside a dash instead of the annual total on both platforms. Refreshing or reopening can restore the number. On iOS the widget already showed 510 while the app showed a dash. The app later showed 510.

Possible causes include lifecycle and first-fetch timing, authentication initialisation, asynchronous state updates, API failure and retry handling, and cache availability. None has been confirmed.

Acceptance requires automatic loading without reopening or manually refreshing, an explicit loading state, and a meaningful failure message with a retry path. Distinguish authentication from data availability and a genuine zero from missing data. Prefer a shared fix and verify it on both platforms. No fix was implemented during this review.

### Outstanding verification

- [ ] Verify missing, invalid and revoked credentials. Check that disconnect clears the widget and cache even during an outstanding request. Repeat authentication lifecycle checks on the smaller phone.
- [ ] Confirm live GitHub API fetching, autonomous iOS widget refresh with the app closed, cache retention during network failures and recovery.
- [ ] Complete light and dark checks for all app and widget states, including large text, safe areas, scrolling and keyboard interaction on both phone sizes.
- [ ] Run on the minimum iOS 17 runtime. The iOS 27.3 observation covers one Simulator configuration.
- [ ] Deploy to the owner’s physical iPhone. Check both signed groups against the expanded plists, shared Keychain access, independent sign-in and persistence after reboot.
- [ ] Complete signed macOS regression testing at the established build path, including both registration queries, signatures, app and desktop widget behaviour.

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

### Product priorities in delivery order

1. Complete iOS Simulator verification.
2. Deploy and test on the owner’s physical iPhone through Xcode.
3. Complete signed macOS regression verification.
4. Resolve shared functional bugs. The [initial contribution-loading defect](#shared-contribution-loading-defect) is deferred to polishing.
5. Establish a stable multiplatform baseline, then review shared widget styling and cross-platform consistency before adding catalogue previews and the free System, Light and Dark themes.
6. Investigate secure cross-platform OAuth. Keep manual GitHub token authentication until that milestone and a separate implementation decision.
7. Complete interface polish and accessibility improvements. Investigate and resolve the initial contribution-loading defect.
8. During polishing, resolve the [macOS Widget Gallery icon](#widget-gallery-icon-release-check).
9. Establish standalone Release packaging and test installation and updates, including the M1 MacBook.
10. Complete security, reliability and App Store compliance reviews.
11. Publish GitTracker for free.
12. Explore paid themes and optional in-app advertising after launch.

**Widgets must remain permanently ad-free.**

The phase checklists below track completed work and remaining tasks across these priorities.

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
- [x] Add the standalone transparent green T grid to the connected welcome screen and a native Themes link above Disconnect. The new page contains only centred “Coming Soon” text.
- [ ] Review the signed macOS build visually. Check the transparent logo, open Themes, use Back and confirm the connected screen still shows the contribution total. The app sources compiled and linked and offline tests passed. The signed build passed. The macOS navigation round trip still needs confirmation.
- [ ] Finalise application interface.
- [x] Create and integrate the application icon.
- [x] Owner confirmed the approved green T in the Dock and application launcher.
- [ ] **Required before public App Store release** — Resolve the placeholder and verify the approved green T beside GitTracker in macOS Edit Widgets on an installed release candidate. Record the build, macOS version, install or upgrade path and visual result. [Deferred investigation and Release test plan](#widget-gallery-icon-release-check).
- [ ] Add token generation instructions.
- [ ] Finalise README.md.

### Phase 6 — Testing and Distribution

- [ ] During pre-release visual QA for the App Store, revisit the medium calendar’s 0.5-point left offset across supported devices. Evaluate alternative whole-point square sizes and grid geometry using the calculation in [DESIGN.md](DESIGN.md#pre-release-visual-quality-assurance). Verify exact centring, balanced padding, identical squares, uniform gaps and pixel alignment at each supported scale. Regression-test the existing calendar date logic without changing it.

- [ ] Complete security review.
- [ ] Complete functional testing.
- [ ] Complete calendar regression testing.
- [ ] Document and repeat the Release archive and export workflow.
- [ ] Test standalone installation and updates on the M1 MacBook, including the Widget Gallery release check.
- [ ] Develop and polish the iPhone version.
- [ ] Complete reliability and App Store compliance checks.
- [ ] Determine code-signing and distribution requirements.
- [ ] Publish the core application for free.

## 6. Future Considerations

Not required for the initial release:

- [ ] Additional colour schemes beyond System, Light and Dark.
- [ ] Transparent-style appearance where supported.
- [ ] Additional widget sizes.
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

### 27 December 2026 — GitTracker app icon

Created a deterministic SVG master and Swift exporter. Verified exact geometry and colours, repeatable PNG exports, all ten compiled macOS icon renditions, signed Debug app and embedded widget, and one widget registration. Inspected macOS workspace previews of the built app at 16–256 pixels. The owner later confirmed the Dock icon. At that stage the default iOS artwork had not yet been tested. The later Simulator observations are recorded above.

### 27 December 2026 — Dock icon investigation

The owner approved the icon and confirmed the launcher shows it. The Dock showed the previous placeholder. The running Xcode app, compiled catalogue and macOS running-app icon all resolved to the current build and artwork. No pinned or recent GitTracker path was found. Refreshed the app directory timestamp and notified NSWorkspace. PlugInKit then returned no matches. Restored the same signed embedded extension and verified one registration. The owner subsequently confirmed the visible Dock tile. Avoid repeating the timestamp change as routine maintenance.

### 27 December 2026 — Widget Gallery icon

The owner verified the green T in both the Dock and launcher, then reported a white placeholder in Edit Widgets. The registered extension had the correct parent but no icon resources or primary icon setting. Enabled its existing AppIcon set using the approved macOS files. The signed Debug build passed with one registered widget, identical app and extension Assets.car files and unchanged app icon resources. The extension now resolves its own green T. The exact gallery lookup and cache behaviour remain unconfirmed. The owner confirmed that the white gallery placeholder persisted after the extension change and again after a full macOS restart.

#### Widget Gallery icon release check

**Investigation temporarily deferred. Resolution required before public release.** The owner confirmed the approved green T in the Dock and launcher. The unresolved icon is beside GitTracker in Edit Widgets, separate from the calendar preview. The exact root cause and production distribution impact remain unconfirmed. Keep the release checklist open until the owner verifies the actual gallery row.

| Surface | Owner observation |
|---|---|
| macOS Dock | Approved green T |
| macOS application launcher | Approved green T |
| macOS Widget Gallery | White placeholder |
| iOS Home Screen (Simulator) | Approved green T |
| iOS Widget Gallery (Simulator) | Approved green T |

This comparison strengthens the possibility of a macOS-specific issue. The cause and production impact remain unconfirmed. Investigation stays deferred and resolution remains mandatory before public release.

**Evidence.** All eleven opaque app PNGs reproduced deterministically. The ten macOS extension PNGs matched the app files byte for byte. The Debug build embedded the extension and passed strict signature checks during implementation. Both compiled plists specified AppIcon for CFBundleIconFile and CFBundleIconName. Both bundles resolved to the T through NSWorkspace. The four shared ICNS representations matched, and fourteen native app controls used the same four representation types as the GitTracker app.

**Controlled installation and rollback — 27 December 2026 (UTC).** A full macOS restart did not clear the placeholder. Earlier restricted-session trust and registration checks were inconclusive. The owner’s normal terminal verified both signatures and exactly one widget under the expected parent. At 21:35 the helper moved the single signed Debug bundle from Xcode DerivedData to `/Applications/GitTracker.app`. It confirmed the installed parent and sole widget twice. The owner still saw the white placeholder. Changing location alone did not resolve the defect on this Mac.

The first rollback attempt stopped before moving the app. At 21:49 the helper returned the same bundle to its original DerivedData location and verified that the Applications path was absent. The app and extension signatures remained valid, and the inode and bundle tree SHA-256 matched the pre-install baseline. The helper confirmed the original parent and exactly one widget registration twice. **Rollback succeeded. The gallery defect remains open.**

The full local record, including the original path, digest and terminal results, remains in `ai-reports/2026-12-27T212702Z-active-gallery-install-preflight.md` alongside the earlier investigation reports.

**Next investigation — standalone Release on the M1 MacBook.** The tested arm64 Debug build required macOS 27.0 or later. Both embedded profiles listed only the development Mac and expire on 1 January 2027 UTC. Use a Release export eligible for the M1 MacBook. Check signing and OS compatibility before testing.

1. Record the archive and export details, app version and build, and exact macOS version and build on each Mac. Identify stable and prerelease systems separately. The original test environment was recorded as macOS 27.3.1 (26C91).
2. Test a fresh standalone install and an update. For each, verify both signatures, one registered widget and the correct installed parent. Launch the app and capture the icon beside GitTracker in Edit Widgets. Compare with the Dock and launcher.
3. Where possible, compare the same export across OS versions. Treat prerelease results separately and confirm behaviour on supported stable macOS before closing the issue. Record any remaining differences in hardware, installation history and OS before attributing a cause.
