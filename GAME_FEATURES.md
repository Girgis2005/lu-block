# Lu Block — Feature Overview

A polished 10×10 block puzzle game built in Flutter, designed to be addictive through layered reward systems and tight game feel.

## Mascot
**Lucy** — a pink kawaii cat that reacts to gameplay. Her mood (`happy / excited / cheering / worried / sleeping`) and speech bubble update in real time based on combos, line clears, and tight board states.

## Core Loop
- 10×10 grid, 3-block tray that refills when emptied
- 28 distinct shapes (singles, lines, squares, L/T/S/Z polyominoes, 3×3 cube)
- Drag any shape to the board; rows/columns clear when filled
- Tray includes occasional **power blocks** (4% spawn rate)
- Game ends when no tray block fits anywhere

## Power Blocks
| Power      | Effect                                         |
|------------|------------------------------------------------|
| 💣 Bomb    | Clears the surrounding 3×3 area on placement   |
| ⚡ Lightning | Clears the entire row + column at once       |
| 🌈 Rainbow | Clears every cell with the same color on board |

## Combo Fever Mode
Three back-to-back line-clearing placements trigger **FEVER** — a 10-second 2× score multiplier with screen glow + heavy haptic burst.

## Rewarded-Ad Boosts (in-game)
A bottom-sheet "Boost" panel offers ad-watch rewards:
- Free Bomb / Lightning / Rainbow power-up injected into tray
- Shuffle tray (new 3 blocks)
- +50 coins / Double current coins
- **Continue after Game Over** (clears 12 random cells, restores tray)
- **Undo last move** (single-step rollback)

## Daily Missions
Three rotating missions per day, persisted by date:
- Score X points
- Clear X lines  
- Place X blocks  
Coin rewards on completion. **Double via Ad** option doubles the reward.

## Themes (6 included, easily extensible)
Neon · Candy · Gems · Forest · Sunset · Classic Light  
Each theme bundles 8 block colors + background + board + accent.

## Localization
English (default) and Arabic, with full RTL support throughout.

## Game Feel
- Per-cell particle bursts on every clear (gravity-affected confetti)
- Screen shake on combos / fever
- Floating score text on every clear
- Block-place haptics, mid-haptic on line clear, heavy on combo, heavier on game over
- Animated ambient blobs on the home screen

## Persistence
SharedPreferences for: high score, coins, theme, language, sound, haptics, daily missions, last play date.

## Known Limitations / Next Steps
- Ads service is a stub (`ADS_SETUP.md` covers AdMob wiring).
- No background music yet — `audioplayers` is in deps; drop an asset and wire it.
- Multiplayer/leaderboards not implemented (would need a backend).
- Story mode with Lucy's village (planned).
