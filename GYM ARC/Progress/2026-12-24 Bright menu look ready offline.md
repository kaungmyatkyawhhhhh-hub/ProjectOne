---
tags: [gymarc, progress, ui]
---
# The bright menu look: ready offline (24 Dec 2026)

Drawings: `Art/UIKit/pack_tricks_24dec/`. Nothing is in Studio, nothing uploaded, nothing published. **Waits for the owner's yes.**

Pictures, drawn by our test tool from the real code (not Studio): `refs_2026-12-24_icon_menus/skin offline phone.jpg` and `skin offline pc.jpg`. Grey circles = pictures the tool cannot load (your head, a trainer).

## What is ready
- One new switch, `IconSkin` (Studio: `TestIconSkin`), off. Every card, button, tab, title, window and pill of the bright look, and both looks of the growth card, are drawn in `Shared/UI/IconMenus.luau`.
- Shop: title, tabs, X, coins and price buttons of the bright look come from there too. The old Store drawing stays in GlowStore, because the Store without the bought icons still needs it.
- Also: Items, Daily, More, Xmas days, the tiles, coins and EXP pills, small boost labels, item bar, Skate, the arrow buttons at the growth card, and a frame round the four older Christmas pages.
- Code: `Patches/after Christmas/bought icon menus/`: `patches/0_modules.luau`, then `patches/8_skin.luau`, on v4841.

## Tested offline
| What | Result |
|---|---|
| Switch off, compared with v4841's code | 149 screens, 16,708 pieces, 0 different |
| Switch on, 7 screen sizes, every button tapped | pass; no word under 9.5 px, no button under 44 px, nothing overlapping |
| Patch goes on once, a second run stops, all code compiles | pass |

Not tested, needs Studio: the live character on the VIP card, the four older Christmas pages in their frame, the small walking pieces on the real screen, the 3D tilt with the new edges.

## To upload after the yes (plain white shapes, no picture of anything)
`Art/UIKit/icons_24dec/own/`: `shape_plate.png` (rounded square), `shape_rays.png` (light rays), `shape_dots.png` (one dot). Ids go in `Config/IconArt` Shape. Without them the game's older plate stands in, without rays and dots.

## The owner's yes must cover
1. **VIP card = your live character.** That is a ViewportFrame; the rule is none except My Body. Its own switch `IconLive` (Studio: `TestIconLive`), off: your head picture with the crown. On: one character, only while the Best tab shows, never before the clothes have loaded, the same one idle clip as in My Body. Measure it in Studio with phone settings; if it costs frames or the light looks bad, it stays off.
2. **Rays in the cards.** The rule says no sunburst rays. Off: `M.Rays = false`.
3. Title on phones: in the Shop and Xmas only the picture fits, not the word (coordinator: fine).

## Fixed after the first look (24 Dec, coordinator's list)
Each food has its own colour, also in the item bar, and the big card is orange. Shop words stand clear of the pictures and in the middle of their half. A long trainer name gets two lines. The X is thick with a dark edge. Every tab is as wide as its word, about 4 px free on both sides.

Our drawing tool made small words wider than they are; it now draws them at their true width. It also has two new checks: a word too near its plate's edge, a word on a picture in the Shop.

## The phone's music row: `patches/9_music.luau`
Goes in after `8_skin.luau`. **It has no switch: it mends the old look too.**
- Before: unfolded, the row covers the tiles, Xmas and the growth card, and the volume card can run off the right edge. v4828 did the same (read in the code).
- Now, on screens under 1200 px wide: the tiles and the growth card step aside while the row is open and come back when it folds. The volume card stays on the screen.
- Added: on those screens the row folds by itself after 8 s without a tap, so a forgotten row never hides the growth card for good.
- `test/music.luau`: the old scripts fail 9 checks, the new ones pass all. Not seen in Studio.
- Scripts: `MusicPlayerClient`, `UI/TopBar`, `UI/RightColumn` (they read the player attribute `MusicOpen`).
