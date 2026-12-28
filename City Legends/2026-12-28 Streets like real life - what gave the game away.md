---
tags: [city-legends, look, buildings, streets]
created: 2026-12-28
---
# Streets like real life: what gave the game away

Owner (28 Dec): "the buildings and map doesnt look like its from real life when posted on social media. it must look identical to real life and we need people to think its not a game and think its real life but with roblox characters". The trailer waits for this.

**Method:** our street at noon next to nine real Yangon photos from the same height, every difference written down and ranked, the biggest one repaired first, new picture from the same spot.

## The ranked list, and what was done
| # | What gave it away | Real Yangon | Repair |
|---|---|---|---|
| 1 | Postcard sky with big hard clouds | pale soft blue, nearly white over the roofs, few thin clouds | `tools/sky/sky_real.py`: new day sky, thin clouds, low pale skyline |
| 2 | Sun straight above, no side light | December noon: 50 degrees, from the south | `DayCycle`: latitude 60 by day, 30 at dawn and dusk as before |
| 3 | One beige block per street | a new house every 7 to 14 m: own colour, roof edge, pipes, AC units | `YangonKitData` (`KD.LOTS`): the long blocks are cut into houses while they are built. No map change |
| 4 | Candy colours | old distemper paint: pale, a little grey, rain streaks | `KD.LOT_COLOURS` |
| 5 | Nearly every shop shut at noon | open, deep, dark inside, full of goods, a white tube light | eight shop pictures of our own on one sheet (`shop_quads.py`, `SHO_shop1..8`), in every opening; they light up at night |
| 6 | All awnings the same bright blue | faded slate, tan, rust | `KD.CLOTH`: a tint per lot |
| 7 | Houses hung in the air on slopes | a stained concrete foot | a foot under every wall |
| 8 | White concrete lanes | grey-beige | concrete road meshes darker (`RMeshRC`, 0.68, 0.66, 0.62) |
| 9 | Myanmar Plaza flat white, black flat glass | beige granite bands, cream ledges, tinted glass that mirrors the sky | `FacadeApply.luau` + `facade_maps.py`. `M.undo()` gives the white back |
| 10 | Purple sky from 19:15 to 20:45 | near black | the night picture starts at 19:24 |
| 11 | No parked cars at all | both kerbs full | `parked_1to1.py` (below) |

## Two tricks worth keeping (every game)
- **Glass towers: let every pane lean a hair.** Up to 1.2 degrees in the normal map, metalness 1, the part's colour is the mirror tint. The sky breaks from pane to pane, and a flat box turns into a building. No extra triangles.
- **A shop needs no room behind it.** One flat picture 0.17 m inside the opening, dark at the edges and to the back, reads as a deep shop from the street.

## Lessons
- Test pictures in Studio look flat unless the player has the attribute `TestLowEnd` = false (Auto picks the low look there: no sun shadows).
- Checked cloth in a picture is read as a printed code by our upload check. Leave it out.
- A metal mirror tint must be light (150 to 200). Below 130 the windows become black holes.
- The owner had set Myanmar Plaza white on 16 Nov. The photos say granite. His newest words went before the old ones; undo is one call.
- Chrome runs on the owner's other PC, so its downloads land there. A picture comes over by showing it 1:1 in the page and saving two zoom screenshots.

## Blind tests (fresh judge each time, ours mixed with real photos)
| Round | Ours taken for a photo | Judge's sureness that ours is a photo | Real ones |
|---|---|---|---|
| 1 (before walls and ground) | 0 of 5 | 1-4% | 95-99% |
| 2 (after walls and ground) | 0 of 4 | 3-6% | 98-99% |

**Not passed.** Round 2 found convincing: signs, stained walls, cables, street depth, stocked shops. Still wrong, worst first: road surface (pale, one even
pattern, pavement the same), no life (people, stalls, motorbikes), plastic cars in cloned rows, repeated shallow windows, light too flat.

