---
tags: [city-legends, yangon, realism, buildings]
created: 2026-11-27
---
# Buildings: real glass, stained walls, less blocky (27 Nov)

Owner, 27 Nov: "also make the buildings look less blocky and more realistic to real life". Goal: next to the TorqX Racing reference ([[2026-11-26 Study - TorqX Racing TikTok (what makes it look real)]]) our buildings read as flat white boxes with window patterns, and white walls blow out in the sun. Checked against walk-up photos (`Games/CityLegends/build/landmarks/refs/kit/walkup_apartment/`: Yankin 5-storey blocks, Sakura roofscape) and the palette in [[2026-11-16 Critique - Yangon kit vs real photos]]. Real walls read 15-35% darker than their paint, with rain and mildew streaks. Saved in Studio (glass pass v2289; v2 saved 07:42 UTC), **not published**. Landmarks were not touched.

## Current state
**Walls**
- Kit walls KW0-KW7 / KWB: `YgnRenderWeathered`, 36 studs a tile (`tools/yangon/city/render_weathered.py`, `KD.VARIANT`). Plain side / party walls: `YgnRenderWeatheredSide`, 48 studs a tile (`KD.SIDE` in `YangonKitData`, B records).
- Newer and villa-type panels (house, villa, condo, condo bands and tops: 144 panels) keep the clean painted render: attribute `MV` on KWX templates (`kit_walls_clean.txt` written by `kit_walls.py`, `KitGlassApply.clean`).
- KWG / KWD2 / KWC keep `YgnRenderStained` on purpose (stained colonial fronts, real on Merchant Rd and Pansodan).
- Grime is vertex stains, darker: streaks under slabs and roof edge (KST 0.66 -> 0.5, KSU 0.84 -> 0.74), top storey (KGM 0.93/0.88/0.8 -> 0.88/0.82/0.74), AC drips (`kit_panels.WALL_K`).
- Wall colours toned down (38% of shell walls were near pure white: 50,193 KW6 and 24,738 KW4 of 197,146 shell parts): KW6 255,252,243 -> **222,212,194**; KW4 226,248,255 -> **200,208,204** (it read sky blue in shade); KW0 trim 252,255,250 -> **226,224,216**. Applied to kit colours, Edit tool, shell generator and 74,931 Studio shells.

**Glass**
- Window glass is its own kit piece KGG next to each panel's KGR (before, it was baked into KGR with grilles, signs, shutters: Metal + YgnSteelPainted, read navy-black). 453 panels rebuilt from saved keys (old KGR = new KGR + glass, triangle counts match); 423 have glass (10 model uploads).
- **Glass material, slate blue-grey (70,78,84)**, no shadow. FacadeNight panes 0.09 studs in front still light.
- Rejected: glossy MaterialVariant on KGR (uploaded image 115891737570275, roughness ~0.16: no visible change); Reflectance on KGR (ignored with a variant; without it signs turned blue); SmoothPlastic + Reflectance 0.15-0.3 (flat royal-blue paint, Roblox reflects only the sky).

![[2026-11-27 Building fronts - rejected, SmoothPlastic + Reflectance glass reads as blue paint (Play).jpg]]

**Roofs and shape**
- Flat roof slabs (KCO): `YgnConcreteStained`.
- Roof slab lip 0.32 x 0.32 m from H - 0.1 with end caps; walk-up floor slab edges 0.18 x 0.22 m (were 0.12 x 0.15). `kit_panels.py` (`lip`, `ROOF_LIP`, `FLOOR_BAND`, `parapet(heavy=)`) -> `city/kit_walls.py` -> 6 Models -> `KitGlassApply` (KWX branch; 520 wall templates). Triangles 277,890 -> 279,026 (+0.4%), 0 parts. Colonial rows keep their cornice; tower crowns keep the light band (the lip flickered).
- Far shells: mottling and streaks under floor slabs (`shell_facades.weather()`, about 40% lighter in v2), new ColorMaps for `YgnShell<Set><0-3>`; windows, normal and roughness maps unchanged. Shell windows already had recess normals and glossy glass.

**Ids** (`tools/yangon/city/kit_walls_ids.json`: `models_v2`, `render_weathered`, `shell_color_v2`): colour maps in use front 89183000986470, side 82472838975172 (the first side upload gave HTTP 502). The first 6 model uploads had the lip on tower crowns and are unused.

