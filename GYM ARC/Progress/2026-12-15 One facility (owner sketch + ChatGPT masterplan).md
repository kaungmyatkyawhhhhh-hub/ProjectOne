---
tags: [gymarc, map, progress]
date: 2026-12-15
version: v3899 (shell), v3903 (layout)
---
# One facility: owner's sketch + ChatGPT masterplan (15 Dec)

Owner: "i sketched the gym facility size, i want it to be like that okay?", then "u can ask chatgpt too for gym rework cuz i dont really think the gym rn is good", "chatgpt forgot vip gym and members gym and the north star pack", "there wont be a thing called pro gym or stuff like that, everyone will have access to the entire gym", and "dont remodel rn, remodel after the gym layout in this session".

ChatGPT plan (my chat, Masterplan Rev02): [[2026-12-15 ChatGPT facility masterplan v2 (raw)]]

## Built
- **Footprint = the sketch.** One building:
  - front wall z +18 for x -160..150, with a glass storefront (mullions every 8, gold band at 16) and a 24-wide entrance at the middle;
  - left wall x -160;
  - back wall z -125 behind the left part.
- **Gaps filled.** Floor, ceilings and walls over the front strip, left strip, left-back block, back strip and mid link (`Workspace.Gym.Facility`). One roof over the whole left wing.
- **Old street front removed:** `Gym.Exterior14` facade, the Starter and Pro front walls (z -3), the entrance side walls, and the tan paving and props inside the new strip. The front strip is now open into the halls.
  - The two leaderboard walls stay as freestanding dark-brick walls with a gold cap (`Facility.FeatureWalls`).
  - The GYM ARC sign and canopy moved out in front of the new glass.
- **Pro Gym lock gone.** `Config.Machines` GymUnlock.Pro 3 -> 0, so every machine is open to everyone. The glass door was already gone.
- **VIP and Members stay gated** where they were. The guards use each room's Zone and ExitSpot, so nothing moved.
  - ChatGPT's smaller rectangles didn't fit the real rooms: Members is 77 wide, its slot was 59.
  - Their outer walls are clad in #26282C.
- **Centre path clear** from the street door to the Winter Yard:
  - the arm-wrestle stage moved off it into the new back hall (x -100..-76, z -122..-106), with brick backdrop, gold ARM WRESTLING sign, hero spot and pendants;
  - entry is a 15-wide opening in the back hall's west wall, with the ARENA sign over it;
  - `Story.Stage` updated to (-83, 0.95, -110.6);
  - the Pro arm-wrestle table now sits beside the stage.
- **North Star pack:** right of the entrance (24 x 20 at x 15..39, z -3..17), facing the centre path.
- **Two boss stages** on the back hall's east wall facing the centre path: `ChampionPlatform` at z -115 (#1) and `ChampionPlatform2` at z -97 (#2, "GYM ARC CHALLENGER"). Both slots are empty, waiting for the bodies session.
- **Cardio along the street glass.** 7 treadmills, their Cardio zone mat and the CARDIO sign moved forward 21 studs. They face the street.
- **Core zone** in the back-left block:
  - 3 pull-up bars, leg raise, dips and crunch bench;
  - two rows with a 13-stud aisle;
  - zone mat, gold corner marks, CORE sign, mirror bank, pillars with gold bands.
- **Lights in the new areas:** 25 linear LED bars (#FFF0D6), with beams across the front strip and the arena hall.
  - `GymMoodClient` has a new facility-wide box after the room boxes, so the new spaces get the hall look instead of town haze.
- **Undo:**
  - everything removed is in `ServerStorage.Backup_Facility15Dec`, with `FAC_OrigParent` set;
  - moved models carry `FAC_OrigPivot`;
  - script backups are there too: Machines_ProLock, Story_Arena, GymMoodClient_pre.

## v3904: in step with the lighting session
- The new walls are now 4a4846 and the new floor tiles 86827c, the hall tones from the lighting session (Was15DecColor set).
- 29 light pools (the lighting session's decal) sit under the new ceiling bars and the arena spot, in `Gym.Facility.LightPools`. There is no fill light in the new rooms.

## Not done / open
- Not Play-tested: I didn't take the shared Play slot. Machine prompts after the moves, the arena flow with the new `Story.Stage`, and runtime lighting in the new spaces are all unchecked.
- Some leftover "Pro" names may still show (zone signs, music areas).
- The front-left strip in front of the VIP glass is open floor (a VIP showcase walk). The left strip is only 8 wide.
- `ThumbnailRigBuilder.RestoreTemplates` still errors: "StageMeshBackup is not a valid member" (older problem, not fixed).
- Next, in this session: remodel every machine as a detailed Blender mesh (the owner asked for it after the layout).

Screenshots: `GYM ARC/Screenshots/facility_2026-12-15/` (aerial_before, aerial_after, plan_top_roofs_hidden, entrance_view, boss_stages, arena, cardio_front, core_zone).
