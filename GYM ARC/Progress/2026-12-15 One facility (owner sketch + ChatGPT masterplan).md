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


## v3906: rebuilt to the ChatGPT plan + bug fixes (owner: "the layout rn is completely different from the chatgpt's one", "there is so many bugs")
- **VIP and Members are now new glass-front rooms** at the back of the left wing, front wall at z -68:
  - VIP is at x -160..-103.5, door at x -131, with 19 machines in 4 rows.
  - Members is at x -103..-45, door at x -74, with 12 machines. Its east glass wall faces the showroom.
  - The old room shells and DoorFrames, the Club lobby and the Club sign are stashed in `ServerStorage.Backup_Facility15Dec`.
  - The Door, ExitSpot (z -61) and Zone parts moved, and `Config.Town` was updated. `Config.GymLighting` lists VIP and Members before Starter, because their Zones now sit inside the Starter Gym's Zone.
- **Public machines are moved into the ChatGPT districts:**
  - dumbbell rows and benches in the left wing;
  - deadlift, overhead press and barbell row along z -23;
  - 6 squat racks on the back wall at z -82.5;
  - the cable/accessory row and the leg machines on the right side;
  - pull-up bars, dips and crunch benches in the front-left strip;
  - 7 treadmills behind the front glass on the right.
- **Arena:** the stage and table are front-left at (-132, 7.5), and `Story.Stage` is now (-127, 0.95, 10.9). The ARENA sign hangs above it.
- **Back wall:** both leaderboards and the PR bell now hang on the back wall behind the squat racks, at about x 58, 85 and 109.
- **Bugs fixed:**
  - the freestanding brick feature walls, the old Pro canopy, the OPEN 24/7 sign and the parapet are gone;
  - 20 old front curtain mullions are stashed;
  - the Starter west wall and the back hall west wall are stashed;
  - snow terrain no longer pokes through the wing floor;
  - the wing has one floor and ceiling, plus 20 LED bars with light pools.
- **Not checked:** not Play-tested. Door locks, prompts and the arena flow are still unchecked. RestoreTemplates fails with the known StageMeshBackup error.


## v3908: textures on every plain surface (owner: "we need full maximum detail on everything to make our game look premium")
- 332 architecture parts that had no texture now use our existing GA_ textures:

  | Material | Texture | Parts |
  |---|---|---|
  | Concrete | GA_CastConcrete | 23 |
  | Big rubber mats | GA_GymRubberTile | 2 |
  | Small rubber | GA_RubberCrumb | 15 |
  | Gold and small metal | GA_BrushedMetal | 117 |
  | Other metal | GA_PaintedSteel | 119 |
  | Wood | GA_PlatformOak | 6 |
  | Fabric | GA_Canvas | 50 |

  Undo: each part's `OldVariant` attribute.
- Machines were left alone on purpose. They get full detail in the remodel as Blender meshes with baked PBR textures (SurfaceAppearance: colour, normal, roughness, metalness).
- Still open:
  - The floors don't match: the Starter floor is #292929, while Pro and the wing are 86827c (the lighting session's tone).
  - Ceilings and the back hall brick have no high-detail sets of their own yet.


## v3909: dumbbell wall (owner: "dumbbell area should have a dumbbell rack, and why the pads so seperate and scattered around so far")
- All 14 dumbbell stations now stand in one tight row, 4 studs apart, along the left wall (x -154.5, z -62..-10), facing into the gym.
- Behind them, in `Gym.Facility.DumbbellWall`: 4 cloned DumbbellRacks against the wall, a dark rubber strip with a gold edge, and a mirror above the racks with a gold frame.
- The 5 Starter wall washers at x -44 that now pointed at open space are stashed in the backup (the lighting session asked for this).


## v3917: exterior, entrance, roof, public walls, ceiling spine + architecture textures (owner: "also the gyms exterior too and also the entrance and walls and every full detailed texture possible in the gym")
ChatGPT's specs are in `Progress/2026-12-15 ChatGPT exterior + entrance + walls spec (raw).md` and `Progress/2026-12-15 ChatGPT ceilings + textures T21+ spec (raw).md`. Built to them in Studio:

- **Front façade** (`Gym.Facility.Facade`); the old `Storefront` is stashed in the backup:
  - 12 concrete pilasters on stone bases with metal caps;
  - 12 storefront bays, each with:
    - a stone plinth and glass (transparency 0.7);
    - mullions at about 7 studs and a transom;
    - a steel lintel;
    - standing-seam cladding from y 20.5 to 29.5;
    - a parapet up to 32.6;
    - a warm band light;
  - 18 vertical fins in 6 groups;
  - 6 pilaster sconces, lit up and down.
