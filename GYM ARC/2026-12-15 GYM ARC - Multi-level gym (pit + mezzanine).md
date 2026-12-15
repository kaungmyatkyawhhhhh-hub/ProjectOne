# GYM ARC - Multi-level gym: lifting pit + cardio mezzanine (15 Dec 2026)

Owner: "In Silver's gym, the gym isnt one level" -> "start the pit and mezzanine". Saved **v4109** (Studio, not published).

## What was built
- **Kit:** `Art/Levels/build_levels.py` -> `LevelsKit.glb` (12,816 tris, backfaces FLAGGED {}), asset 116396816435871. Groups: pit stair, mezzanine stair, pit rail, glass rail, column, deadlift platform.
- **Studio script:** `Art/Levels/LevelsBuild.luau`. Everything new is in `workspace.Gym.Levels15Dec` (Pit, Mezzanine).
- **Sunken pit:** x 8..66, z -88.5..-60, 9 studs deep (floor top -8.9, same GA_TrainingRubber floor).
  - 12-wide stair from the centre walkway, x 8 -> 23, z -74..-62, with an invisible walk ramp.
  - Concrete retaining walls, rubber wainscot, an amber light line under the rim, a yellow safety edge, and black rails on 3.5 sides (open where the stair lands).
  - 4 squat racks in a row at z -67 (x 30 / 39.5 / 49 / 58.5).
  - 4 deadlifts on oak lifting platforms at z -78.
  - Plate trees and chalk bowls along the back wall.
  - PR stage (20x6.4) under the leaderboard wall, with the PR bell moved over it (x 55).
- **Mezzanine:** deck x 66..149, z -20..17, top y 10.1. Columns on z -19.2, a powder-coat fascia with an amber line, glass rails, 5 downlights underneath.
  - 10-wide oak stair up from the front strip, x 50 -> 66, z 2..12.
  - Cardio moved upstairs: Starter Cardio, 2 ProTreadmills, Rower, Bike, plus the Cardio zone mat.
- **Reach:** each level is about 4-5 s of walking from the spawn walkway (WalkSpeed 16).

## Undo
- Cut floor pieces (12 hall floors/slabs, 5 Power zone parts) are in `ServerStorage.Backup_Levels15Dec`, each with an `LV15Parent` attribute.
- Every moved model/part keeps its old pivot in `LV15From`.
- Terrain under the pit was cleared to Air.

## Not done / follow-ups
- Edit check only: no Play test yet (walk the ramps, check machine prompts and the PowerliftingService Y range in the pit).
- Bosses are not moved into the pit arena yet.
- The arm-wrestling row at z -57 sits about 2.7 studs from the pit rail.
- NPC walk paths may cross the pit.
- Pre-save RestoreTemplates still fails on StageMeshBackup (reported, not fixed).
