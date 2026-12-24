---
tags: [gymarc, progress, gui]
date: 2026-12-24
---
# Bought icon menus: code ready, offline

The owner said "Yes, build it" to the menu drawings, and "its like this right? the 3d effect" to the 3D tilt. The code for all of it is ready in `GYM ARC/Patches/after Christmas/bought icon menus/` (README there: order, switches, icon table, what to check in Studio).

**Not in the game:** no Studio, no uploads. It waits for the owner's Christmas publish.

- Six screens, each with its own switch, all off: More, Daily, Items, Shop, Christmas, walking screen. Plus `Tilt3D`.
- The tilt moving, PC and phone: `Art/UIKit/icons_24dec/tilt/SHOP 3D TILT.mp4` (a drawing, not the game yet).
- Beast is a red tub now, "Clean 10 trash" is a trash can. Icons: 28 from the pack by asset id, 25 of ours need an upload.

## What the tests say
- Every patch goes in once, in any order and alone; a second run changes nothing.
- Every button on every screen was tapped with made-up player data and leads where it should. Six screen sizes from 667x375 to 1920x1080: no button under 44 px on a phone, no word cut or covered.
- Tilt: nothing leaves the screen at full lean, no loop is left after closing.
- A second pair of eyes (not the author) read all the code and found functions the new screens would have lost, such as what to train next, the way to the next rank, and Christmas when its button has no room. Fixed.

Offline tests cannot show real fonts, blur, colours or taps on a tilted window. That comes in Studio.
