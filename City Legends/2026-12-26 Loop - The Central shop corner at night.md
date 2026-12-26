# Loop: The Central, shop corner at night (26 Dec 2026)

Reference: `refs_2026-11-27/IMG_0797_photo.jpg` (owner's photo, 20 Nov 2026, 19:22). Second angle, for depth only: IMG_0798.
Ours, same camera and size (720 x 960): `a.jpg` and `b.jpg` in the lead's scratch folder `loop_corner`. They are Blender renders, not the game.
Blind here: sound, driving, fun, frame rate, daytime.

## Which place in the game
North block of The Central Boulevard, its north-west corner on Kabar Aye Pagoda Road. In `TheCentralData.units`: units 1 and 2 are the CB BANK glass building (its north wall runs on over units 8 and 9 behind), units 3 and 4 are the dark block with two shops.
How we know: the camera was solved from the photo (error about 2 px). The tower outlines from OpenStreetMap, seen through that camera, land where the towers stand in the photo. The south block does not fit.
Zero point of the model: x 1.4, y 0 = world x 34999.5, z 25096.9 (line between units 2 and 3). Height 0 = shop floor. 3 studs = 1 metre.

## The two ideas
- **A, real depth:** rooms behind clear glass, bars, solid letters, open windows with slats. The strips stand a second time behind the glass, so their reflection moves when you walk.
- **B, one drawn night picture:** flat walls with glass, rooms and strips painted on. Real relief only at the curve and north side, ledges, canopy, piers, pylons.

## Facts of the reference
Measured in the pictures at 720 x 960. "Start" is read from the build script, not from a game picture.

| # | Fact | Reference | Start | Round 1, A | Round 1, B |
|---|---|---|---|---|---|
| 1 | Heights in px, sign band : middle floor : top floor : visible ground floor | 21 : 65 : 45 : 58 | 2 floors, no band | 21 : 62 : 43 : 59 | 21 : 62 : 44 : 58 |
| 2 | Warm upright strips: near volume 8 up and 7 down, far volume 5 and 3 | 23 | 0 | 23, each within 3 px | 23, each within 3 px |
| 3 | Blue band, left to right end in px; share of its length past the start of the curve | 194 to 443; 49% | no band | 195 to 445; 48% | 192 to 443; 48% |
| 4 | Signs (2 big CB BANK, logo box, 2 shop names, 2 blade signs) | 7 | 4 | 7 | 7 |
| 5 | Share of the front brighter than 110 of 255 | 32% | not measured | 30% | 31% |
| 6 | Brightness, strip : lit panel : dim panel : dark glass : dark block | 4.3 : 2.3 : 1.2 : 0.7 : 1 | not measured | 4.4 : 2.3 : 1.1 : 0.8 : 1 | 4.2 : 2.3 : 1.2 : 0.7 : 1 |
| 7 | Colour of the blue band (red, green, blue) | 1, 24, 247 | none | 10, 35, 251 | 11, 34, 250 |

## Must stay
1. Place: on units 1 to 4, on the same street line.
2. Outline: the street front of units 3 and 4 stays 55 studs wide. The bank front is 34.6 studs in the photo; OpenStreetMap gives 44.3 (probably the canopy or the terrace), the rest is terrace and steps.
3. Cost: at most 12,000 triangles, 8 meshes, 3 textures of 1024. A: 6,251 triangles, 6 meshes, 3 textures. B: 3,073 triangles, 4 meshes, 2 textures.

## Repaired by the maker before handing over
- Far volume had its floors 4 studs too low: the photo has a short top row and a higher lower row.
- Brick was 1.7 times too bright, hedge 1.3 times, a dark brown panel beside the strips on the curve 2.4 times (now 1.5 in A, 1.2 in B).
- The warm light line sat at the wall; along the street it runs at the edge of the canopy.
- Steps: 5 thin lit treads and a landing, moved to where the photo has them.
- 12 views with inside faces painted red: hedge ends, window edges, back and south side were open or turned the wrong way. B now shows none, A at most 88 px of 307,200, behind the glass.
- Faces closer than 0.05 studs: none left in either file.

## Round 1
Pair: (the judge fills this in)

| Where | Fault | Reference has / ours has | Measured or seen | Must or later | Cause | Repair | Check again by |
|---|---|---|---|---|---|---|---|

## Repairs that failed
- Copying the second light line at px 210 on the middle floor (a reflection in the photo): hidden behind the strip next to it. The other one, at px 226, works.

## Known to be wrong
- The real building is about 34 studs high, today's boxes 26. The neighbour units will look low beside it.
- Underside of the canopy is 0.8 of the photo's brightness and bluer. Hedge top 0.8.
- Rooms, shop windows and posters are simple drawings. The posters are our own.
- The steps and the terrace reach about 4 studs past the outline of unit 1 to the north.

## Not judged, not checked
- Never seen in Roblox. The glow masks are separate pictures (`_glow.png`), not inside the .glb. Their strength must be set in Studio and switched by the day cycle.
- Not checked in Roblox: the painted corner shadows (vertex colours) together with a SurfaceAppearance.
- Not checked: clashes with the cars, palms and pavement that stand there today; daytime; phones.
- The maker gave no marks and does not say which version is better.

## Lesson (cause: maker didn't know | tool | brief | judge | not possible)
(after the judge)

Files: `Games/CityLegends/tools/yangon/central_corner/make.py` (`python make.py a` or `b`) and `build.py`; `Games/CityLegends/imports/sync/central_corner_a.glb`, `_b.glb` and their pictures.
Source of the glow rule: Roblox docs, https://create.roblox.com/docs/reference/engine/classes/SurfaceAppearance
