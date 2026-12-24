---
tags: [gymarc, ui]
---
# 25 Dec 2026: calendar, Poses and Gym Buddy card, v4890 (gui-modern)
Saved, not published. FreshPlayer is on. v4890 = v4884 + this. Follows [[2026-12-25 New walking buttons and right-hand card v4884]].

Pictures: `Art/UIKit/rework_25dec/IN GAME v4890.jpg`, beside the drawing `NOW and NEW.jpg` (grey boxes = covered characters).

## What changed
- **Calendar:** pack presents, three pairs in turn (red card + green present, blue + red, green + purple). Opened day = dark card with a tick. White ring on the newest ready day. Rules, prizes, buttons and the "?" are as before.
- **Poses:** cards on the right, your real character on the left, the camera turns to them. A tap hits the pose at once and the window stays open. No body pictures, no ViewportFrame. People standing in front of the camera are hidden while it is open.
- **Dex's Poses tour** points at the first card; his box is under the character.
- **Icons:** Stats = blue star (tile and title bar). Shop's Packs tab and Starter Pack = gift pile. Premium Pack = closed chest.
- **Updates window:** its cards were 404 high with 91 to 332 of words; they fit now (same fault as the right-hand cards).
- **Gym Buddy card, phone:** it lay on Body. It now takes the free room between the buttons and the growth card, without its picture and with one short line. Live scripts: `UI.MiniOffer` (place(), new `short`) and `FriendClient` (the short line).

## Checked
| What | PC | Small phone (A06) |
|---|---|---|
| Poses: open, tap a pose, close, camera back | yes | yes (closed by the test switch, not by a finger on the X) |
| Poses: three fast taps, walking, death, respawn | yes | no |
| Calendar | yes, day 1 opened for real | looked at, no tap |
| Present tab, Updates, Stats | no | yes |
| Shop packs, More | yes | no |
| Gym Buddy card | no | yes |
| Trainer tour, one trainer: tap the trainer, Dex goes on to EQUIP | yes | no |

No errors from these scripts in the last two Plays. Old lines still there: EventService missing, three pictures that do not load.

## For the coordinator
- **Premium Pack looks weaker than before:** a small grey chest next to the bright gift pile, and it costs more. My pick: a bigger chest or the gold coin pile. Not changed.
- Trainer tour: Dex says EQUIP, but the button reads UNEQUIP when the trainer is already on.

## Later
- After the publish: one road (Star Track into Your Road), see `Art/UIKit/rework_25dec/README.md`. Not started. The crown is not used.
- Not done: grey WRESTLE button in the arm ladder, boss card words of 9 to 10 px on the phone.

Goal: calendar and Poses as the owner approved them ("Yes, build it"), one picture for one thing, Body button free on the phone | Check: `test/poses.luau` 8 faults on v4884, 0 now (PC); right-hand cards 4 of 4 and buttons + title bars pass again (both failed on v4881); Gym Buddy card lay on Body, now clear (phone picture) | Verified by: NOT YET, onboarding re-checks | Buffer: two lines | 3D gate: no 3D

## Added in v4896 (saved, not published; on top of the auras session's v4894)
From [[2026-12-25 Check of v4890 (menus)]]:
- **Pose words over the calendar:** the pose name and "Move or jump to stop" hide while any window is open, and come back after it if the pose is still held (`PoseClient`, one line).
- **Bar at 600 / 600 coins:** goals that cost coins (Power Bar, Silver plates) show the coins in the bar; other goals show the workout as before. The title counts the goals (`NextGoalClient`). The Silver plates goal was not seen in Play.
- **Not changed: the Poses camera.** That fault came from the Studio tool. A real weak spot stays: if one of our own scenes gives the camera back while Poses is open, the window lets go of it. Fix and check, not tried in the game, are ready for the first update: `Patches/after Christmas/bought icon menus/later/`.
- Console: no script errors. New in it: asset 124402305158630 does not load; it is in none of our scripts and on nothing in the running game, so I do not know where it comes from.

Goal: no leftover words on other windows, and a bar that matches its words | Check: `test/small_faults.luau` 2 faults on v4894, 0 now (PC); looked at on the small phone | Verified by: NOT YET, onboarding re-checks | Buffer: one line | 3D gate: no 3D
