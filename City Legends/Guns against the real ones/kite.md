# Kite, the small pistol: against a real one (28 Dec 2026)

Owner: guns so real that nobody on social media knows it is a game. **Our own design:** a hammer pistol with a slide over the frame, teak grips and a brass kite in them. No maker's name, number or sign, not a copy of one real pistol.

Pictures: `Games/CityLegends/build/guns28/kite/compare.jpg` (real left, ours right).

## Photos looked at (Wikimedia Commons)
- Side, flash, wooden table: "CZ 75 D Compact" by JiNej, CC BY-SA 3.0. The reference for the comparison.
- Worn edges: "Browning HighPower MK3 side view Avalon 2025" by AussieSurplus1510, CC0.
- Three-quarter in its box, and a nickel one: "CZ 75 no. 1,000,001", "CZ 75 COMPACT".

## Ten things that make the photo look real
1. Black steel is dark grey with a soft shine, never black. Flash makes a wide bright patch on it.
2. Thin bright lines only on the edges that rub: muzzle, sights, slide corners, grip cuts. Broken up, never one even line.
3. A dark line of a hair's width between slide and frame. No light comes through.
4. The barrel is another metal: bright, with brown and blue stains.
5. The grip has fine cut diamonds with a plain edge round them; the tops are rubbed flat where the hand is.
6. Wood has long pores along the grip and is darker in the corners.
7. Screws sit a little deep, in a ring, each slot turned another way.
8. Pins, levers and buttons stand proud or lie in, each with its own small shadow gap.
9. Fine scratches run along the slide, few across.
10. Dust and old oil in the deep corners; shine is uneven where fingers were.

## Built
- 1 cm = 0.1 stud, hand at 0,0,0, muzzle at the old height. Muzzle point 0.002 studs from the old one, so scripts and animations fit.
- Five parts, one texture set: `Kite` (frame, barrel, grips), `KiteSlide`, `KiteTrigger`, `KiteHammer`, `KiteMag` (with a cartridge on top, comes out at reload). How each one moves: `points.json`.
- Script: `Games/CityLegends/tools/guns/small28/` (`kite.py` shape, `look.py` materials, `bake.py`, `shoot.py`).

## Repairs
- **Shape rounds before the first compare:** daylight between slide and frame (rails put under it), scratches looked like rain (fewer, finer, longer), a hole in the back of the grip, a gap above the magazine's foot.
- **Triangles:** the automatic reducer made torn triangles with wrong colours. Better: build with fewer steps and take away the faces no eye can reach.
- **Round 1:** steel was too black (now 9% instead of 4.5%), dirt in the grip cuts too bright, pixels blurry (more of the picture used).
- **Round 2:** levers were egg-shaped, the magazine's foot had a pointed nose: both cut square.
- **Round 3, found in the baked pictures:** dark triangles on the barrel and a broken red dot. 26 faces shared the same pixels in the texture. `bake.py` now looks for such overlaps before every bake and separates them.
- **The real cause of the wrong triangles:** two double faces were dropped halfway and the texture coordinates after them slipped. `bake.py` now takes doubles out first and counts stretched faces (0).
- **Roblox's scan:** the cut diamonds on the grip and long rows of thin strips in the textures looked like a printed code and a barcode. The diamonds are a third shallower and only on the flat face; `weave.py` lays thin strips crosswise. Do this for every baked texture.

## Checks
- 11,717 triangles (light version 2,396). 3D gate: passes, except "no design sheet" (made from photos). `upload_check.py`: 0 FAIL, 2 LOOK (four round screw rings in a row, read as "0000"; seen enlarged, no text).
- Honest: one tiny dark chip at the bottom corner of the right wooden grip, only seen enlarged. Nobody else has judged it yet.
- Files: `Games/CityLegends/imports/sync/guns28/kite.glb`, `kite_far.glb`, 4 textures of 1024, `kite_points.json`, `icon_kite.png` (weapon bar, 512, see-through). Build it again: `tools/guns/small28/` (`run.py`, then `deliver.py kite`).
