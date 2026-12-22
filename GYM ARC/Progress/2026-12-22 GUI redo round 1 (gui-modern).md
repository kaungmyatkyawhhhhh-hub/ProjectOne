# GUI redo, round 1: HUD and Physique mocks (gui-modern, 22 Dec 2026)

Brief: [[2026-12-22 GUI rating (Claude) and redo brief]]. Nothing in the place has changed. I built these, so I don't score them.
- **To rate (PC, 1220x745):** `Art/UIKit/gui_22dec/round1/`, three A/B pairs in the same game state. Key: `gui_22dec/round1_KEY.md`, open it after rating.
- **Phone (844x390):** `gui_22dec/*_phone_NEW_mock.jpg`. No current phone shots in the same state yet, so no pairs.
- The new ones are mocks drawn over old screenshots. Smears where the old HUD was removed (top edge, beside the avatar) are not part of the design. They also give away which one is new.
- Correction: Studio's viewport is 976x596 here and screenshots come out 1.25x larger (1220x745), so in-game sizes are 80% of what the PC pictures measure.

## Walking HUD: 8 things (was 17)
Currency plate, growth card, boost strip, SHOP, MUSCLES, ITEMS, MORE, one event tile.
- HOME, TOP, PASS and SETTINGS move into MORE. The sound button moves into Settings.
- The event tile shows what is ready: DAILY when it can be claimed, else XMAS.
- One icon, one meaning: biceps = MUSCLES only, dumbbell = EXP, green arrow = growth.
- Height leaves the HUD; it is the big number in Physique.

## Lifting HUD: 4 things on PC
Reps with weight + CHANGE, stamina with PUMP, AUTO REP. On a phone also STOP. Menu tiles, currency, growth card and boosts slide away for the set. Nothing sits in the middle half. The rep timing bar still appears during a rep.

## Physique
- Left 40%: the player's real, live avatar. `StatsClient` already turns the camera to it (`startShowcase`), so the window opens onto it. No ViewportFrame.
- Right: next Growth Spurt, six muscles with a picture, the one to train next glows, one ember button TRAIN CHEST.
- No 0%, no D D D, no ATHLETIC at 0%. The X is neutral. Teal is the window's one accent.
- New behaviour to build: TRAIN CHEST closes the window and points the floor arrows at that machine.

## For the owner's eye
- HOME, TOP and PASS go one tap deeper (MORE). PASS and Christmas earn Robux, so watch their opens after the change.
- The muscle pictures are the Run Cards art. The owner once refused reusing that art in the muscle picker.

## What changed in windows since the 17 Dec shots (v4357), from notes and commits
| Version | Change |
|---|---|
| v4367 | Growth card barbell redrawn |
| v4372, v4398 | Weight picker and speed / stack pickers, intensity bar |
| v4515, v4516 | Sweep card; trainer roll reveal fix |
| v4526, v4530 | Lift HUD out of the middle; phone rail and text fixes |
| v4651 | Living Legend aura and roll reveal |

Bodies also changed (v4640), so every avatar picture is out of date. To be confirmed by the new captures.

## Still to do
0. Same Studio turn, first: re-check lifting's reps-freeze fix (v4653) on a fresh player with the tutorial running, and grips on calf raise, leg curl, Pro leg press, Pro hack squat, Pro pull-up bar.
1. Capture every window, PC and phone. Waits for Studio: money-system, lifting, body-limbs, then me.
2. Phone A/B pairs, and new mocks over clean shots.
3. Build only what wins the rating by 1 point or more.
