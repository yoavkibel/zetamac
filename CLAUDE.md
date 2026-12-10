# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

SumDrill is a native macOS timed mental-math game in SwiftUI that follows the Zetamac default rules, with an iOS target planned for later. The bundle ID is `com.yoavkibel.sumdrill`. The project, target, scheme and save folder keep the old name MathRush; only what users see says SumDrill. Don't change the bundle ID or save folder, or existing progress is lost.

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

Three parts: the `GameCore` Swift package (rules, state, persistence), the `DesignSystem` Swift package (SwiftUI components, level chart, art) and the `MacApp` folder, which composes them.

- `GameCore` uses Foundation, Observation and SwiftData only, never AppKit, UIKit or SwiftUI.
- `DesignSystem` does not import `GameCore`. Components take plain values, and `MacApp` maps model state to them, so an iOS app can reuse both packages.
- `GameModel` (`@MainActor @Observable`) is the single object views bind to. It owns navigation (`page` for the sidebar destination, `screen` for where that page is in a round, `sheet`), the active round, history, progression and saving. Its store, clock, date, calendar and random seed are injected so tests can run a whole round instantly.
- `RoundEngine` is a value type that never reads a clock. Every call takes the current time as a `Duration`, and answers at or after the deadline do not count. The views drive the countdown by calling `GameModel.tick()` in a loop.
- `ProblemGenerator` is deterministic for a given seed. It picks from operations in `allCases` order because `Set` order changes between launches.
- Subtraction is generated as addition reversed and division as multiplication reversed, so they share those ranges in `GameSettings`.
- A `Problem` is an `Expression` tree; its text and answer both come from it. Squares, roots and the multi-step types are `SpecialDrill`s set on `GameSettings.special`, never `MathOperation` cases, because levels use every operation. Every step of a generated expression is a positive whole number.
- Personal best compares rounds with `GameSettings.hasSameRules(as:)`, which ignores ranges that no enabled operation uses.
- Only rounds and practice settings are stored. XP, stars, the current level, the career rank, the daily streak and the training grades are computed from the rounds (`LevelProgress`, `Rank`, `DailyStreak`, `Transcript`), so don't add stored counters.
- Level rounds always use `GameSettings.standard` (120 s) and end as soon as the target is reached. Stars come from `RoundResult.finishTime`; rounds saved without one ran the full time and are starred by score. `GameModel.settings` is the custom training drill, and its `duration` is the chosen length for every drill. The level config is `LevelTable`; the preset drills are `Drill.all`.
- Rounds are identified by their settings, not by a stored drill name (`Drill.title(for:)`).
- Training mirrors Home: a middle column and a side panel (`StudyPanel`). Drill grades compare the best pace with `Drill.parPace`; `Transcript.assigned` picks what to practice next. The desk in `StudyCard` gains a clutter layer every 10 solves.
- Levels are played on the Home page (`.home`), drills on `.training`. `summary` outlives the results screen so the chart can celebrate a cleared level; changing page clears it.
- A first clear that changes rank sets `GameModel.promotion`, which plays the cutscene (`DesignSystem/Promotion`) over the app. The character shows `shownRank`, the old one, until it closes. Nothing is stored: replaying (click the character) is derived from the current rank. Only the freshman promotion has a story; the others go straight to the card, and level 30 has no finale yet.
- The sidebar is disabled while a round runs, and `GameModel.show(_:)` refuses to switch pages then.
- Saves are a SwiftData store under `~/Library/Containers/com.yoavkibel.sumdrill/`. Model changes need to stay readable by existing stores or come with a migration. The version 0.1 `save.json` is imported once (`LegacySave`) and left in place.
- Debug builds started with `MATHRUSH_IN_MEMORY=1` use a throwaway store. Use it when trying the app so test rounds don't land in real progress. Adding `MATHRUSH_PROMOTION=2` (up to 6) opens a promotion cutscene on launch.
- The operation type is `MathOperation` to avoid clashing with Foundation's `Operation`.

`MacApp/Platform/AnswerField.swift` is the only AppKit code. It keeps keyboard focus, swallows Return and Tab, maps Esc to quit, and clears itself synchronously on a correct answer so the next keystroke is never appended to the old one. Keep other views platform-agnostic.

The Xcode project is maintained by hand (no generator). `MacApp/` is a synchronized folder, so new files there need no `project.pbxproj` edit.

## Product constraints

- Gameplay matches Zetamac, except that a level stops at its target (training always runs the clock out): 120 s round, input checked on every keystroke, auto-advance on a correct answer, no penalty for wrong input, score is the number solved. Defaults are (2–100) + (2–100) and (2–12) × (2–100).
- Fully offline: no network calls, accounts or analytics. The sandbox has no network entitlement; keep it that way.
- No third-party dependencies.
- macOS 14+ deployment target, built with Xcode 26 in Swift 6 language mode.
- Animations must never block typing, and focus stays in the answer field for the whole round.
- The theme is finance satire for quant-minded students: a character climbs from freshman to hedge fund manager (`Rank`), and Marty, a senior PM (`MentorAdvice`), is very mean about scores. Aim the insults at performance, never at who the player is. All art is original: no likenesses of real people, no real brand logos, nothing copied from other games.
- Light mode is "old money", dark mode is a trading terminal, following the system setting. Colors are asset catalog color sets, so check both.
- Figma is the source of the visuals: https://www.figma.com/design/DwYi4tvgiqibsufIQy1zOQ/ZetaMac-Elements. `Theme` mirrors the variables of its "Finance" collection by name. Art in `DesignSystem/.../Assets.xcassets` is PDF exported from the components on the "Finance restyle" page (`Rank/*`, `Scenery/*`, `Mentor/Marty`), so change it in Figma and re-export. Characters and scenery share a 240×372 canvas, as do `study-*` and `clutter-*`, exported from the "Study sources" frame on the "Training" page; each study room keeps the desk and left-hand pile in the same place so the clutter lands on them. Cutscene art (`scene-*`, `cast-*`, `puppet-*`) comes from the "Art sources" section of the "Promotions" page; scenes are 720×450 and `PromotionStage` draws them at that size, with positions and chalk text matching the storyboard frames. In Figma, set transparency on the layer, not the paint: variable-bound paints lose their opacity.
- Nothing on the side panels (`YouPanel`, `StudyPanel`) animates during a round.
- Passing a method reference as a `Binding` setter (`set: model.method`) crashes the Swift 6.3 compiler. Wrap it in a closure.
