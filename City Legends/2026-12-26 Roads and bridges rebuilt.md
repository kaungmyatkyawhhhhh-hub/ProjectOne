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
| 4 | `kerb_tidy.py <work>` | loose kerb scraps out, ragged islands redrawn round |
| 5 | `road_drape.py <work>` | lays lines and lane wear on the new surface, packs the files |
| 6 | `RoadSwap26.luau` | puts them in the place, then takes the old ones out |

Checks, each written apart from the builder: `road_gap_check.py` (open edges inside a road), `road_level_check.py` (does the road you see lie where cars drive), `visfix_check.py` (are the old plates covered).
Undo: `meshes_before_26dec.txt` lists every old mesh with place, size and id. Collisions (`Roads.Collide`) were not touched.

## Lessons
- **A second check that thinks differently finds what the first misses.** The gap check said "fixed" while the first version had made 89,303 sq studs of false ramps between bridges and the roads under them. Only a check for steep new road showed it.
- **Two roads above each other must never share one sheet.** Pieces that touch seen from above with more than 2 studs between them are two roads; the ramp that joins them is cut halfway. Under 0.9 studs they are one road.
- **Long is not thin.** A rule "narrow and more than 0.6 high = rubbish" threw away 40-stud strips of a sloping road. Judge by slope, not by height.
- **The driving boxes on this PC are from 16 November**; some areas were rebuilt later. They only count where they fit most of the road around.
- **Measure at phone level.** Studio runs at graphics level 21, a cheap phone at 3 to 8. At 21 Roblox draws the ground of the whole map (2,440 draw calls), at 1 to 12 none of it.
- **Hiding parts to measure them is wrong:** it breaks batches and adds draw calls. Take the group out on the client.
- **Heavy runs on the PC while Studio has the map open can freeze Studio** (26 Dec, 2 minutes, then the place was closed). Run them with Studio closed or with 5 processes at most.
