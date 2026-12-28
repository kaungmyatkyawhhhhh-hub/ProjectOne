# Padauk, the rifle: against a real one (28 Dec 2026)

Owner: guns so real that nobody on social media knows it is a game. **Our own design:** a short rifle with a curved magazine, a ribbed cover, a bare steel bolt in an open port, and dark red Burmese padauk wood on the stock, the grip and both hand guards. A small brass lotus sits in the stock. No maker's name, number or sign.

Pictures: `Games/CityLegends/build/guns28/padauk/compare.jpg` (ours left, real right); earlier rounds `compare_round1.jpg`, `compare_round2.jpg`. **Only its maker has judged it so far. Not in Studio, not uploaded.**

## Photos looked at
- Whole gun on a work bench: a player's photo on Reddit (r/airsoft), found through Bing pictures. The reference for the top row.
- Close-up of the worn receiver, magazine and grip: from Vecteezy, through Bing pictures. The reference for the bottom row.

They are other people's photos: only to look at, never in the game or online.

## Ten things that make the photo look real
1. Black steel is dark grey and blue-grey, with a wide soft shine on top. Never pure black.
2. Bare metal shows only as thin, broken lines on edges that rub: cover, receiver edge, magazine ribs.
3. Rivets and pins are shinier than the plate around them, each with a small dark ring.
4. The cover is another tone than the receiver, and a dark line runs between them.
5. The wood is dark red-brown with long uneven black lines. No two pieces have the same grain.
6. Wood shine is patchy: glossy where hands go, dull elsewhere.
7. The magazine ribs are pressed, so their edges are round and catch a long thin light.
8. Fine scratches go in many directions, most of them hard to see.
9. Oil and dirt darken every inside corner.
10. The phone itself: little depth of focus up close, some grain, darker picture corners.

## Built
- **11,960 triangles** (limit 12,000), far version **2,500** (limit 2,500), one 1024 picture set for both.
- Model name `Rifle`. Hand, off hand and muzzle are where they were. Points in studs: Grip (0.0, 0.0, 0.0), OffHand (0.0, 0.36, -1.547), Muzzle (0.0, 0.587, -2.527), Shell (0.093, 0.707, -0.627).
- `RifleBolt`: slides back along +Z, 0.227 studs. 480 triangles.
- `RifleMag`: hooks in at the front: turn about X, then down. 1,496 triangles.
- `RifleTrigger`: turns about X, pulled back, 14 degrees. 308 triangles.
- Files: `Games/CityLegends/imports/sync/guns28/`: `padauk.glb`, `padauk_far.glb`, `padauk_color.png`, `padauk_normal.png`, `padauk_roughness.png`, `padauk_metalness.png`, `padauk_points.json`, `icon_padauk.png` (weapon bar, 512, see-through).
- Script: `Games/CityLegends/tools/guns/long28/` (`padauk.py` shape, `mats.py` materials, `job.sh padauk` makes everything again, `check.sh padauk` checks it).

## Repairs
- Round 1: wood was too orange and striped (darker, finer rings); metal was lumpy (bumps lowered); grey "wear" on flat faces is gone.
- Round 2: the magazine was blotchy (thinner, weaker wear); the lever left a ghost on the other side (each side now painted for itself).
- After that: open spots and parts too close to each other fixed, an O-shaped mark on the gas block taken out, triangles under 12,000.

## Checks
- 3D gate: triangles, sheet and views PASS; shade "look by eye", looked at. The sheet is made from our own model, not from a drawing made before.
- Upload check: 5 pictures: 5 PASS, 0 LOOK, 0 FAIL.
- Rays from 26 sides: 14 of 58,609 see the inside of a face, 5 hit two faces closer than 0.004 studs (they could flicker). With the parts moved: 9 and 12 of 54,188.

## Limits
- It is a familiar kind of rifle in outline (curved magazine, wooden guards). The parts and proportions are ours, no sign or number is on it.
- The gun was photographed on a table, not in a Roblox hand. How it looks in the game's own light is not tested.
