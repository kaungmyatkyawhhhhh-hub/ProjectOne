---
tags: [gymarc, progress, ui]
date: 2026-12-24
---
# Steel menus in the game (v4874, saved, not published)

**Goal in my words:** the owner said yes to the steel look. Every window must look like one tough gym, so nothing in the game looks unfinished next to it.

**Pictures of every window:** `Art/UIKit/gym_steel_24dec/IN GAME v4874 phone.jpg` and `... pc.jpg`. Grey boxes cover characters. Taken on v4870, before the last small word fixes: on phone More, Shop packs, item page and lifting; on PC Walk, More, Shop, Items, Daily, Xmas, Codes and Favourite.

## What changed
- One table in `Shared/UI/IconMenus` holds the look: colours, fills, tread, rubber, plate, edges, corners, letters. No light rays. VIP keeps the live character.
- `IconMenus/Dress` puts it on the older windows: Pass, Trainers, Genes, Crew, Poses, Settings, Physique, Ranks, Road, Star Track, Arm Wrestling, Aura Roll, Supplements, Smoothie Bar, Updates, Profile, pack windows, growth card, boost labels, Top list.
- Lifting screen: Stop, Change, Max, Undo and Lift are steel too. The round faces, the player's ring and the plate shelf are as before.
- Shop packs: every pack shows its picture, two word sizes at most, no line twice on an item's page.
- Pack windows: no light rays, the price once, a different picture for each pack.
- **The Codes tile opens the Codes window itself.** It used to open HOME, the board in the world: words far too small on a phone, the X on top of the offer, a goal label over it. Offers are in the Shop, rank in Stats. HOME is still in the game and comes back with IconRest off.

## Checked
| What | Result |
|---|---|
| 28 screens on iPhone 7 size and PC, plus lifting, picking weight, packs, item page | seen |
| Script errors in the last Play | 0 |
| Missing picture ids in the console | same as before this work, not mine |
| Frames at graphics 1 | 60 in Shop, More, Christmas; dips came on the empty walking screen too, so it is the PC |
| First opening of a window | worst 205 ms (was 10 seconds with my first version) |
| Tilted pattern edges, yellow numbers on the dark foot | clean |

## A fresh viewer looked at v4870: FAIL
Bars, X, letters and floor match. But the older windows read as "grey forms under a coloured bar" with small words.

**Fixed in v4874:** words were rounded down to 11.5 px, now 12; the old dull coin in the top bars and Smoothie Bar; "Not lifted yet" ran into "Deadlift" (now "None yet"); the squashed level on Profile's small trainer card. Not looked at again by fresh eyes.

**Words still under 12 px on the smallest phone** (their boxes are too small, the window needs a new layout): Supplements 9 to 11, Genetics 9.6 to 11, Arm Wrestling 7 to 9, Christmas Pass challenge line 8.6 to 11, Profile 9 to 10, Trainers 8.6 to 9.4, one Road tag 10.

**Windows that need a new layout, not a new coat** (big work, so named instead of left half done): Christmas Pass, Star Track, Road, Ranks, Trainers, Physique, Genetics, Arm Wrestling, Aura Roll, Supplements, Profile, Updates. They have the steel look but no big picture cards like Shop and More. Star Track and Road stay brown: brighter cards hide their yellow words.

## Open
- Opening motion: Shop, More, Items, Daily and Xmas zoom, tilt and fade. The older windows mostly only fade. For the motion list.
- Not seen: the window for launch-day news (LaunchInfo), real phones, tablets. The Shop's Auras page was not put on the sheet (skins).
- Genetics has "Done" and no X.

**Way back:** `Config/GlowUI` IconSkin and IconRest off = the v4841 look.
