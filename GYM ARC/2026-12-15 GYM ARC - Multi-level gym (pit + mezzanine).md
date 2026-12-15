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

## Follow-up fixes (v4111)
- **Boss arena:** GymGoerService (backup `ServerStorage.Backup_Levels15Dec.GymGoerService_preLevels15Dec`).
  - In their free time, roaming bosses (BossRoam) stand at 4 new `Gym.NpcSpots` "Arena" spots on and around the PR stage (for both Starter and Pro), and pose half the time.
  - When their signature machine is taken, they pick a pit machine instead.
  - Boss tags and taunts are untouched.
- **Stair routes:** `StairRoute_Pit` and `StairRoute_Mez` (tag StairRoute, Order 1 = foot). The stair-route picker now only uses a flight that spans both heights.
- **Aisle:** the ProGym cable rows moved from z -57/-43/-29 to -50/-38/-26. That leaves 6.1 studs of clear aisle at the pit rail and 5 studs between rows.
- **Light decals:** the baked floor-light decals and the chalk stencil over the pit were lowered 9 studs.
- **RestoreTemplates:** Config.StageMeshBackup is gone, but all 14 arm templates are healthy. It now returns 0 and errors only if a template actually lost its mesh (backup `ThumbnailRigBuilder_preLevels15Dec`).
- **Edit checks:**
  - Ramps are 30-31 deg against a max slope of 89, collide, and run flush at both ends; the step meshes don't collide, so no jump is needed.
  - None of the 149 prompts sits under a rail or floor (the 8 pit lift prompts sit on their own bases as before; LOS is off on all).

## v2 (v4114 -> v4119)
- **Pit v2** (owner: "tight and compact"): pit x 8..66, z -88.5..-50, floor -8.9; stair at z -56.5; racks at z -57.5; deadlift platforms at z -71; PR stage at (55, -85.3). Cable machines in 2 rows (z -27 / -39). Mezzanine slimmed to a balcony (x 66..149, z -2..17, top 10.1) with cardio in one row at z 9.3.
- **Grass / terrain**: LeafyGrass under the hall was replaced with Ground (x -164..156, z -128..20). The terrain inside the pit is cleared to Air.
- **Flicker**: 478 coplanar parts were raised 0.02 (`LV15ZFix` attribute). NPC and arm-table parts were reverted.
- **Arm wrestling moved to the back hall (Hall of Champions)**:
  - The stage (Gym.ArmWrestleStage + StageRail/Lamps/Sign, workspace.ArmWrestleTable) is at x -2, z -111.5, turned 180.
  - The 7 hall tables and ArmWrestleTablePro sit on a grid at x -37/-27/-17, z -96/-107/-118, each with a TableMat (Hall15Dec.ArenaMats15Dec). The showroom wood floor was extended to x -43.6.
  - The ARM WRESTLING gantry is now the hall entrance arch at (-27, -90.2).
  - Story.Stage changed from (-127, 0.95, 10.9) to (-6.9, 0.95, -106), in both the RS and SS Config.Story. The RS.StoryTables templates are moved to the stage plus (4.9, 1.85, 0).
  - Arnie's corner moved to the old room. Every moved thing keeps `LV15From`.
- **Old arm room is now a Stretch & Recovery zone**: 5 stretch mats, 3 foam rollers, a plyo box set (30/24/18 in) and 2 wall bars. They come from `Art/Levels/build_recovery.py`, `RecoveryKit.glb` (3,160 tris), asset 109449229684644, and live in Gym.Facility.ArmRoom.Recovery15Dec. The arm leaderboards on the FeatureWall stay where they are.
- Lighting session: the fake contact-shadow pools (Gym.BakedLighting.StationPools) still sit under the old positions.
- **VIP prints swapped (v4121)**: Gym.Facility.Murals.VipPrint1-4 showed shirtless lifters (account warning risk), so they now show equipment-only art.
  - Images: boulder, farmer's handles, rack and plates, cropped from Item15/src into `Art/Murals/vip_print_*_v2.png`.
  - Asset ids: 133073160677782, 106984407547216, 92713660461583, 111191371652124.
  - The old ids are in each Decal's OldTexture attribute. Ids 2-4 were still in moderation review at save time.
