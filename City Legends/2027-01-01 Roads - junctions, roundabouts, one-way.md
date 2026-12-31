# Roads: junctions, roundabouts, one-way streets (1 Jan 2027)

Owner, 31 Dec: "all the roads are wrong and messed up, go do ur studies and fix all of them", "ingame some roads that are one way / two way are two way / one way in real life", "the roundabouts are wrong from real life too".

## What was done
Three drawings were stacked and loaded once, 409 map squares (2,381 road pieces):
1. **Junctions:** torn kerbs, open street ends and gaps closed over the whole map by rule; 13 bad places by hand.
2. **Roundabouts:** size, arms and painted islands redrawn from satellite pictures; Sule's island is egg-shaped as in real life; the gold canopy stands on U Htaung Bo, the gold urn on Hanthawaddy, U Wisara's column on its own ring.
3. **One-way streets:** paint and traffic lanes follow OpenStreetMap: 32 km of lane turned.

| Whole map | Before | After |
|---|---|---|
| Open road edges | 891 | 54 |
| Torn kerbs | 3,005 | 319 |
| Raw street ends | 4,202 | 128 |
| Triangles of the roads | 8.16 M | 8.76 M |

(Counted before the roundabouts and the 13 hand places went on top.)

## Lessons
- **Stack drawings on files, load once.** Three rounds would have meant 3 x 400 MB in Studio.
- A tool that has "never run in real Studio" has a fault: `Rings31` looked for plants "not inside a Model", but the whole map is a Model. Look at the first answer ("0 hedges" was the hint).
- Far ground in Edit looks like grass over the road. Stand there 25 seconds before calling it a fault.
- After road pieces always: floor boxes again (`build/swarm31/floor`), then trench, pits, ground poke.

## Where
Tools: `tools/road_surface/RoadSwap29.luau`, `Places29.luau`, `Rings31.luau`. Data in Studio: model 95485688345031 (`imports/sync/final31.rbxmx`). Road files `build/swarm31/final/upload/`. Ids below.

## Not certain
- **Baho Road:** sources disagree on one-way or two-way. It is one-way north now. The owner knows the street.
- Roundabout 3 has red and white kerbs in photos of 2014 and 2018. They are off: the owner called such kerbs unreal in November. `R.kerb3(true)` turns them on.
- 733 solid lines still end in open road; slabs in the road at (42076,25449) and (48115,17683).

## Undo
Place version 3459.

## 1 Jan, night: floor, things on roads, Sule kerb
- **Floor under the new drawing laid again** (`build/swarm31/floor`, two halves, 412 map squares): road spots without a floor 4,143 to 393 of 27 million; more than 0.3 studs off 29,958 to 4,375. Boxes about the same (217,000).
- **Pavements still carry about 0.5 studs lower than drawn** in 7 of 10 spots (wheel sinks 17 cm). All of them right would need 290,000 more boxes: too heavy for phones. Those beside main roads come first.
- **Painted kerb round Sule** stood on the old circle, in the road: `tools/yangon/SuleKerb31.luau` puts the 296 blocks on the new egg shape (points out of the drawing: `sule_kerb31.py`).
- **Three invisible walls** lay across the redrawn lane under the city end of the Dala bridge (`WallBoxes31` finds them).
- **Old street kit on roads:** `tools/yangon/KitOnRoad.luau` (whole map now): 9,224 things stood on the new carriageways: 591 trees, 2,031 pieces of garden wall, drains, poles, cables. The invisible shell of a garden wall is cut only where it runs over the road (before, all of it went). **Run it after every change of the roads.** The kit has its own letters: never write them with ordinary base64.
- Ground that covers road or forecourt right after arriving is Roblox's coarse ground (gone after about 25 s). Judge a place only after 30 s.
- Petrol stations: all ten seen, filling tried in a Play (46 to 60 litres). New sounds `FuelFill`, `FuelDone` (real pump recordings), not heard by a person yet.