- **Entrance crown:**
  - stone piers at x ±19 rising to 34.5, with a gold reveal and edge diffusers;
  - a metal fascia with a big silver "GYM ARC" and gold "BODYBUILDING CLUB";
  - a 24 × 14.5 open portal with gold reveals;
  - a cantilevered canopy with 2 arms and no posts, 6 downlights and an edge glow. It was shortened to z 24 because the sidewalk is only 4.5 deep;
  - TRAIN / BECOME banners;
  - an interior logo mat and an exterior scraper mat;
  - the old vestibule walls, doors and ceiling, plus the 2 pillars and 2 door frames in the avenue, are stashed.
- **Roof** (`Gym.Facility.Roof`); `Town.GymRoofs` (old solar panels, AC units and skylights) and the ProGymEast seams are stashed:
  - one membrane at top y 30.6 over the whole footprint, including the rear-right setback at z -90 / x 45;
  - a perimeter parapet with a cap;
  - 5 HVAC units with fans and louvred 3-sided screens;
  - 3 closed skylight modules at x 0, z -28/-52/-76 (the ceiling below is solid);
  - 6 drains, 2 hatches, 4 vent stacks;
  - paver walkways.
- **Side and rear walls** (`Gym.Facility.Exterior`):
  - a stone plinth along each wall;
  - standing-seam cladding from y 19.5 to the roof. On the rear centre and the setback this also closes the open slot between the 26-high hall walls and the roof;
  - concrete pilasters per ChatGPT's spacing;
  - 12 up/down wall lights.
- **Public interior walls** (`Gym.Facility.PublicWalls`):
  - west wall: skirting, wainscot, steel cap, graphic band, perforated acoustic panels above the mirrors, pilasters, 2 wall washers;
  - rear brick hall: "HALL OF CHAMPIONS" with a gold underline, plus 4 wall washers;
  - rear-right wall: acoustic band and 4 washers;
  - storefront inside: "TRAIN WITH PURPOSE" and "EARN YOUR STRENGTH";
  - a steel trim on the VIP/Members header.
- **Ceiling spine** (`Gym.Facility.CeilingSpine`):
  - side beams at x ±11.5 with a reveal;
  - 12 paired linear lights at x ±8.5 leading to the Hall of Champions;
  - a transverse frame at z -40;
  - the entrance slat ceiling: 12 slats and 4 light strips.
  - The 5 old centre pendants at x 0 are stashed.
- **New textures**, from `Art/Architecture/arch_textures.py` (procedural, seeded, 1024 px):

  | Texture | Base material | Studs per tile |
  |---|---|---|
  | GA_ArchConcrete | Concrete | 12 |
  | GA_StandingSeam | Metal | 8 |
  | GA_CharcoalStone | Slate | 8 |
  | GA_RoofMembrane | Slate | 12 |
  | GA_DarkBrick | Brick | 7.2 |
  | GA_AcousticPerf | Metal | 1.2 |
  | GA_Walnut | Wood | 4 |

  - Ids are in `Art/Architecture/ids.json`. `ArchApply.luau` applied them to 216 parts and can undo it. Both the back-hall brick and the Members rear wall now use GA_DarkBrick.
  - Checked in Edit screenshots: brick, concrete and cladding all load; no 502 errors.
- **Not done yet:**
  - The east wall (x 154) is glass, so ChatGPT's east mirrors and graphics were skipped. The sidewalk is 4.5 deep, so planters, benches and bins were skipped.
  - The P1/P2 textures (T32–T100) are not made, and neither are the murals (T89, T95) or the crest art (T17, T18).
  - Props from the specs (VIP lounge, lockers, cabinets, plants) are not built; they will be Blender meshes.
  - The machine remodel is still to come.
  - The dumbbell mirrors look pale in Edit screenshots; this needs a runtime check.
- **Not checked:** not Play-tested. RestoreTemplates fails with the known StageMeshBackup error.

