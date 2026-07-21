# Lu Block

A 10×10 block puzzle game built in Flutter — part of the **Lu** family.

Drag shapes from a three-block tray onto the grid. Fill a row or column and it clears.
The game ends when nothing in the tray fits anywhere.

## Core loop

- 10×10 grid, three-block tray that refills when emptied
- 28 distinct shapes — singles, lines, squares, L/T/S/Z polyominoes, 3×3 cube
- Power blocks spawn occasionally in the tray

| Power | Effect |
|---|---|
| Bomb | Clears the surrounding 3×3 area on placement |
| Lightning | Clears the entire row and column at once |
| Rainbow | Clears every cell sharing the same colour |

## Fever mode

Three back-to-back line-clearing placements trigger **Fever** — a 10-second 2× score
multiplier with a screen glow and haptic burst.

## Around the game

- **Lucy**, a mascot whose mood and speech bubble react in real time to combos, line
  clears and tight board states
- Levels, missions, achievements, streaks and a stats screen
- Unlockable themes and avatars, plus a spin wheel
- Tutorial and intro flow

## Structure

```
lib/
├── core/        # constants and shared config
├── models/      # block shapes, grid cells, game state, levels
├── screens/     # game, home, levels, missions, achievements, themes, stats, ...
├── services/    # persistence, scoring, audio
└── widgets/     # grid, tray, mascot, dialogs
```

See [GAME_FEATURES.md](GAME_FEATURES.md) for the full feature breakdown.

## Build & run

```bash
flutter pub get
flutter analyze
flutter build apk --release   # -> build/app/outputs/flutter-apk/app-release.apk
```

Requires the Flutter SDK.
