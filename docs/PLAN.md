# MathRush: level map and progression plan

Status: built. All four steps of the build order are done.

Differences from the plan below: `TileArt` was added in Figma so tile art can be exported without number labels. Path connectors are drawn in SwiftUI from the node positions, and only the left-tail speech bubble is used in the app.

## Where the code is now

The round itself works: Zetamac rules, per-keystroke checking, 120 s timer, settings, history. `swift test` passes 20 tests and the app builds with Xcode 26.6. Still missing are levels, XP, the daily streak, the two-panel window, the design system and SwiftData.

## File structure

```
GameCore/                      rules, state, persistence (no UI imports)
  Models/                      existing, plus Level
  Engine/                      RoundEngine, Scoring (stars now come from the level)
  Progression/                 LevelTable, LevelProgress, DailyStreak          new
  Persistence/                 GameStore, SwiftDataGameStore, Records,
                               LegacyJSONImport                           new
  GameModel.swift
DesignSystem/                  new local package, SwiftUI only
  Tokens/                      colors, type, radii, shadows from Figma
  Components/                  one file per Figma component
  Map/                         LevelMapView and isometric layout math
  Resources/Assets.xcassets    exported art
MacApp/
  Platform/AnswerField.swift   unchanged
  Playfield/                   left 60%: home, round, results
  Progression/                 right 40%: header, mascot, map, footer
  Sheets/                      Settings, History
```

`DesignSystem` doesn't depend on `GameCore`. Components take plain values, so an iOS app can reuse them along with the map.

## Data model

SwiftData stores two things:

| Record | Fields |
| --- | --- |
| `RoundRecord` | id, date, score, fastestAnswer, settings, level (empty for practice) |
| `SettingsRecord` | practice operations and ranges |

Everything else is computed from the rounds, so counters can't drift out of sync:

| Value | Rule |
| --- | --- |
| XP | sum of all scores |
| Daily streak | consecutive local calendar days with a finished round; survives until the end of the following day |
| Completed levels | any round on that level with score ≥ target |
| Stars | best score on the level: target = 1, target + 5 = 2, target + 10 = 3 |
| Current level | first level not completed |

`LevelTable` is a config table: 30 levels, target `15 + 2 × (level − 1)`, so 15 up to 73.

Your existing `save.json` gets imported into SwiftData once and then kept as a backup.

## Proposed rules where the spec was open

1. Level rounds always use the default Zetamac rules. Custom settings apply to Practice rounds, which count toward XP and streak but don't complete levels. Otherwise level 30 can be beaten with 1 + 1.
2. The footer progress bar shows your best score on the current level against its target, since levels unlock by score and XP has no thresholds.
3. The left panel's "streak" is the in-round combo (answers within 3 s). The flame on the right is the daily streak.
4. Nothing on the right panel animates during a round. The avatar hop and tile flip play after it ends.
5. Play is the footer button (Return). Settings, History and Practice sit behind the menu button.

## Figma components

| Component | Variants |
| --- | --- |
| LevelNode | state: completed, current, locked; stars: 0 to 3; number label |
| PathConnector | direction: up-left, up-right; state: done, locked |
| Landmark | kind: abacus statue, number-block tower, potted fern, lollipop tree, hourglass fountain |
| Mascot | pose: idle, happy, encouraging |
| PlayerToken | single |
| SpeechBubble | tail: left, bottom |
| LevelBadge | single, number label |
| StreakFlame | state: active, cold |
| ProgressBar | state: partial, full |
| PrimaryButton | state: default, hover, pressed, disabled |
| IconButton (menu) | state: default, hover, pressed |

All art is original. The layout borrows the idea of a puzzle app's progress map and none of its artwork.

## Build order

1. Progression logic and SwiftData in `GameCore`, with tests for level unlock, stars, streak and import.
2. Two-panel window with plain placeholder views, playable end to end.
3. Figma tokens and components.
4. `DesignSystem` and the styled map, then the hop and flip animations.

Each step is committed and pushed when its tests pass.
