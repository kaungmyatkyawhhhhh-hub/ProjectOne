---
tags: [gymarc, ui]
---
# 25 Dec 2026: new walking buttons + the right-hand card, v4884 (gui-modern)
Saved, not published. FreshPlayer is on. v4884 = v4881 + this. Follows [[2026-12-25 Re-check of v4878]].

Picture: `Art/UIKit/hud_icons_25dec/IN GAME v4884.jpg` (grey boxes = covered characters).

## New icons (owner: "Use A")
| Button | Colour | Icon | Id |
|---|---|---|---|
| Shop | gold (was red) | red basket | 88678567800678 (new upload) |
| Body | purple | red dumbbell | 118330562502493 (new upload) |
| Items | blue | open chest | 79466628555036 |
| More | green | purple book | 88251876852077 |

- Bigger icon, soft white light behind it, no weight plate, faint tread, dark only behind the word. The Xmas button is drawn the same way with its own icon.
- The same icon is in the title bar of the window: Shop, Physique, Items, More. The Shop bar was orange, not red, so it stays orange.
- One place holds the four names: `IconArt.Button`.

## Right-hand card
Cause: the card's height was automatic and counted our own plate, so it grew to the bottom. `Dress` now takes the height from the card's list (`stand()`, the same idea as `hug()` for width).

| Card | High on v4881 (PC) | PC now | Phone now |
|---|---|---|---|
| NextGoal | 559 | 191 | 169 |
| DailyTracker | 550 | 70 | 61 |
| LaunchTracker | 550 | 58 | 51 |
| XmasGoal | 550 | 58 | 51 |

The ">" was pressed for real on PC and on the phone. The quest and daily cards were seen that way; the other two were shown by the check.

## Also looked at
- Tour ring and arrow on Shop, Body, Items and More on the phone: right. Pointed by hand, not in a tour.
- Red dot on More: right, phone and PC.
- PC, tilted window: a mouse that travels to the X closes Items. The X moves about 120 px on the way, so a jump to its old place misses.
- Script errors in the Play: 0.

## The same picture twice (not changed)
- Book: More's button and title, and the Stats tile right under it, and the Profile bar. My pick for Stats: the blue star.
- Chest: Items, the Shop's Packs tab and the Premium Pack.

## Not checked
A new player's tour, tablets, graphics 1, the X on the phone in this version (it passed in v4878).

Goal: the four walking buttons get the icons the owner picked, and the right-hand cards stop growing | Check: `test/buttons.luau` 12 faults on v4881, 0 now; `test/right_cards.luau` 4 of 4 cards failed (about 550 high), 4 of 4 pass now, PC and phone | Verified by: NOT YET, onboarding re-checks | Buffer: one line | 3D gate: no 3D
