# GitTracker

A native macOS and iPhone app with a WidgetKit widget for viewing your GitHub contributions.

GitTracker aims to bring your GitHub contribution activity to your Mac desktop and iPhone Home Screen, providing a simple way to keep track of your development activity without opening GitHub.

## Project Status

**Currently in development.**

GitTracker is not yet ready for public installation or production use.

The year-to-date total and rolling calendar are implemented and tested with synthetic data. The owner observed live daily data consistent with GitHub. The owner also confirmed an automatic desktop update after a new GitHub contribution. Exhaustive date checks remain open.

## Initial release goals

- Native macOS desktop and iPhone Home Screen widgets.
- A total above the widget calendar showing GitHub contributions from 1 January of the current year through today.
- An independent rolling 24-week calendar with rotating month labels, including dates from the previous year when the grid crosses 1 January.
- Daily contribution intensity colours.
- Automatic contribution updates.
- Secure GitHub token authentication.
- Offline contribution caching.
- Simple account connection and disconnection.

## Independent widget operation

The desktop widget has demonstrated autonomous refresh. Updating after a Mac restart and login without reopening GitTracker still needs verification.

The widget must read your token from the shared Keychain and fetch contributions directly from GitHub. GitTracker requests another timeline after 15 minutes, or later during a rate limit. WidgetKit decides when to refresh. New contributions may take longer than 30 minutes to appear. The design excludes background daemons, persistent helper processes and external backends.

During a temporary network outage, the widget should keep showing the last successful update. Disconnecting in GitTracker must sign the widget out and clear your cached contribution data.

## Technology Stack

- Swift
- SwiftUI
- WidgetKit
- GitHub REST API
- GitHub GraphQL API
- Apple Keychain Services
- App Groups

## Authentication

GitTracker uses a manually supplied GitHub personal access token to retrieve contribution information.

The initial release uses no OAuth client credentials or environment files. Enter the token only in the application's secure sign-in field.

The application is designed to operate as a read-only GitHub contribution viewer.

Authentication tokens are intended to be stored securely using Apple's Keychain.

Supported token types, minimum permissions and token generation instructions will be documented once verified.

## Installation

Public installation instructions will be provided with the initial release.

## Development

GitTracker is being developed using Xcode and native Apple frameworks.

The app and widget have been observed working on the iPhone 18 Pro Max and iPhone 17e Simulators running iOS 27.3. The iOS 17 minimum still needs runtime testing. Physical iPhone testing and signed macOS regression checks remain outstanding.

## Project Documentation

- AGENTS.md — AI-assisted development instructions.
- DESIGN.md — Technical architecture and design decisions.
- STRUCTURE.md — Repository organisation.
- PROGRESS.md — Development progress and outstanding tasks.

## Roadmap

Complete platform testing, resolve contribution-loading and macOS Widget Gallery issues, add free System, Light and Dark themes, and finish accessibility and release checks. GitTracker will launch for free. Widgets will always be ad-free. See the [development roadmap](PROGRESS.md#product-priorities-in-delivery-order).

## Security

GitTracker is intended to retrieve GitHub contribution information without modifying repositories or other GitHub content.

Credential handling and minimum token permissions must be verified before public distribution.

Never share your GitHub authentication token or commit it to a repository.

## Licence

To be determined before public release.
