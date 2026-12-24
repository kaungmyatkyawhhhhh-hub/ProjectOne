---
tags: [gymarc, ui]
---
# 24 Dec 2026: steel menus with motions, v4878 (gui-modern)
Saved, not published. FreshPlayer is on. Follows [[2026-12-24 Steel menus in the game v4874]] and the full check of v4874.

Pictures: `Art/UIKit/gym_steel_24dec/IN GAME v4878 small phone.jpg` and `IN GAME v4878 pc.jpg` (grey boxes = covered characters). More was seen by hand and is not on the sheets.

## Fixed
| What | Before (v4874) | Now |
|---|---|---|
| Christmas Pass on the A06 | ran off the bottom | 72 to 350 of 359; with reduced motion 14 to 292. Claim all hit by a real tap |
| Next Challenge, Unlocked | dark words on dark | readable |
| Boss card, arm wrestling card | old look | coloured title bar, steel; boss card: red X, green fight button |
| Aura Roll on the A06 | "12 free rolls" lay on the buttons | clear of them |

## Motions, from the tower defense pack (ideas only, no pack file in the place)
Seen in a Play: coins fly and "+100" rises after GET, count ticks over, light on the one main button (4 in 7 s), cards one after the other, tilt. Reduced motion: no tilted plate, no coins or light added while two windows were opened.
Written, not looked at: the big band, hover and press sizes, fewer motions on a slow device.

## Speed (graphics 1, this PC, other programs running)
Three rounds, frames a second: no window 44, 41, 37; Shop 36, 60, 39; Road 51, 37, 60; Christmas Pass 55, 38, 38. The noise is as big as the difference, so no slowdown was found and none is ruled out. Opening a window for the first time had one hitch of up to 0.3 s.

## Fresh viewer (not the author), from the sheets
23 of 24 windows pass as one game. **Genetics fails**: a green DONE, no red X, no title picture. The Shop picture on PC was taken while it was still opening.
Weakest for an 8 year old: Genetics (wall of percentages), Christmas Pass (tiny words), Star Track (dim, wordy), Arm Wrestling (ten small boxes; WRESTLE is grey when opened from the test), Hall of Fame (empty when opened from the test, the game sends its words).

## Still open
- Coach Dex's box covers the X in Poses on the phone and two tasks in Daily; his picture is a whistle, not his face.
- Dark red CHEST in Growth Spurt and dark green FREE in the Christmas Pass are hard to read.
- 12 older windows need a new layout, not a new coat (list in the v4874 note).
- All five bars in Items share one picture.
- Not tested: GO TO bar, small messages over the coins on the phone, iPhone 7 pictures for this version.
- Not the menus: five pictures of the Loaded aura do not load (`Shared.VFX.LoadedAura`: 105022238227439, 109253080879901, 128409772171352, 127491416628606, 114794290861531). For vfx-lead.

Goal: fix the two faults of v4874 and put the pack's motions in the menus | Check: Christmas Pass off the A06 in v4874, fits now; `one_look.luau` 23 of 24 windows PASS, More by hand; I did not run that check on v4849 | Verified by: a fresh viewer, 23 of 24 pass, Genetics fails; onboarding re-checks | Buffer: three lines | 3D gate: no 3D
