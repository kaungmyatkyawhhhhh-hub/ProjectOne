# prison_kit: the big prison behind the City Police (27 Dec 2026)

What it is and why: `City Legends/2026-12-27 The big prison and the start of the round.md`.

| File | What |
|---|---|
| `plan.py` | every number once: walls, rooms, stairs, gates. Models, code and paper test read it |
| `build_walls/cells/rooms/yard.py`, `build_prison_bits.py` | the five models (Blender 3.6 in the background) -> `Prison*.glb`, `plan_*.json` (their solid boxes) |
| `ids.json` | the uploaded models on Roblox (PATCH the same ids for a new version) |
| `PrisonPlace.src.luau` + `make_place.py` | -> `PrisonPlace.luau`: puts everything on the map in Studio's Edit |
| `PrisonLane.luau` | the square where the cable lands: old road piece out, ground lower, floodlights on the west wall |
| `PrisonSign.luau`, `build_sign.py`, `exit_sign.py` | the green exit lamps (stay lit in the blackout) |
| `ways_out.py`, `test_prison.py` | all four ways out walked on paper; every gate, lamp, camera, the truck |

**Put it on the map again** (Studio, Edit, with your turn): insert the five models from `ids.json` into ServerStorage as `PrisonHold_Yard`, `_Bits`, `_Walls`, `_Cells`, `_Rooms`, run `PrisonPlace.luau`, look, then **delete the five `PrisonHold_*` folders** (the place is at Roblox's size limit).

**Traps:** ground dug or filled shows up in Studio only seconds later. The trees and houses you see inside in Edit are the edit preview, not the game. `NovoEpoxy` has yellow parking lines painted in it: floors use `YgnConcreteBare`. `Config.BigPrison` only goes live together with the map and `ReplicatedStorage.PrisonKit`.
