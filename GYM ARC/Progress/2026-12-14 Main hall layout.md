# 14 Dec 2026: main hall re-layout (organized zones)

Owner (screenshot of the hall): "our layout and map is so unorganized, as u see in other gym games, theyre all organized ... i allow u to expand the gym and change layout and anything in map, ur like the executives".

**Saved v3830-v3831. Not published, not Play-tested.**

## The plan of the hall (x west -> east, z front -> back)
The hall is x -44..154, z -3 (street front) .. -89, plus the back hall z -89..-126. The entrance is at x 0 on the south side.

| Band / zone | Where | What |
|---|---|---|
| Front band | z -3..-18 | West: front desk + Trainer Agency, lockers, water, leaderboard (unchanged). East: **CARDIO** row facing the street windows: 7 treadmills (x 72..114), 3 bikes, 2 rowers; lockers on the east wall |
| Promenade | z -18..-26 | Clear aisle across the whole hall; zone signs hang over it |
| Club walkway | x -44..-36 | Clear strip along the west wall to the club doorway (Members / VIP) |
| **FREE WEIGHTS** | x -36..-6 | Rows: 3 flat benches / flat + 2 incline / incline + 2 crunch; two dumbbell rows (7 + 7 spots) with a rack behind each |
| **Main aisle** | x -6..6 | From the entrance straight to the arena |
| **POWER** | x 6..62 | Rows of 4: squat racks / racks + 2 OHP / OHP + 3 barbell rows / 4 deadlifts on oak platforms; plate trees + chalk at the back |
| **MACHINES** | x 68..151 | Rows of 7: legs (4 leg press + 3 hack squat) / hack + leg curl, calf, hip thrust, shrugs, lateral, reverse fly / biceps, triceps, woodchop, dips, hanging leg raise, crunch / 3 pull-up bars; stretching corner at the back |
| **ARENA** | back hall | The arm-wrestle stage at x 0, z -107, at the end of the main aisle, under the old showroom spotlights. Practice table at x 24. The North Star stand is on the west side (x -30). |

Rows sit at z -28 / -42 / -56 / -70 / -83, with 5-7 stud aisles between them. All strength stations face north (toward the arena); cardio faces the windows. Each zone has one dark rubber mat with a thin brass edge (`Workspace.Gym.Zones`, visual only: no collision / query).

## Moved or stored
- **Moved:** all 69 main-hall machines.
- **Stage complex:** the dais, the 6 StoryTables, the practice table, `Story.Stage` (-3.4, 0.95, -102) and `Social.TableSpot` / `ProTableSpot` all moved together.
- **Also moved:** spawn -> (0, -14); 3 NPCs that stood on new machine spots.
- **Stored** (ServerStorage.Layout14Dec_Stored):
  - the old yellow floor outlines and the Pro makeover zone mats/lines;
  - the cardio mats;
  - the back-hall mat;
  - the whiteboard;
  - the LEGS sign;
  - the showroom's candy-cane pillars, red carpet and presents.
- **Zone signs:** retexted FREE WEIGHTS / POWER / MACHINES / CARDIO / STRETCH / ARENA and turned to face the entrance.
- **Undo:** `require(ServerStorage.Tools.Layout14Dec).Undo()` puts the moved pieces back and restores the stored ones. The two config spots and the spawn are separate: their old values are in the comments.

## Checked
- **MapAudit:** CLEAN for machines and cardio. The only flags are "crowded" on the two dumbbell rows (4.5 studs apart, a rack line).
- **Collision sweep:** clean, apart from pieces that are meant to touch (the table on the stage, the mannequin on its dais).
- **Pathfinding from the spawn:** every zone, the arena, the club lobby, Members, VIP, the North Star stand and the agency desk can be reached.

## Not done / for the look pass
- Ceiling pendants and Pro lamps are where they were: line them up over the rows (z -28 / -42 / -56 / -70 / -83) and the aisles.
- The shell was not expanded: the hall (198 x 86 + the back hall) holds everything with room left (the back strip of each zone is open).

## Owner should test in Play
1. Walk in: the main aisle runs straight to the arena; the zone signs read from the door.
2. Boss match: the ARM WRESTLE walk now goes to the back-hall stage. The walk lasts up to 5 s, so check it is long enough from the far machines.
3. The tutorial's bench step and Benny still find their spots.
4. Cardio: treadmills face the windows and can be used.
