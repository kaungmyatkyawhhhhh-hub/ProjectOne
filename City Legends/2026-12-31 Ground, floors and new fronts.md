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

## Later that night: floor follows the drawing, fronts second round, painted kerbs
- **Floor (the wheel in the pavement).** 408 of 417 map squares got new invisible floor boxes cut to the drawn road (`tools/yangon/FloorSwap31.luau`). Same spots before and after: road where a wheel sinks 10.2 % -> 0.8 %. Pavements still sink a little in many places (a third has no box; full cover would need 277,000 more boxes, too many for phones). Nine squares (Dala, Lotte) come with the next road batch.
- **Order after a floor swap:** `RoadTrench31` cut, then mend (W.go(nil,nil,nil,nil,true)), then `GroundPoke31`.
- **Coarse ground at Junction City:** for 10 to 20 seconds after you arrive, banks of earth can cover the pavement. The road stays free. Smoothing the inner city took 265,714 bumps away; new option `W.walks` / `W.also` cuts under pavements and forecourts.
- **Novotel, Optima, Rider second round** (`Novotel31b`, `Optima31b`, `Rider31b`): one paved court with palms, longer garden wall, dark metal hall and grey-white fence.
- **Rider Auto has more than one showroom** (owner, 31 Dec: "also the rider auto, not the premium exclusive one"). Ours beside Optima IS the "Premium Exclusive" one. The main one was missing; it is being studied and built at its own address.
- **Red and white kerbs** (`StreetDress31.luau`): worn, only where a photo shows them (Central, Novotel, Sedona, Melia, Junction City, Diamond Inya). On 27 November the owner called clean ones unrealistic, so he must look at these.
- **The Central's phantom median** came from `YangonMedians.lua`: built before the road boxes had streamed in. It now waits for them.
- Road patches softer and smaller, asphalt more neutral grey (113, 110, 106).

## Shortly before midnight: five more places (version 3440, clean)
- **New in the game:** Meliá and Plaza second round, Central Station, Secretariat, Strand Hotel, and the first Rider Auto (No. 6/B Ma Kyee Kyee Street). The owner asked for "the rider auto, not the premium exclusive one". The one beside Optima stays.
- **Seen in a Play, day and night.** The station front is still too dark at night. A sign of a neighbour hung behind the Rider yard: its keep-out box is now 6 studs wider (not looked at again yet).
- **Pit closed:** between the side street and the Rider hall lay a hole 4 studs deep (`SideStrip31`). Lesson: a picture from the front did not show it, a low picture from the corner did. After every new front, shoot rays along the edge between pavement and wall.
- **After a jump of 14,000 studs** the road drawing needed more than 24 seconds in Studio (22 GB in use). The car did not fall. Normal driving showed no such gap.
- Undo: everything of this section = version 3425.

## Night to 1 January 2027 (after version 3440)
- **Ditches beside pavements are filled** (`PitFill31.luau`): the trench under the roads had been cut into narrow verges too. About 41,000 ground columns filled, the deepest nearly 15 studs. Low edges went from 3,081 to 144 before the second round. After new road pieces run PitFill31 after RoadTrench31, then GroundPoke31.
- **Ten petrol stations** (`Fuel31.luau`, ten lines in `Config.Fuel.Stations`): SPC follows photos of that exact station. The other nine stand at the real spot, their form is the chain's usual look or a guess. The FUEL button works at the pump. No refuelling sound yet.
- **Baked shop signs.** Signs of old houses are big merged sheets, so they stay hanging when a new building replaces the houses. 70 pieces in 14 sheets cut out (`tools/yangon/city/signs_in_lots.py`, `ShopSignsCut31.luau`). After every new KeepOut box: export the boxes, run the script, it must say "in lots 0". The sheets are stored turned by 180 degrees: a first count without that turn found the wrong signs.
- **Colours:** outside judge said the ground of the new places shines too white. Pictures of station, Plaza, both Riders, Secretariat and Optima are darker (ids in `Swarm31_ids.luau`).
- **Night:** `NightFronts31.luau` lights the station front and the Rider Auto letters.
- **Judge 3** (did not build it): recognisable 7 to 9 of 10, passes for a photo 4 to 6. None passes yet.
- **Real drive with the car's own wheels** past 16 new places: no fall, the road itself without a bump. Hits were kerbs, one traffic car and a station wall after the test driver left its lane.
- **Judge 3's open list is in** (`JudgeFix31.luau`: cones, trees, novotel, rider, lights, night, patch, cables; each with look, go, check, undo): 16 street trees (Strand, Plaza, Optima, Rider) and 12 royal palms at the Secretariat, round palm trunks with small lights at Novotel, warm windows at the Strand, two lamps at Melia, one joined R+A mark at both Rider Autos (our own drawing). Seen in a Play by day and night. Not judged again yet.
- **Leaving something out in one spot:** `src/client/CalmBoxes.lua` reads boxes in `ReplicatedStorage.YgnKit.Calm`: `Wear` = no road stains, `Wires` = no cables. No code change needed for the next spot.
- **The save row of the one-button check** failed once by mistake: Goals looks every 5 seconds, the test waited 1.6. Now 5.6. Players' saves were never wrong.
