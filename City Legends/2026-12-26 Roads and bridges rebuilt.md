# Roads and bridges rebuilt (26 Dec 2026)

Owner: "some roads have holes, lines, glitched textures and bugs", "And most of the overhead bridges are messed up too and the roads under overhead bridges too", "so many things still look unrealistic. and we also need to have less lag because most players are on low end devices and phones".

## What was wrong
- **Roads:** the surface was 6.6 million loose, cut triangles whose edges did not meet (211,529 open edges inside roads). That gives slits, holes and lines. On top of it dark "repair patches" and "tar seams" were painted into the corners of the triangles, which look like broken textures.
- **Tilted strips:** many strips were tilted across, up to 2 studs at one end, so two strips next to each other left a step.
- **Bridges:** 10,040 loose boxes with sky showing between them.
- 172 old patch plates lay over holes as separate parts.

## How it is built now (`Games/CityLegends/tools/road_surface/`)
| Step | Script | What it does |
|---|---|---|
| 1 | `visfix_road.py` | makes the old patch plates part of the road (run once) |
| 2 | `road_rebuild.py <work>` | one closed surface per area (1,536 studs): joins strips, closes slits, fills holes, levels tilted strips, keeps upper and lower roads apart |
| 3 | `bridge_rebuild.py` | bridges as closed bodies: smooth underside, metal top rail, yellow and black guards on the pillars |
| 4 | `ramp_feet.py` | solid concrete sides under 69 ramp ends, where the road is less than 7 studs over the ground |
| 5 | `kerb_tidy.py <work>` | loose kerb scraps out, ragged islands redrawn round |
| 6 | `median_split.py <work>` | grass only on medians at least 7 studs wide; thin strips and barrier walls are concrete |
| 7 | `road_drape.py <work>` | lays lines and lane wear on the new surface, packs the files |
| 8 | `RoadSwap26.luau` | puts them in the place, then takes the old ones out |

Second round, same day (order: 2, 3, 4, 5, 6, then these, then 7):

| Script | What it does |
|---|---|
| `tools/yangon/RoadHoles26.luau` + `hole_fill.py` | lists every driving box with no drawn road over it, then draws that road. 57,652 → 832 sq studs of holes |
| `one_surface.py` | patches of concrete inside asphalt streets (and the other way) get the street's own surface |
| `edge_smooth.py` | saw-tooth edges off, strips under 14 studs closed |
| `roundabout_fix.py` | the roundabout at 35288, 38108: island, kerb and a missing piece of ring road drawn again |
| `glb_changed.py` | packs only the pieces that changed |
| `tools/yangon/RoadPoke26.luau` | grass and earth sticking up through roads and pavements: cut |
| `tools/yangon/RoadSink26.luau` | **road you can see but fall through**, see below |
| `tools/yangon/RoadTrees26.luau` | trees through or on a road |
| `tools/yangon/ShopGround26.luau` | concrete ground in front of shops instead of lawn (3,003,282 squares of 4 studs marked, 2,606,590 changed). No parts, no triangles |

## Road you can see but fall through
The drawn road reached 1 to 6 studs further than its invisible driving boxes. Wheels dropped into a slot along the edges, and some streets had a real pit (up to 9 studs) under perfect-looking asphalt. 208,041 squares of 4 studs, 2.8% of all road. Now 66,312 driving boxes reach a little further (no new parts) and 2,881 small boxes close the pits (`Roads.CollideFix_Pits26Dec`). Left: 4,783 squares, nearly all a dip of about 1 stud.

## Trees and pavements through overhead roads
Owner: "in some overhead roads, there is trees or pavements poking out". Every one of the 330,809 trees tested against every road: 1,069 went through a road, 16 stood on one, 121 more only as far-away trees. All taken out, near and far. Pavement or kerb inside a raised road: 17 sample points on the whole map after the rebuild. 14 paths of People's Park ran through park roads: out.

## Third round: islands, lake palms, ground (evening)
- **Junction islands:** 9,202 bigger islands looked at, 355 redrawn round (`kerb_tidy.py`, up to 6,000 sq studs when road is on at least 75% of the edge). 300 pieces swapped (`RoadSwap26.luau`, upload `road26f`). Slivers of grass between two roads became pavement.
- **Lake palms at the start:** the trunk is one mesh now (`tools/trees/fan_trunk.py`, `tools/yangon/FanPalms26.luau`), the flowers under them too: the lakeside went from 1,647 to 324 parts and looks better.
- **Ground through the changed pavement and the roundabout:** 729 points down to 279 of about 10 million.

## Driven and measured in a Play (26 Dec, 21:10 to 21:35)
- 26 drives over driving boxes that were made longer or added, 40 to 60 studs a second, some along the road and some straight across it. Nothing fell through, no bump that throws the car. Every sudden stop was a real thing: guard rail (it holds, the car does not fall off the bridge), a house, a car in traffic.
- Turning at 53 studs a second: about 50 degrees a second, straight again without a wobble.
- Looked at by day on a flyover and under one, by night at the lake: clean.
- **Lag, phone mode, before and after all of this** (draws / triangles / ms):

