# Repository Guidelines

## Project Structure

- `whisperer/`: macOS SwiftUI app source (e.g., `whispererApp.swift`, `ContentView.swift`, services like `TranscriptionService.swift`).
- `whisperer.xcodeproj/`: Xcode project (schemes, build settings, signing).
- `whispererTests/`: unit tests (Swift Testing framework).
- `whispererUITests/`: UI tests (XCTest UI testing).
- `cline_docs/`: project notes/context (not required for builds).

## Build, Test, and Development Commands

This is a native macOS app built with Xcode.

```bash
# Build (Debug)
xcodebuild -project whisperer.xcodeproj -scheme whisperer -configuration Debug build

# Run unit + UI tests
xcodebuild -project whisperer.xcodeproj -scheme whisperer test

# Clean
xcodebuild -project whisperer.xcodeproj -scheme whisperer clean
```

For interactive development, open `whisperer.xcodeproj` in Xcode (Cmd+B build, Cmd+R run).

## Coding Style & Naming Conventions

- Follow Swift API Design Guidelines; prefer clarity over terseness.
- Indentation: 4 spaces; keep SwiftUI view bodies and state localized and readable.
- Names: `UpperCamelCase` for types, `lowerCamelCase` for vars/functions; keep file names aligned with the primary type (e.g., `StatusBarManager.swift`).
- Avoid committing secrets; API keys should be stored via `KeychainManager` (not in source or git history).

## Testing Guidelines

- Unit tests live in `whispererTests/` and use Swift Testing (`import Testing`, `@Test`, `#expect(...)`).
- Prefer small, deterministic tests (e.g., pure parsing/provider-detection helpers) over UI-driven flows.
- When adding tests, keep grouping consistent (e.g., `struct ProviderDetectionTests { ... }`).

## Commit & Pull Request Guidelines

- Commit subjects are typically imperative and sentence-case (e.g., “Add unit tests…”, “Refactor …”); optional scope prefixes like `docs:` are used for documentation-only changes.
- For non-trivial changes, include a short body with bullet points explaining behavior changes and any user-impact (permissions, settings, endpoints).
- PRs should include: what changed, how to verify (exact `xcodebuild`/Xcode steps), and screenshots for UI/status bar changes.

## Security & Configuration Tips

- The app requires Microphone + Accessibility/Input Monitoring permissions to record audio and type into other apps.
- Keep endpoints/keys configurable; avoid hardcoding provider URLs and credentials.
