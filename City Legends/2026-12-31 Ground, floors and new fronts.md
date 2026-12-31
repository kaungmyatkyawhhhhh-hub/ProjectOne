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

