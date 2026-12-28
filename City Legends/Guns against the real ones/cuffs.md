# Handcuffs: against real ones (28 Dec 2026)

Steel handcuffs with a real chain and teeth. **Our own design**, no maker's name or number.

Pictures: `Games/CityLegends/build/guns28/cuffs/compare.jpg` (real left, ours right).

## Photo looked at (Wikimedia Commons)
- Worn pair on blue cloth in the sun, by Andrey Butko (Donetsk 2011, picture 093), CC BY-SA 3.0.

## Ten things that make the photo look real
1. Each cuff is two plates with a slot between them; the toothed arm runs in the slot.
2. The arm turns on a big rivet at the FAR end, away from the chain (ours had it at the lock).
3. The lock case is thicker than the ring and has a wavy outline.
4. A keyhole with a post in it, on one side.
5. The plating is worn through in patches with crisp edges, dull brown-grey under it.
6. Inner edges of the ring are the brightest: they rub.
7. The chain hangs on swivel eyes and its links stand across each other, each touching the next.
8. The chain is darker than the cuffs, with dirt where the links meet.
9. Small rivets on the case, each with a dark ring round it.
10. Sun makes hard white shine on one part and leaves the rest grey.

## Built
- Same length, grip, off hand and muzzle point as before. `Handcuffs` = first cuff, chain, second fixed half; `CuffJaw` = the open arm of the second cuff.
- **Changed for the game script: the arm's turning point sits at the far end now.** Pivot and angle: `points.json`.

## Repairs
- Round 1: far too much bare brown, it looked like camouflage paint. Now most of the plating is still there.
- Round 2: flat light and cloth that was too smooth: now sun, a real shadow and wrinkled cloth; the metal shines more.

## Checks
- 11,610 triangles (light version 2,397). 3D gate: passes, except "no design sheet" (made from photos). `upload_check.py`: 0 FAIL, 1 LOOK (sides of the teeth in a row, seen enlarged, no code).
- Honest: the shape is very close; the real pair is still warmer and shinier in the sun. Nobody else has judged it yet.
- Files: `Games/CityLegends/imports/sync/guns28/cuffs.glb`, `cuffs_far.glb`, 4 textures of 1024, `cuffs_points.json`, `icon_cuffs.png` (weapon bar, 512, see-through). Build it again: `tools/guns/small28/` (`run.py`, then `deliver.py cuffs`).
