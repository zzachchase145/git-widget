# qGitTracker — Agent Instructions

## Project Overview

GitTracker is a native macOS application and widget that displays a user's GitHub contribution activity.

The project uses Swift, SwiftUI, WidgetKit and the GitHub API.

Development is now primarily AI-assisted, with the project owner responsible for architectural decisions, requirements, review and approval.

## Development Philosophy

- Start simple and build up.
- Prioritise completing a reliable minimum viable product.
- Avoid unnecessary complexity and overengineering.
- Prefer native Apple frameworks where practical.
- Reuse existing working functionality.
- Keep the codebase readable and maintainable.
- Do not introduce dependencies without a clear justification.

## Development Workflow

1. Read the relevant project documentation.
2. Inspect the existing implementation.
3. Identify the problem or requested improvement.
4. Explain the proposed approach.
5. Implement the approved changes.
6. Build and test the affected functionality.
7. Report results, limitations and outstanding issues.
8. Update relevant documentation.

## macOS verification builds and desktop widget registration

- Keep one development app path for Xcode and command-line builds. Separate temporary DerivedData directories produced competing GitTracker widget registrations on 26 December 2026. Even a build without launching the app can schedule RegisterWithLaunchServices.
- This supersedes the temporary signed-build example in STRUCTURE.md. For routine signed verification use the same project, GitTracker scheme, Debug configuration, My Mac architecture and DerivedData location as the owner's Xcode build. Avoid concurrent Xcode builds. Temporary directories remain suitable for standalone tests and logs.
- Before building, compare the resolved app product path with the owner's current Xcode product and inspect both the default and duplicate-inclusive extension matches. Resolve symlinks when comparing paths. From the repository root on Apple silicon, use fish:

```fish
set widgetID com.zachchase.GitTracker.GitTrackerWidget
pluginkit -m -v -i "$widgetID"
pluginkit -m -A -D -v -i "$widgetID"
set buildArgs -project GitTracker/GitTracker.xcodeproj -scheme GitTracker -configuration Debug -destination 'platform=macOS,arch=arm64'
env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild $buildArgs -showBuildSettings | grep -E ' (TARGET_BUILD_DIR|FULL_PRODUCT_NAME) = '
```

- If the app's TARGET_BUILD_DIR/FULL_PRODUCT_NAME differs, resolve the actual Xcode DerivedData root using its project metadata and pass that same root with -derivedDataPath to both inspection and build. Never guess a hash or create a new temporary app location by default. If the intended product is unclear, stop before creating a competing bundle.
- Once paths agree, use the same arguments with build instead of -showBuildSettings. Keep existing local signing only. Verify both signatures and the embedded extension. Repeat both PlugInKit checks and compare any running GitTrackerWidgetExtension executable path with the expected app's Contents/PlugIns/GitTrackerWidgetExtension.appex/Contents/MacOS/ directory. Report discovery and runtime evidence separately.
- If an isolated signed product is necessary, explain the registration risk and agree on a plan with the owner first. Do not assume an unverified build flag suppresses registration. Never automatically unregister copies, delete products, clear caches or restart services. Registration changes require explicit owner approval for the exact paths.

## Scope Control

- Only implement functionality requested or approved by the project owner.
- Do not perform unrelated refactoring.
- Do not remove existing functionality without approval.
- Do not make unnecessary architectural changes.
- Do not introduce OAuth or alternative authentication systems without approval.
- Do not commit or push changes unless explicitly requested.
- Preserve existing working behaviour.

## Code Standards

- Use descriptive variable, function and type names.
- Maintain consistent formatting.
- Use clear section headings and comments where they improve readability.
- Avoid unnecessary comments that merely repeat the code.
- Separate responsibilities where doing so improves maintainability.
- Handle errors explicitly.
- Remove temporary debugging code once it is no longer required.
- Avoid unnecessary force unwrapping.
- Prefer straightforward implementations over clever abstractions.

## Security Requirements

- GitTracker must operate as a read-only GitHub contribution viewer.
- Request only the minimum GitHub token permissions necessary.
- Never perform GitHub write operations.
- Store authentication tokens securely using Keychain.
- Never store tokens in UserDefaults, shared contribution caches or plaintext configuration files.
- Never print or expose authentication tokens.
- Never commit credentials, secrets or .env files.
- Do not introduce an external backend or transmit user information to third parties without approval.
- Verify authentication and credential-sharing behaviour before release.

## Account Security and Human-Controlled Operations

These permanent rules apply to all future tasks, scripts, subprocesses and automated workflows.

- Never access, request, extract, store or transmit the owner's personal Apple account credentials.
- Never access personal Keychain entries, browser sessions, cookies, authentication tokens or saved passwords.
- Never sign in to, create, modify or delete external accounts on the owner's behalf.
- Never initiate Apple developer account operations, automatic provisioning updates, certificate creation or certificate revocation.
- Never export or inspect private signing keys.
- Never bypass authentication, permission prompts or operating system security controls.
- Never make purchases or manage subscriptions.
- The owner must manually perform all account authentication, certificate management and provisioning.
- Local compilation, normal code signing using existing configured identities, build verification and inspection of public signing metadata are permitted.
- If a task requires a restricted operation, stop and explain the manual steps the owner must perform.

## Testing Requirements

- Do not claim functionality works solely because it compiles.
- Distinguish code inspection, successful builds and runtime verification.
- Test both the main application and widget extension where applicable.
- Test valid, invalid, missing and revoked tokens.
- Test offline behaviour and network recovery.
- Test contribution caching and widget refresh behaviour.
- Report any tests that cannot be performed.

## Confirmed Product Requirements

- The total above the widget calendar must count GitHub contributions from 1 January of the current year through today, inclusive.
- Keep the calendar independent of that total. Show the current week and the preceding 23 weeks, including dates from the previous year where applicable.
- Preserve the existing 24-week contribution calendar layout.
- Preserve the existing dynamic date mapping, rotating month labels and month positioning behaviour.
- Do not redesign the contribution calendar without explicit approval.
- Use manual GitHub token entry for authentication.
- Do not introduce OAuth or an external backend for the initial release.
- Prioritise completing and verifying the existing macOS application and widget.
- App Store distribution and iOS compatibility are long-term goals, not requirements for the current development phase.
- Do not introduce additional features until the core functionality is working reliably.

## Documentation

Maintain the following project documentation:

- README.md — Public-facing project information.
- DESIGN.md — Architecture and technical decisions.
- STRUCTURE.md — Repository organisation and component responsibilities.
- PROGRESS.md — Development progress, known issues and outstanding work.
- AGENTS.md — AI development instructions.

Historical personal documentation should be preserved unless the project owner explicitly approves its removal.

Documentation must distinguish implemented, verified, planned and proposed functionality.

## Reporting

- Save substantial audit reports, implementation summaries, investigation findings and testing reports as Markdown files in `ai-reports/` at the repository root.
- Use descriptive, timestamped filenames such as `2026-12-25T180000Z-widget-keychain-investigation.md`.
- Include changes made, testing results, outstanding issues, limitations and decisions requiring approval. Indicate when a category does not apply.
- Never include credentials or sensitive information in reports or summaries.
- Provide a concise terminal summary alongside the report's file path.
- Keep `ai-reports/` excluded from Git version control.
- Routine short responses do not require a report file.

## Current Priority

Recover and verify the existing implementation before introducing new functionality.

The first technical priority is investigating the unresolved widget execution and shared Keychain access issue.

Do not assume the root cause has already been established.
