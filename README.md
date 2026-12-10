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

## Levels

There are 30 levels, each one round with a score to reach: 15 for level 1 and 2 more for every level after. Reaching it unlocks the next. Scoring 5 or 10 over the target earns a second or third star.

Levels always use the rules above. Practice, in the menu, lets you turn operations off and change the ranges. It earns XP and keeps your daily streak going. XP is the total number of problems you've ever solved.

| Key | Action |
| --- | --- |
| Return | Start the current level |
| Esc | Quit a round without saving it |
| Command-Return | Next level or retry from the results screen |

The app works offline. It has no accounts or analytics, and scores stay on your Mac.

## Status

The level map, XP, streaks and the candy-style interface are in place. The app has no icon yet, and there's no iOS target.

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

- `GameCore/` is a Swift package with problem generation, the round timer, scoring, levels and saving. It imports no UI framework, so an iOS app can reuse it.
- `DesignSystem/` is a Swift package with the SwiftUI components, the level map and the art, mirroring the [Figma file](https://www.figma.com/design/DwYi4tvgiqibsufIQy1zOQ/ZetaMac-Elements).
- `MacApp/` composes the two panels.
