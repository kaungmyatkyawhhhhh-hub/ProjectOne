---
tags: [gymarc, ui, rating]
date: 2026-12-22
---
# GUI rating by Claude, and the redo brief (22 Dec 2026)

Owner: "The gui's could be better. This time dont let chatgpt rate it, You rate it, Unbiased."
So: **no ChatGPT or Gemini scores for GUI.** The coordinator (Claude) rates, from screenshots. The session that builds a screen never rates it.

**Basis:** window shots are from 17 Dec (`Art/UIKit/gui_16dec/group3/after_r3`, v4357), HUD shots from 22 Dec (`Progress/2026-12-22 v4640 verify`, `2026-12-22 body verify`). Rivals from our own play studies (29 Nov, 9 Dec), rated by the same eye.
**Bias note:** the coordinator approved the earlier passes, so rivals are scored alongside as an anchor.
**Not seen, so not rated:** Christmas, Pass, Top, Trainers + roll, Auras, Arm Wrestling, weight picker, filled Inventory, offers, reward cards.

## Scores
| Screen | Score | Why |
|---|---|---|
| Growth spurt card (HUD) | 7 | One icon, one number, barbell bar. The best piece we have. |
| Store, Passes | 7 | Real character art and colour. But the VIP picture is a small square with blurred edges in an empty gold card, only one VIP perk shows, and grey price buttons look disabled. |
| HUD while lifting | 6.5 | Clean middle. Six menu tiles stay on during a rep; reps and weight, the numbers that matter, are small in a corner. |
| HUD walking | 6 | 10 menu tiles + 2 pills + sound + goal + 3 boost chips = 17 things. Round pills and clipped tiles are two styles. The biceps picture means HOME, EXP, MUSCLES and growth. |
| Daily | 5.5 | Small tiles in a half-empty window; day 7, the prize, isn't exciting. |
| Settings | 5.5 | Every row shouts orange, so ON, a choice and a button look alike. |
| Coach Dex | 5 | About half is empty. Two of three buttons look dead. "BUY 600" has no coin. The plate is small. |
| Physique | 5 | A large 0% on empty red, six empty bars, six grey D's. Says ATHLETIC at 0%. Nothing invites you to train. |
| Crew | 5 | A web form. No picture of what a crew is. |
| Inventory (empty) | 4.5 | Subtitle runs into the tab row; the rest is blank. |
| HOME | 4 | Tiny tilted text on black. Boost chips cover the offer and the X floats over them. White tabs, a different style from every other window. |
| **Average of ours** | **5.5** | |
| Pet Sim 99 | 8.5 | Few words, huge pictures, one button. |
| Winter Arc store | 7.5 | Dark like ours, but every card has a big render and its own colour. |
| Silver's HUD, Power Lifters shop | 6.5 | |
| Gym League HUD | 6 | |

## What is really wrong (four causes, not eleven screens)
1. **No hero.** Most windows are text and boxes. The rivals' best windows are led by one big picture.
2. **Empty space with small content.** Windows cover about a third of the screen and are still half blank.
3. **One grey, one orange.** Every window looks the same, and orange marks tabs, X, ON, sliders and BUY, so nothing stands out.
4. **Two or three styles.** Round pills, clipped tiles, white-tab board.

## Redo rules (LOADLINE stays: matte carbon, one clipped corner, Montserrat, ember)
1. Each window gets **one hero picture**, 35-45% of the window, rendered from our own game (your avatar, the real plate, the real trainer).
2. **Ember = the one main action**, plus the picked tab (settled). X, ON switches and sliders go neutral or their own colour.
3. **One accent colour per window**, used in the hero's backlight and progress bars. Carbon stays the base; no candy colours.
4. Main windows take **60-70% of the screen**. Body text 16+, title 28+, prices 22+ with the currency icon always beside them.
5. **Blank test:** no empty area bigger than a button. Empty states show what you could own and one button to get it.
6. **HUD diet:** max 8 things while walking, max 4 while lifting (menu tiles slide away during a set). One shape style. One icon = one meaning.
7. Reps and weight become the biggest text on the lifting HUD, still outside the middle 50%.
8. Boost chips hide whenever any window or board is open.
9. HOME: keep the owner's 3D board, but face it to the camera, text at least 16 px on a phone, same tabs as other windows.
10. No meaningless zeros: show the next step instead of 0% / D D D.

## Order (worst first, by how often kids see it)
HUD, then HOME, Physique, Coach Dex, Inventory, Daily, Settings, Crew, then the Store card fixes. The unrated screens get captured first and join the list.

## How it gets judged
- The builder sends PC (1280x720 or larger) and phone (844x390) shots at native size, same game state for old and new, files named A and B with the key in a separate file.
- The coordinator rates before opening the key, with the rivals re-rated in the same sitting.
- Ships if new beats old by at least 1 point. Target 8. A real reason is written for every score.
- The owner's eye beats every score.
