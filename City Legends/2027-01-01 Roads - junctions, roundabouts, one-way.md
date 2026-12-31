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