## What was found and changed after round 1
- **Blurry walls:** the two weathered wall materials had blurry grey bars. New maps with fine mould drips, flaked paint and cracks (`tools/yangon/city/grime_maps.py`),
  28 studs a tile. In with `GrimeApply.luau` (has an undo).
- **Blurry lanes:** each concrete street mesh had ONE picture stretched over 64 studs. Now a shared material at 26 studs (Organic pattern hides the repeat).
- **White van windows:** the repaint also painted the detail part (glass, lamps). Only bodywork is painted now.
- **Parked cars:** 13,740 along the kerbs, 60 around the camera at most.
- **Draw calls** (`SceneDrawcallCount`, wait 15-20 s for streaming first): shop pictures 20, plinths under 12, tints none. The Central's stickers cost about
  215 draws downtown only because the test player had started beside it: it is 20,000 studs away and streams out (Opportunistic) on a phone. For true numbers
  start the test in the street you measure.
- Lesson: hiding a whole group to measure it misleads, because what was behind it gets drawn.
- Owner, 28 Dec: do not study only their own clips; look up more videos and photos from everywhere.

**Saved as version 3238** (28 Dec, SHORT check 14 of 14 PASS, not published).

## 28 Dec, evening: house fronts, ground, night (after 3238)
- **House fronts** (AC units, tin hoods, dishes, washing, cages, plants, cables, mildew under sills): 13 templates `HNG_h*` in `YgnKit.Templates`, one picture sheet.
  `KD.HANG` says per house kind which windows are free; `hangOn` in `YangonKitData` hangs them. Only built within 450 studs. Cost downtown on this PC: about 80 draws
  and 0.01M triangles, 60 fps with and without. Undo: `KD.HANG_SHARE = 0` keeps only mildew, cables and shop eaves.
- **Lesson, imported meshes stand right way round here.** I turned them half round and saw black undersides from above. Test: read a known face (the AC fan) with
  `EditableMesh` and look which way its normal points. Do not switch `DoubleSided` on to hide it.
- **Lesson, soft see-through pictures:** a SurfaceAppearance with AlphaMode Transparency on a part with Transparency 0 is drawn in 4 or 5 hard steps. That made the dark blots
  on all main roads. Part Transparency 0.02 = truly soft (344 `RMeshW` lane-wear parts, mildew sheets).
- **Lesson, night sky:** Roblox shows a night sky picture about 5 times darker than the file. Draw it brighter (`sky_real.py`).
- **Ground under pavements** raised to just below the drawn pavement (`PaveGround28`), 648 slabs over deep holes (`PaveSink28`), grass poking through the road cleaned
  (`RoadPoke26`: 101,374 points to 51). Eight spots that used to swallow the car: it stands on the pavement and drives.
- **Underground car parks:** the ramps were invisible staircases; smooth slabs now (`RampSmooth28`).
- **Ground not loaded yet:** the car stays on a safety floor and slows until the ground is there (`Driving/Step.lua`).
- **Calmer lane surface** (normal 114772951342659), a dark shadow under every parked car, stalls on the footway (`FootwayKit`).
- **Lanes** (judge's number one): `tools/roads/lane_life.py` + `LaneLife.luau`: patches, cracks, oil and dirt as one see-through picture over all 413 concrete streets. The
  street meshes' own coordinates run along the lane (64 studs a picture), so it lines up. No extra draws measured (1,801 to 1,802).
- **Blind round 3** (fresh judge, before the lane layer): 0 of 3 (1-3%), real ones 98-99%. The view from above "at small size could pass at first glance". Left, worst first:
  no people (owner took the walkers out), cars (flat lamps, no dirt), the clean kerb strip under parked cars, repeated signs and shutters, night light too even.
- **Invisible walls:** 183 taken out. 50 lanes past the last suspicious spots driven by a script in Play: every stop looked at was concrete you can see. 70 lanes not driven.
- **Lesson, test switches:** `testOff` put back the Config from BEFORE the test, over a newer one. The one-button check caught it. Now it only turns the switch itself back.

**Saved as version 3250** (28 Dec evening, SHORT check 14 of 14 PASS, 329 scripts equal to the files, not published).