## v3923 — declutter, new floors, murals (15 Dec)
Owner: "map so bad rn. everything is messy" + "does the current textures like floor textures even fit? i dont think it does".
- **Front hall declutter:** the floating wall decor on the old Starter front-wall line (posters, speakers, WallTVs), Lockers, SignIn, the loose plants/bags/bins/benches/fountain/towel rack and the mirror mullions were stashed to `ServerStorage.Backup_Facility15Dec` (FAC_OrigParent). The Coach Dex shop moved to the front-left retail spot (moved by -47, 0, +20.7; FAC_OrigPivot). `Quests.CoachSpot` was updated to (-26.5, 0.15, 13.3). The trainer desk moved -10 X, the Xmas tree moved +37 X out of the avenue, the Muscle of the Day board is on its own steel stand, and the clock is over the entrance.
- **Floors:** the walkways use the new GA_PorcelainTile (4x4-stud large-format tile, #86827C, `Art/Architecture/floor_tile.py`, ids 118192761903631 / 83261457442278 / 86798853100255), replacing the blotchy GA_GymFloorTile. The Starter hall's black floor is now tile too. The training islands (FreeWeights, Power, Machines, Cardio and the dumbbell mat) use the new GA_TrainingRubber (#2B2D31, `training_rubber.py`, ids 116676327518583 / 89192386675433 / 117404349938612). The old values are kept in OldVariant/OldColor/OldMaterial.
- **Murals (ChatGPT, `Art/Murals/`):**
  - west wall front double biceps, 11x8.8 (97934327887666);
  - back-hall side chest "BUILT THROUGH DISCIPLINE" above the #1/#2 podiums (74635361837918);
  - 4 VIP prints (back double biceps, most muscular, deadlift, OHP) on the walnut band, with frame, gold lip and picture lights (100449917992771, 133377492466989, 124820258369517, 121418784735742).
- Not done: the T93 monogram and the T17/T18 crests (the VIP crest exists); the Gemini refine pass; a Play-mode check under runtime lighting.

## After v3923: floors to the lighting guide, gym-bro nods; the account is MODERATED (15 Dec)
- Floors moved to the lighting session's Silver's guide: walkways GA_PorcelainTile at an effective #55524D, the 4 ZoneMats and the dumbbell mat on GA_GuideRubberCrumb #666058. Not saved.
- Gym-bro nods (Workspace.Gym.Facility.GymBroNods, text SurfaceGuis, no images). Not saved.
  - "WE'RE ALL GONNA MAKE IT" on the west wall band above the mural;
  - "NEVER SKIP LEG DAY" on the west band at z -59.5;
  - "MIRIN'?" between the VIP prints;
  - floor stencils "DO YOU EVEN LIFT?" (entrance) and "CHALK ZONE" (power platforms).
- Parody posters made in ChatGPT (`Art/Murals/poster_*.png`: PUMPIN' STEEL / ZAZZ / METROFLEKS / BARRY WHEELZ).
  - 3 uploaded (78245921554696, 111115647010142, 94339640315936). The 4th upload returned **HTTP 403 "User is moderated"**, and Studio then disconnected (the place unloaded).
  - Upload stopped; none of these posters are placed.
  - Suspects: shirtless / thong bodybuilder images (ZAZZ, PUMPIN' STEEL) or the VIP prints.
- **Do not upload anything else until the owner checks the account's moderation notice.**

## Arm-wrestling room, goal pedestal, event board (v3937, 15 Dec)
Peer brief from the owner's Powerlifters screenshots (refs 39-42), finished to the owner's rule the same day: "Powerlifters gym is clean. Silver's gym is premium and more gym-bros likeable and longer lasting and more realistic." Systems from Powerlifters, look from Silver's Gym.
- **Kit:** `Art/ArmRoom/` holds the Gemini sheet (`kit_sheet_gemini.png`), `build_spec.json` (measured from the sheet; Gemini's own JSON could not be downloaded), `build_armroom.py` (2,148 tris) and `sheet_vs_render.png`. Asset 75204726268061; the props are in `ServerStorage.GymAssets.ArmRoom`:
  - TitleBelt;
  - GoalPlinth (LED groove);
  - SnakePlant;
  - FernPlant;
  - SignFrame (a gold bezel with an LED edge in place of the sheet's carnival bulbs).
- **Arm-wrestling room** (`Gym.Facility.ArmRoom`, west end of the front hall, x -158 to -107):
  - walnut WoodPlanks floor;
  - black rubber mat with gold tape under the second table;
  - gantry at x -106.6 with a backlit "ARM WRESTLING" sign facing the main hall (SurfaceLight);
  - 2 snake plants by the posts and 2 ferns along the glass.
  - Barry Wheelz's record board, Zazz's mirror and Sam's shelf now sit inside the room.
- **Goal pedestal** (`Gym.Facility.GoalPedestal`, left of the doorway at x -11, z 6): plinth ×1.3 with the belt on top, and a screen behind it.
  - `StarterPlayerScripts.GoalBoardsClient` fills the screen per player from Config/LiftRanks and the LiftTotal attribute: NEXT RANK, the rank's buff, a progress bar and "x / y LB TOTAL".
  - At the top rank it reads TOP RANK REACHED.
  - No made-up reward: the belt is the trophy, and the buff is the real reward.
- **Event board** (`Gym.Facility.EventBoard`, right of the doorway at x 11): the same script reads Config/LiveEvents.
  - A countdown shows COMING SOON with the clock; a launch within 30 days shows LIVE NOW; otherwise MORE EVENTS SOON.
  - Checked in Play: it showed "LIVE NOW / CHRISTMAS".
- **Leaderboard wall:** already exists (`StarterGym.Feature_Leaderboards.LeaderboardWall`, x 58, z -88), so I didn't add another.
- **Not done:**
  - the arm-wrestle NPC ladder (a system, not map work);
  - a lighting pass on the new sign and screens (lighting session).
- `RestoreTemplates` still errors on StageMeshBackup (reported, not fixed).

## Arm-wrestling room, part 2: gold neon on black marble, win boards (v3942, 15 Dec)
This follows the peer's description of the owner's further Powerlifters shots (no image files were saved): a huge gold neon sign on black marble with gold veins, and MOST WINS / WIN STREAK boards. Finished in Silver's style: muted warm gold, glossy black.
- **Kit:** `Art/ArmRoom/build_neon_marble.py` builds:
  - NeonLetters: Bahnschrift "ARM / WRESTLING" channel letters, Neon face #8A6634 over brushed-gold returns;
  - MarbleFascia: 20.6 × 6.6;
  - MarbleWall: 14 × 9;
  - 1,868 tris in total, asset 136425420919334.
  - The black stone is SmoothPlastic #111113: Roblox's own Marble material drew a busy white crackle. The veins are gold Metal strips laid in loose diagonals.
  - Vein faces must wind outward (-Y on the front) or they only show from behind; the first upload had this bug.
- **Gate:** the marble fascia sits on the gantry, with the neon letters and a warm SurfaceLight (#FFC978, range 14) washing the floor in front.
  - The old boxed sign is in `ServerStorage.ArmRoom_SignBefore15Dec`.
- **Feature wall:** on the room's south edge (x -123 to -109, z -2.35), facing into the room, with two LeaderboardPanel clones (×1.45, pps 48) under gold plaques:
  - MOST WINS (board ArmWins);
  - WIN STREAK (new board ArmStreak).
- **New stat:**
  - ArmWrestleService counts `stats.armStreak` up on each win, resets it to 0 on a loss (a draw keeps it), and keeps the best in `stats.armBestStreak`. Both are added to the DataTemplate.
  - Config/Leaderboards has the board `ArmStreak` ("Win streak", "N in a row"), and LeaderboardService ranks armBestStreak.
  - Backups of the 4 scripts are in `ServerStorage.ArmStreak_Before15Dec`.
  - All 4 compile; not play-tested (the owner asked for no playtests).
  - The board fills as players win in a row; it starts empty.
- The walnut floor is darkened to #3A281C to sit with the lighting session's dark concrete.

## Grit pass: charcoal brick and grime (v3944, 15 Dec)
This is the owner's request relayed by the lighting session: Silver's gritty late-night look, still premium.
- **Brick:** new MaterialVariant `GA_CharcoalBrick` (Brick base, 8 studs a tile, procedural maps from `Art/Architecture/grit_textures.py`: running bond, low-contrast mortar, rough, no shine). It is on the Facility LeftWall, BackLeftWall and RightReturn, and on both Pro Gym BackWalls, with Part.Color #4A4744.
  - The mean-corrected #49443F read tan under the warm lamps.
  - The bare concrete columns between the bays are left as they were.
- **Grime:** Texture overlays only (no parts), every one tagged `GritPass`, alpha ≤ 0.28:
  - wall foot dust and faint water streaks on the 5 brick walls;
  - foot wear on 7 zone mats (#34322F);
  - chalk on 9 platforms;
  - edge wear on 17 walkways (BakeFloorId).
- **Undo:** `GritApply.luau` with `MODE = "UNDO"`. The old wall values are in the OldGrit* attributes.
- **Ids:** listed in `ids.json` under `grit_15dec`.
- **Shots:** before and after in `Art/Architecture/grit_shots/`. Checked in Edit only (the owner said no playtests). Ceiling ducts were not added.
