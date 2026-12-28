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
- **Draw calls** (`SceneDrawcallCount`, wait 15-20 s for streaming first): shop pictures 20, plinths under 12, tints none. The Central's ~304 Texture decals cost about
  215 draws even seen from downtown: turn them into materials.
- Lesson: hiding a whole group to measure it misleads, because what was behind it gets drawn.
- Owner, 28 Dec: do not study only their own clips; look up more videos and photos from everywhere.
