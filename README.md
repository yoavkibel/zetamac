# Zetamac

A native macOS mental-math game that follows the default rules of [Zetamac](https://arithmetic.zetamac.com). The app is called MathRush for now. It's an independent project with no connection to Zetamac.

## How it plays

You get 120 seconds and one problem at a time. Type the answer and the next problem appears as soon as it's correct. There's no Enter key and no penalty for a typo. Your score is the number of problems solved.

| Operation | Default range |
| --- | --- |
| Addition | (2–100) + (2–100) |
| Subtraction | addition in reverse, so the answer is never negative |
| Multiplication | (2–12) × (2–100) |
| Division | multiplication in reverse, so the answer is always whole |

You can turn operations off and change the ranges in Settings. Personal bests are kept separately for each combination.

| Key | Action |
| --- | --- |
| Return | Start from the home screen |
| Esc | Quit a round without saving it |
| Command-Return | Play again from the results screen |

The app works offline. It has no accounts or analytics, and scores stay on your Mac.

## Status

The game is playable with a plain interface. The candy-style visual layer isn't built yet.

## Build and run

You need macOS 14 or later and Xcode 26.6 or later. There are no third-party dependencies.

Open `MathRush.xcodeproj` and press Command-R, or build from the terminal:

```sh
xcodebuild -project MathRush.xcodeproj -scheme MathRush -derivedDataPath build build
open build/Build/Products/Debug/MathRush.app
```

Run the tests:

```sh
swift test --package-path GameCore
```

## Layout

- `GameCore/` is a Swift package with problem generation, the round timer, scoring and saving. It imports no UI framework, so an iOS app can reuse it.
- `MacApp/` holds the SwiftUI views.
