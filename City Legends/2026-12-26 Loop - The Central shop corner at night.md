# Loop: The Central, shop corner at night (26 Dec 2026)

Reference: `refs_2026-11-27/IMG_0797_photo.jpg` (owner's photo, 20 Nov 2026, 19:22). Second angle, for depth only: IMG_0798.
Ours, same camera and size (720 x 960), in the lead's scratch folder `loop_corner`: `a.jpg` and `b.jpg` (round 1), `a2.jpg` (version A after the repairs of round 2). They are Blender renders, not the game.
Blind here: sound, driving, fun, frame rate, daytime.

**In the game since 27 Dec (version 3047)**, `TheCentral.Corner27`; the 36 old parts wait in `ServerStorage.TheCentral_old.Corner27`. Tool: `tools/yangon/central_corner/Place.luau` ("undo" puts all back).

![[2026-12-27 The Central, shop corner in the game (day, night).jpg]]

Learned while placing it:
- **Night colours need day colours too.** One rule turned the night picture into the day picture: the hedge became mint, the dark block violet. Unlit pieces now have their own day colour.
- **White boxes floating at a new building at night = the lit windows of the ordinary house that stood there before.** They are one mesh per map square (`Buildings.Night.Cell_*.NWH`). Cut them out, keep a hair-thin triangle at the old edge so the mesh keeps its size. Same suspicion: the white squares beside the Novotel.
- Judge in a Play: in Edit the camera holds a preview of ordinary houses that hides the front.

## Which place in the game
North block of The Central Boulevard, its north-west corner on Kabar Aye Pagoda Road. In `TheCentralData.units`: units 1 and 2 are the CB BANK glass building (its north wall runs on over units 8 and 9 behind), units 3 and 4 are the dark block with two shops.
How we know: the camera was solved from the photo (error about 2 px). The tower outlines from OpenStreetMap, seen through that camera, land where the towers stand in the photo. The south block does not fit.
Zero point of the model: x 1.4, y 0 = world x 34999.5, z 25096.9 (line between units 2 and 3). Height 0 = shop floor, 1.3 studs above the game's paving (the photo has steps and a terrace there). 3 studs = 1 metre.

## The two ideas
- **A, real depth:** rooms behind clear glass, bars, solid letters, open windows with slats. The strips stand a second time behind the glass, so their reflection moves when you walk.
- **B, one drawn night picture:** flat walls with glass, rooms and strips painted on. Real relief only at the curve and north side, ledges, canopy, piers, pylons.

## Facts of the reference
Measured in the pictures at 720 x 960. "Start" is read from the build script, not from a game picture.

| # | Fact | Reference | Start | Round 1, A | Round 1, B | Round 2, A |
|---|---|---|---|---|---|---|
| 1 | Heights in px, sign band : middle floor : top floor : visible ground floor | 21 : 65 : 45 : 58 | 2 floors, no band | 21 : 62 : 43 : 59 | 21 : 62 : 44 : 58 | not measured again, no height was changed |
| 2 | Warm upright strips: near volume 8 up and 7 down, far volume 5 and 3 | 23 | 0 | 23, each within 3 px | 23, each within 3 px | 23, not moved |
| 3 | Blue band, left to right end in px; share of its length past the start of the curve | 194 to 443; 49% | no band | 195 to 445; 48% | 192 to 443; 48% | 190 to 445; 49% |
| 4 | Signs (2 big CB BANK, logo box, 2 shop names, 2 blade signs) | 7 | 4 | 7 | 7 | 7 |
| 5 | Share of the front brighter than 110 of 255 | 32% | not measured | 30% | 31% | 31% |
| 6 | Brightness, strip : lit panel : dim panel : dark glass : dark block | 4.3 : 2.3 : 1.2 : 0.7 : 1 | not measured | 4.4 : 2.3 : 1.1 : 0.8 : 1 | 4.2 : 2.3 : 1.2 : 0.7 : 1 | 4.2 : 2.2 : 1.1 : 0.7 : 1 |
| 7 | Colour of the blue band (red, green, blue) | 1, 24, 247 | none | 10, 35, 251 | 11, 34, 250 | 11, 35, 251 |

## Must stay
1. Place: on units 1 to 4, on the same street line.
2. Outline: the street front of units 3 and 4 stays 55 studs wide. The bank front is 34.6 studs in the photo; OpenStreetMap gives 44.3 (probably the canopy or the terrace), the rest is terrace and steps.
3. Cost: at most 12,000 triangles, 8 meshes, 3 textures of 1024. A: 6,347 triangles after round 2 (6,251 before), 6 meshes, 3 textures. B: 3,073 triangles, 4 meshes, 2 textures.

## Repaired by the maker before handing over
- Far volume had its floors 4 studs too low: the photo has a short top row and a higher lower row.
- Brick was 1.7 times too bright, hedge 1.3 times, a dark brown panel beside the strips on the curve 2.4 times (now 1.5 in A, 1.2 in B).
- The warm light line sat at the wall; along the street it runs at the edge of the canopy.
- Steps: 5 thin lit treads and a landing, moved to where the photo has them.
- 12 views with inside faces painted red: hedge ends, window edges, back and south side were open or turned the wrong way. B now shows none, A at most 88 px of 307,200, behind the glass.
- Faces closer than 0.05 studs: none left in either file.

## Round 1
Pair: version A won. Two fresh judges, both orders, both knew the trap pair of two equal pictures. Version B is dropped, its files stay.
The judges named as good, so they had to stay: the rounded gold corner of two floors that fades to grey at the right, the uneven spacing of the strips, the blue band with its logos.

| Where | Fault | Reference has / ours has | Measured or seen | Must or later | Cause | Repair | Check again by |
|---|---|---|---|---|---|---|---|
| Gold strips | Hard bars, no soft glow | Glow melts into the panels / sharp edge | Measured, see 1 below | Must | The panels were painted without the strips' light, the strip was a thick glowing bar | Thin glowing core on a bronze fin with painted light, measured light curve on the panels | Brightness across the same strips |
| Shop letters TEMPO, MODA | Too dark, no glow round them | 219, 228, 246 / 182, 179, 189 | Measured, see 2 | Must | Letters thinner than in the photo, board plain | Fatter letters, painted glow on the board | Letters and board apart |
| Bank, ground floor | Flat cream boards | Lit room with depth, uneven light / flat boards | Seen; middle and spread were equal already (181, 177, 137 against 189, 188, 141) | Must | One wall with one light | Real rooms behind the door and the dark window, each blind with its own lamp, posters, posts | Judge's eye; bright and dark zone, see 3 |
| Light line of the canopy | Thin and lilac | 150, 130, 108 / 127, 109, 122 | Measured, see 4 | Must | Underside too blue, line too thin | Warm underside along the street, line spills on the band below | The same rows of pixels |
| Dark block, upper wall | "Too light and too blue" (all four judges) | 51, 55, 84 / 55, 55, 82 in one box in the middle; top 37, 42, 71 / 48, 46, 68, foot 80, 76, 97 / 82, 77, 98 | Measured too little: **the judges were right**, the photo fades upwards, ours was even | Must | The lead measured one box | Round 3: fade in the paint | Top, middle and foot |

Left alone on purpose: road, far right shop, surroundings (the game has its own).

## Round 2, repairs on A (maker's numbers, no marks)
Red, green, blue or brightness, 0 to 255.

| # | Measured | Photo | Round 1 | Round 2 |
|---|---|---|---|---|
| 1 | Across a strip of the upper floor (px 297 to 304) | 89, 117, 158, 216, 250, 192, 138, 141 | 157, 134, 126, 237, 243, 233, 129, 105 | 143, 110, 153, 216, 247, 202, 135, 136 |
| 1 | Across a strip of the middle floor (px 320) | 72, 110, 155, 199, 247, 228, 96 | 94, 82, 90, 193, 244, 240, 137 | 101, 94, 137, 191, 241, 228, 97 |
| 1 | Wall between the strips, spread of ours against the photo in stops: upper, middle, light band over the shop line | 0 | 0.66, 0.77, 0.83 | 0.13, 0.23, 0.09 (all three 0.09 under the photo) |
| 1 | The same on the far volume, upper and lower | 0 | 0.73, 1.03 | 0.36, 0.53 |
| 2 | Letters, brightest quarter | 246, 255, 255 | 235, 242, 255 | 249, 254, 255 |
| 2 | Letters with the board round them | 190, 191, 210 | 167, 158, 182 | 190, 177, 200 |
| 2 | Board between the letters | 112, 126, 180 | 91, 96, 151 | 115, 121, 163 |
| 3 | Bright zone (blinds) | 186, 170, 135 | 206, 188, 141 | 189, 172, 133 |
| 3 | Dark zone (round the corner) | 88, 77, 91 | 89, 76, 82 | 88, 74, 85 |
| 3 | Door | 117, 111, 100 | 122, 109, 96 | 142, 128, 110 |
| 4 | Light line, street | 153, 126, 104 | 129, 108, 118 | 165, 135, 118 |
| 4 | Light line, north side | 233, 199, 177 | 147, 136, 206 | 214, 186, 201 |

Also changed: hedge 1 stud nearer to the building, because the parked cars of the game would touch it. Both ends of the terrace are closed.
Mesh check: no two faces closer than 0.05 studs, also not against the old boxes that stay. 3D gate: exit 0, 6,347 triangles.

## Round 2, judged (27 Dec)
A tie: one judge took round 2 ("sure": the gold light fades across the panels, letters glow), the other round 1 ("a little": posters blue, no lines on the blinds). Measured: round 2 is closer in the blinds (188,171,134; was 208,188,141, now 194,175,133), the gold and the canopy line, and worse in the posters (photo 153,203,241; was 148,193,239, now 175,216,246).

## Round 3, the last one (27 Dec, by the lead: four changes in the paint only)
1. Posters back to blue. 2. The dark block's wall fades from the canopy's light to nearly black and gets bluer towards the top. 3. The blue light fills the window. 4. The violet panel by the steps 81,66,134 as in the photo (was 73,56,155).

| Place | Photo | Round 2 | Round 3 |
| --- | --- | --- | --- |
| Left poster | 153, 203, 241 | 175, 216, 246 | 154, 194, 241 |
| Right poster | 139, 195, 242 | 173, 215, 247 | 153, 193, 240 |
| Dark wall, top | 38, 43, 72 | 52, 52, 77 | 39, 44, 73 |
| Dark wall, middle | 49, 53, 82 | 54, 54, 80 | 46, 49, 78 |
| Dark wall, foot | 80, 76, 97 | 82, 77, 98 | 82, 77, 97 |
| Dark wall, top right | 37, 41, 68 | 51, 51, 77 | 36, 41, 71 |

Triangles 6,347 as before, model_gate exit 0.

**Judged: a tie again** (one judge round 3, one round 2, both "a little sure"), and both only looked at the dark wall: "navy blue" and "too light". Measured over the whole right block: photo 41,46,78, ours 44,46,75, so the wall is right. What stands around it is not: the tower behind is 33,38,58 in the photo and 23,18,22 in our Blender picture. Beside warm black the same colour looks blue. The tower is only a stand-in, not part of the model.
**Kept: round 3** (closer in every measured place, posters right again). Three rounds are the limit. The last comparison is done in the game, with the game's own tower and sky behind it.
Can wait: brick pillars of the shops a little too pink (photo 107,83,91, ours 109,81,77: too little blue).

## Repairs that failed
- Copying the second light line at px 210 on the middle floor (a reflection in the photo): hidden behind the strip next to it. The other one, at px 226, works.
- Round 2: light painted on both sides of every fin. Along the street fine, on the north side the strips looked like thick tubes (100 to 190 where the photo has 60). There the side is dark bronze now.
- Round 2: the first light curve took the lamp post in front of the photo's wall for light on the wall and made a bright stripe at the right end. That stretch is left out now.
- Round 2: the first lamp behind the door made the door too bright (173, 156, 126). Darkened, still above the photo.

## Known to be wrong
- The real building is about 34 studs high, today's boxes 26. The neighbour units will look low beside it.
- Underside of the canopy is 0.9 of the photo's brightness, the light line on the north side still a little lilac. Hedge top 0.85.
- Far volume: its leftmost strip is darker than in the photo (0.69), the panel beside it brighter (1.6).
- The door is 1.2 times as bright as in the photo.
- Rooms, shop windows and posters are simple drawings. The posters are our own.
- The steps and the terrace reach about 4 studs past the outline of unit 1 to the north.

## In the game: Place.luau (written, never run in Studio)
`Games/CityLegends/tools/yangon/central_corner/Place.luau`, Edit only. MODE look, do, undo. The table IDS at the top is empty, "do" refuses without it.
- Parks 26 old parts in ServerStorage.TheCentral_old.Corner27: 4 each of Unit, Roof, RoofUnit, Canopy, Sign, and 3 old pylons with their glow. The third pylon was made with unit 5, but stands in the new floor.
- 6 meshes, 26 invisible boxes, 2 lamps without shadows (3 old lamps go). Only the shell casts a shadow. Streaming Default.
- Night: tags FacadeNight with attribute Glow, LampGlow, LODLight and DayOff. WorldFx switches them already, no new loop.
- **Open question for the lead:** units 8 and 9 stand back to back with 1 and 2, inside the back half of the new bank. Unit 8 sticks 9.7 studs out of its north front and hides the far volume of the photo. `BEHIND = "park"` parks them too, then the walking street behind sees the bank's plain back wall.
- No prompt, seat or shop door was found near units 1 to 4 in the source files. "look" searches the real place again.
- Tested outside Studio with a small stand-in on the old row's data: look changes nothing, undo gives the same list of parts and places as before, wrong counts and a prompt on an old part make "do" stop.
- The 7 things to check first, each with its Luau line, are at the top of the file.

## Not judged, not checked
- Never seen in Roblox. The glow mask is a separate picture (`_glow.png`), not inside the .glb. Its strength at night, 1.55, is worked out from the game's exposure (2.6 / 2^0.75), not seen.
- Not checked in Roblox: the painted corner shadows (vertex colours) together with a SurfaceAppearance.
- Worked out from the data, not seen: clashes with the cars, palms and paving that stand there today.
- Not checked: daytime; phones.
- The maker gave no marks and does not say which version is better.

## Lesson (cause: maker didn't know | tool | brief | judge | not possible)
- **Judge and tool:** the lead measured one box in the middle of a wall and called the judges wrong. Several judges with the same fault are right: measure top, middle and foot.
- **Maker:** a repair made one thing better and a neighbour worse (the posters went pale while the letters got brighter). Measure the "must stay" list again after every round, not only the repaired places.
- **Tool:** the stand-ins in the test picture (tower, sky, ground) need the reference's colours too, or a right colour looks wrong beside them.

Files: `Games/CityLegends/tools/yangon/central_corner/make.py` (`python make.py a` or `b`), `build.py` and `Place.luau`; `Games/CityLegends/imports/sync/central_corner_a.glb`, `_b.glb` and their pictures.
Source of the glow rule: Roblox docs, https://create.roblox.com/docs/reference/engine/classes/SurfaceAppearance