- **Keep the EntranceGantry** (Gym.Facility.ArmRoom.EntranceGantry) at the arena entrance. ArmLadderNpcClient reads its position at runtime to pick the 2 hall tables nearest the entrance for ladder opponents (arm-ladder commit 3d6b6ecf7).
- **Powerlifters-style arena + leftovers (v4126)**, owner: "arm wrestling place and lighting should look like powerlifters". Reference: `Research/2026-12-14 Power Lifters arm wrestling/aw_sheet.jpg` (red walls, black-gold leaderboard wall behind the tables, gold neon sign, warm spots, plants).
  - The FeatureWall (marble wall with the MOST WINS / WIN STREAK boards and the Item15 posters on its back) moved from the old room to the arena's west side at (-43.3, -107). The boards face the tables.
  - The table columns moved to x -36.3 / -26.9 / -17.5.
  - The back and east hall walls are now red brick (#86302A on GA_DarkBrick; old colours are in `LV15OldColor`). A new red brick wall plus a wood wainscot sits inside the Members east glass (Hall15Dec.ArenaWestWall15Dec).
  - `Hall15Dec.ArenaLights15Dec`: a warm spotlight over each table and the stage, 4 warm wash lights, and a gold wash on the boards. GoldGlow15Dec PointLight on the gantry neon.
  - Plants moved into the arena. The old room's hanging ARENA sign now says RECOVERY, and its wall bars stand at the facade.
  - Treadmills: the 2 Starter treadmills were repainted to the Pro (black/gold) look, part by part. Backups are in Backup_Levels15Dec.Treadmill_preRepaint*.
  - Lighting session to do: re-bake the graphics-1 FloorLight tiles f16_0_0 / f16_1_0 (old wall shadow strips) and the arena tiles.
- **Arena v2: an enclosed Powerlifters-style room (v4128, 16 Dec)**. The owner said v4126 (an open hall, all red brick) was "not like powerlifters". I studied the full-size frames of the owner's recording (`Videos/Captures/Roblox 2026-12-14 00-13-16.mp4`, 2:20-2:40).
  - **Powerlifters' room**: enclosed, with a doorway. A big gold ARM WRESTLING logo in a gold A-frame on amber-backlit wood slats. Dark grey walls with red strips, red brick only behind the MOST WINS board. A light stone walkway grid with a black mat per table. Lockers, plants, warm up/down sconces.
  - **Ours**: `Hall15Dec.ArenaRoom15Dec`.
    - Grey walls (16 tall): back panel, east wall at x 8.4 (keeps the Winter Yard arch outside), front walls with the doorway under the ARM WRESTLING gantry.
    - Red strips, red brick insets behind the boards and on the east wall.
    - Stone floor under the table grid. A slat logo wall behind the stage with a gold SurfaceGui logo and a SurfaceLight.
    - 2 locker banks on the front wall, 8 sconces with up/down spots.
  - **New kit**: `Art/Levels/build_arena.py` → `ArenaKit.glb` (8,772 tris), asset 97885484929590.
  - The back-hall brick tint from v4126 is reverted.
- **Phone arm tables + PhoneMidtone fix (v4131, 16 Dec)**:
  - **Bug fixed:** MobilePerfClient set `Color3.fromHex(PhoneMidtone)`, but 865 of 2,438 PhoneMidtone attributes are Color3 values, so on low-end devices it would throw and skip the rest of the phone setup. It now accepts both.
  - **Phone tables:** 203 SurfaceAppearance parts on 15 arm tables (hall, Pro, stage, StoryTables) are marked `PhoneDropSA`. On low-end only, the client destroys their SurfaceAppearance and turns Metal into SmoothPlastic, so the PhoneMidtone shows instead of black metal. PC is unchanged.
  - Backup: `Backup_Levels15Dec.MobilePerfClient_prePhoneTables16Dec`.
  - The two leftover skirting boards are moved to the backup.
  - Not play-tested at graphics 1.
- **Automatic entrance doors (v4133, 16 Dec)**:
  - **Model:** Blender kit `Art/Levels/build_autodoor.py` → `AutoDoorKit.glb` (1,532 tris, FLAGGED {}, asset 139939230129618). It has a door leaf (powder-coat frame, smoked glass at 0.85 SmoothPlastic, gold leading edge, seal) and a track header with gold lines and red sensor eyes.
  - **Client only:** the template is `ReplicatedStorage.AutoDoors.Template` and the spot is `AutoDoors.Spots.MainEntrance` (0, 0, 18.5). The LocalScript `StarterPlayerScripts.AutoDoorClient` builds each player's own door in `workspace.LocalAutoDoors`.
    - It opens when the LOCAL character is within 11 studs or inside the doorway, and closes 1 s after they leave.
    - The 0.5 s Quad-out tween moves the leaves ±5.8 studs; the swoosh sound is 138779541423133.
    - Sliding leaves never collide. Side panels collide for that client only. The server has nothing in the doorway.
  - **Phone:** parts carry PhoneMidtone + PhoneDropSA. Client-made parts aren't streamed out.
  - The street facade has no other open entrance (ray probe x -170..170).
  - Not playtested.
- **Arena logo wall: glow and flicker fix (v4136, 16 Dec)**:
  - Owner: "should have the effects like in powerlifters and glow too and also its flickering and overlapping".
  - **Flicker cause:** the logo wall's Back and Glow meshes sat inside or coplanar with the BackPanel face (z -123.5). The whole LogoWall moved +0.5 z (attribute LV16Moved).
  - **Effects added:**
    - Glow neon is warmer (#FFAA3C), with a SurfaceLight LV16Light (2.2, range 14).
    - Two floor uplights graze the slats.
    - Gold dust motes drift up in front of the wall (LV16Dust, 7/s).
    - SurfaceGui Brightness is 2.2, so the text blooms.
  - **Fern:** it poked through the east wall and then onto the stage. Moved to the front-east corner (6.2, -93.6); its old spot is kept in LV15From.
- **Open arena entrance + Winter Yard path (v4138, 16 Dec)**:
  - **Arena entrance.** Owner: "no breathing space when theres a huge sign covering almost the entire doorway".
    - Moved to `Backup_Levels15Dec.GantryBoard16Dec`: the big marble ARM WRESTLING board (MarbleFascia, NeonLetters, Neon, Vein, Cap, GoldSide, TextHost, NeonGlow) and the room's DoorHead.
    - The opening is now clear to y 14.1 (about 2.5x player height), 19 wide between the gantry posts.
    - New slim LOADLINE strip `EntranceGantry.SignStrip16Dec`, 1.7 tall (about 1/4 of the old board) on the header beam. It has a carbon plate, gold neon edges and an ember tick, and reads "ARM WRESTLING" in Montserrat Heavy Italic with a gold gradient.
    - The gantry's WorldPivot is unchanged, so ArmLadderNpcClient's DOOR stays the same.
  - **Winter Yard.** Owner: "people cant go to winter yard any more".
    - The arena room's NE corner (FrontWallE end at x 8.7 against the pit-rail corner) left about a 2-stud diagonal gap into the corridor to the yard arch.
    - Cut the corner: FrontWallE now ends at x 2.4, EastWall starts at z -96.55, and a new `CornerWall16Dec` runs at 45 degrees.
    - The corner sconces and red strip moved to `Backup_Levels15Dec.ArenaCorner16Dec`. The fern is also there now.
    - The yard is reachable with a 7-stud-wide agent (radius 3.5), with no jump. YardDoorFill was removed for the test, as AdventService does while the event is on.
  - **Walk-path check (PathfindingService from spawn, no jump):** Winter Yard arch and middle, arena door and stage, recovery zone, and all 40 Gym prompts reached. Prompts inside a machine or stool were checked from 3 studs away.
- **Pit to Winter Yard stairway (v4139, 16 Dec)**: owner drew the path: "revert the cut corner and make the path like this, the stairway from the pit to the winter yard".
  - **Corner cut reverted:** FrontWallE and EastWall restored from the clones. CornerWall16Dec deleted. The sconces, red strip and fern are back in place.
  - **Stairway:** `Levels15Dec.Pit.YardStair16Dec` is a clone of the pit's own stair kit (treads, yellow nosing, concrete cheeks, steel rails) plus its walkable 30-degree StairRamp.
    - It is turned to run straight up the pit's south wall to the deck in front of the WINTER YARD arch.
    - Pivot is at (17, -3.1, -81), so the lane is x 10.4-23.6: about the arch's width, with no racks or platforms in it.
  - **Rail gap:** PRails x 14/18/22 moved to `Backup_Levels15Dec.PitRailYard16Dec`. PRail x 10 was shortened to x 8-10.3 (original copy in the same backup). The stair's own rails are the handrails on both sides.
  - **Pathfinding, no jump:** spawn to pit, pit to arch over the stair, pit to yard with a 6-wide agent, and spawn to arch all succeed.
  - No StairRoute tag was added, so GymGoer NPCs don't use the new stair.
