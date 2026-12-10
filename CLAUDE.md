# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

MathRush (placeholder name) is a native macOS timed mental-math game in SwiftUI that follows the Zetamac default rules, with an iOS target planned for later.

## Commands

```sh
# Build the app (the .app lands in build/Build/Products/Debug/)
xcodebuild -project MathRush.xcodeproj -scheme MathRush -derivedDataPath build build

# All tests (fast, no Xcode project needed)
swift test --package-path GameCore

# One suite or one test
swift test --package-path GameCore --filter RoundEngineTests
swift test --package-path GameCore --filter RoundEngineTests/timerEndsAt120Seconds
```

Tests use Swift Testing and all live in the `GameCore` package; the app target has none. `#expect` cannot call a mutating method inline, so assign the result to a local first. There is no linter configured.

## Architecture

Two layers: the `GameCore` Swift package (rules, state, persistence) and the `MacApp` folder (SwiftUI views).

- `GameCore` uses Foundation and Observation only, never AppKit, UIKit or SwiftUI.
- `GameModel` (`@MainActor @Observable`) is the single object views bind to. It owns navigation (`screen`), the active round, history and saving. Its store, clock and random seed are injected so tests can run a whole round instantly.
- `RoundEngine` is a value type that never reads a clock. Every call takes the current time as a `Duration`, and answers at or after the deadline do not count. The views drive the countdown by calling `GameModel.tick()` in a loop.
- `ProblemGenerator` is deterministic for a given seed. It picks from operations in `allCases` order because `Set` order changes between launches.
- Subtraction is generated as addition reversed and division as multiplication reversed, so they share those ranges in `GameSettings`.
- Personal best compares rounds with `GameSettings.hasSameRules(as:)`, which ignores ranges that no enabled operation uses.
- Saves are one JSON file (`SaveData`) in the app's sandbox container, under `~/Library/Containers/com.yoavkibel.mathrush/`. A file that fails to decode is renamed aside before anything can overwrite it, so changes to `Codable` models need to stay readable by old saves or come with a migration.
- The operation type is `MathOperation` to avoid clashing with Foundation's `Operation`.

`MacApp/Platform/AnswerField.swift` is the only AppKit code. It keeps keyboard focus, swallows Return and Tab, maps Esc to quit, and clears itself synchronously on a correct answer so the next keystroke is never appended to the old one. Keep other views platform-agnostic.

The Xcode project is maintained by hand (no generator). `MacApp/` is a synchronized folder, so new files there need no `project.pbxproj` edit.

## Product constraints

- Gameplay matches Zetamac: 120 s round, input checked on every keystroke, auto-advance on a correct answer, no penalty for wrong input, score is the number solved. Defaults are (2–100) + (2–100) and (2–12) × (2–100).
- Fully offline: no network calls, accounts or analytics. The sandbox has no network entitlement; keep it that way.
- No third-party dependencies.
- macOS 14+ deployment target, built with Xcode 26 in Swift 6 language mode.
- Animations must never block typing, and focus stays in the answer field for the whole round.
- The visual layer (not yet built) is candy-styled with original art taken from the owner's Figma file. Do not copy Candy Crush assets or characters. Ask for the Figma link if you don't have it.
