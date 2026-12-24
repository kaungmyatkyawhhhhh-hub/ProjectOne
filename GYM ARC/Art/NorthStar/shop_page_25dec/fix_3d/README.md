---
tags: [gymarc, northstar]
---
# North Star page: the body and the dragon (lifting, 25 Dec 2026)
In the game since v4927 (saved, not published), with menus' window. Menus looked at it in Play on small, middle and biggest body, with a tall hat, and with the fists. No uploads.

**Cause**
- No hands: my glove fix (v4806) hides the hand inside the glove and brings it back when the glove goes. The page copies the stand's figure and removes the gloves from the copy; the copy has lost that link, so the hands stay hidden.
- No face, no hair: the stand figure's head mesh has no picture layout (all UVs 0,0), so its face decal can't show, and it wears no hair.
- Dragon round the head: the page wakes the dragon every 5.5 s, and awake it circles at head height (about 4.6 of every 5.5 s). The shoulder measuring is right.
- Red bits at the hands (found by menus in Play): the `NSB_Vortex` swirls of the worn aura, `Workspace.AuraLocal.NorthStarBig`. The new page does not build them.

**Where else**
- Players who wear it: no fault found in the code: own face, dragon at rest on the shoulders. On v4928 it stays there during reps too: nothing calls `NorthStarBig.FireRep` since the calmer lift of 15 Dec, on purpose (seen by menus on the flat bench; `TestDragon = "rep:1"` still makes it rise and circle).
- Stand in the gym: also no face, always. It wakes its dragon every 8 to 10 s. Hands are inside gloves. Fixed in v4930, see `GYM ARC/Patches/2026-12-25 North Star page/stand.md`.

**Files**
- `GYM ARC/Patches/2026-12-25 North Star page/LimitedLive.luau`: the new module, `ReplicatedStorage.Shared.UI`. `LimitedLive.Show(frame, items, opts) -> handle` as agreed with menus (they build the window and own LimitedShop).
- `edits.luau`: five edits in DragonAura: `Still()`, the dragon at rest in a picture. Live dragons unchanged.
- `install.luau`: dry run by default, WRITE to install, UNDO to take out. `check.luau`: the check. `make_check.py [install]` glues one paste.

**Star behind the head**
- On the page: yes (owner, 25 Dec). `Portrait.HALO` = 1.
- On players in the gym: NOT done. Measured from 12 studs behind, on bodies 1, 12, 25, eight turns: level with the head it hides 43 to 47 of 49 points of the back of the head (36 to 41 from a higher camera), half way up 33 to 37. Worn as now: 0. It never goes through the body (nearest 1.2 studs) at any height.

**Check** (bodies 0, 1, 6, 12, 25 x no, tall, wide hat; 60 moments each; boxes, not pixels)
- Old page: face covered in 31 of 60 moments, up to 79 of 81 points; dragon's head cut off in 28.
- New picture: dragon alone and dragon + fists: 12 of 12 clean on bodies 1 to 25; body 0 has 1 of 81 points at the cheek's rim touched now and then (a bulb's box corner), allowed. Fists on the hands, all in view above the name strip: 9 of 9 on bodies 1, 12, 25; fists alone too.
- Star: since v4930 right behind the head on every body (`wreath.aim`: it stands on the line from the camera through the head). Before it was 0.29 / 0.40 / 0.46 heads to the side on bodies 0 / 12 / 25, now 0.00.
