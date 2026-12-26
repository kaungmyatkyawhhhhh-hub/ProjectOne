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

New concrete picture for bridges, kerbs and pavements: `tools/yangon/city/bridge_concrete.py` (the old one had dark blotches that read as camouflage on a big wall).

Checks, each written apart from the builder: `road_gap_check.py` (open edges inside a road), `road_level_check.py` (does the road you see lie where cars drive), `visfix_check.py` (are the old plates covered), `road_cover_check.py` (is every bit of old road still there, and no road where none was), `road_files_check.py` (reads the finished files: lines and wear on the road, faces up, Roblox limits).
Undo: `meshes_before_26dec.txt` lists every old mesh with place, size and id. Collisions (`Roads.Collide`): only made longer at the edges (`RoadSink26.luau`), version 2941 has the old ones.

## The night sky (same day)
Roblox darkens a sky picture at night and dyes it purple between 18:40 and 21:30 on the sun clock. Painted in the colours it should have, it came out pure black. Now: the picture is painted far too bright (horizon 255, 244, 222), measured with a ladder of greys, and the sun clock hurries over the purple hours at 20.3 to 20.9 (`DayCycle.lua`). Script: `tools/yangon/city/yangon_night_sky.py`.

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
- **Take pictures late:** big meshes and ground load for 6 to 10 seconds; earlier pictures show faults that aren't there.
