---
tags: [log, merged]
created: 2026-12-23
---
# 2026-11 City Legends - merged log

Short notes from 2026-11 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-11-16 Yangon 1 to 1 - blueprint index

### Yangon 1 to 1 - blueprint index

> Owner (16 Nov):
> - "the scaling measurements must be 1:1 accurate too"
> - "run every agent for every possible occasion for the best 1:1 EXACT yangon city"
>
> Owner, 16 Nov: "dont forget about textures & materials & every detail of everything too!": every surface uses a real texture and material (no flat plastic), and every detail is modelled.
> Everything the rebuild is built from, in one place. Method for any future real place: [[Brain/Methods/Real-world look match]].

#### Plan and rules
- [[2026-11-16 Yangon rescale plan - 1 to 1 at player scale]]: one scale for everything (3 studs = 1 m), the step order and the budget rules.
- Owner rules:
  - autopilot, no permission questions
  - interiors only where real photos exist
  - colours from midday photos, never dusk
  - no invented signs, boards or text
  - real Burmese text only

#### Blueprints
| Area | Note |
|---|---|
| Roads, lanes, medians, junction paint | [[2026-11-16 Audit - Yangon roads 1 to 1]] |
| Real building outlines (224,831) | [[2026-11-16 Research - Real building footprints for Yangon]] |
| Building kit: types, sizes, real colours | [[2026-11-16 Research - Yangon building kit references]], [[2026-11-16 Critique - Yangon kit vs real photos]] |
| Street detail, densities per 100 m | [[2026-11-16 Research - Real Yangon street detail survey]] |
| Street furniture, vehicles, pedestrians | [[2026-11-16 Research - Yangon street furniture and traffic life]] |
| Terrain, lakes, rivers, trees | [[2026-11-16 Research - Yangon terrain, water and trees]] |
| P1 greenery, ground and Inya Lake edge (built, in Studio) | [[2026-11-16 P1 greenery, ground and Inya Lake edge (1 to 1)]] |
| Landmarks (71) | [[2026-11-16 Research - Yangon landmarks catalogue]] |
| Shwedagon | [[2026-11-16 Research - Shwedagon 1 to 1 blueprint]] |
| Sule Pagoda and Botataung Pagoda (3D, in Studio) | [[2026-11-16 Sule and Botataung 1 to 1]] |
| Shwedagon 3D model (built, in Studio: Yangon1to1.Landmarks.Shwedagon) | [[2026-11-16 Shwedagon 3D model 1 to 1]] |
| Sites (Sedona, Myanmar Centre, landmarks, venues) | [[2026-11-16 Audit - Yangon sites 1 to 1]] |
| Interiors that can be built (53 rated) | [[2026-11-16 Research - Yangon interiors catalogue]], [[2026-11-16 Research - Melia Yangon interior]] |
| Myanmar Plaza and Sedona look | [[2026-11-16 Research - Myanmar Plaza and Sedona real look (photo measurements)]] |
| Myanmar Centre (mall, towers, Meliá) and Sedona built at 1:1 in P1 | [[2026-11-16 Myanmar Centre and Sedona 1 to 1 refit (P1)]] |
| Textures and materials (real PBR surfaces, MaterialVariants) | being built: `Games/CityLegends/build/materials/materials_library.md` |
| Materials and textures (50 MaterialVariants) | [[2026-11-16 Research - Yangon materials and textures library]] |
| What is missing (places, systems, decorations, walls) | [[2026-11-16 Audit - What is missing from the Yangon map]] |
| What was invented, and the fixes | [[2026-11-16 Audit - invented content in the Yangon map]] |
| Chaukhtatgyi + Ngahtatgyi halls (1:1 models, walkable insides; Ngahtatgyi position fixed) | [[2026-11-16 Chaukhtatgyi and Ngahtatgyi 3D models]] |
| Maha Wizaya Pagoda (1:1 model, walkable hollow chamber with the star-sign dome; 51.5 m, 36k tris, in Studio) | [[2026-11-16 Maha Wizaya Pagoda 3D model]] |
| Ordinary pagodas and stupas (48; 26 placed round P1) | [[2026-11-16 Pagoda generator]] |
| P1 street detail: poles, cables, transformers, white lamps, signals, YBS stops, real name signs, tea shops, stalls, trishaws, drains (client-streamed, in Studio) | [[2026-11-16 P1 street detail (1 to 1)]] |
| P1 real places and condos: 2 fuel stations, 4 car parks, 29 courts / pitches, 2 playgrounds, 16 walled compounds, condos at real levels (Pearl Condo crowns) | [[2026-11-16 P1 real places and condos (1 to 1)]] |
| District P2 north of P1 (Inya north / east, Kaba Aye on real ground, P1 seam, Pyay Road bund, buildings, trees; roads placeholder) | [[2026-11-16 Yangon rescale plan - 1 to 1 at player scale#Step 5 progress: P2]] |
| District P3 downtown (colonial shophouse rows, river quay + jetties, Sule / Botataung pads, empty landmark lots; built in the copy place, roads pending) | [[2026-11-16 Yangon rescale plan - 1 to 1 at player scale#Step 6 progress: P3]] |
| Districts P4-P12 up to batch 3 (Hledan, Hlaing, Sanchaung, Shwedagon / Bahan, Kandawgyi, batch 3 east; seams, landmark pads, empty landmark lots, roads05 clearance; built in the copy place) | [[2026-11-16 Yangon rescale plan - 1 to 1 at player scale#Step 7 progress: up to batch 3 (P4-P12)]] |
| Downtown landmarks (City Hall, High Court, Strand Hotel, Immanuel Baptist, Holy Trinity, Central Station, Secretariat, Bogyoke Market, Independence Monument): built offline, Studio placement pending | [[2026-11-16 Downtown landmarks 1 to 1 (P3)]] |
| roads05 fault audit (J35): is the check right? kerb_gap / pave_step / pave_gap sampled, false class fixed (kerb_gap 177 -> 161), real patterns for the builder (18 Nov) | [[2026-11-18 roads05 fault audit]] |
| roads05 fault census: every built-surface fault at the 17 Studio spots by pattern, root cause, close-ups; deterministic check, false positives removed (18 Nov, J28) | [[2026-11-18 roads05 fault census]] |
| Yangon Convention Centre (P2) + GG Gaming Fest dressing, GG Quest, GGFest look (17 Nov, in the main place) | [[2026-11-17 GGFest at YCC (in game)]] |

#### Already live in the current map (16 Nov, version 957)
- Yangon's pale hazy midday sky and warm daylight.
- Real Burmese and English sign words.
- Myanmar Plaza: white walls, real escalators, no invented boards.
- The Meliá is enterable from photos.
- The kit pilot is on its test platform.

#### Next: the pilot district (Myanmar Plaza / Kabar Aye Pagoda Road), at 3 studs a metre
1. **Ground:** smoothed GLO-30, with the lakes at their real levels.
2. **Roads:** real widths, from OSM plus the road audit.
3. **Building outlines:** from the footprints file.
4. **Buildings:** the kit, with the measured palette.
5. **Landmark sites:** Myanmar Centre, Meliá and Sedona from the site audit.
6. **Trees:** by canopy target.
7. **Street furniture and life:** from the street catalogue.
8. **Lanes, venues, spawn, minimap.**
9. **Checks:** a Play check and a critique against the photos.

- 2026-11-17: [[2026-11-17 Concrete blobs on the grass removed (P1-P3)]] (no terrain concrete; paved ground = part slabs)
- 2026-11-18: [[2026-11-18 Minimap 1 to 1 (new map pictures)]] (minimap + world map redrawn from the J37 roads; blank-map cause; players-not-spawning fix)
- 2026-11-19: [[2026-11-19 Loading scenes - fixed]] (loading / menu shots out of the buildings; MenuShots checked in open air at server start)

## 2026-11-18 Cars still on old models

### Cars still on old models (checked in Studio, 18 Nov 2026)

How it was checked: every car in `Cars.All` against `ReplicatedStorage.CarModels` in the main place. **New-pipeline** models (the 2026-11-08 to 11-15 imports) have PBR SurfaceAppearances (20+) and wheel kit 2 (JDM cars use their own wheels). **Old** models have almost no SurfaceAppearances and no wheel kit. Trims (`_sport` / `_top`) use their base car's model, so replacing the base fixes them too.

#### Old models, on sale (31 cars, plus their trims)
Toyota-style: `toyoka_camri` (Belta Camri), `toyoka_alfard`, `toyoka_lc300`
Bavarica: `bnw_540i` (+ `bnw_m5_f10` uses it), `bnw_m3_f80`, `bnw_m8gc`, `bnw_x6`, `bnw_x7`, `bnw_750li`
Tri-Star: `bentz_e400` (+ `bentz_e63s` uses it), `bentz_cls63s`, `bentz_gle53`, `bentz_g63`, `bentz_s63`, `bentz_gt63s`, `bentz_190e`, `bentz_s65_w221`, `brabos_g63`
Others: `nisun_r34`, `dodger_challenger`, `xiaomo_su7`, `lexis_lx700`, `byt_u8`, `porsha_panamera`, `chevo_camaro`, `chevo_c7`, `rolls_wraith`, `rolls_cullinan`, `maseroti_levante`

#### Not sure: older conversions (some PBR, no wheel kit)
`kio_ev6`, `toyoka_lc200`, `bnw_m6_v10`, `porsha_boxster`, `astin_db9`, `astin_vantage`, `lexis_lc500`

#### Waiting for a model (Pending)
`bentz_a45s` (+ trims), `ronin_ct9a`, `ronin_cz4a`, `pleiad_gdb`, `pleiad_zc6`, and `pleiad_gc8`. Studio's `Cars` lists `pleiad_gc8` as Pending, but it was imported on 15 Nov, so Studio's `Cars.lua` may be behind git.

#### Retired (owners keep them; not on sale)
`suzaki_swift`, `toyoka_belta`, `toyoka_crown`, `byt_seal`, `mazdo_rx8`, `bnw_530i`, `bentz_e300`, `bentz_cla45`, `chevo_c6`, `ferrara_458`, `lambrini_urus`

- **19 Nov evening:** old-model cars put away, see [[2026-11-19 Old-model cars put away]].

## 2026-11-18 roads05 J13 data pass

### roads05 J13 data pass (18 Nov 2026)

Ninth pass on the roads05 P1-P12 network (batch 0.5 builder). Data and builder code only: **no Studio test this pass** (the session ran out of room). Full state: `Games/CityLegends/build/city_1to1/roads05_HANDOVER.md`. Before: [[2026-11-18 roads05 J12 junction test]].

#### What changed
- Streets that OSM joins to another road but ours left open are now joined: an end beside a road bends onto it, an end running past a road is cut back to it (41 ends). The four slip lanes at University Ave x Kabar Aye now join the flyover's side roads.
- Roads round a roundabout: no road is made steeper than 5% by the levelling unless the hill itself is already steeper (then by at most 1.3%). Roads that meet at one point keep one height.
- Flyovers: 17 of the 24 too-steep decks are now under 8% without losing clearance; the deck end that sat off its road's height is fixed. The deck fork by Yangon Central (Sule Pagoda Road splitting into Alan Pya Pagoda Road and Gyophyu / Zoological Garden Road) now meets with no gap. Ramp walls are rebuilt so their faces line up (not checked in Studio yet).
- Kun Chan Road by Yangon Central: the area between the two link roads is one asphalt surface, and the grass median stops before the junction (owner's drawing).
- QA now marks every "road ends here" row against OSM, so the count shows only real faults; two new checks (short road stubs ending in grass, streets with no pavement).

#### Counts (J12 -> J13)
| check | J12 | J13 |
|---|---|---|
| ends OSM joins but ours leaves open | 49 | 3 |
| real OSM dead ends (explained, not faults) | 33 | 30 |
| kerb on another road | 22 | 14 |
| median on another road | 1 | 1 |
| decks steeper than 8% | 24 | 7 |
| deck end off its road | 1 | 0 |
| failed joins | 0 | 0 |
| stubs ending in grass (new) | - | 7 |

Yangon Central: in the new data Alan Pya Pagoda Road and Zoological Garden (Gyophyu) Road are already two separate bridges; the merged bridge in the game is the old road build. The station's access streets are OSM "service" ways, not built yet (the next pass widens which OSM ways we build).

Plan status: not ready for approval. Next: the Studio test of all junctions (plus the Yangon Central area), then the owner's new list (markings, corners, medians, missing small lanes); see the handover.

## 2026-11-18 roads05 J25 studio check

### roads05 J25 studio check (18 Nov 2026, GEOMETRY agent)

Owner refs: `Owner ref - median road dead end, missing lanes (owner paint 1).png` and `(owner paint 2).png`.

#### The owner's spot: Sule Pagoda Road north arm at Bogyoke Aung San Road
- The picture is a crop of the J24 `sule_shangrila` test shot. The "dead end" was the edge of the Studio TEST box: the arm's full-width flyover ramp starts 13 studs inside the box edge, so the test built nothing past it.
- In the data (and OSM) the road goes on: both carriageways climb the Sule Pagoda Road flyover (93 studs wide), which curves north-west onto Alan Pya Pagoda Road. That curve is the owner's red line.
- New test spot `sule_north` (half box 300) covers the arm, the ramp and the curve: it is built with no dead end and with lane lines. All its built checks are 0.
- QA rules added: `dual_dead_end` (geometry) = **0**. `lanes_unmarked` (paint) went from 30 to **3**: streets with 2+ lanes in a direction now get lane lines. The 3 left are short route stretches (Strand Road 56 studs, Min Nandar Road #2 31, Shwe Gone Dine Road #2 32), not traced yet.
- Driver cameras at bahan_ring, hanthawaddy and roundabout4 are now on the road, not in the island mound.

#### Per spot, J24 -> J25 (box_hole / kerb_gap / road_step / pave_step / buried)
Builder unchanged (YangonRoads checksum 1649648240), data J23. Version saved: 1241. Terrain never written. Scratch removed.

| spot | J24 | J25 |
|---|---|---|
| bahan_ring | 5 / 63 / 8 / 7 / 0 | 5 / 63 / 8 / 7 / 0 |
| deck_run | 1 / 11 / 2 / 23 / 0 | 1 / 11 / 2 / 23 / 0 |
| double_junction | 12 / 93 / 1 / 30 / 2 | 12 / 93 / 1 / 30 / 2 |
| downtown_straight | 0 / 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 / 0 |
| hanthawaddy | 5 / 11 / 0 / 0 / 0 | 5 / 11 / 0 / 0 / 0 |
| hledan_flyover | 4 / 5 / 7 / 1 / 0 | 4 / 5 / 7 / 1 / 0 |
| kunchan_gyophyu | 6 / 69 / 1 / 15 / 0 | 6 / 69 / 1 / 15 / 0 |
| lane_taper | 0 / 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 / 0 |
| long_median | 2 / 2 / 0 / 0 / 0 | 2 / 2 / 0 / 0 / 0 |
| pazundaung_y | 2 / 16 / 0 / 0 / 0 | 2 / 16 / 0 / 0 / 0 |
| pyay_univ | 8 / 30 / 37 / 23 / 2 | 8 / 30 / 37 / 23 / 2 |
| roundabout4 | 6 / 51 / 1 / 19 / 0 | 6 / 51 / 1 / 19 / 0 |
| slip_triangle | 3 / 40 / 32 / 19 / 1 | 3 / 40 / 32 / 19 / 1 |
| sule_north (new) | - | 0 / 0 / 0 / 0 / 0 |
| sule_shangrila | 5 / 8 / 4 / 1 / 0 | 5 / 8 / 4 / 1 / 0 |
| univ_kabaraye | 7 / 47 / 14 / 3 / 0 | 7 / 47 / 14 / 3 / 0 |
| ycentral | 0 / 0 / 0 / 2 / 0 | 0 / 0 / 0 / 2 / 0 |
| **total** | **66 / 446 / 107 / 143 / 5** | **66 / 446 / 107 / 143 / 5** |

#### Shots
Shots taken this pass (the other spots' builds did not change; their J24 shots still show them):
- `2026-11-18 roads05 J25 test - sule_north - overview.jpg`
- `2026-11-18 roads05 J25 test - sule_north - driver.jpg`
- `2026-11-18 roads05 J25 test - bahan_ring - driver.jpg`
- `2026-11-18 roads05 J25 test - hanthawaddy - driver.jpg`
- `2026-11-18 roads05 J25 test - roundabout4 - driver.jpg`

#### Not done (context ran low)
These J24 items are still open:
- corner pavement height rule (deck_run pave_step 23)
- rounded kerb noses at the 6 dropped corners
- deck-foot road_step (pyay_univ 37, slip_triangle 32)
- double-junction box holes
- Kun Chan seam and the strip at (36150, 42666)
- Bahan hole strip
- overview / driver shots of the 12 unchanged spots

## 2026-11-19 District rebuild P6 (Sanchaung, Ahlone, Kyimyindaing) into the game

### District rebuild P6 (Sanchaung, Ahlone, Kyimyindaing) into the game

**State: in the game and saved, but NOT drive-tested yet.** Not published.

#### In the game (19 Nov)
- District moved in: 9,059 buildings, terrain, green, 2 pagodas.
- Roads swapped: 42 cells, 422 meshes, 21,032 boxes. Lanes for P1 P2 P3 P4 P6 P7: 1,033 lanes, 0 dead ends.
- Verge (grass edge by the roads) done over 15 tiles.

#### Scheduled run, 20 Nov (nobody at the PC)
**Passed**
- Save store is `CityLegends_v1` (0 scripts with the test store). Saved v1627.
- 50 old car models in `ServerStorage.OldModelCars`, 61 in `CarModels`.
- Cars by data (in Play, server): 75 on sale, 0 old, 0 without a model. Dealer turntables hold 5 new-model cars. The job van model is still there.
- Terrain scan P6: 0 road boxes with terrain over, 0 stray terrain near flyovers.
- Deck feet: 65 ok.

**Failed / found**
- **New bug: May Ni Gone flyover, south end (29045, 35057).** An invisible pavement box (8 x 57) lies along the ramp start, 1.5 to 2.9 studs over the road. A car would hit it. Not moved (not driven yet). Fix: move that box to `ServerStorage.RB_PBoxOnDeck`, then drive it.
- Deck feet: 2 more bad = the known Road #25 valley foot (still open).

**NOT done**
- **Drive test of the 11 spots, traffic count, looking at the dealer / CARS list / turntables / YBS van.** Why: Windows was locked. A locked PC draws no frames, and the game's client only runs while frames are drawn. The car spawned on the server but the player never got in.
- After screenshots (same reason).
- Clean-up: `RB_OldP6`, `RB_PBoxOnDeck`, `MapBugScanP6` all KEPT (only deleted after a passed drive). `RB_OldR25` / `RB_OldR25B` kept.
- Kit props on roads. Minimap for P6 (needs the home PC).

#### To finish
1. Be logged in, Studio on screen (not minimised, PC not locked).
2. Move the May Ni Gone box, run the drive test (steps in `rebuild_progress.json` "P6" -> "resume" and "run_20nov").
3. Then shots, clean-up, save.

## 2026-11-19 Flyover feet (P3) and junction holes fixed

### Flyover feet (P3) and junction holes fixed (19 Nov 2026)

**Flyover starting in the air, P3** ([[Owner ref - flyover deck starts in the air (gap at the foot).webp]])
- The Lanmadaw Road flyover was built about 18 studs too low 30 studs up its ramp. Its 3 road cells (19x27, 21x27, 21x28) were rebuilt with the fixed road builder and swapped in (saved v1573).
- A new check now looks at the real road surfaces in the game (not a simulation): every flyover end in P1, P2, P3, P4 and P7 is flush with the road below, except the Road #25 ramp (below).
- The two Khayaypin flyovers were already fine in the game.

**Junction holes**
- Two junctions failed to build (Hledan side: Lane #1255 x Lane #7606; Bahan: one in the Kabar Aye Pagoda Road cell). A failed junction leaves a hole in the road.
- Cause: where a bigger road turns a corner right on a smaller road, the builder gave up. It now closes the junction instead.
- Both road cells were rebuilt and swapped in.

**Found, cause fixed, cells still to rebuild**
- Near the Dala bridge (P3, Road #25): a flyover ramp was built about 20 studs too high, because its low end sits right under the Dala bridge flyover and the builder thought they joined. Its ramp starts in the air. The builder is fixed; the 3 road cells there still need rebuilding with it (next step).
- On the other half of that flyover, an invisible kerb sits on the ramp for about 30 studs.

**Traffic lanes** were re-measured against the new roads and re-installed (901 lanes, no dead ends). Play test: all 28 traffic cars moving, no script errors. Saved v1591.

**P6 and P8** are prepared offline (buildings re-cleared against the new roads, packs and road data uploaded). Moving them into the game is next.

Steps, ids and traps: `Games/CityLegends/build/city_1to1/roads05_HANDOVER.md` "REBUILD P3 deck feet + failed mouths" and `rebuild_progress.json` ("P3_feet", "mouths").

## 2026-11-19 Laptop in Yangon - setup and GGFest publish checklist

### Laptop in Yangon: setup and GGFest publish checklist

The owner left for Yangon on 19 Nov 2026. The home PC keeps running the agents (P4, P6, P8 move-in). The laptop has 16 GB RAM.

#### 1. When you arrive (about 15 min)
1. **Vault:** open the vault in Obsidian on the laptop and pull (Obsidian Git), so you have every note.
2. **Studio:** open Roblox Studio and sign in. Open **City Legends** from your creations. It's Team Create, so it's the same place the PC is working on.
3. **Don't edit in Studio while the PC agents are working**: only look and test. (The home PC may be off after a power cut; then nothing is working on it.)
4. **Optional, for Claude on the laptop:** install the Claude desktop app, open this vault folder, and install the Roblox Studio MCP plugin in Studio.

#### 2. Before GGFest (Saturday), test first
In Studio, press **Play** and check:
- Spawn by Myanmar Plaza, the loading screen and menu, a drive around P1–P3 and P7.
- **JOBS** tab: take Tea Shop, and get a paycheck.
- **DEALER** button, **SHOP** button, the plates screen.
- **Settings → Language → မြန်မာ**: does it look right? Note any translation you'd change.
- Phone view: in Studio, use the **Device** emulator, pick a phone, and check that the driving buttons fit.

If the PC is still in the middle of a district swap, wait until it says done. The `rebuild_progress.json` in `Games/CityLegends/build/city_1to1/` says which step it's on.

#### 3. Publish (makes it live for players)
1. In Studio: **File → Publish to Roblox**.
2. Open the live game in the **Roblox app** on the laptop. Test the same things, plus:
   - **One real Robux test buy** (the cheapest: Spin, 25 R$), to check that the purchase is given.
   - The full map zooms out to all of Yangon.
   - The car spawns and jobs pay.
3. On a **phone** (ideally a cheap Android), run the low-end check:
   - Settings → Graphics → Performance should say AUTO.
   - Type `/console`, then open the Memory tab (Client). Note **Total** and **GraphicsTexture**, and the FPS at spawn and at Sule.
   - Send the numbers to Claude.

#### 4. At the booth
- Plug the laptop in. Bring a phone hotspot in case the venue Wi-Fi is bad.
- GGFest content (YCC, the GG Quest, the wrap and plate) switches on by itself on 21–22 Nov, Myanmar time.

#### If something is broken
Tell Claude what you saw, with a screenshot. The home PC agents can fix it if the PC is still on.

#### If the home PC lost power mid-move (P4 / P6 / P8 not done)
- **Don't finish the move on the laptop.** The rebuild needs up to ~18 GB of Studio memory; the laptop has 16 GB.
- **What's safe:** P1–P3, P7 and every district that finished.
- **What may not be:** the district being moved when the power went may be partly placed (for example, buildings in but its roads not yet). Road cells are never half-swapped.
- **Steps:**
  1. Pull the vault, then open `Games/CityLegends/build/city_1to1/rebuild_progress.json` to see the last district and step.
  2. In Studio, press Play and drive into that district.
  3. If it looks broken, hide it for GGFest: drag its new folders from `Workspace.Yangon1to1` to `ServerStorage`. Nothing is lost. If Claude is on the laptop, just say "hide the unfinished district".
  4. Then test, publish, and test the live game (sections 2–3).
- The move continues on the PC at home, from the progress file.

#### Continue the move on the other laptop (it has the build folder)
Only if the home PC is off. Two machines can't see each other's Studio lock.
1. **Files:**
   - Vault at `D:\ObsidianOne\Claude+Obsidian` (same path as the PC), pulled with Obsidian Git.
   - The copied folder at `...\Games\CityLegends\build`.
   - If `build\city_1to1\rebuild_progress.json` differs from the vault's copy, keep the vault's (newer) one.
2. **Install:**
   - Python 3, then `pip install shapely numpy scipy pillow`.
   - Roblox Studio with the Studio MCP plugin.
   - The Claude desktop app (Code tab, vault folder).
3. **Start:** open City Legends in Studio, close Chrome, and give Claude this prompt:
   > Continue the City Legends district move-in (P4, P6, P8) exactly from `Games/CityLegends/build/city_1to1/rebuild_progress.json` and the REBUILD sections of `roads05_HANDOVER.md`. The home PC is off; this laptop has the build folder. Studio: City Legends. The laptop has 16 GB RAM, so restart Studio between districts. Save after every batch.
4. **While it runs:** keep the laptop plugged in, with sleep off. Restart Studio when Claude asks.
5. **When the home PC is back:** pull the vault on the PC before doing any work there.

#### Easier: the vault now has the files P6/P8 need (commit 8783fc89, ~86 MB)
There's no need to copy the 9.5 GB folder. After pulling the vault on the laptop, unzip 3 files once. Run this from `Games/CityLegends`:
```bash
gunzip -k -f build/city_1to1/roads05_P1_P2_P3_P4_P5_P6_P7_P8_P9_P10_P11_P12/*.json.gz build/footprints/ygn_footprints.json.gz
```
Then give Claude the prompt from the section above. Its first step is a dry run: `district_files.sh P6 --no-roads buildings`. The rest of P4 only needs Studio.

## 2026-11-21 Research - Real venue locations (Google Maps)

### Real venue locations from Google Maps (21 Nov, owner's order)

Owner: "check from google, open view, earth, 3d, maps for the venues and place them exact at their location in game. Mainly dealerships, hotel, workshops, malls. Rider auto, Optima Werkz, Novotel, lotte are most important." Also: People's Park, the Shwedagon view point, the Shwedagon Pagoda parking, "the central point" (view and build).

Coordinates read from the Google Maps place pages (the `!3d<lat>!4d<lon>` in the URL). Game studs by `tools/yangon/city/geo.py` at the 1:1 scale: X = 30000 + (lon - 96.14) x 106,558 x 3, Z = 30000 - (lat - 16.82) x 110,540 x 3.

| Place | Real | lat, lon | Game X, Z | Venue in the game | Where the game has it now |
|---|---|---|---|---|---|
| Rider Auto Premium Car Sale Center | car dealer | 16.8087921, 96.1349875 | 28398, 33717 | Legends Motors (dealership) | 35454, 22409 (a made-up row on Kabar Aye) |
| Optima Werkz Yangon | tuning workshop | 16.8156414, 96.1451333 | 31641, 31445 | Legends Customs (workshop) | 35534, 21839 |
| Novotel Yangon Max | hotel | 16.8199958, 96.131663 | 27335, 30001 | the hotel | 36030, 19833 |
| Lotte Hotel Yangon | hotel + residences | 16.8443204, 96.1372798 | 29130, 21935 | a tower (penthouses) or a second hotel: to decide | tower_aurum 34841, 19737 |

Rider Auto sits about 1,500 studs south of the Hanthawaddy Roundabout (28250, 32194).

#### Not done yet
- Nothing is moved. Moving a venue = a new lot (`Config.YangonVenues.Sites`), `tools/yangon/city/venues_1to1.py` -> `VenueLots1to1.luau` check -> `YangonSites.prepare` (flat pad, shells out, KeepOut box), fast-travel spots, minimap, then a Play check. Each real lot must first be looked at on the satellite view and Street View for its size and which way it faces.
- Still to look up: the other dealerships, hotels, workshops and malls; People's Park; the Shwedagon view point; the Shwedagon parking; "the central point" (The Central on Kabar Aye, already has letters and a pavilion in the game, or another place: check with the photos).
- Check each of the four lies inside a built district (P1-P4, P6-P8) before moving.

## 2026-11-22 Research - Myanmar plates (Wikipedia), to apply

### Myanmar number plates from Wikipedia: what to apply (owner, 22 Nov)

Owner: "read this, https://en.wikipedia.org/wiki/Vehicle_registration_plates_of_Myanmar ... apply it to the game" and "for the myanmar license regional city it will only be 3, MDY,YGN,NPW". To do AFTER the tail lights, flame tune and performance mods jobs. Read 22 Nov in the built-in browser (the quick fetch was blocked by the network).

#### What the page says
- Current format since 1 July 2021, Latin letters since September 2013 (Burmese characters before). Plate 358 mm x 162 mm. Run by the RTAD.
- Three lines: top = three-letter region code + township number (e.g. `YGN-38` = Yangon Region, Dagon Township); middle = the serial; bottom = the vehicle's make and model (e.g. `SUZUKI ERTIGA`).
- Region codes on the page: 15 (AYY, BGO, CHN, KYH, KCN, KYN, MGY, MDY, MON, NPW, RKE, SGG, SHN, TNI, YGN). **The game uses only three (owner): YGN townships 1-45, MDY 1-28, NPW 1-8.**
- Colours by type (background / text): private black / white; hire vehicles and trailers red / white; touring blue / white; religious yellow / black; embassies and organisations white / black; volunteer service green / white; hearse red / white.
- Serials by type (the page's examples): private `3G-7224`; hire vehicle / truck `1A-1234` (red); taxi `AA-1234` (red); religious `RLG-1234`; industrial zone `8A-1234` with `I-ZONE` on the bottom line; volunteer `AA-1234` (green); UN `UN 12-34`; diplomats `CD 12-34`; other international organisations `IO-1234`; touring `1A-1234` (blue); hearse `HSE-1234`; tractor `1A-12345`; motorcycle `MDY-10 W` over `12345`; three-wheeler `MDY-18 U` over `1234`.

#### The game now (`src/shared/Plates.lua`, 19 Nov)
- Private `[1-9][A-Z without I, O]-[1000-9999]`, black with white, top line `YGN-<township>`; taxis `AA`..`HH` on red; job vehicles and the chauffeur get red plates.

#### Gaps to close
1. Region: let a plate be YGN, MDY or NPW (township number within that region's range), chosen at the Plate Office; default YGN.
2. **No bottom line (owner, 22 Nov: "dont add bottom line car names").** The plate keeps two lines: region + township, and the serial.
3. Colours for the game's vehicle kinds: bus / truck / delivery job vehicles red (hire), tour or chauffeur service blue if the owner wants touring, taxis red with a two-letter serial (already), everything else black.
4. Keep the pricing rules of 19 Nov (lucky numbers) as they are; a region code is cosmetic unless the owner prices it.

## 2026-11-26 Overlaps round 3 - backup manifest (deleted from the place)

### Overlaps round 3: backup manifest (deleted from the place, 26 Nov 2026)

The place stopped saving ("could not upload place. File too large") after the P1-P3 building swap. The swap's backups
were the biggest new thing in it. They were deleted from `ServerStorage.OverlapFixBackup` after this record was written.

#### What was deleted, and how to get it back
| Backup folder | Parts | What it held |
|---|---|---|
| RebuildOld_P1 | 10,533 | old P1 shells and roofs (10,339), 30 old night cells, old `Data_P1`, 164 new shells left out in KeepOut boxes |
| RebuildOld_P2 | 13,081 | old P2 shells and roofs (12,954), 46 night cells, old `Data_P2`, 81 new shells in KeepOut |
| RebuildOld_P3 | 14,721 | old P3 shells and roofs (14,673), 44 night cells, old `Data_P3`, 4 new shells in KeepOut |
| OldShellsP123 | 0 (2.7 MB strings) | the old S / R shell records used for the matching (also asset 92302468599227) |

- **Old buildings:** they can be built again from the builder. Tool: `tools/yangon/city/buildings_1to1.py`, last changed in
  commit ff9a22de. The old footprints are `build/city_1to1/buildings_P1/plots.json` as of commit 8783fc89 (the
  version before 520edd77), and the same for P3. P2's plots did not change. The old run's full outputs (Shell / Inst
  pages, kit glbs, night cells, `ygnkit_p*.rbxmx`) are on the home PC in `build/city_1to1/_pre_rebuild_P1P2P3_26nov/`.
  The old shell records are Roblox asset 92302468599227. The rebuild steps are in `tools/yangon/RebuildSwap.luau` and
  `tools/yangon/DistrictPlace.luau`.
- **Old night cells (120 MeshParts):** each one's name, CFrame, size and MeshId is in
  `2026-11-26 Overlaps round 3 - backup parts (night originals, road-trim originals).json` (kind `night_old`). To put
  one back, make a MeshPart from that MeshId at that CFrame and size.
- **New shells in KeepOut:** not needed. They come out of the new packs again (`rebuild_ids_26nov.txt`), and
  `RebuildSwap.placeNew` drops them the same way.

#### Kept in the place (small hand items)
- `RoadTrim26` (184 originals of the shells cut back from the roads; also in the JSON, kind `roadtrim_original`).
- `Shells` (67: the Shwedagon-edge and station buildings deleted in rounds 1-2), `ParkTrees` (28), `PrepareTaken` (32),
  `Night` (10), `Parts2` (1), and the `Data_*` tile string copies from rounds 1-2.

#### Save fix (26 Nov, v2178)
- The place hit "File too large" after the P1-P3 swap and the road agent's RB10 / RB6 / RB11 swaps.
- Deleted from the place:
  - The four backups above: 38,335 parts and about 9.3 MB of strings.
  - `ServerStorage.DealerBody_before_RiderLook` (1,882 parts), `DealerBody_before_remodel` (880) and `StraightLinkOld`
    (782). No script names them; the live `DealerBody` and the built Straight Link replaced them.
  - In all, about 41,900 parts and 9.3 MB of strings.
- Kept:
  - `OldModelCars`: `TrafficLOD` reads it to make traffic bodies, and the Pending cars' models are there.
  - `OldCarModels`: CarSwap / RimSwap / LogoFix undo copies of the owner's imported cars, and the E92's own wheel.
  - `ToolboxHouses` and `DalaBridge_WIP_21Nov`: no script uses them, but they are the owner's Toolbox houses and
    another job's work in progress. That is the owner's call.
- `workspace.Camera._YgnEditPreview` (about 8,600 parts) is NOT in the saved file. The Yangon Edit preview plugin
  (`tools/yangon/YangonEditPreview.plugin.lua`) makes it Archivable = false, so a save skips it. Nothing to change.
- Saved v2178 with the road agent's swaps in it: 415 road cells, 3,791 meshes, 0 duplicates.

## 2026-11-27 City Hall - old invisible parts removed

### City Hall: old invisible parts removed (27 Nov 2026)

**Owner:** "in sule, the city hall has some invisible parts from the old pillars that were removed and redesigned".

#### What it was
- The 21 Nov rebuild (`Landmarks.city_hall.Rebuild21Nov`, see [[2026-11-21 Night run - P8, code sync, minimap, lamps]]) hid five of the old design's meshes in `city_hall.Visual` instead of removing them. Each was set to Transparency 1 and kept an `Old21Transparency` attribute:
  - `GLD`, `ROW`, `WAL`, `TRM`, `WTR`.
  - Each is a building-sized invisible shell (WAL alone is 362 x 111 x 263).
- They weren't solid in Play (CanCollide / CanQuery off). In Studio, though, a click on the City Hall selected these invisible shells, and they still carried weight in the place.

#### Fix
- Moved those five into `ServerStorage.CityHall_hiddenOld_27Nov` (each part's attribute `From` gives its old path). The older full backup `ServerStorage.CityHall_before_21Nov` is unchanged.
- **Kept**, because the rebuild still uses them:
  - `GLW` (glass) and `GRL` (grille): with them hidden, the window and arch openings disappeared;
  - `GR2`, `STN`, `STK`, `SLB`;
  - `NIT` (the night windows, tag `FacadeNight`).
- Saved as version 2246, not published.

![[2026-11-27 City Hall - after the old hidden shells were moved out (Edit).jpg]]

#### Checked
- **Nothing else invisible and solid is near the building**, in Edit or in Play (client side, within 150 studs). The only invisible solid parts there are:
  - the City Hall's own collision box, which matches the rebuilt walls to within 0.1 stud;
  - Sule Pagoda's wall blocks;
  - road collision;
  - other buildings' shells.
- No other Yangon landmark has parts hidden the same way. The two hidden lights at Myanmar Centre look intentional.

#### Not sure
- Whether these were the parts the owner saw. If something invisible still blocks the car or player at the City Hall, the next step is a screenshot of the spot.

## 2026-11-27 Fewer people, 3 jobs, delivery beam, double-sided cars, no manholes

### Fewer people, 3 jobs, delivery beam, double-sided cars, no manholes (27 Nov 2026)

Owner requests from the evening of 27 Nov. In Studio (Team Create save) and pushed; not published.

#### Fewer people
- **Owner:** "the npc characters are too much".
- `Config.YangonStreetLife.PedMax` went 40 → 20. Phones and low graphics still scale it down.

#### 3 jobs for release
- **Owner:** "rn lets have 3 jobs only to not complicate things in release".
- Kept: **Delivery** (the new-player guide's job), **Taxi** and **Tea Shop** (the one AFK post).
- `Config.Jobs.Live` lists the live ids; the rest move to `Config.Jobs.Off`: Bus, Police, Fuel Station, Dealership Staff and Mall Shop. To bring one back, add its id to `Live`.
- **Trap fixed:** `server/Jobs.lua` deleted saved XP for any unknown job id on load. Jobs in `Off` now keep their XP.
- A save whose current job is Off starts with no job.

#### Delivery beam and signs
- **Owner:** "the delivery job beam are annoying ... make it show for only that specific job".
- The tall mint waypoint beam (`Minimap.setWaypoint(pos, noBeam)`) is no longer drawn for the Delivery job; the minimap blip stays.
- The DELIVERY JOBS signs at the dispatch rings show only while your job is Delivery (`Activities.showDispatch`, called from JobsClient).
- The new-player guide still draws its beam.

#### Double-sided car meshes
- **Owner:** "the cars dont look good because i think the doublesided is turned off? ... some parts missing on some angles".
- Before: only 240 of 5,116 MeshParts in `ReplicatedStorage.CarModels` were DoubleSided (and 87 of 587 in TrafficModels). Thin single-shell panels vanished when seen from behind.
- After: all are DoubleSided. This is set in the place only.
- The FPS cost on phones was not measured.

#### Manhole covers off the roads
- **Owner:** "there is a random rusted metal plate on the road, irl there isnt anything on the road".
- `YangonRoadside.MANHOLES = false`. This goes into Studio with the night-lights helper's YangonRoadside sync.

#### Checked
- Play on the test store: no script errors from these scripts, and Config loads with 3 live jobs and 5 off. The store was put back on `CityLegends_v1`.

#### Not checked
- Phone FPS with double-sided cars.
- A save that was on a now-Off job, loaded live.

## 2026-11-27 Palms - real palms

### 2026-11-27 Palms - real palms

Owner, 27 Nov: the palms looked like flat dark star-shaped cards (the tall palms in front of Myanmar Plaza near the spawn, and the street palms). They are now real-looking coconut palms and toddy (fan) palms, made the same way as the new rain tree ([[2026-11-27 Trees - new broadleaf tree]]).

#### Where the palms came from (census)
| Source | What it was | Count |
|---|---|---|
| Streamed street / park palms `op1` / `op2` (`ReplicatedStorage.YgnKit.Templates` `OKA/OKB/OKC_op1/op2`) | Monaco kit palm: trunk mesh 10562881447 + two flat star crown cards 10562874217 (3 parts per palm) | 48,458 op1 + 39,136 op2 records in `Data_P*G` (40 within 600 studs of the spawn) |
| Placed `FANPALM` models | the same palm, smaller | 131 in `Green.Edges.Props`, 13 in `Parks.OptimaNeighbours`, 2 in `Parks.ThanlwinRoad` |
| Kit copies | the same palm | `GreenEdgeKit.FANPALM`, `MonacoKit.Dressing.Palm` (Hotel / Rewards Palace copy it), `DealerBody(Compact).Remodel.Palm` x2 each |
| 3D landmarks **Myanmar Plaza** (`Landmarks.MyanmarCentre`) and **Sedona** | palms and broad trees baked into one `KTW` (trunks) + one `KTL` (flat dark green fronds / 12-sided crowns) mesh each. **These were the dark star palms in front of Myanmar Plaza.** | Myanmar Plaza 10 palms + 2 trees, Sedona 6 palms + 10 trees |
| `RoadsideKit.ToddyPalm` (median palms, built on the client) | a plain Part trunk + crown mesh 109780764737295 | 1 template |
| Not changed | `YangonData.GreenKit` Palm / PalmA (source of `YangonGreen1to1.oldTemplates`), `RivieraAssets` (Monaco originals), `VenueKit.PottedPalm`, `Camera._YgnEditPreview` (an edit preview) | |
There are no far palms in the place: the far layer has only rain trees (`TFP_fp1` never existed), so no far palm was made.

#### What was built
- **Atlas** `tools/trees/palm_atlas.py` (PIL, 1024 px, cut-out alpha, colour bled into clear pixels): 3 coconut frond sprites (green, deep green, dry yellow), 2 toddy fan leaves (green, dry), ringed coconut bark, dark toddy bark, husk, crown fibre.
- **Meshes** `tools/trees/palm_tree.py` (headless Blender 3.6), one MeshPart each, origin = trunk foot:
  - **CocoPalm** (~12 m, for op1 and the FANPALMs): curved ringed trunk with a root flare, 18 fronds that rise then droop, each frond V-folded leaflet cards whose width follows the leaflets, 2 dry hanging fronds, 9 coconuts. **1,190 triangles.**
  - **CocoPalmT** (~16 m, straighter, for op2): **1,190 triangles.**
  - **ToddyPalm** (~19.5 m): straight dark trunk, a ball of 40 folded fan leaves (dry ones low). **300 triangles.**
  - Crown-shaped normals (lit as one head), `DoubleSided` on, SurfaceAppearance AlphaMode Transparency + the rain tree's white roughness map.
- **Swap script** `tools/yangon/Palms.luau`: `templates()`, `placed()`, `toddy()`, `landmarks()`, `undo()`. Backup in `ServerStorage.PalmBackup_20261127` (`Templates`, `Placed`, `Landmarks`).

#### What changed in the place (saved, Team Create **v2276**)
- Templates: `OKA_op1` = CocoPalm, `OKA_op2` = CocoPalmT (one part per palm instead of 3); `OKB/OKC_op1/op2` removed. Scale 1 = the old palm's height (op1 36.7 studs, op2 48.9), so every record keeps its height.
- **152 placed palm models** swapped (146 in workspace + the kit copies), same foot, yaw and height.
- `RoadsideKit.ToddyPalm`: one ToddyPalm mesh, 58.5 studs, foot at the pivot like before.
- Landmarks: `KTW` + `KTL` of Myanmar Plaza and Sedona moved to the backup. Their trunks were found in the KTW mesh (EditableMesh, clustered): each palm is now a CocoPalm(T) with its trunk top where the old one was; each broad tree is the rain tree, in a new `Trees` folder in the landmark. Counts match the layout file (Myanmar Plaza 10 palms + 2 trees).

#### Asset ids (group 33151111)
| What | Id |
|---|---|
| Model "CL Palms v1" (CocoPalm, CocoPalmT, ToddyPalm) | 111240851902621 |
| meshes CocoPalm / CocoPalmT / ToddyPalm | 98663367910318 / 72042975005593 / 105310359287642 |
| palm atlas (image, approved) | 86989180507805 (decal 71719478200849) |
| roughness (the rain tree's) | 129339459957618 |

#### Numbers (Studio Play on PC, same spot and camera at the Myanmar Plaza spawn, two 6 s runs)
| | before | after |
|---|---|---|
| FPS | 58.0 | 58.3 / 59.2 |
| worst frame | 35 ms | 36 / 32 ms |
| streamed palm parts near the spawn | ~596 crown cards + trunks (3 per palm) | ~172 (1 per palm) |
| triangles per palm | ? (Monaco mesh) | 1,190 (toddy 300) |

#### Pictures
![[2026-11-27 Palms - Myanmar Plaza front (Edit) - before.jpg]]
![[2026-11-27 Palms - Myanmar Plaza front (Edit) - after.jpg]]
![[2026-11-27 Palms - Myanmar Plaza spawn (Play) - before.jpg]]
![[2026-11-27 Palms - Myanmar Plaza spawn (Play) - after.jpg]]
(the dark umbrellas on the right were Sedona's baked broad trees; now rain trees)
![[2026-11-27 Palms - Myanmar Plaza palms (Play) - after.jpg]]
![[2026-11-27 Palms - lake edge palms (Edit) - after.jpg]]
![[2026-11-27 Palms - toddy palms (Play) - after.jpg]]
![[2026-11-27 Palms - Blender renders (row, from the street, crown).jpg]]
![[2026-11-27 Palms - palm atlas.jpg]]

#### Lessons / traps
- The "palms in front of Myanmar Plaza" were not the street kit: the 3D landmarks bake their palms into `KTW` / `KTL`. Look for those groups in every landmark when trees or palms change.
- In a baked trunk mesh each limb tube has vertices only at its ends, so a limb's far end shows up as a tiny separate cluster. A palm trunk leans (cluster 1.3-2.3 wide); a broad tree trunk is upright and exactly 2.2 wide.
- The FBX came in with `DoubleSided` off this time: set it in the script.

#### Not checked / risks
- **Not tested on a real phone.** Transparent fronds cost more fill rate than the opaque star cards; watch the phone FPS where palms are dense (lake edges, parks).
- Re-running `YangonGreen1to1.oldTemplates` brings the old op1/op2 back (run `Palms.templates()` after). Re-building a landmark with `LandmarkPlace3D` brings back its KTW/KTL (delete them and run `Palms.landmarks()`).
- `RewardsPalace.palm` / Hotel `realPalm` place the palm by its bounding box; the new palm leans, so its foot can sit 1-3 studs off the old spot (not looked at).
- Shadows of the frond cards and the palms at night were not checked closely. Only one FPS spot.
- `tools/trees/rain_tree.py` now only runs `main()` when started directly (so palm_tree.py can import its helpers); its output is unchanged.

## 2026-11-27 Pavement gaps - grass poking through

### Pavement gaps - grass poking through (27 Nov 2026)

Owner: in a picture there was a sloped grey block with a broken edge between pavements, and grass. "idk where it is too. i think its like that everywhere".

#### Cause
- The road pavements (RMeshP) are runs of flat slabs at slightly different heights along curves. Between them there are triangular gaps, and road meshes have hairline seams.
- The terrain under them is grass, sometimes just under the surface and sometimes about 9 studs below. It shows through as jagged green wedges in the pavement and thin lines across the road.
- Proof: grass recoloured magenta lit up every wedge and seam.

![[refs_2026-11-27_pavement_gaps/before_grass_wedges.jpg]]
![[refs_2026-11-27_pavement_gaps/cause_terrain_magenta.jpg]]

#### Fix (Studio terrain only, whole map)
- **Which pieces:** every road collision box with RoadBox "P" (pavement, 51,693) or "R" (road, 119,187).
- **Which ground:** terrain columns inside the box's real footprint (not its world-aligned box) whose top surface is more than 0.6 studs below the surface.
- **What changes:** Grass, LeafyGrass, Ground and Mud from 14 studs below up to the top become Concrete under pavements and Asphalt under roads. A gap now shows grey, not green.
- **Colour:** Concrete terrain was recoloured to pavement grey (138, 135, 128). This affects any other Concrete terrain too.
- **Left alone:** flush ground (terrain level with the surface, i.e. ground you can see) and Pavement terrain (the Myanmar Plaza paved lot).

![[refs_2026-11-27_pavement_gaps/after.jpg]]

#### Lesson (mistake on the first try)
- The first pass replaced terrain inside every box's world-aligned bounding box, with no height test.
- Some R boxes cover open ground with no visible road, so whole fields turned dark asphalt.
- It was undone step by step (ChangeHistoryService:Undo, then the same spots checked), then redone with two tests: only ground hidden under the surface, and only inside the real footprint.
- **Rule:** before any mass terrain edit, test on two spots, one of them open ground next to a road.

![[refs_2026-11-27_pavement_gaps/mistake_first_try_dark_field.jpg]]

#### Not done
- A few flush grass spots inside pavements are still left, by design; they're rare.
- The stepped slab heights themselves are still there; they now read as slab joints.
- The concrete street texture: the owner says real concrete has no panels and no mirrored band. The roads helper is redoing it.

## 2026-11-27 Shadows, plain kerbs, clip-matched street lamps

### Shadows, plain kerbs, clip-matched street lamps (27 Nov 2026)

Owner: "the shadows on the cars arent showing", the red/white kerbs and grass edges "are not realistic", "the lighting from the streetlamps and lights" is still bad, then "try to match the streetlights lighting with the ones in the video clips". Studio v2373.

#### 1. Shadows (cars, people, everything)
- **Why none showed:** the daytime sky fill (OutdoorAmbient about 150-160, EnvironmentDiffuseScale 1) was so strong that every sun shadow washed out. A 30-stud test pillar on the road threw no shadow you could see. With the sun turned up, the shadows were there.
- **Fix (DayCycle `SUN_PUNCH`):** in full day the sun is x1.35, the outdoor fill -36 %, the ambient -30 %, the sky light -40 %, and exposure -0.12. It fades in from 7:00 and out by 17:30. Measured live in Play before it was coded.
- **Traffic (TrafficBodies `prepare`):** the car's big solid pieces cast the shadow. Each one is at least 15 % of the biggest, at most 10, with no wheels, glass or small trim. That is about 4 casters a car, 180 for 46 cars, about 1 fps out of 14 in Studio Play.
- ![[refs_2026-11-27_shadows_kerbs_lamps/day_before_no_shadows.jpg]]
- ![[refs_2026-11-27_shadows_kerbs_lamps/day_after_shadows_plain_kerbs.jpg]]

#### 2. Kerbs
- The road meshes had **no plain kerb at all**: every kerb was RMeshKR (red) or RMeshKW (white), even the back edge of a pavement against grass.
- The research says plain grey concrete on most streets, red/white only at main-road medians and junctions, yellow at bus bays.
- **Now:** all 1,532 RMeshKR/KW kerbs are plain weathered concrete (148, 145, 138). This is Studio data only. The road mesh build (`tools/road_mesh/build.py`, `{0: KS, 1: KR, 2: KW}`) still writes red/white, so redo this after a rebuild.
- Red/white stays only on the planted medians of Pyay Road and Kabar Aye (YangonMedians), in dirty matte paint (146, 50, 44) / (196, 192, 182), as measured on the Myanmar Plaza photos.
- ![[refs_2026-11-27_shadows_kerbs_lamps/kerbs_after_plain_concrete_sedona.jpg]]
- **Not fixed yet:** the "error" in the owner's 2nd picture (a sloped grey block with a broken edge between two pavements, by a white pillar fence). That fence is client-built (YgnKitNear), so it isn't in the editor, and the exact spot wasn't found. There are similar jagged grass/terrain bits inside the Sedona gate drive.

#### 3. Street lamps matched to the night clips
- **Clips** (0797, 0799, 0809, 0820; `refs_2026-11-27`):
  - each head is a small sharp cold-white point with a little glare, not a big glowing ball;
  - the road under the lamps is an even pale grey: wide, soft, overlapping pools;
  - the light on the ground is neutral white;
  - a few old heads are orange sodium.
- **Before:** a PointLight hung 10 studs under the head (round, flat, lit the pole and tree undersides) plus an 11-stud glow ball.
- **Now** (`Config.NightLamps`, used by YangonRoadside, YangonMedians and the kit templates in ReplicatedStorage.YgnKit, built by `tools/yangon/YangonStreetKit.luau`):
  - a SpotLight in the head facing straight down: Angle 170, Brightness 5, Range 60, colour (250, 246, 238), shadows on (people and cars throw shadows under the lamps);
  - the glow sprite is 3.2 studs at brightness 3;
  - about 1 in 8 roadside lamps is an orange sodium head (255, 172, 88).
- ![[refs_2026-11-27_shadows_kerbs_lamps/night_before_pointlight.jpg]]
- ![[refs_2026-11-27_shadows_kerbs_lamps/night_after_clip_matched.jpg]]

#### Not checked
- Phone/low-end FPS with lamp shadows on (low-end already turns the lamp lights off).
- Flyover deck lamps at night (same code path, not looked at).

## 2026-11-27 Street people - signal crossings and idle

### 2026-11-27 Street people - signal crossings and idle

Owner (27 Nov): "make it so that npc characters can cross the road when the traffic light is green. and u know theres 2 sides so if 1 side traffic light is clear, let npc characters go and then wait at a place where it meets the other side lane that has the red light. and when that red light becomes green, they continue. also add an idle animation."
Then: "make it so that npc characters can start running if ur car is near them and faces them, and also if ur car stands in their way, they can turn around because theyre scared or walk around ur car", and "when i go slow near npc character and bump them with my car, they just teleport 2 studs away rn".

#### Signal crossings (src/client/YangonStreetLife.lua)
- Uses the same lights the cars obey: `RivieraTraffic.build().signals` (junction, axis, stop points) and `CityLayout.lightState` / `lightTimeLeft` (what `YangonSignals` draws).
- At a pavement end near a signalled junction (3 in 4 try it), the walker picks a **zebra**: each arm of the junction has one about 5 studs back from where its first lane ends (`ZEBRA_BACK`, measured from above). They walk along the kerb to the zebra's near end (`towait`, at most 35 studs, crossing no lanes), wait there, cross on the zebra's line, then walk on to the far pavement.
- The lanes the zebra crosses are split by the way their cars go: one **stage per carriageway**. A stage starts only while that traffic has red, with time left to get over. People cross on the lights 30% faster (`SIG_PACE`). A carriageway wider than a whole red phase starts as the red starts.
- Between the stages they **wait where the carriageways meet**: half way between the nearest lanes, which is the median, or the centre line when there is no median. Never in a lane. Then they continue when that side's traffic gets red.
- People on the road (crossing, waiting in the middle, running from a car) are obstacles for Traffic (`Traffic.peds`). Cars stop for them like for a stopped car, never use the gridlock breaker on them, and racers don't weave round them. So a car turning in on its green waits too.
- People waiting together keep 2.4 studs apart (`separate`).
- Studio: model attribute `Sig` = "towait / wait / cross k/n"; player attribute `TestPedStage` = "sigcross" stages one.
- Honest note: in this game both directions of one road change together, so the middle wait happens when the light changes while someone is half way over, or when the first half ate the red. Tested: walk to the zebra end -> wait at the kerb -> cross on red -> wait 17 s at the median -> cross the second half.

#### Idle (src/client/PedMotion.lua)
- Standing (at a kerb, in the middle, a pause on the pavement, the shop / bus-stop standers): the weight moves to the other leg about every 7 s (eased), hips and chest sway, breathing, loose arm sway, head drift. Glances come from the walker's look.
- Now and then (40%) they take the phone out for a look for 2-4 s.

#### Players' cars
- **Car coming at someone:** it is moving toward them, they are in its path, and it is closer than 8 + 2.2 x speed. They give a startled look at the car (shorter the faster it comes), run sideways out of its path (away from the road when they can), then calm down to a walk with a look back. Someone in the middle of a crossing finishes it. A car standing close only gets a wary look.
- **Car standing in the way:** they walk round it past its far end (like a bin, now with more room), or, if scared (a car came at them in the last 10 s) or if there's no room, turn round and walk back.
- **Slow bump (PedHits):** no jump any more. `YangonStreetLife.bump` pushes them back over 0.5 s along the car's push, facing the car with both hands out on the bonnet, stumbling steps back (PedMotion `bumped`). While the car keeps pushing they keep stepping back in front of it, never inside its box. Then they look at the car and step aside, or shake a fist (`fist`). Fast hits still ragdoll as before. A ragdoll clears any stumble or run.
- Kept cheap: player cars are read every 0.15 s, and each walker checks them every 0.15 s (only cars within 45 studs count).

#### Pictures and recordings
- ![[2026-11-27 Street people - signal crossings and idle - 1 waiting at the kerb by the zebra.jpg]]
- ![[2026-11-27 Street people - signal crossings and idle - 2 waiting where the carriageways meet.jpg]]
- ![[2026-11-27 Street people - signal crossings and idle - 3 second stage, turning truck held.jpg]]
- ![[2026-11-27 Street people - signal crossings and idle - zebra position check (from above).jpg]] (blue = the first zebra guess, inside the junction box; fixed after this)
- ![[2026-11-27 Street people - signal crossings and idle - idle, three queuing at the kerb.jpg]] ![[2026-11-27 Street people - signal crossings and idle - idle, 4 s later.jpg]]
- Car coming at a walker: ![[2026-11-27 Street people - signal crossings and idle - car coming at a walker (frames).jpg]] [[2026-11-27 Street people - signal crossings and idle - recording, car coming at a walker.mp4]]. This one was recorded BEFORE the wider warning: the walker ran but was clipped at 29 km/h. The fix (8 + 2.2 x speed, shorter startle) is in, but not re-recorded.
- Slow bump: ![[2026-11-27 Street people - signal crossings and idle - slow bump (frames).jpg]] [[2026-11-27 Street people - signal crossings and idle - recording, slow bump.mp4]] (pushed 23 studs over 6 s by a creeping car, always in front of it, then off to the side).
- Parked across the pavement: ![[2026-11-27 Street people - signal crossings and idle - car parked across the pavement, walking round (frames).jpg]] [[2026-11-27 Street people - signal crossings and idle - recording, parked across the pavement.mp4]]. Another trial: the walker turned round instead.

#### Lessons
- Sparse pavement paths: "3 points before the end" can be hundreds of studs. Stage by distance.
- A walker staged far from the camera is recycled at once: put the camera there first.
- The brake test hook reverses a stopped car; for slow-speed tests use throttle-only control and `TestEngine = false` to park.
- A Signal stage that takes longer than the whole red never opens: cap the wait at the red length.

#### Not done / open
- No pedestrian lights (walk / don't walk heads); people read the car lights.
- Standers at shops / bus stops get the idle and the bump, but don't run from a car.
- The fast-car flee is not re-recorded after the fix; phones not checked.

## 2026-11-27 Windshield flicker

### Windshield flicker (27 Nov 2026)

The owner said: "also some car windshields are flickering / overlapping". Later the same day: "after the glossy paint update, the cars have flickering/overlapping things."

#### Cause
- **Probox, Hiace, Carry and YBS bus (our own traffic cars from `tools/yangon_traffic_cars.py`).** The window pillars were made by cutting a piece out of the glass shape and extruding it across the whole car.
  - Because of that, each pillar's front and back faces sat in the same plane as the windscreen and the rear glass. Painted pieces fought the black glass and showed as white wedges on the windscreen.
  - On the Probox the rear window was covered completely.
  - These four make up most of the city's traffic: in the test, 36 of 46 live traffic cars were one of them, 22 of those Probox.
  - Today's glossy, metallic paint on traffic bodies makes the painted wedge shine through, so it shows much more now.
- **Camry traffic copy.** It has a black under-layer with exactly the same shape and position as the painted hood. Since all car meshes were made DoubleSided today, that layer's back face shows through the hood as black triangles.

#### What changed
- `tools/yangon_traffic_cars.py`:
  - New `Car.pillar`: a pillar is now a slab on each side, between the glass and 0.02 m outside it, never across the car.
  - The Carry's cab back wall stays solid but now sits 0.02 m behind the glass and reaches the roof top.
  - The YBS bumpers sit 0.02 m outside the body sides.
  - A coplanar check on the exported triangles finds no same-facing overlaps of different colours now. Before the fix there were 42 on the Probox, 49 on the Hiace, 59 on the Carry and 144 on the YBS. The pairs left are faces touching inside the car, which can't be seen.
- **New mesh in Studio:** Model 84402848780660 (group upload).
  - The Body meshes of the four templates in `ReplicatedStorage.TrafficModels` were swapped with `ApplyMesh`, plus the YBS Detail mesh. Size, attributes, TrafficPaint and DoubleSided were kept.
  - The old parts are in `ServerStorage.TrafficBodyOld_20261127`.
- **Camry:** the under-layer has `DoubleSided = false` and attribute `UnderPaint`. The rule: in TrafficModels, a non-paint MeshPart with the same box as a TrafficPaint part gets DoubleSided off. It was the only one.
- Gloss is kept: CL_PaintGloss is unchanged.

#### Checked (Play, test store, then back to v1)
- Every player car model (55) and every traffic template was checked from the front three-quarter view in three ways:
  - real colours;
  - all glass turned opaque white;
  - every part a different flat colour, to find overlaps.
- Windshield wedges showed only on Probox and Hiace. Both are clean after the fix (pictures below).
- Player-car glass was clean in every check.
- The Camry's black hood triangles are gone.

![[2026-11-27 Windshield flicker - Probox (before and after).jpg]]
![[2026-11-27 Windshield flicker - Hiace (before and after).jpg]]
![[2026-11-27 Windshield flicker - Camry hood (before and after).jpg]]

**Saved** in Studio, version 2395 (not published).

**Not checked:**
- Rear and side views of every player car.
- A phone.
- Night.

The colour-coded view also shows ragged seams between paint pieces of the same colour, for example on the Chaser bumper. These can't be seen in the real paint, so they were left alone.

## 2026-11-30 Research - Myanmar Plaza area surroundings (Google Maps)

### Myanmar Plaza area surroundings: what Google Maps shows (30 Nov 2026)

Owner, 30 Nov: "Myanmar Plaza area" (make it like real life, the environments too). Sources: Google Maps satellite (2026) and visitors' 360 photos on Google Maps. There is no Google car Street View on Kabar Aye Pagoda Rd, only visitors' photospheres. The buildings themselves were measured on 16 Nov (`2026-11-16 Research - Myanmar Plaza and Sedona real look (photo measurements).md`). The current Myanmar Plaza front is the 2026 one (owner, 27 Nov), so the 2018 photos below are used only for the street side.

#### Satellite (2026)
- Myanmar Plaza at the Kabar Aye Pagoda Rd x Maw Ya Waddi St junction, with the round roof drum in the middle of the mall roof. Its towers stand behind, Melia to the south, Sedona across Maw Ya Waddi St to the north.
- **Sedona compound:**
  - The zig-zag original hotel with red hip roofs.
  - A free-form pool in the courtyard and two tennis courts to the east.
  - The Inya Wing tower to the south-east.
  - All built on 16 Nov.
- Inya Lake lies west of Kabar Aye Pagoda Rd behind a lawn strip. In the game the strip is ~44 m wide (OSM lake edge): kept.

#### Visitors' 360 photos
1. **Lan Ni Lay bus stop, lake side of Kabar Aye Pagoda Rd** (`Ref - Kabar Aye Pagoda Rd lakeside strip, fan palms ...jpg`):
   - A mown lawn with short fan palms (~5 m) about 10 m apart.
   - Pink bougainvillea shrubs and white planters.
   - Sedona and the office towers across the road.
   - **Done 30 Nov:** `tools/yangon/KabarAyeLakeside.luau` (54 palms, shrubs, kit trees kept off the lawn).
2. **The junction, Oct 2018** (`Ref - Kabar Aye Pagoda Rd x Maw Ya Waddi junction, corner island with toddy palms ...jpg`):
   - In front of Myanmar Plaza's north-west corner, a green traffic island inside red-and-white kerbs.
   - On it, **two tall toddy palms** (straight trunks, round fan crowns, ~15 m) side by side, and two big leafy rain trees toward Maw Ya Waddi St.
   - **Tool ready:** `tools/yangon/MPJunctionIsland.luau` finds the island itself and plants them. Not run yet (Studio was reloading).
3. **The same spot, looking south down Kabar Aye Pagoda Rd:**
   - On the lake side, a row of mixed palms and leafy trees along the pavement edge, the open lawn behind it, and tall single-arm street lights.
   - Red-and-white kerbs on both sides.
4. **The same spot, looking east along Maw Ya Waddi St:**
   - Sedona's white building behind a white fence with trees.
   - The cream Inya Wing.
   - The green corner island with the rain trees on the Myanmar Plaza side.
5. **Sedona at night, May 2026** (`Ref - Sedona from Kabar Aye Pagoda Rd at night ...png`):
   - The white tiered-roof building, lit windows, and the dark glass tower with a lit vertical strip and its name on top.
   - Red-and-white kerbs and white LED street lights, which the game already has.

#### Not found
- No photo of the island or the lawn strip after 2020. Plantings change, so these show the 2018-2020 state.
