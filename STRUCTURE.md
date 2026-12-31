# GitTracker — Project Structure

## Overview

GitTracker uses one repository, one Xcode project and two shared multiplatform targets for macOS and iPhone. Keep business logic and reusable SwiftUI views shared, with minimal platform-specific code. Authentication uses manual GitHub tokens until a later OAuth decision.

This document describes the currently identified files and their responsibilities.

The project is at `GitTracker/GitTracker.xcodeproj`. Its two shared schemes are in `xcshareddata/xcschemes/` inside the project.

## Development and deployment responsibilities

The owner manages device connections, authorisation, signing and deployment through Xcode. Codex handles implementation, code verification, testing and documentation. Account, certificate and provisioning operations remain owner-controlled and require explicit approval.

## iOS target configuration and authentication

Both targets support iphoneos and iphonesimulator with a 17.0 minimum in Debug and Release. Existing schemes, target dependency and embed phase remain. The widget has iOS-specific framework search paths at runtime. Mac sandbox, network and extension AppIcon settings use macOS SDK conditions.

- GitTracker/GitTracker-iOS-Info.plist supplements the generated app plist on iOS. GitTracker/GitTrackerWidget/Info.plist supplies the extension point and shared group template. Its group key is ignored on macOS.
- KeychainHelper.swift uses SecTask on macOS and validates the expanded group on iOS. Its common query scopes all four Security operations. Tests/KeychainGroupTests.swift is a standalone configuration test outside both targets.
- GitHubAuth.swift remains app-only. GitHubContributions.swift, KeychainHelper.swift and GitTrackerWidget.swift retain their existing membership. PhoneContent.swift provides the iOS-only layout used by SignInView and WelcomeView. ThemesView is shared.
- GitTrackerWidget.swift contains the WidgetKit adapter and an iOS Debug-only synthetic grid preview. Tests/WidgetLayoutTests.swift checks desktop constants and phone sizing without running the timeline provider.

### Shared widget rendering — implemented 30 December 2026

GitTracker/GitTrackerWidget/WidgetAppearance.swift defines WidgetAppearance and ContributionGridLayout. ContributionWidgetView.swift in the same folder owns the SwiftUI content and state rendering. Both files compile in both targets. GitTrackerWidget.swift retains the provider, adapter, configuration and a Debug sample anchored to the current date. ThemesView has no preview yet.

