# Cicada, the sub-machine gun: against a real one (28 Dec 2026)

Owner: guns so real that nobody on social media knows it is a game. **Our own design:** a pressed steel box with long ribs, a round barrel jacket with 24 holes, a wire stock, a ribbed walnut grip, and a straight magazine with look-in holes where brass shows. No maker's name, number or sign.

Pictures: `Games/CityLegends/build/guns28/cicada/compare.jpg` (ours left, real right); earlier rounds `compare_round1.jpg`, `compare_round2.jpg`. **Only its maker has judged it so far. Not in Studio, not uploaded.**

## Photos looked at
- Old sub-machine gun on a wooden floor: from Birmingham Militaria, a shop for collectors, through Bing pictures. Both rows; the bottom one is cut from the same photo.

They are other people's photos: only to look at, never in the game or online.

## Ten things that make the photo look real
1. The box is folded from one plate: soft round edges, no sharp corner.
2. Pressed ribs have the same dark colour as the plate, with only a thin light on the crest.
3. The steel is grey-green to grey-blue and a bit uneven.
4. Bare brown-grey metal shows where parts rub for years, not everywhere.
5. The parts have different blacks: box, magazine and stock never match.
6. Holes are dark, with a thin worn ring.
7. The sights stand between two ears that are rubbed at the tips.
8. The wire stock is dark, with one line of light along each rod.
9. Brass shows only as a small warm spot deep in a hole.
10. The shadow under the gun is soft and darkest where it touches the floor.

## Built
- **11,037 triangles** (limit 12,000), far version **2,500** (limit 2,500), one 1024 picture set for both.
- Model name `Smg`. Hand, off hand and muzzle are where they were. Points in studs: Grip (0.0, 0.0, 0.0), OffHand (0.0, 0.2, -0.72), Muzzle (0.0, 0.573, -1.54), Shell (0.1, 0.633, -0.7).
- `SmgBolt`: slides back along +Z, 0.133 studs. 508 triangles.
- `SmgMag`: straight down out of the well. 728 triangles.
- `SmgTrigger`: turns about X, pulled back, 14 degrees. 284 triangles.
- Files: `Games/CityLegends/imports/sync/guns28/`: `cicada.glb`, `cicada_far.glb`, `cicada_color.png`, `cicada_normal.png`, `cicada_roughness.png`, `cicada_metalness.png`, `cicada_points.json`, `icon_cicada.png` (weapon bar, 512, see-through).
- Script: `Games/CityLegends/tools/guns/long28/` (`cicada.py` shape, `mats.py` materials, `job.sh cicada` makes everything again, `check.sh cicada` checks it).

## Repairs
- Round 1: ribs and stock were solid silver (now dark, worn on the crest only), corners at the end cap had nicks, the guard was angular.
- Round 2: less grey speckle near the magazine, less brown on the magazine's top (seen at a reload; a few stains are left), wood darker.

## Checks
- 3D gate: triangles, sheet and views PASS; shade "look by eye", looked at. The sheet is made from our own model, not from a drawing made before.
- Upload check: 5 pictures: 4 PASS, 1 LOOK, 0 FAIL. The LOOK is on the metalness picture; seen at eight times the size: a soft smudge of wear, not a code.
- Rays from 26 sides: 0 of 73,893 see the inside of a face, 0 hit two faces closer than 0.004 studs (they could flicker). With the parts moved: 0 and 0 of 65,678.

## Limits
- The pressed ribs are like those on some old guns; the layout is our own (magazine in front of the trigger, round jacket, wire stock).
- The gun was photographed on a table, not in a Roblox hand. How it looks in the game's own light is not tested.
