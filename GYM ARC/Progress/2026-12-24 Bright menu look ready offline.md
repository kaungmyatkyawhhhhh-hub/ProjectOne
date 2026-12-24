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
1. **VIP card = your live character.** That is a ViewportFrame; the rule is none except My Body. Off: `M.Live = false`, then your head picture with the crown.
2. **Rays in the cards.** The rule says no sunburst rays. Off: `M.Rays = false`.
3. **Title band on phones.** Roblox's own buttons with the microphone reach further than in the drawing. The band starts after them; in the Shop and Xmas only the picture fits, not the word.

## The phone's music row
- Unfolded it is about 270 px wide. `TopBar.makeRoom` only counts pieces under 260 px, so the tiles do not step aside. The volume card can also run off the right edge.
- v4828 did the same: its music code is the same, and the tiles and the growth card stood in the same corner. Read in the code, not seen in a picture.
- Fix (not made): on a phone the open row hides the tiles and the growth card until it is closed, and the volume card stays inside the screen. One script, `MusicPlayerClient`.