Future catalogue previews should use a fixed sample with the [shared renderer](DESIGN.md#shared-widget-rendering). To test standalone layout and palette inheritance, reuse testdir from the offline tests below in fish.

```fish
env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun swiftc -module-cache-path "$testdir/modules" GitTracker/GitTracker/GitHubContributions.swift GitTracker/GitTrackerWidget/WidgetAppearance.swift Tests/WidgetLayoutTests.swift -o "$testdir/layout"
and "$testdir/layout"
```

## Root-Level Files

### README.md

Public-facing project overview, features, installation instructions and usage documentation.

### AGENTS.md

Instructions and development boundaries for AI-assisted development.

### DESIGN.md

Technical architecture, authentication, data flow, security requirements and design decisions.

### STRUCTURE.md

Repository organisation and component responsibilities.

### PROGRESS.md

Development progress, unresolved issues and outstanding tasks.

### .gitignore

Defines files and directories excluded from Git version control.

### Environment files

No environment file is required. No local `.env` was present during cleanup. The OAuth-only `.env.example` was removed. Git ignores `.env` and `.env.*`.

## Main Application

### GitTrackerApp.swift

Main application entry point.

Responsibilities:

- Authentication state management.
- Startup authentication checks.
- Screen routing.
- Contribution state management.
- Periodic contribution refresh.
- Network monitoring.
- Authentication recovery after connection failures.

### SignInView.swift

GitHub authentication interface.

Responsibilities:

- Secure token input.
- GitHub token validation.
- Saving valid tokens to Keychain.
- Authentication feedback.
- Transitioning into the authenticated application state.

### WelcomeView.swift

Authenticated application interface. Its NavigationStack displays the transparent ContributionLogo vector from the app asset catalogue above the welcome heading and opens ThemesView from the Themes button above Disconnect.

Responsibilities:

- Displaying connection status.
- Displaying the contribution total.
- Account disconnection.
- Removing the stored authentication token.
- Displaying disconnection errors.

### ThemesView.swift

App-only SwiftUI destination with centred “Coming Soon” text. The enclosing NavigationStack provides Back in the same window.

### GitTracker.entitlements

Application entitlement configuration.

Currently declares:

- Shared App Group.
- Shared Keychain access group.

## Authentication and Data Services

### GitHubAuth.swift

GitHub token validation.

Uses the GitHub REST API to determine whether the supplied token is valid.

Primary function:

- validateGitHubToken()

### KeychainHelper.swift

Secure GitHub token management.

Primary functions:

- saveToken()
- loadToken()
- deleteToken()

Resolves the configured sharing group independently in each process and scopes all operations to the data protection Keychain. The owner observed shared retrieval in macOS Debug. The owner later demonstrated an autonomous desktop update. Deletion still needs verification.

### GitHubContributions.swift

GitHub contribution data retrieval.

Responsibilities:

- Defining the GraphQL query.
- Defining response decoding models.
- Sending authenticated GraphQL requests.
- Extracting the contribution total.
- Saving the year, annual total and date-indexed days together in shared UserDefaults.

Primary function:

- fetchGitHubContributions()

ContributionWindow calculates day keys and query ranges. ContributionSnapshot validates the response and provides cache and square lookup functions.

## Widget Extension

### GitTrackerWidget.swift

Contains the timeline provider, entry model, adapter to ContributionWidgetView and widget configuration.

Primary components:

- Provider
- SimpleEntry
- GitTrackerWidgetEntryView
- GitTrackerWidget

Responsibilities:

- Reading shared contribution data.
- Retrieving the stored GitHub token.
- Fetching updated contributions.
- Creating WidgetKit timelines.
- Supplying the shared renderer with entry data, sizing mode and appearance.

The grid uses GitHub intensity levels and outlines missing dates.

### GitTrackerWidgetBundle.swift

Widget extension entry point.

Registers GitTrackerWidget with WidgetKit.

### GitTrackerWidgetExtension.entitlements

Widget extension entitlement configuration.

Currently declares:

- Shared App Group.
- Shared Keychain access group.

The extension target enables outgoing connections in Debug and Release through ENABLE_OUTGOING_NETWORK_CONNECTIONS in project.pbxproj. Only Debug has been verified by signature inspection.

### Info.plist

Widget extension configuration.

Declares the WidgetKit extension point identifier.

## Historical Personal Documentation

The Personal-Docs directory contains historical development notes.

Identified files:

- done.md — Previously completed development tasks.
- left_off.md — Historical development checkpoints.
- notes.md — Technical notes and previous authentication plans.
- to_consider.md — Potential future implementation considerations.
- todo.md — Outstanding tasks and feature ideas.

Some of these documents predate the current implementation.

They should be preserved as historical references but should not override verified current code or the main project documentation.

## Shared Component Verification

The following files are intended to support functionality across the application and widget extension:

- KeychainHelper.swift
- GitHubContributions.swift

## Xcode configuration observed during recovery

- The app sources and app entitlements are in `GitTracker/GitTracker/`. The widget sources and Info.plist are in `GitTracker/GitTrackerWidget/`. Its entitlements are at `GitTracker/GitTrackerWidgetExtension.entitlements`.
- The main app uses Assets.xcassets/AppIcon.appiconset. The extension uses its own AppIcon set with identical macOS artwork. No third-party packages or automated test targets were found.
- The Debug build plan makes GitTracker depend on GitTrackerWidgetExtension and schedules a copy to `GitTracker.app/Contents/PlugIns/GitTrackerWidgetExtension.appex`. The signed Debug build confirmed the extension and its executable at that destination. The extension registers the medium widget through its bundle and WidgetKit extension point.
- The successful Debug build’s Swift file lists confirm both helpers and GitTrackerWidget.swift belong to both targets. The app alone includes GitTrackerApp.swift, GitHubAuth.swift, SignInView.swift and WelcomeView.swift. The extension alone includes GitTrackerWidgetBundle.swift. Both plan generated asset symbols.
- Both targets specify macOS 27.0, Swift 5 language mode, sandboxing and automatic signing with the same team. The app also lists iOS and visionOS platforms. The extension now targets macOS and iOS. Signed phone operation remains unverified. The widget's pre-macOS 14 fallback is unreachable at the current minimum.

## Reproducing the macOS Debug build

The owner manually manages signing identities, certificates, accounts and provisioning. Use only existing local signing configuration. If signing prerequisites are missing, stop and ask the owner to resolve them in Xcode.

Follow AGENTS.md for the registration and product path checks before building. Reuse the verified Xcode destination. From the repository root in fish, after checking buildArgs and the resolved product path as described there, run the following with the same arguments. Set app to the verified full product path first.

```fish
env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild $buildArgs build
set widget "$app/Contents/PlugIns/GitTrackerWidgetExtension.appex"
codesign --verify --strict --verbose=2 "$widget"
codesign --verify --strict --verbose=2 "$app"
```

## Offline calendar tests

Tests/main.swift compiles with the shared contribution source outside both Xcode targets. It uses synthetic JSON and a unique disposable defaults suite. Run from the repository root in fish.

```fish
set testdir (mktemp -d /private/tmp/GitTracker-tests.XXXXXX)
env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun --sdk macosx swiftc -module-cache-path "$testdir/modules" GitTracker/GitTracker/GitHubContributions.swift Tests/main.swift -o "$testdir/tests"
and "$testdir/tests"
```

ContributionRefresh in GitHubContributions.swift calculates reload dates and checks GitHub response limits for both targets. GitTrackerWidget.swift applies the policy and displays the annual total and grid without exposing internal timestamps. SignInView.swift and WelcomeView.swift request targeted WidgetCenter reloads on successful credential changes. The offline harness above also covers scheduling, cooldowns, cache timestamps, session changes and year rollover.

## Application icon

Artwork/GitTracker.svg is the editable vector master. Artwork/export-icons.swift reads its solid, axis-aligned SVG rectangles with numeric coordinates, explicit corner radii and six-digit hex fills. Keep edits within that subset. The exporter reads the filenames, point sizes and scales in GitTracker/GitTracker/Assets.xcassets/AppIcon.appiconset/Contents.json and writes opaque sRGB PNGs. It is a manual development tool outside both targets.

Regenerate from the repository root in fish with the local Xcode toolchain.

```fish
env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun --sdk macosx swift Artwork/export-icons.swift
```

Use the normal in-place build checks in AGENTS.md after changing the artwork.

The widget extension selects AppIcon for macOS only in Debug and Release. GitTracker/GitTrackerWidget/Assets.xcassets/AppIcon.appiconset contains copies of the ten macOS PNGs. The exporter only writes the app catalogue. After any approved artwork update, copy the matching macOS files to the extension and compare them before building. Keep iOS assets in the app catalogue.
