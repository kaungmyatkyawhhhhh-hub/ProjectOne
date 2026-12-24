---
tags: [gymarc, progress, ui]
---
# Bought icon menus and the 3D tilt: in the game (v4841, 24 Dec 2026)

Saved, not published. All seven switches on. FreshPlayer is still ON: onboarding turns it off as the last save. Way back: v4828.

Next look: [[2026-12-24 Bright menu look ready offline]].

Pictures: `refs_2026-12-24_icon_menus/` (Daily is cut on the right, the trainer card is left out).

## Seen working (Play on temporary data)
| What | Where | Result |
|---|---|---|
| Icons load | PC | 19 of 19 pack icons in use, 25 of 25 ours |
| Buttons hit where drawn at full lean | PC | Shop: X, tabs, buy buttons (mouse over only, no Robux prompt); Items, More, Daily, Xmas: tabs, cards and X clicked |
| Colours flat and tilted | PC, Shop | 9 samples, at most 1 of 255 apart |
| Smallest phone | iPhone 7, graphics 1 and automatic | all windows, tabs, X, finger scroll; leans 2.8 degrees at most |
| Notch phone | iPhone 16 Pro | walking screen and Shop |
| Snow | PC | walking screen, Items, More, Daily, Xmas |
| New player, no test flags | PC | arrow path and first bench; the Shop opens flat in the tutorial, on purpose |
| Script errors | PC and phone | none |

## Faults found and fixed
- The X slid about 180 px from the mouse at full lean: the window now turns round the place under the mouse.
- 1.25M coins read "125" in the Shop. Shop tabs lay under Roblox's microphone on notch phones. "Workout" lay under "Miss 2 days" in Daily.
- The phone joystick lay over a tilted window. The tutorial arrow pointed at the wrong tile with two columns. The growth card showed a bare chest, now the player's head picture.

## Doctor
UI on phone and PC: FAIL on OVERLAP and SPILL (17 lines phone, 8 PC). Not fixed. Measured: the tile and card pictures have a soft see-through edge about 15 to 25 px wide, and the Doctor counts that as solid; the solid shapes are 3.5 px apart on PC. It also counts the folded music buttons. The Doctor should learn both.

## Open
- **Phone, real overlap:** tap the speaker and the music buttons unfold over the Xmas tile and the growth card, and run off the right edge. Tap again and they fold. The music row is not part of this work; not compared with v4828.
- Christmas tabs Prizes, Climb, Present, Saturday open the old flat window (as planned).
- Riley (Mike O'Hurn) has a second, plain name label behind the left tiles (old).
- White selected tab: slight steps on its edge while tilted.
- Not tested: a controller, a real phone, back to a wall, the real Dex guide popup (the arrow was tested with the game's own arrow).