| Place | level 3 before | level 3 after | level 8 before | level 8 after |
|---|---|---|---|---|
| Start | 525 / 0.60M / 9.9 | 463 / 0.53M / 9.9 | 705 / 1.07M / 8.5 | 669 / 0.76M / 8.5 |
| Plaza | 556 / 1.05M / 8.7 | 604 / 0.92M / 8.1 | 701 / 1.24M / 9.1 | 709 / 1.23M / 8.9 |
| Sule | 445 / 0.81M / 8.0 | 482 / 0.69M / 7.8 | 465 / 0.71M / 7.9 | 520 / 0.72M / 8.2 |
| Flyover | 492 / 0.47M / 7.8 | 533 / 0.42M / 7.9 | 509 / 0.50M / 7.9 | 550 / 0.40M / 10.5 |

So the good roads cost about the same as the broken ones. Short freezes while driving very fast are still there: [[2026-12-26 High FPS - same look]].

New concrete picture for bridges, kerbs and pavements: `tools/yangon/city/bridge_concrete.py` (the old one had dark blotches that read as camouflage on a big wall).

Checks, each written apart from the builder: `road_gap_check.py` (open edges inside a road), `road_level_check.py` (does the road you see lie where cars drive), `visfix_check.py` (are the old plates covered), `road_cover_check.py` (is every bit of old road still there, and no road where none was), `road_files_check.py` (reads the finished files: lines and wear on the road, faces up, Roblox limits).
Undo: `meshes_before_26dec.txt` lists every old mesh with place, size and id. Collisions (`Roads.Collide`): only made longer at the edges (`RoadSink26.luau`), version 2941 has the old ones.

## The night sky (same day)
Roblox darkens a sky picture at night and dyes it purple between 18:40 and 21:30 on the sun clock. Painted in the colours it should have, it came out pure black. Now: the picture is painted far too bright (horizon 255, 244, 222), measured with a ladder of greys, and the sun clock hurries over the purple hours at 20.3 to 20.9 (`DayCycle.lua`). Script: `tools/yangon/city/yangon_night_sky.py`.

Saved in version 2987 (26 Dec, 21:46). Version 2941 is the last one with the old roads.

## Lessons
- **The geometry library sometimes loses a whole ring** (shapely/GEOS `buffer` and `union_all` on big outlines): one block between streets came back as road, one area lost its side streets. Nothing warned. Now `grow()` and `union()` in `road_rebuild.py` compare the area before and after and try again. Always check the area after such a step.
- **Compare with the old, not only with the rules.** Both faults passed every other check; only "is all old road still there" found them.
- **A test save name can end up in a version Roblox saves by itself** (2931 to 2940). Switch only with `tools/perf/test_store.luau`.
- **A second check that thinks differently finds what the first misses.** The gap check said "fixed" while the first version had made 89,303 sq studs of false ramps between bridges and the roads under them. Only a check for steep new road showed it.
- **Two roads above each other must never share one sheet.** Pieces that touch seen from above with more than 2 studs between them are two roads; the ramp that joins them is cut halfway. Under 0.9 studs they are one road.
- **Long is not thin.** A rule "narrow and more than 0.6 high = rubbish" threw away 40-stud strips of a sloping road. Judge by slope, not by height.
- **The driving boxes on this PC are from 16 November**; some areas were rebuilt later. They only count where they fit most of the road around.
- **Measure at phone level.** Studio runs at graphics level 21, a cheap phone at 3 to 8. At 21 Roblox draws the ground of the whole map (2,440 draw calls), at 1 to 12 none of it.
- **Hiding parts to measure them is wrong:** it breaks batches and adds draw calls. Take the group out on the client.
- **Heavy runs on the PC while Studio has the map open can freeze Studio** (26 Dec, 2 minutes, then the place was closed). Run them with Studio closed or with 5 processes at most.
- **Look under the road too.** Every picture was right and cars still fell through. The check that found it asks for each drawn point: what is solid under this?
- **A cut in the ground is a new hole.** My cuts against grass on the road left 3 to 7 studs of nothing where no driving box was. After every cut: run `RoadSink26`.
- **Raising the ground in narrow strips doesn't work** (squares of 4 studs jump with their neighbours). Make the driving box reach further.
- **Dry-run a rule on the whole map before it changes anything:** the first `one_surface` rule would have turned 1,268 real concrete side streets into asphalt.
- **Ground materials:** Concrete, Asphalt and Pavement are drawn as jagged blocks; Mud, Grass, Ground and Sand are smooth. The shop ground is Mud wearing our own concrete picture (`YgnForecourt`), and grip, dust and footsteps were set to concrete.
- **A test car dropped on a road by script keeps its own heading.** Pick roads that run the way it faces, or it drives across them.
- **Take pictures late:** big meshes and ground load for 6 to 10 seconds; earlier pictures show faults that aren't there.
