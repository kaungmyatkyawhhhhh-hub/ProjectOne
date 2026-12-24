---
tags: [gymarc, check]
---
# 25 Dec 2026: short check of v4884 (tutorial-audit)
**Not READY, on purpose.** v4884 does not have the new Poses window, the new calendar presents or the Shop's gift pile yet. The full check runs on the version that has them.

One Play, smallest phone (Galaxy A06), new player, temporary data. Nothing changed in the game. Picture: `refs_2026-12-25_check_v4884/phone.jpg`. Follows [[2026-12-25 New walking buttons and right-hand card v4884]].

| What | Result |
|---|---|
| New icons on Shop, Body, Items, More | PASS, readable, red dots right |
| Real arrows: "Tap Items" after Ned, More for the Poses line | PASS, ring and arrow on the right button |
| Shop, Items and More open from their buttons | PASS (Body not opened) |
| X on More, real tap | PASS |
| Right-hand card after ">" (Sam Sulky quest card), and back | PASS, normal size. On v4881 this card was an empty panel |
| First minutes: 8 reps, plates, stop, growth, Dex's shop (-600), Ned, win card | PASS. Growth Spurts 1 and 7 were set by the test tool |
| Script errors | none from the menus. The known `MachineHud:515` text warning came twice |
| **Gym Buddy invite card covers the Body button** | **FAIL** |

## To fix (menus)
1. **Gym Buddy card on the phone.** It starts at x 91 and the left buttons end at x 159, so 68 px of it lie on Body. Cause: `MiniOffer`, `place()` (lines 152-162): the card is always 384 wide and only looks at the growth card on the right, never at the left buttons. `GuideClient` lines 164-173 already do this right for Dex's box (measure `MenuBar`, then pick the width). Not new in v4884.
   Again: new player, phone, Growth Spurt 7, wait for GYM BUDDY; its left edge must be right of the left buttons.

## Small
- With the tall quest card open, the boost row lies on the bottom of the jump button.
- First time the Shop opened, the Robux signs, VIP's crown, the PUMPED flame and the BEST icon were missing for at least 12 s. They came later by themselves. It may be this PC; loading them before the Shop opens would be safer.

## Not checked in this version
PC, Body, the other windows, Doctor, tablets, real phones, graphics 1, two players.

Goal: tell the menus session early what is still wrong, before the last version | Check: right-hand card after ">" failed on v4881, passes on v4884 (phone) | Verified by: tutorial-audit, not the author (gui-modern) | Buffer: none | 3D gate: no 3D