## Cost
- Glass pass: spawn FPS (PC, capped 60) 59.5 -> 59.0; parts 45,779 -> 45,685; about 430 glass parts near spawn, about 2,800 in busy downtown within 1,000 studs.
- Kit parts within 1,000 / 300 studs (before -> after lip): township street 7,324/926 -> 7,639/926; rooftops 8,330/1,035 -> 8,822/1,035; downtown 9,298/803 same; Kabar Aye spawn 1,767/62 -> 2,027/64. Near counts in v2 unchanged; differences are streaming. PC FPS 55-60 in v2.
- `kit_flicker_test.py`: P1 kit 436 pieces 0 pairs (2 old KWC compound-wall pairs); P3 kit 392 pieces 0, but 60 old pairs across `market` panels (p2ad0ddb1, p5e64db40, p60ee56fa, p89865b18) crossing around (30090, 19, 45175).

## Open
- **Fix the crossing market walls in P3** in `buildings_1to1.py`.
- Not measured on a phone. Far shell maps not checked in Play from a distance.
- Glass reads as tinted, not mirror (no local reflections).
- Spawn view is mostly landmarks (Myanmar Plaza, Myanmar Centre, Sedona), so it barely changes.
- Vertex streaks are rectangles, blocky up close. My read of v2: downtown good; township street a bit clean (cold blue is partly `DayCycle` noon light). If it needs to be dirtier, raise `WALL_K`, not the wall map.
- Villa plain side walls still use the side render (B records have no archetype).
- New districts: run `kit_glass.py` + `KitGlassApply` (and `kit_walls.py`) for new panels, or a full `buildings_1to1.py` run (writes KGG and the lip).
- Fresh meshes take a few seconds to load (roofs without walls at first).
- (Resolved) After a Play test PlayerData was on `CityLegends_test`; put back to `CityLegends_v1`.

## History (same day)
1. Glass pass (v2289): glass split, three wall colours.
2. Less blocky v1: stained render (`YgnRenderStained`, 9 studs) on all kit walls, concrete roofs, lip, weathered shells.
3. v2 after review (walls read cold blue-grey and grimy, 9-stud repeat showed): the weathered renders above.

## Pictures: glass pass (before / after)
`2026-11-27 Building fronts - <spot> (Play) - before.jpg` / `- after.jpg` for township street noon, 17.30, night, downtown street noon, Kabar Aye spawn noon.
![[2026-11-27 Building fronts - township street noon (Play) - before.jpg]]
![[2026-11-27 Building fronts - township street noon (Play) - after.jpg]]
![[2026-11-27 Building fronts - township street 17.30 (Play) - before.jpg]]
![[2026-11-27 Building fronts - township street 17.30 (Play) - after.jpg]]

## Pictures: less blocky (Play, noon)
| Spot | Before | After |
|---|---|---|
| Township street (34640, 50, 28376) looking west | ![[2026-11-27 Buildings less blocky - township street noon (Play) - before.jpg]] | ![[2026-11-27 Buildings less blocky - township street noon (Play) - after.jpg]] |
| Township rooftops (34760, 120, 28520) | ![[2026-11-27 Buildings less blocky - township rooftops noon (Play) - before.jpg]] | ![[2026-11-27 Buildings less blocky - township rooftops noon (Play) - after.jpg]] |
| Downtown street (35780, 30, 45290) looking north | ![[2026-11-27 Buildings less blocky - downtown street noon (Play) - before.jpg]] | ![[2026-11-27 Buildings less blocky - downtown street noon (Play) - after.jpg]] |
| Kabar Aye spawn (34605, 52, 27600) | ![[2026-11-27 Buildings less blocky - Kabar Aye spawn noon (Play) - before.jpg]] | ![[2026-11-27 Buildings less blocky - Kabar Aye spawn noon (Play) - after.jpg]] |

- Roof lip corner, grazing close-up: ![[2026-11-27 Buildings less blocky - roof lip corner close-up (Play).jpg]]
- Far shell maps (walk-up, shop, villa): ![[2026-11-27 Buildings less blocky - far shell facade maps weathered.png]]
- The spawn view is almost all landmarks (Myanmar Plaza), which were left alone on purpose, so it barely changes.
- The sky in the "after" township shots is hazier because another session was testing the lighting at the same time. It is not part of this change.

## Pictures: v2
| Spot | v2 (after the review) |
|---|---|
| Township street | ![[2026-11-27 Buildings less blocky - township street noon (Play) - after v2.jpg]] |
| Township rooftops | ![[2026-11-27 Buildings less blocky - township rooftops noon (Play) - after v2.jpg]] |
| Downtown street | ![[2026-11-27 Buildings less blocky - downtown street noon (Play) - after v2.jpg]] |
| Kabar Aye spawn | ![[2026-11-27 Buildings less blocky - Kabar Aye spawn noon (Play) - after v2.jpg]] |
| Walk-up fronts close | ![[2026-11-27 Buildings less blocky - walk-up fronts close (Play) - after v2.jpg]] |
| Maps (front, side; 2 x 2 tiles on a KW6 wall) | ![[2026-11-27 Buildings less blocky - weathered render maps v2 (front, side).png]] |
