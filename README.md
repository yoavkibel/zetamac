# Zetamac

A native macOS mental-math game that follows the default rules of [Zetamac](https://arithmetic.zetamac.com). The app is called MathRush for now. It's an independent project with no connection to Zetamac.

## How it plays

You get 120 seconds and one problem at a time. A level ends early once you reach its target. Type the answer and the next problem appears as soon as it's correct. There's no Enter key and no penalty for a typo. Your score is the number of problems solved.

| Operation | Default range |
| --- | --- |
| Addition | (2–100) + (2–100) |
| Subtraction | addition in reverse, so the answer is never negative |
| Multiplication | (2–12) × (2–100) |
| Division | multiplication in reverse, so the answer is always whole |

## Pages

The sidebar switches between two pages. Career has your character, the chart of levels, your XP, streak, best score and history. Training has one-click drills (mixed, each operation, times tables) and a custom drill, at 30, 60 or 120 seconds.

You start as a freshman and get promoted every five levels: math club kid, summer intern, analyst, quant, and finally hedge fund manager. Marty, a senior PM, comments on your scores and isn't kind about it. The app follows your Mac's light or dark appearance.

## Levels

There are 30 levels, each one round with a score to reach: 15 for level 1 and 2 more for every level after. The round ends the moment you reach it, which unlocks the next level. Finishing faster earns a second or third star, at the pace that would solve 5 or 10 over the target in 120 seconds. For level 1 that means within 90 or 72 seconds.

Levels always use the rules above. Training rounds earn XP and keep your daily streak going, but don't clear levels. XP is the total number of problems you've ever solved.

| Key | Action |
| --- | --- |
| Return | Start the current level, from Career |
| Command-1, 2 | Career, Training |
| Esc | Quit a round without saving it |
| Command-Return | Next level, retry or play again from the results screen |

The app works offline. It has no accounts or analytics, and scores stay on your Mac.

## Status

The level chart, ranks, XP, streaks and both themes are in place. Choosing items and customizing your character are planned. The app has no icon yet, and there's no iOS target.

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
- `DesignSystem/` is a Swift package with the SwiftUI components, the level chart and the art, mirroring the [Figma file](https://www.figma.com/design/DwYi4tvgiqibsufIQy1zOQ/ZetaMac-Elements).
- `MacApp/` composes the pages.
