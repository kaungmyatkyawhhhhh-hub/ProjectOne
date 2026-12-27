# Road wear: what real Yangon main roads look like, and what we built (27 Dec 2026)

Why: seven blind judges (real photo or game?) named the road first or second in every picture: "the same grain everywhere, no tyre marks, stains, patches or cracks, the car sits on a clean plane".
Owner's rule: like Yangon but a clean version. No metal plates, no symmetrical panels, no holes. The asphalt keeps its own colour.

**State: files ready, NOT in the game yet.** Nothing was tested in a Play. Everything below about looks comes from an offline picture.

## Measured in 12 real views
Percent = how much darker it looks on the picture than the asphalt beside it.

| What | Numbers |
|---|---|
| Wheel paths | From a driver's eye and from above they melt into **one broad dark band per lane**, 55 to 60 % of the lane wide (2 m of 3.5 m), soft edges. 15 to 17 % darker (Sule Pagoda Road), 15 to 19 % (Kabar Aye), 18 to 30 % (Pyay Road) |
| Beside the lane lines | Pale, dusty stripes stay: nobody drives there |
| Long strips of newer asphalt | 30 to 45 m long, 1.5 to 2.5 m wide, straight edges, a little askew, 20 to 22 % darker |
| Blotches | About 8 x 3 m, no clear edge, 10 % darker |
| Joints and cuts across | Straight and thin, 4 to 5 % darker |
| Cracks | Thin, mostly not sealed, low contrast |
| Dust at the kerb | 12 % paler, warm, 0.5 to 1 m wide |
| Per 100 m of a six-lane road (counted by eye, rough) | 1 long strip, 1 to 2 patches, 1 joint or cut, 2 to 3 cracks, several blotches |

Views (looked at only, no picture kept in the vault):
- Wikimedia Commons: [Pyay Road](https://commons.wikimedia.org/wiki/File:Pyay_Road.JPG) (driver's height, the best one), [Sule Pagoda Road](https://commons.wikimedia.org/wiki/File:Sule_Pagoda_Road.jpg), [Yangon Downtown](https://commons.wikimedia.org/wiki/File:Yangon_Downtown.JPG), [Pyay Road and Hantharwaddy roundabout](https://commons.wikimedia.org/wiki/File:Pyay_Road_and_Hantharwaddy_Roundabout.jpg), [2021 street view from above](https://commons.wikimedia.org/wiki/File:CDM_Myanmar_2021.jpg)
- Google Street View, Kabar Aye Pagoda Road (Jul 2022): 16.8345,96.1553; 16.8362,96.1557; 16.8352,96.1555; 16.8385,96.1560; 16.8340,96.1552; 16.8405,96.1561. Flyover 16.8225,96.1545 (2018). Sule 16.7770,96.1585 (2018)

## Lesson
**Roblox mixes see-through layers in linear light.** A black layer of alpha 0.18 looks only 8 % darker, not 18 %. For 20 % darker it needs alpha 0.39. That is why the wear layer of 26 Dec (`lane_wear.png`) was there all the time and nobody saw it.

## Built
1. **`lane_wear_v2.png`**: a new picture for the wear meshes that already lie on the roads (344 `RMeshW`). One broad band, 14 to 20 % darker, heavier stretches 20 to 28 %, soft edges, oil drops. No new parts and no new draw calls.
2. **`src/client/RoadWear.lua`**: 60 flat Beams (30 in low-end mode), made once and moved to what is near. Patches, long strips, cuts across the road, sealed cracks, paving joints, heavier stretches, always one before a stop line. The place decides the mark, so everybody sees the same one, always. In low-end mode the wear meshes are hidden, there the Beams draw the lane bands close by.
3. Pictures: `tools/roads/road_wear.py` (own drawings, seeded). Check without Studio: `tools/roads/look.py` (picture) and `look.py count`, `look.py drive normal 1`, `look.py drive low 1` (numbers; runs the real module on the real lanes).

What it comes to over the whole town (1,411 km of lane), per 100 m of a six-lane road: 0.5 strips, 1.0 patches, 0.3 cuts, 1.1 joints, 2.7 cracks, 3.5 heavier stretches (stop lines in this count are stand-ins).

Left out on purpose: the pale dust at the kerb. A pale Beam may glow in a tree's shadow; a nearly black one only takes light away and is right in any light.

## To check in a Play
- Do the marks lie on the road without flicker (slopes, bridge decks, over the paint)? Does a cut across darken the lane paint too much?
- At night, under the lamps' light patches (`LampPools`): the order of the two layers.
- Script time while driving (goal 0.3 ms a second): not measured. Offline it asks for 15 to 45 short rays and 110 to 280 property changes a second. In Studio's Edit mode, with a Play running beside it, 89 such rays took 24 seconds once: measure the rays first (`LampPools` uses the same kind).
- Blind judges again, with this on and off (`workspace` attribute `RoadWearOff`).

Found on the way: `YgnRoadAsphaltWet` still has 16 studs per tile, the dry one 5. In rain the stones grow three times.

## Undo
- Marks: `Config.RoadWear = false`.
- Lane bands: put `rbxassetid://89090450345943` back as ColorMap of the wear meshes' SurfaceAppearance.
