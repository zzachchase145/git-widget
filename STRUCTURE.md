# GitTracker — Project Structure

## Overview

GitTracker contains a native macOS application, a WidgetKit extension, shared authentication and contribution-fetching functionality, and project documentation.

This document describes the currently identified files and their responsibilities.

The project is at `GitTracker/GitTracker.xcodeproj`. Its two shared schemes are in `xcshareddata/xcschemes/` inside the project.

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

Authenticated application interface.

Responsibilities:

- Displaying connection status.
- Displaying the contribution total.
- Account disconnection.
- Removing the stored authentication token.
- Displaying disconnection errors.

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

Resolves the signed sharing group independently in each process and scopes all operations to the data protection Keychain. The owner observed shared retrieval in Debug. Independent desktop access and deletion remain unverified.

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

Contains the widget timeline provider, timeline entry model, contribution calendar interface and widget configuration.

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
- Rendering contribution totals.
- Mapping calendar dates to grid squares.
- Rendering month labels.
- Rendering contribution intensity colours.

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
- Each source directory has an asset catalogue with no populated app icon identified. No third-party packages or automated test targets were found.
- The Debug build plan makes GitTracker depend on GitTrackerWidgetExtension and schedules a copy to `GitTracker.app/Contents/PlugIns/GitTrackerWidgetExtension.appex`. The signed Debug build confirmed the extension and its executable at that destination. The extension registers the medium widget through its bundle and WidgetKit extension point.
- The successful Debug build’s Swift file lists confirm both helpers and GitTrackerWidget.swift belong to both targets. The app alone includes GitTrackerApp.swift, GitHubAuth.swift, SignInView.swift and WelcomeView.swift. The extension alone includes GitTrackerWidgetBundle.swift. Both plan generated asset symbols.
- Both targets specify macOS 27.0, Swift 5 language mode, sandboxing and automatic signing with the same team. The app also lists iOS and visionOS platforms. The extension targets macOS only. Cross-platform compatibility is unverified. The widget's pre-macOS 14 fallback is unreachable at the current minimum.

## Reproducing the macOS Debug build

The owner manually manages signing identities, certificates, accounts and provisioning. Use only existing local signing configuration. If signing prerequisites are missing, stop and ask the owner to resolve them in Xcode.

Run from the repository root in fish on Apple silicon with matching development profiles installed. The app scheme builds the widget dependency. This command leaves the global developer directory unchanged and does not request provisioning updates.

```fish
set baseline (mktemp -d /private/tmp/GitTracker-baseline.XXXXXX)
env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild -project GitTracker/GitTracker.xcodeproj -scheme GitTracker -configuration Debug -destination 'platform=macOS,arch=arm64' -derivedDataPath "$baseline/DerivedData" build
```

After success, inspect `$baseline/DerivedData/Build/Products/Debug/GitTracker.app` and its embedded extension. The 25 December repeat build passed after manual setup. Use normal macOS trust services to verify both bundles individually.

```fish
set app "$baseline/DerivedData/Build/Products/Debug/GitTracker.app"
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

ContributionRefresh in GitHubContributions.swift calculates reload dates and checks GitHub response limits for both targets. GitTrackerWidget.swift applies the policy and displays the snapshot timestamp. SignInView.swift and WelcomeView.swift request targeted WidgetCenter reloads on successful credential changes. The offline harness above also covers scheduling, cooldowns, cache timestamps, session changes and year rollover.
