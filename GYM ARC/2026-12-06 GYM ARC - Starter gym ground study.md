---
tags: [gymarc, look, materials, study]
created: 2026-12-06
---
# Starter gym ground: study (6 Dec 2026)

**Owner (6 Dec):** "i think for starter gym's ground, we should make our own texture like how we did for city legend's roads, concrete, pavements".
Method copied from City Legends: [[2026-11-27 Sharp textures - kerbs, pavement, road lines]], [[2026-11-27 Roads - realistic surfaces by road type]] (our own 1024 px colour + normal + roughness maps made in Python, MaterialVariants that take each part's colour, no visible repeat, `OldVariant` for undo). Build log: [[Decisions]] 6 Dec "Starter gym ground". Tools: `Art/Ground/`.

## 1. Where the starter gym is, and every ground surface
New players spawn at `Workspace.SpawnLocation` (6, 0, -26), inside `Workspace.Gym.StarterGym` (shell 88 x 85 studs, x -44..44, z -89..-4). The entrance (`Gym.Entrance`, z ~5) opens onto the town street (`Town.GymFront`, `Town.Street`, z 0..30). Behind the gym is the Christmas yard (snow).

| Surface | Parts (before) | Real thing |
|---|---|---|
| Gym floor | `StarterGym.Shell.Floor` 88x85, built-in Rubber, colour 43,43,43; 20 `Seam` strips on an 8-stud grid (on top, 0.015 above, not z-fighting) | black rubber gym tiles with EPDM fleck |
| Entrance floor | `Gym.Entrance.Floor` 20x16, Rubber 43 | same tiles |
| Lifting platforms (Deadlift, Barbell Row x2 each, OHP, Squat x3) | `Machines.*.Platform.Base` Rubber 32,32,34 (8.56 x 6.06) + `Platform.Wood` WoodPlanks 118,82,54 (3 x 5.7 centre) | Olympic platform: wood centre, rubber impact sides |
| Pull-up platform | `Machines.PullUpBar.Platform` Rubber | rubber mat |
| Floor mats | `Props.FloorMat` Mat + Edge, `Props.StretchingArea` Mat (green) + MatEdge | crumb rubber mats |
| Front pavement | `Town.GymFront.Paving` (3), Pavement beige 201,183,156; `Band` strips; `EntryPad` Concrete | concrete block pavers |
| Sidewalk + kerb | `Town.Street.Sidewalk` / `Curb`, Concrete 185,178,166 / 156,151,142 | broom-finished concrete |
| Street | `Town.Street.Asphalt`, Asphalt 42,43,47 | asphalt |
| Not touched | Xmas yard snow + stone paths (seasonal meshes), treadmill decks (equipment), yoga mats, other gyms | |

Before this, every one of them used Roblox's built-in material look (MaterialService had no override for Rubber / WoodPlanks / Pavement / Concrete / Asphalt). Built-in Rubber is a flat dark smear with no fleck; it reads as "plastic floor".

## 2. The real things
- **Gym rubber tiles:** 1 m x 1 m interlocking or square tiles, 15-40 mm thick; black SBR (recycled tyre) rubber with coloured EPDM fleck. Fleck levels vary by maker: 15% grey fleck is a common spec, up to 35% and 95% colour-fleck ranges ([factoryweights 1m pro fleck](https://www.factoryweights.co.uk/products/1m-x-1m-pro-fleck-gym-flooring), [gymgear 15% grey fleck](https://gymgear.com/?p=9852), [greatmats Sterling 35%](https://greatmats.com/tiles/sterling-rubber-tile-125premium-35.php)). Up close: hard-edged chips of grey/white in a matte, slightly granular black; seams are thin dark lines ("almost invisible when interlocked", [EZ-Lock sheet](https://cdn.shopify.com/s/files/1/0838/3349/files/EZ-Lock_Tiles.pdf)). Wear: smoother, slightly lighter paths where people walk; chalk near the lifting zone.
- **Lifting platforms:** standard 8 ft x 8 ft; oak (or plywood) centre, rubber impact zones either side, polyurethane-finished oak ([York red oak platforms](https://www.ironcompany.com/york-barbell-54230-54231-red-oak-olympic-weight-lifting-platforms), [Rogue 8x8](https://www.roguefitness.com/rogue8x8-oly-platform): 24"x24" crumb or smooth rubber tiles, [Bells of Steel sizes](https://bellsofsteel.us/blogs/content/how-big-is-an-olympic-lifting-platform)). Up close: boards running the platform's length, staggered end joints, a satin lacquer sheen, white chalk dust; the side rubber is dense crumb, no fleck.
- **Street front:** concrete block pavers (rectangular, running bond, sand joints, bevelled edges, each block a slightly different tone); broom-finished concrete sidewalks; asphalt with small stones in dark binder (the City Legends v4 recipe the owner already approved).

## 3. Top games at the game camera
- Rivals ([[2026-11-30 GYM ARC - Rivals study (Silver's Gym, Gym Star, Muscle Legends)]]): Muscle Legends and most gym sims use flat built-in materials or plain colours; the floor carries no detail at the camera, the equipment and VFX do. That is exactly the "cheap" look we want to beat, without going photo-noisy.
- What reads at our camera (phone 844x390, FOV 70, camera ~10-15 studs from the player): about 25-40 screen px per stud on the floor near you, ~90 px per stud when zoomed right in. So maps need ~64 px a stud for the big floor and more on small close-up parts (platform oak 170 px a stud). City Legends' 128-170 targets were for car close-ups on PC.

## 4. Target look (fits GYM ARC's style)
GYM ARC is stylised and clean (readable shapes, saturated UI, Roblox avatars), so the ground must be **sharp and hand-made but calm**:
1. One clear idea per surface, readable at the camera: fleck on the gym floor, boards on the platform, blocks on the pavement, stones in the asphalt.
2. Hard-edged detail (chips, stones, joints), never blurry noise (City Legends lesson: make grain crisp and small, not big).
3. Low-contrast large variation (wear blotches 3-8 studs) so the repeat doesn't show; no unique features (cracks, big stains) inside a repeating tile (they repeat as a pattern).
4. Near-neutral colour maps; the part colour sets the shade (part colour = old colour / map mean, so the gym keeps its brightness).
5. Phones: 6 sets x 3 maps at 1024 px (no 2048), base materials unchanged (footstep sounds stay the same).

| Set | Variant | Tile | px a stud | Look |
|---|---|---|---|---|
| Gym floor + entrance | GA_GymRubberTile (Rubber) | 16 studs | 64 | black rubber, ~14% grey + ~1.6% white hard chips, soft foot-wear blotches, matte (0.88), chips a bit glossier |
| Platform sides, pull-up platform, mats | GA_RubberCrumb (Rubber) | 8 | 128 | dense crumb granules, dark gaps, matte |
| Platform centre | GA_PlatformOak (WoodPlanks) | 6 | 170 | 0.75-stud oak boards, wavy sharp grain lines, staggered joints, light chalk, satin (0.42) |
| Front pavement | GA_FrontPavers (Pavement) | 16 | 64 | 2x1-stud blocks, running bond, bevels, sand joints, per-block tone |
| Sidewalk, kerb, entry pad | GA_Sidewalk (Concrete) | 12 | 85 | broom lines, pores, faint stains, continuous (no joints) |
| Street | GA_StreetAsphalt (Asphalt) | 16 | 64 | City Legends v4: hard 1-3 px stones, few pale chips, glossy stone tops |

Map preview (1:1 crop on top, 2x2 tiles below): `Art/Ground/maps/` (`preview_sheet.png`).

## 5. Owner corrections (7 Dec) and the final floor
1. v1 (fleck, table above): "looks more like white dust scattered across the floor and the grass blends in with the scattered white dust floor".
2. "i think the white dust should be darker" -> v3b: dark-grey fleck on 4-stud tiles.
3. The owner's picture, "this floor would be nice for starter gym" (`Art/Ground/refs/2026-12-07 owner floor reference.webp`). It replaces the fleck direction: big dark charcoal tiles (~1.2 m = 4 studs against the treadmills), each tile its own tone with soft mottled cloudiness, thin crisp dark seams, no fleck, satin finish (lights smear in it), slight wear. Built as **GA_GymFloorTile**: 8x8 tiles of 4 studs in one map (32 studs a tile, 64 tones before a repeat), roughness 0.44-0.56 per tile.
4. The "grass" = the green stretching mat: now **GA_StretchTurf** (short blades), its own green, dark crumb edge.

Reference | before | after (phone framing): ![[Art/Ground/shots/trio_reference_before_after.jpg]]
