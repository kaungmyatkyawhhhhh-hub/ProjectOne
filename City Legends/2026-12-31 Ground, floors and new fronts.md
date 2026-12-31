# Ground, floors and new fronts (31 Dec 2026, evening)

## Why cars fell through the ground
My own mistake of the day before: the trench cut under the roads was wider than the solid boxes above it. Drawn roads are not solid; the car stands on invisible boxes. Between road and pavement there was a hole.
- `tools/yangon/RoadTrench31.luau` fills it again (whole map), `GroundPoke31.luau` pushes ground that sticks through a road down. A cell a quarter full is drawn up to 1.7 studs higher than its number says, so ground stays 3.2 under a road.
- Test: 31 cars dropped at the bad spots, none sank. 169 of 10.2 million points are still above a road.
- Wheels IN the pavement and cars floating are a second thing: the floor boxes do not follow the drawing everywhere. A whole-map repair is being calculated (`build/swarm31/floor/`).
- After every new road piece: PaveSink28, RoadTrench31 (cut, mend), GroundPoke31, WallBoxes31, RoadKind31.

## New fronts in the game (each from photos)
| Place | Script | Still wrong |
|---|---|---|
| Novotel | `Novotel31` | 18% too low, garden paving lumpy |
| Optima Werkz | `OptimaFront31` | four bays, the real one has five (owner wants four); ditch in front |
| Rider Auto | `RiderFront31` | white fence too bright, cables without all poles |
| Lotte | `Lotte31`, `LotteFloor31` | gate guessed, forecourt dark at night |
| Myanmar Plaza and Melia | `PlazaMelia31` | hotel drop-off runs in front of the podium, in reality under it; no mall gate bars |
| Dala bridge and Dala side | `DalaFloor31`, `DalaNight31`, `DalaTown31` | thin town, few stalls; toll name must be read by a Burmese reader |

Each has `go()` and `undo()`; ids in `tools/yangon/Swarm31_ids.luau`. Old parts sit in `ServerStorage.*31Old` until the next publish.
**Lotte and drives:** drawn drives are never solid. Give every new forecourt its own floor boxes and push the ground under it (`LotteFloor31`), islands included, or a hill stays in the middle.

## Lamps on wide decks
`LampPools`: on a deck wider than 44 studs with lamps at both edges each lamp lights its own half, brighter. Dala bridge is now evenly lit, white towers and cables as in the photos.

## Lesson
A place is done only when it is seen in a Play beside its photo. And finish the owner's whole list: `build/swarm31/PLACES.md` and the 162 missing places (list below).


## Later the same evening (version 3418)
- **In:** Central (`Central31`, 21 meshes, moving LED ring `client/LedRing`), Sedona front (`SedonaFront31`), Diamond Inya end walls (`DiamondInya30`), second round of Optima, Rider and Lotte, junction under the city end of the Dala bridge (`road31j1`), Plaza island (`PlazaIsland31`).
- **Lumpy ground:** `GroundSmooth31` takes mounds and spikes out of open ground (count first, then `GroundPoke31`). Done at the Dala junction, Optima and Rider, Novotel, Plaza to Melia, Central. At the junction asphalt had been painted on the grass: back to grass.
- **Violet night:** the night air itself was light violet (158,162,196), so everything far away turned violet. Now 76,68,60: black night, faint warm city glow.
- **White paint burns out:** a painted picture above about 200 turns into a glowing white in the afternoon sun, and a part's Color does not tint a picture. Paint white as 185 to 200.
- **Close a door in the numbers:** shoot rays across the whole opening. A door that looks shut can leave a gap beside it.
- A new helper tool does not know what was added meanwhile: `LotteBoxes31.go()` took 346 of Lotte's floor boxes away. Count before and after. **Do not run it.**

## Night of 31 December (version 3425)
- **Junction City** (outside, `JunctionCity31.luau`): both towers, mall, screen, canopy, footbridge, 19,111 triangles in 17 pieces instead of about 257 plain parts. Seen in a Play by day and night beside the photos: shape and colours fit. Still open: the market sign has no Myanmar line, the back is guessed from satellite, red and white kerb missing.
- **Shwedagon east, north and west stairs** (`ShwedagonStairs31.luau`): the hanging stairway over a cut bank is gone. A test character walked all three from the street to the platform without stopping.
- Two kit blocks of flats stood exactly on the west and north gate (the map data counts the gate halls as buildings). Now kept out by `ShwedagonW_hall` and `ShwedagonN_hall`.
- Lesson: Studio's Edit preview ignores the keep-out boxes, so a wrong tower seen in Edit may not be in the game. Look in a Play before repairing. And a camera inside a house sees no walls, only ledges.
- After a place is loaded: `GroundSmooth31`, then `GroundPoke31`, over its square. New ground at Junction City was full of lumps before that.
- Second judge (did not build): Dala 9/7, Sedona 8/6, Central 8/6 by day and 8/5 by night, Plaza 8/5, Melia 8/4, Novotel 8/4, Optima 7/4, Rider 7/3, Diamond Inya 5/3 (recognisable / passes for a photo). **None passes yet.** Repairs running: kerbs, planting, parked cars, flat forecourts at Melia and Novotel, Rider's fence.
