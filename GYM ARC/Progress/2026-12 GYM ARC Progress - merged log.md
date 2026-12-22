---
tags: [log, merged]
created: 2026-12-23
---
# 2026-12 GYM ARC Progress - merged log

Short notes from 2026-12 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-12-04 GYM ARC - Deep rework built (5 workstreams)

### GYM ARC: deep rework, what was built (4 Dec, owner's 5-hour brief)

Owner: "find a million ways to make monetization better ... an hour for game system rework ... christmas update planning & rework ... retention ... everything else". Five plans (read-only research) -> the strongest simple items built in Studio, each checked. Plans:
- [[2026-12-04 GYM ARC - Christmas update review + launch plan]]
- [[2026-12-04 GYM ARC - Everything else (performance, growth, analytics)]]
- [[2026-12-04 GYM ARC - Retention deep plan]]
- [[2026-12-04 GYM ARC - Game system rework plan]]
- [[Monetization/2026-12-04 GYM ARC - Monetization deep dive (100+ ideas, ranked)]] (pending at the time of writing)

#### Built (Studio, not published)
**Christmas**
- **Advent days 14 / 21 / 24 fixed:** they named items that don't exist (gave nothing on the biggest days). Now Gingerbread skin / Santa Hat / Frost Titan skin (the cane shop's real ids); already bought = its cane price back (`Config/Advent`, `AdventService.pay`). Xmas skins have no alter gate (checked `Alters.OwnsVariant`).
- **`Xmas_CaneMult` Creator Hub switch** (1-5): earned canes x this, for 2x-cane weekends without a publish (refunds excluded). `LiveConfig.Defaults`, `AdventService.AddCanes`.
- **First Mega Gift each day: +25 canes** (`AdventService.FirstGiftBonus`).

**Analytics**
- The offer whitelist now logs today's cards: AfterSpurt2x, AutoRepTrialEnd, TitanMaxOutFail, TitanLiftOff, Premium / Sticky packs (they would have shown 0). Checked: `Offer_Shown_PremiumSticky` now fires.

**Retention**
- **Come-back gift worth coming back for:** 3,000 coins + 3 trainer rolls (was 500 + 1), window 7 days (was 3), promised at 6 min (was 8).
- **Login calendar:** 100 / **1,000** / 300 / 400 / 500 / 700 / **5,000** (big day 2 and day 7).

**Game systems**
- **The Growth Spurt wall:** a spurt needed all 6 groups at the goal and a full group counted for nothing (a kid who skipped one muscle sat at 83% forever). Now a full group keeps counting to **120%** of its goal (`GrowthSpurts.Overflow = 1.2`, `Share` / `Progress.ready`); perfect play unchanged, `met` still drives GO TRAIN. Unit-checked: 6 at goal = 100%; 5 at goal + 1 short = 95%; strong favourites carry a weak group.
- **Growth Spurts 3 and 4 shorter:** goal levels 35 -> 31 and 37 -> 34 (GS3 was the longest and the live funnel's worst).
- **MAX OUT never gets weaker after growing:** capacity uses at least the level of the best weight already trained on that machine (`MaxOut.Capacity`, `data.machines[id].best`).
- **Free trainer roll at 50% of every spurt bar** (`SpurtMilestoneService`).
- **Duplicate names fixed:** meals "Protein Shake" -> Gym Smoothie, "Coconut Water" -> Coconut Juice (ids kept).

Play check: 0 script errors.

#### For the owner (Creator Hub)
- Add the config keys (removes 798 warnings a day): Xmas_CaneMult = 1, plus the existing ones in the launch checklist.
- `notify_key` secret + the "Today's present is ready" notification id (retention plan #12).
- Christmas launch checklist: see the Christmas review note.

**More (same session)**
- **Intro barbell error fixed** (197 a day): never re-parent a destroyed IntroBarbell (`IntroCutscene` lines 1234 / 1285 guarded).
- **Favourite prompt earlier:** Growth Spurt 2 OR 10 minutes of play (not in the tutorial), whichever first, once a session (`FavoriteClient`). 69% of live players never reached Spurt 2, so most were never asked.
- Not fixed: the posing-show warning "player is not a valid member of Player" (90 a day, the show cancels and recovers); cause not found in the obvious places. Next: log `err` with the stack.

**Monetization (from the deep dive, 148 ideas: [[Monetization/2026-12-04 GYM ARC - Monetization deep dive (100+ ideas, ranked)]])**
- **Fairness fix:** TITAN's +10% MAX OUT power does NOT count inside a LIFT-OFF of that lift (paid power in a competition); the LIFT-OFF card sells TITAN's EXP / coins instead. Server + MAX OUT window + shop text.
- **Free 5-minute 2x EXP trial** once per player at Growth Spurt 3 (non-owners): the real pass boost with an end time (`ActionService` GrowthSpurt handler, `BoostService "PassDoubleGains"` untilTime), toast "FREE 2x EXP: 5 MIN!", then one card "Trial over: keep 2x EXP?" (`OfferClient Trial2xEnd`). Saved `settings.exp2xTrialUsed`. The after-spurt 2x card waits while the trial runs. Sim (deep dive): +9-11%.
- **Purchase shout:** a pass bought -> players within 150 studs see "Name got AUTO REP!" (one toast, never in the tutorial; queued behind the top card).
- Already existed (checked): the coin-pack card after any "Not enough coins" (CoinOffer, max once per 2 min).
- New offers are on the analytics list (Trial2xEnd added).

**Needs the owner (Creator Hub), from the deep dive's TOP 10:** Holiday Pass 399 (sim +11-15%, code waits for its id), Restore-a-present 25, Server Boost 99 (coded), Candy Cane packs 49 / 149 / 399, Starter Pack price test 29 vs 49, VIP 299 -> 399 after a VIP perk, "Full Gym" bundle 599, Mega Titan Pack 999, regional pricing on passes, private servers 99/month. Robux trainer rolls (+7-9% in the sim) were left out: the owner said no on 29 Oct.

**More (same session)**
- Friends: +25% gains each (was +10%; `Social.Friends.GainsPer`).
- Posing prize uses the best spurts (an alter or a star = at least the Growth Spurt 6 show; `PosingCompService bestSpurts`).
- Christmas calendar footer names the next big day ("DAY 14: GINGERBREAD SKIN IN 10 DAYS").
- Already existed (checked): the rank-up screen says what the rank gives.
- Wired, waiting for Creator Hub ids: Holiday Pass (key HolidayPass), Candy Cane packs (Canes150/500/1600), Restore a present (Advent.RestoreProduct), Server Boost.

#### Still open from the five plans (next, in order)
1. Wire the Creator Hub ids (agent running) + a "GET CANES" button in the Christmas shop + the Holiday Pass card in the Rewards tab.
2. Retention: the locked "tomorrow" present chip on day 1; the come-back card when opening the Roblox menu; the card names the nearest goal.
3. Monetization: bundles + Titan in the Store; dim 2x EXP / AUTO / VIP icons in the boost row (tap = the pass card); one queue for all offer cards; a Creator Hub on/off switch per card; first-purchase bonus.
4. Systems: crews open at Growth Spurt 1. (DONE: MAX OUT button pulses with a NEW tag until the first try, settings.maxOutSeen.)
5. Everything else: posing-show warning (stack), 15 signposts without draw distance, the hidden court's per-frame loops, Coach Dex position at the pull-up bar.
6. Tests: a full launch run (TestLaunchIn), 2 players, a real phone.
7. Owner only: notify_key (an API key: Claude may not create or type keys), publish Sat 15:00 UTC, restart old servers.

## 2026-12-09 Step 1 map plan

### STEP 1 map plan (worker gym-banner, 9 Dec, offline)

Source: MASTER list STEP 1 "Map (within the owner's layout)", the study `Research/gym_games_play_2026-12-09/vs_7_maps.jpg` and §11 of `Research/2026-12-09 Why their games work and what we lack.md`.
Hard rule: the owner's hand layout (8 Dec) is the truth. Nothing the owner placed moves, and no placement script runs again. Studio work is 5th in the step-1 chain (after ui-polish).

#### What the shots show (ours vs theirs)
- `ga_body_world1`, `ga_spawn_hud`, `ga_play_to_spawn_frames`:
  - From the spawn (6, -26) the top third of the screen is string bulbs, garlands, red/yellow lights and pendants.
  - The walls are red brick with garlands.
  - Plates are rainbow (blue, yellow, green).
  - The green stretch mat sits under spawn.
  - The only "where to go" signal is the big GO TO button.
- `ga_cam_roof`: when you zoom out, the camera hits the low ceiling at y 16. RoofCameraClient already holds the camera at 13.4.
- Power Lifters: a dark, muted room; ONE machine glows yellow, with green chevrons on the floor leading to it. Gym League and Gym Star have open sky or a big landmark.
- Already good:
  - The North Star stand sits at the end of the hall's long axis, straight down the aisle from the spawn (stand bay at z -108). That makes it a landmark visible from spawn.
  - The white outline square round the next machine already exists (the tutorial highlight).

#### Plan per item
| # | Item | What I do (no owner piece moves) | Owner question? |
|---|---|---|---|
| 1 | Fewer ceiling decorations / more camera room | Inventory every hanging deco part above y 10 in the Starter hall (string bulbs, garland drops, ornaments, extra pendants). Then, only for NON-owner pieces from the Christmas pass (XmasHide / Winter decor scripts): keep the garlands on the walls and cut what hangs over the machine floor by ~60%. Keep one straight bulb run along each beam, none across the camera zone of a machine. Removed parts go to `ServerStorage.Step1_RemovedDecor` (reversible), never deleted. | If a hanging piece is in the owner's 8 Dec snapshot: list it, don't touch it. |
| 2 | Calmer palette around machines | Bulbs: only warm white plus a few red, no yellow/green/blue party mix; Brightness about -40% within 15 studs of a machine. Garland lights: same. Rainbow plates: keep the colour (real bumper plates are coloured), but no Neon or glow on them; check Material/Reflectance after the material pass. Red brick: one notch darker with less saturation (colour only, same parts, nothing moves). Low graphics (gfx 1) checked too. | No. |
| 3 | Only the next machine glows + floor chevrons | The next machine gets one warm yellow Highlight (Occluded, slow pulse), and all other machine glows go quiet while a guide target is set. A row of flat kit-style chevron decals (green, PL style, about 1.5 studs) on the floor from the player to the next machine, recomputed with PathfindingService, scrolling slowly. Hidden on the machine and in menus. GO TO button: it stays, but small and lower; it shows big only if the player stands still for 6 s with a target set (the tutorial step 03 loses 9%, so no blind removal). Coordinate with the tutorial / ui-polish owner of the GO TO button before touching it. | No (founder call on GO TO size). |
| 4 | One clear aisle kept free | Mark the aisle that already runs spawn → North Star stand (x about -2..10, z -30..-100): a subtle darker floor runner (a texture on the existing floor parts, or a 0.05-stud flat strip with no overlap or z-fight) and a MapAudit check that nothing loose sits inside it. Loose plates, benches and dumbbells left on the floor IN the aisle that are NOT owner pieces get moved to the nearest rack or into storage. | Every owner piece found inside the aisle: list it (name, position) for the owner. |
| 5 | Machines read as rows | No moving. Read rows with lighting and floor: one rubber mat zone (darker tile) under each row of machines, and one ceiling light run straight above each row (the bulbs cut in item 1 make room for this). Rows that are only angled, scattered pieces: list them as an owner question with a suggested row line drawn on a top-down shot. | Yes: the drawn row suggestion. |
| 6 | 1-2 big landmarks visible from spawn | Landmark 1 = the North Star stand at the end of the aisle (exists). Check at spawn eye height (5 up, FOV 70) that it is not hidden by deco, Legend or NPC tags. Landmark 2 = the Pro Gym glass doorway / next-gym gate, lit with one strong warm spot, if visible from spawn. No new big objects unless the founder asks. | If the spawn view is blocked by an owner piece: list it. |
| 7 | Short, open walks; you see where to go from spawn | It comes from 3 + 4 + 6. Measure the walk spawn → flat bench (tutorial step 03) and spawn → each first-5-minute machine. Target: under 25 studs, nothing blocking the line. Anything over that goes on the owner list. | Only from the measurement. |

#### Studio steps (when my turn in the chain comes)
1. Take the lock (newest line on top), Edit mode.
2. Read-only inventory script:
   - hanging deco above y 10 in the Starter hall (name, parent, position, Neon/light, owner-snapshot yes/no);
   - every Light near machines;
   - loose objects in the aisle box;
   - machine pivots per row.
   Write it to `Progress/2026-12-09 Step 1 map inventory.md`.
3. Before shots: spawn eye (5 up, FOV 70), each hall entrance, top-down, one machine camera (zoomed out), gfx 1 and gfx 10, phone 844x390.
4. Changes 1 → 2 → 4 → 5 (map), then 3 (guide client, a new `GuideChevronsClient` + Highlight). Move each removed piece to `ServerStorage.Step1_RemovedDecor`.
5. Run MapAudit until it is clean (owner-piece lines reported, not fixed).
6. After shots from the same spots, then a side-by-side with `vs_7_maps.jpg` (PL row).
7. Play: tutorial from a fresh save. The chevrons lead to the flat bench, the glow moves to the next machine, and nothing flickers or overlaps.
8. Save, Edit, Test* cleared, lock DONE. Decisions entry, tick the MASTER list, push. Never publish.

#### Owner questions (filled after the inventory)
- (none yet)

## 2026-12-15 Bar redesign - modelled bars (renders, ready to upload)

### Bar redesign: modelled bars (15 Dec)
Owner: "our bar models are ugly so we need to redesign them way better and with full on details on everything and model them".
Status: **modelled and rendered; NOT uploaded** (account moderation warning today). Ready to upload as soon as the owner clears it.

![[Art/Bars/render/bars_showcase.jpg]]

#### What was made (skill: roblox-3d-model-from-sheet)
- **Sheets (Gemini, no people):**
  - `Art/Bars/sheet/exploded.jpeg`: exploded view of every part;
  - `lineup.jpeg`: the 6 tiers;
  - `detail.jpeg`: end caps and collars face-on, plus a half section.

  The first try was refused because the attached Silver's frame showed bare-chested avatars; the text-only prompt worked.
- **Numbers:** Gemini wrote the numeric spec, `Art/Bars/build_spec.json`. The game's own sizes win: shaft 6.0 × 0.22, sleeve 0.34 × 1.81.
- **Build:** `Art/Bars/build_bars.py` (Blender 5.2, headless: `blender -b -P build_bars.py -- all`). It rebuilds every mesh, texture and render from the script.
- **Modelled detail, every bar:**
  - raised knurl bands (centre + 2 grip bands) and knurl-mark ring grooves;
  - collar shoulders and a stepped spindle;
  - snap ring + bronze bushing lip at the shaft-to-sleeve joint;
  - inner collar with chamfers;
  - sleeve with an inner flange and an outer lip;
  - a flush end cap with a recess, a stamped GYM ARC and 2 pins;
  - a spring clip (2-turn coil, arms, rubber grips).
- **Premium tiers get real geometry:**
  - **POWER:** stepped collar face, deeper knurl.
  - **BLACK IRON:** hammered, lumpy forged collar + hammered sleeve finish.
  - **TITAN:** brass collar with 3 rim ridges + 3 engraved face rings; brass cap with 2 engraved rings.
  - **JUGGERNAUT:** gold sleeves, gold collar with 24 chevrons engraved round the rim, black cap with a gold ring inlay and gold lettering.
  - **LEGEND:** gold knurled shaft, black sleeves with a gold inlay band, a gold laurel wreath on the collar (22 leaf pairs on stems), black cap with a gold star, 3 small stars, a ring and the GYM ARC mark.
  - Engravings sit on the collar's inner face (the side the lifter sees), not the side the plates cover.
- **Fine surface (normal maps, `Art/Bars/tex/`):**
  - the diamond knurl pattern (`bar_knurl_n` + AO);
  - machined sleeve grooves (`bar_groove_n`);
  - hammered iron (`bar_hammer_n`).

  These are 0.003 to 0.005 studs deep, too fine for geometry at game size.
- **Triangles** (one full shaft + one side's collar, joint, sleeve, cap, clip): GYM 6.5k, POWER 6.3k, IRON 6.5k, TITAN 7.8k, JUGGERNAUT 7.3k, LEGEND 9.6k. The other side reuses the same meshes.

#### Gates
- **Sheet | render** side by side: `Art/Bars/gate/compare_lineup.jpg`, `compare_endcaps.jpg`, `compare_collars.jpg`. I judged these by eye; there is no IoU score. The sheet's sleeve and shaft proportions differ from the game's fixed sizes, so a silhouette IoU against the sheet doesn't apply.
- **Backfaces on the exported glbs:** `check_backfaces_bars.py`, a bar-scale copy of the dragon checker. It uses exact volume and a 0.002 minimum extent, because inlays are 0.003-0.008 thick by design. All 6 glbs: `FLAGGED {}`.
  - That checker's original wrote its report into `NorthStarDragon/gate/`. Running it on another model overwrote the dragon's report; I restored it from git.
- **Fixed along the way:**
  - chevrons pointed out radially like spikes (wrong rotation order);
  - smooth shading wrapped round machined corners (now edges over 32° are split);
  - a reversed `ring_solid` range made a self-crossing ring that was inside out;
  - both end-cap pins landed in the centre (moved along the extrude axis);
  - the end caps sat too deep and their text was too small.

#### Files ready to upload (once the owner clears the account)
- **Meshes:** `Art/Bars/mesh/Bar_T1_GYMBAR.glb` … `Bar_T6_LEGENDBAR.glb`.
  - One glb per tier, every piece named (Shaft, ShaftKnurl, Collar, CollarInlay, Joint, JointBushing, Sleeve, SleeveInlay, EndCap, EndCapMark/Inlay, Clip, ClipGrip).
  - Each sits at its place on the LEFT half, with the bar centre at the origin.
- **Images:** 4 normal/AO images in `Art/Bars/tex/` for SurfaceAppearance.

#### Swap plan (after upload; not done)
- The game's bar today: a plain `Bar` Part (6 × 0.22) on each of ~60 machines. `PlateClient` draws the sleeve, collar, end cap and clamp as cylinders, tinted per tier (`Bars.List`, LEGEND = `HallOfFame.LegendBar`).
- **Swap:**
  - PlateClient clones the tier's MeshParts in place of those cylinders;
  - the Sleeve is stretched along X to the tier's sleeve length (1.81 + 0.4 × tier) × `PlateLook.VisualStretch`. Its grooves are a normal map, so stretching only spaces them a little;
  - the Clip replaces `Clamp`, after the last plate;
  - the Shaft + ShaftKnurl go over the `Bar` part, which becomes transparent.
- **Check in Play:** that the glb import turn (180° about Y) puts the left-half pieces on the right side, and mirror them for the right sleeve.
- **Materials:** Metal + Color per MeshPart, SurfaceAppearance for the knurl and grooves.
- Then test, save, don't publish.

#### Final (15 Dec, v6, in game, saved v3966)
- Review loop: Gemini 6.5 → 8.2, ChatGPT 7.5 → 8.6 over 5 scored rounds; the owner stopped at v6 ("this is good").
- Uploaded (group 33151111): models T1 83380095450189, T2 121029578756491, T3 97243990645920, T4 88816672384034, T5 116120420394147, T6 92984098833510; maps in `Art/Bars/mesh/asset_ids.json` (+ bar_gloss_r 127014852597840).
- Studio: templates `ReplicatedStorage.GymAssets.BarMeshes.T1..T6` (colours + SurfaceAppearance, measured attributes CollarIn / SleeveX0 / SleeveX1 / ClipX), module `Shared.BarMesh`, `PlateClient` draws the shaft + both sides (sleeve stretched to the bar's sleeve length, lock-jaw clip after the last plate), plain Bar part hidden on the client. Tier: LEGEND → T6, bought bar k → T(k+1), else T1. Old cylinders stay as fallback. Backup: `ServerStorage.BarMesh_Before15Dec`.
- Checked in Play: 84 bar machines, all 6 tiers drawn; no PlateClient errors.
- Code: `Art/Bars/studio/` (BarMesh.luau, import_templates.luau, colors.luau).

## 2026-12-15 Free plate set redesign

### Free plate set redesign (15 Dec 2026)

Owner (via replan), with a close-up of candy bench plates (blue with a leopard print, red, green, yellow, orange): "are these even using the new plate models?" They were not: the free 5-45 set and the ~180 coloured rack plates still used the 6 Dec bumpers. Asked for: Blender, full detail, realistic premium, no candy, no animal patterns, unbiased review to 8/10.

**Look:** dense matte black rubber (crumb grain), a stainless insert with 6 bolts, a rubber collar, a recessed face with shallow moulded lettering ("GYM ARC" light grey, the weight in a muted ID colour), a muted ID ring on the step, an outer band with a groove and a crisp protective rim. 45 slate blue, 35 amber, 25 ochre, 10 green, 100 silver; the 5 lb is a small machined steel plate. About 5.2k tris a bumper, 2.9k the 5.

**Scripts** (`Art/Plates/free/`): `free_spec.py` (profiles, colours, sizes), `free_ink.py` (letters), `free_mesh.py` (lathe + letters + UVs), `free_tex.py` (PBR), `free_render.py` (review renders), `asset_ids.json`.

**In game (v4018):** GymAssets.PlateMeshes/PlatePrints `bumper_<lb>` replaced (RenderFidelity Precise); the 182 world rack plates (Plate5..45 models) got the new mesh + print via ApplyMesh. `PlateLook.FreeThin`: the 35 / 25 / 10 lb draw thinner (0.155 / 0.14 / 0.12 of 0.175), like real change bumpers; only frees sleeve room. Old meshes and prints: ServerStorage.FreePlates_Before15Dec. The 55 / 65 / 75 lb plates were removed before this (v4008).

**Review** (fresh chat each round, renders + neutral question): R1 ChatGPT 7.8 / Gemini 7.5 -> R2 **ChatGPT 8.4** / Gemini 7.5, so it stopped per the 8/10 rule. Still open: wear/scuffs and chalk (Gemini); the steel insert reads plain white-grey under the gym's lights.

## 2026-12-15 Gym zones + levels plan

### GYM ARC: gym zones, levels and pec deck (plan, 15 Dec 2026)
Owner: the machines are "random stuff like 2 or 3 ab crunch and then like 1 dip and then 4 pull up bars"; Silver's "has multiple levels and also they got the pec deck machines". This plan comes first; moves follow it.

#### What is live now (CollectionService "Machine", in Workspace)
| Room | Folder | Machines (MachineId x count) |
|---|---|---|
| Starter hall | Gym.Machines + StarterGym.Props.Cardio | FlatBench 2, InclineBench 2, SquatRack 3, Deadlift 2, BarbellRow 2, OverheadPress 2, PullUpBar 2, CrunchBench 2, LegPress 2, HackSquat 2, DBCurl spots 14, Treadmill 3 |
| Pro Gym | ProGym.ProMachines | ProFlatBench 2, ProInclineBench 1, ProSquatRack 3, ProDeadlift 2, ProBarbellRow 1, ProOverheadPress 1, ProPullUpBar 1, ProCrunchBench 1, ProLegPress 2, ProHackSquat 2, ProDBCurl spots 8 (on the Starter dumbbell racks), ProTreadmill 4 |
| Pro Gym | ProGym.Machines | Dips, HangingLegRaise, LateralRaise, ReverseFly, Shrugs, LegCurl, HipThrust, CalfRaise, BicepCurl, TricepPushdown, CableWoodchop: 1 each |
| Members room | Town.MembersGym.Machines | one of each Starter machine, DBCurl 2 |
| VIP room | Town.VipGym.Machines | Starter set: 2 of the barbell lifts, 1 of the machines, DBCurl 4 |

Out of scope (other worlds or not live): Beach, Gem Mine, North Deck, and the Powerlifting gym plus strongman yard in ServerStorage.FutureWorlds.

#### Rule
Zones are by TYPE inside each tier's room, so the tier gating (Starter / Pro) is unchanged. Inside a zone the same machine type stands in one aligned row, evenly spaced (one pitch per zone), in matching counts. Each zone gets a hanging zone sign and a muted floor line (#5C5040). Aisles stay at least 10 studs wide. Extra copies are clones with the same MachineId; the prompt and tutorial code key on the MachineId, not the instance.

#### Starter hall (target)
| Zone | Level | Machines (now -> target) |
|---|---|---|
| Bench row | main floor | FlatBench 2 -> 3, InclineBench 2 -> 3, in one row |
| Power pit | SUNKEN 3 studs, wide steps at both ends, oak + rubber platforms, concrete walls, black rail, muted safety edge | SquatRack 3 -> 4, Deadlift 2 -> 4 platforms, BarbellRow 2 (on the platforms), OverheadPress 2 (in racks) |
| Machine row | main floor | LegPress 2, HackSquat 2, **Pec Deck 2 (new)** |
| Bodyweight | main floor, by a wall | PullUpBar 2 -> 3, CrunchBench 2 -> 3 |
| Dumbbells | main floor (DumbbellZone, already tidy) | DBCurl spots 14 (unchanged) |
| Cardio | **MEZZANINE** over the front of the hall, a 12-stud-wide stair, glass rail, looks down on the floor | Treadmill 3 -> 4 |
| Arm wrestling | ArmRoom (unchanged) | tables |

#### Pro Gym (target)
| Zone | Machines |
|---|---|
| Bench row | ProFlatBench 2, ProIncline 1 -> 2 |
| Racks | ProSquatRack 3, ProDeadlift 2 -> 3, ProBarbellRow 1, ProOverheadPress 1, Shrugs 1 |
| Cable row | **Cable crossover x2 (multi-exercise)** replaces BicepCurl, TricepPushdown, CableWoodchop, LateralRaise, ReverseFly as single stations; **Pec Deck x2** (Pec Fly + Rear Delt Fly) |
| Leg machines | ProLegPress 2, ProHackSquat 2, LegCurl 1 -> 2, HipThrust 1 -> 2, CalfRaise 1 -> 2 |
| Bodyweight | ProPullUpBar 1 -> 2, Dips 1 -> 2, HangingLegRaise 1 -> 2, ProCrunchBench 1 -> 2 |
| Cardio | ProTreadmill 4 (same row, now on the Pro mezzanine edge) |

Members and VIP rooms stay as small mini-gyms with one row per type (tidy only).

#### Multi-exercise machines
- Config.Machines entries get `exercises = { id, ... }`. Each exercise keeps its own muscles and tiers: Pec Fly = MidChest/UpperChest; Rear Delt Fly = RearDelts/Rhomboids; the cable crossover = BicepCurl, TricepPushdown, CableWoodchop, LateralRaise, ReverseFly.
- Pressing the machine key opens SELECT AN EXERCISE: a flat Silver's bracket panel listing each exercise with the player's max. The UI style goes through the inventory/menus session; the poses through the lifting-visuals session.
- Each machine gets a hanging sign: the machine name, a body icon, and its exercises with muscle %.

#### Models (Blender skill, Gemini sheets, unbiased 10/10 per model)
Pec Deck; cable crossover; plus the detail pass (goal belt + plinth, sign posts, the tall cable machine), then a sweep of the plain-block props.

#### Order
1. Detail-pass models + Pec Deck (reviews).
2. Pit + mezzanine shells (Edit only).
3. Move and clone the machines per this table.
4. Check the tutorial path to the first bench, MachineSignsClient GO TO, and MachineKeyClient.
5. Aerial before/after.
6. Save v####, not published.

## 2026-12-15 Gym-bro legend bosses (owner idea)

### Gym-bro legend bosses (owner idea, 15 Dec)
Owner: "we can use real life gym bro references so that the gym bro community will be locked in with our game, like for example zyzz, larry wheels, sam sulek, arnold, ronnie coleman"

**Decision:** homage, not the real people. Gym bros should recognise each boss right away, but there are no real names, faces, likenesses, trademarked catchphrases or photos. Real people's names and likenesses can't go into a Roblox game without permission: they can be reported and taken down. Several of these people also own trademarks on their catchphrases.

The archetype is in the build, pose, outfit, setting and slang. All bosses stay under 6'0"; each has its own physique.

| Nod to | Our boss (working name) | Build | Recognisable through |
|---|---|---|---|
| Zyzz | **AESTHETIC PRINCE** | lean, tanned, peak aesthetic, small waist | shirtless, the arm-behind-head pose, raves and lights, "we're all gonna make it" energy (an original line) |
| Larry Wheels | **IRON WHEELER** | huge arms and traps, strongman thick | powerlifting chalk, record pulls, an arm-wrestling side |
| Sam Sulek | **THE QUIET BULK** | young, giant mass, soft-edged bulk | baggy tank, eats between sets, few words |
| Arnold | **GOLDEN OAK** | Golden Era: classic V-taper, big chest | Golden Era beach gym, classic poses, cigar-free |
| Ronnie Coleman | **MASS MONARCH** | the biggest mass, thick everywhere | heavy everything, cheerful hype lines (our own wording, not "Yeah buddy" or "Light weight baby") |

Fit them to the existing 6 bosses on GS1–25 (v3811 replan). The Golden Era world already exists in FutureWorlds, which suits GOLDEN OAK.

#### Names update (owner: "the name has to sound abit same too")
Use sound-alike parody names. Each must be spelled differently from the real name and read clearly as a joke; there are still no real faces or photos and no trademarked catchphrases.
- Zyzz -> **ZAZZ**
- Larry Wheels -> **BARRY WHEELZ**
- Sam Sulek -> **SAM SULKY**
- Arnold -> **ARNIE STRONGEGGER**
- Ronnie Coleman -> **RONNIE COLDMAN** (fits the Christmas update)

#### Map nods (owner: "how about in our map too, we need some references")
Same rule: sound-alike parodies, and no real photos, faces or logos. They're built as Blender props and drawn decals in the premium late-night style, never clutter in the walk paths.
- **Posters / murals:** a "PUMPIN' STEEL" retro movie poster (ARNIE STRONGEGGER, Golden Era); a ZAZZ rave-night poster (neon, the arm-behind-head silhouette); a "METROFLEKS" banner over RONNIE COLDMAN's heavy corner; a BARRY WHEELZ record board ("BIGGEST PULL").
- **Boss corners:** each boss trains in its own zone with matching props:
  - SAM SULKY: a garage-gym corner with food containers and an egg crate;
  - RONNIE COLDMAN: a heavy-dumbbell rack;
  - ZAZZ: a mirror wall with lights;
  - BARRY WHEELZ: an arm-wrestle table and chalk bowl.
- **Gym-meme signs:** "NEVER SKIP LEG DAY" (at the squat racks), "DO YOU EVEN LIFT?" (at the entrance), "MIRIN'?" (on the mirror wall), "WE'RE ALL GONNA MAKE IT" (big wall line), "LIGHTWEIGHT?!" (on the heaviest rack, worded our own way), a "CHALK ZONE" floor stencil.
- **Small Easter eggs:** a pre-workout fridge, a protein-shaker shelf, a scale with "BULK SEASON", a whiteboard PR list.

#### 15 Dec: account warning, posters cancelled
Roblox flagged the uploaded PUMPIN' STEEL poster (asset 78245921554696, a bodybuilder in posing trunks) as "sexual content" and put a warning on the owner's account. Studio closed, and the account had to be re-activated.
- All 4 parody posters are cancelled; the files are being deleted.
- **Rule:** no uploaded image may show a shirtless or near-naked figure. Figures wear a tank top or tee and shorts; otherwise use text signs or silhouettes.
- No uploads until the owner says the account is clear. The text meme signs stay.

#### Boss corners built (v3928, 15 Dec, facility session)
- **Kit:** 7 faceted low-poly Blender props, 3,288 tris, from a Gemini exploded sheet + numeric spec: `GYM ARC/Art/BossCorners/` (kit_sheet_gemini.png, build_spec.json, build_bosscorners.py, BossCorners.glb, gate/).
  - Props: heavy hex-dumbbell rack, chalk bowl, record board, garage shelf, meal prep + egg crate, golden-era bench + vintage dumbbell stand, mirror light bar.
  - Uploaded as Model 79850482862756 (group). Library: `ServerStorage.GymAssets.BossCorners`; placed in `Workspace.Gym.Facility.BossCorners`.
- **RONNIE COLDMAN:** 2 heavy racks (x1.1) under the dumbbell-wall mirrors at x -158, z -28 / -20, with a "METROFLEKS / RONNIE COLDMAN'S HEAVY END" banner above at y 16.
- **ZAZZ:** a mirror (VIP mirror finish) with 2 LED light bars (Neon + PointLights) in the west wall bay next to the front-double-biceps mural, and a "ZAZZ · AESTHETICS" plate.
- **SAM SULKY:** a 1.3x garage shelf on the west wall at z 13, meal prep + egg crates on two levels, "SAM SULKY'S PANTRY" plate.
- **BARRY WHEELZ:** a record board ("BIGGEST PULL / 1,000 LB / ARM-WRESTLE THE TABLE. CHALK UP FIRST.") behind the arm-wrestle tables at the front glass, and a chalk bowl beside it.
- **ARNIE STRONGEGGER:** golden-era bench + vintage dumbbell stand and a "PUMPIN' STEEL / THE GOLDEN ERA" board, back hall west end (x -35, z -120).
- Text-only signs from earlier: WE'RE ALL GONNA MAKE IT, NEVER SKIP LEG DAY, MIRIN'?, DO YOU EVEN LIFT? and CHALK ZONE stencils.
- No images of people were uploaded (clothed-only rule).
- Not done: Play check under runtime lighting; boss NPCs standing in their corners (the bosses' own work).
- Gotcha: setting TextWrapped=false on TextScaled labels turned TextScaled off. Rebuild the SurfaceGui (clone) to refresh.

## 2026-12-15 Heavy plates 300-1000 (models + weights)

### Heavy plates 300-1,000 LB (15 Dec 2026)

**Weights (v3981, v3990):** Config.PlateTiers 9-13 = 300 / 400 / 500 / 750 / 1,000 LB plates, each with `needBar` (Black Iron, Black Iron, Titan, Juggernaut, Juggernaut). PlayerData + PlateForgeUI refuse the plate without its bar. A machine's steps grow x `HeavyGrowth` 1.59 a tier past 240 LB (PLSquat / PLDeadlift top 16,009; PLBench ~10.9K), so the top step fits a JUGGERNAUT sleeve of 1,000s (16,045). Ladder + TotalGate extended. Prices set by the money session.

**Models (v3990):** one machined calibrated plate per weight, built by script in `Art/Plates/heavy/`:
- `heavy_ink.py`: lettering masks + glyph loops (GYM ARC top, weight bottom, Bahnschrift Bold)
- `heavy_mesh.py`: lathe profile (chamfered steel sleeve, hub collar, recessed field, tier ring sunk between two rubber shoulders), 3 grip slots (boolean, rounded mouths), raised letters, ~5.5k tris
- `heavy_tex.py`: per-tier PBR (charcoal rubber body; steel / bright steel / bronze / gold / bright gold on ring, hub, letters)
- `heavy_render.py`: review renders (`review/`, renders at the game's 1.5x VisualStretch)
- `asset_ids.json`: model + map ids

In game: GymAssets.PlateMeshes.forged_<lb> (RenderFidelity Precise: Automatic LOD hid the slots at range) + PlatePrints.forged_<lb> SurfaceAppearance. PlateLook.Fx glints forged300..1000.

**Review (unbiased, fresh chat each round, renders + neutral question):** R1 ChatGPT 7.2 / Gemini 7, R2 7.8 / 6, R3 7.5 / 6, R4 **ChatGPT 8** / Gemini 6.5, so it stopped at 8 per the 15 Dec rule. Gemini's remaining points: no wear/scuffs, the plates are not much thicker per tier (the sleeve rule fixes the thickness), the extruded letters cost triangles.

The 100-240 premium plates (owner-approved 10 Dec) are unchanged.

## 2026-12-15 Lift animations vs Silver's Gym (bench timing)

### Our lift animations vs Silver's Gym (15 Dec)

This checks GYM ARC's lifts against the owner's capture ([[2026-12-15 Silver's Gym animations (owner video)]]), with frames every 0.2 s:
- ![[refs_2026-12-15_silvers_anims/bench_vik_0.2s_33-38s.jpg]] Iron Vik, 0:33–0:38.
- ![[refs_2026-12-15_silvers_anims/bench_player_0.2s_38-41.6s.jpg]] the cyan-outlined player, 0:38–0:41.6.

Our side comes from `Shared.LiftMotion`, `MachineClient` FEEL, and the 14 Dec screenshots in `refs_2026-12-14_lift_presentation/`.

#### What Silver's bench actually does (measured)
- **Slow and heavy.**
  - Iron Vik: the bar is down on the chest at 0:35.4–0:36.0. It is clearly up over the chest by 0:36.2–0:36.8, so the press takes about 0.8 s. The camera cuts before the next rep.
  - The player: the bar is high at 0:38.0–0:38.6, then low and **held** from about 0:38.8 to 0:41.6 (2.8 s, no visible movement).
  - So the cycle is about 2–3 s, with real pauses. Nothing snaps.
- **Full range.** The bar goes from touching the chest to locked arms. The arms bulge out past the bench on both sides.
- **No effects on a rep at all.** No rings, sparks, shells or flashes in any of the ~45 frames. The read comes only from body + bar + plates, plus a thin cyan outline round the player.
- **The plates sell the weight.** 5–6 thick plates a side in one colour (pink, or dark iron for the NPCs), about as tall as the lifter's torso. No logos or rainbow sizes.
- **The camera is close and at chest height from a 3/4 angle**, so the body fills about 60% of the screen. (Theirs. Our owner chose the plain Roblox camera on machines; see below.)

#### Ours (v3862)
- A rep is Lower 0.35 s + Press 0.3 s + Hold 0.1 s = **0.75 s**. It's tap-driven, so it reads as a quick pump, not a heavy lift. Heavy tiers add only 0.035 s per tier.
- Range: the bar travels a short way over a small blocky torso, and (per the body session) dips about 0.03–0.06 studs into the UpperTorso at the abs at the bottom.
- Plates: thin, multi-coloured (yellow 25 / green / blue 45, "GYM-ARC" logos), small next to the body. They read as toy plates.
- Effects: since v3862, heavy reps have no shell, and a critical has one ring + crack. Hype words, the mint muscle glow and the pump bar stay (part 1).
- Camera: high and behind, so the lifter is small in the middle of the screen.

#### Gaps, worst first, and the fix in our own style
1. **Weight doesn't look heavy (plates).** Make the plates thicker and taller, in one colour per tier band (iron → coloured at higher tiers, "rarer looks better"). Stack count grows with tier, up to 6+ a side. Remove the logo text at range. *Owner: the map / equipment session.* This matches ChatGPT's list, point 4.
2. **The rep is too fast and too small.** Keep the tap pace, because the economy is tied to `Gains.RepSeconds`. Change only the shape inside the 0.75 s:
   - the press uses the full depth (chest touch → lockout);
   - the top hold goes from 0.1 s to about 0.18 s, taken out of Lower;
   - Auto Rep and NPC champions use a slow 2–2.5 s cycle with a 0.5 s hold at the chest, which is Silver's look.

   Also lift the bench bottom about 0.08 studs and move it toward the chest. That fixes the dip into the torso, and is the body session's finding. *Lift presentation (me), `LiftMotion` + Poses; needs one Play check.*
3. **Body silhouette.** Their read is arms bulging past the bench. That is the body session's work (muscle pads on Blocky R15), point 1 in ChatGPT's list. Lift poses should spread the elbows a little wider on the bench so the arms show past the pad.
4. **Effects.** Already done in v3862. Silver's proves that plain reps with no effect look premium, so keep effects for criticals, MAX PUMP and auras only.
5. **Player outline.** Silver's uses a thin cyan outline on players. We could add a thin soft outline on the local lifter only while on a machine. Our LiftVibe glow already outlines the worked muscle in mint, so check this against the aura rim (tier 4+) before adding it, to avoid two outlines.
6. **Champion NPCs lifting all the time**, with a name plate, total, LOCKED bar and a "Lift-off" prompt. This is the parent session's progression plan (ChatGPT, point 5).
7. **Camera.** Theirs is close and low. Ours stays the plain Roblox camera (owner decision; `LiftCamera` off). Don't change it without the owner.

#### BUILT (15 Dec, v3892, saved, not published)
Parent session go-ahead: owner on autopilot, "make our lifts match Silver's". Backups: `ServerStorage.LiftHeavy_Before15Dec`.
- **Slow heavy rep.**
  - `MachineClient` FEEL: Lower 0.45 / Press 0.75 / Hold 0.2. A rep is 1.4 s (was 0.75 s).
  - `Gains.RepSeconds` is 1.4, so `TempoScale` follows and pays each rep more. **EXP, coins and canes a minute are unchanged.**
  - `AutoRepGap` 0.52 → 0.97 (same rep-to-rest ratio, so Auto Rep pays the same a minute).
  - `Muscles.RepUnitXp` uses 1.4, so a first-weight rep still shows "1".
- **The press shape** (`LiftMotion.Depth`): a 14% pause with the weight at the bottom, then a steady drive. It used to be an explosive out3 start; it is now half out2, half smoothstep, and keeps the slow sticking point. CRITICAL reps still explode.
- **Measured in Play** (hand height over the torso front, every 0.1 s):
  - down 0.4 s → pause on the chest about 0.2 s → press about 0.85 s, with a visible slow-down at the sticking point → lockout hold;
  - the whole rep took about 1.5 s;
  - no console errors.
- **Bench bar off the torso.** The bottom point moved toward the chest (-0.22 → -0.14 of torso height) and higher (+0.2 → +0.3 × kit scale). At the bottom, the hands sit 0.14 studs off the torso front. Before, the bar sank 0.03–0.06 into the abs.
- **Plates.**
  - Every free bumper (10–75 lb) is full size, diameter 2.7–2.82 (25 lb was 1.6, 10 lb was 1.3), in ONE deep iron colour, `PlateLook.StandardColor` #2B2E35. The weight print stays.
  - Forged tiers are +0.5 bigger (3.00 → 3.56), so they are still bigger and coloured: rarer looks better.
  - Thickness is **not** changed. It sets how many plates fit the sleeve (the server's Loadout rule), so thicker plates would cut players' max loads.
- **Rep effects stay quiet** (v3862): no shell on heavy reps; a CRITICAL gets one ring + the crack.

![[refs_2026-12-15_silvers_anims/ours_after_seated_lockout.jpg]]
![[refs_2026-12-15_silvers_anims/ours_after_bench_bottom.jpg]]

**Follow-ups:**
- Phone not re-checked. The changes are timing and plates only, with no layout change.
- The storage-horn props on the racks are still blue/green/yellow (map models): map session.
- The change-weight plate icons keep their per-weight colours on purpose, so weights stay easy to tell apart.
- Rep-count goals (quests, spurts, "10 reps") now take about 1.9× as long in time, though pay a minute is the same. Watch retention.

#### Not checked
- Silver's exact rep sound. The 0.1 s frames can't show it.
- Silver's deadlift rep from the floor. Only lockout holds are visible.
- Whether Silver's is tap-driven or auto. The video shows no tapping.

## 2026-12-15 Mechanics review 2 P1 - active reps, intensity, PR attempt

### Mechanics review 2, P1: active reps, intensity, PR attempt (15 Dec 2026)

Source: `2026-12-15 ChatGPT whole-game mechanics review 2 (unbiased).md`, where the core loop scored 5/10. Saved, not published: **v4071** (part A), **v4076** (part B). Code copies are in `GYM ARC/Code/MechReview/` and `GYM ARC/Code/HeadLook/`.

#### What changed
1. **Optional active reps** (`Shared.UI.ActiveRep`, `MachineService` `RepTiming`, remote `Remotes.RepTiming`, config `Config.Intensity.Timing`).
   - Every rep is still a normal rep.
   - A slim LOADLINE track shows for the last 0.45 s before each lockout: a chalk tick slides into an ember notch.
   - A tap is GOOD within 0.2 s (+15% EXP, 5% stamina back) and PERFECT within 0.09 s (+35%, 10% back).
   - A PERFECT streak adds +3% per rep, at most +15%.
   - Feedback is calm: one small word ("Perfect x3" / "Good"), a quiet tick, and a 0.18 s chalk edge on PERFECT.
   - The **server judges** each tap from the arrival gap between the Lift and the RepTiming. The client sends the lockout time with the Lift; a client grade is never read. Mashing gets nothing (one tap per rep, nothing within 0.3 s of the last tap).
   - Off in the tutorial, on cardio and on Strongman stations.
   - The old PERFECT REP window (Gains.PowerRing PerfectEvery) is off.
   - Play-tested: 4 of 4 server-judged PERFECTs, with the streak bonus at 0.35 / 0.38 / 0.41 / 0.44.
2. **Training intensity** (`Config.Intensity`, `StarterPlayerScripts.IntensityClient`, `PlateRack.ApplyTarget / Ratio / CanPR / Machine / Panel`).
   - A tab row above CHANGE WEIGHT (or above the open rack): Light / Working / Heavy / PR attempt.
   - A tab only loads plates: 0.65 x / 1.0 x / 1.15 x the working max, or the working max for a PR attempt.
   - Manual plates still work; the row shows the level they land in.
   - "Repeat last set" re-loads the level you last picked on that machine.
   - Server pay is by the real load against the working max:

     | Level | EXP | Stamina |
     |---|---|---|
     | Light | 65% | 50% |
     | Working | 100% | 100% |
     | Heavy | 140% | 145% |
     | PR | 160% | 200% |

   - EXP is paid at the WORKING tier times the level. Gains.Zones.Bonus is no longer used, so nothing is counted twice.
   - Stamina is the working rep's cost times the level. The client's canAffordRep uses the same rule (`ActiveRep.Cost`).
3. **PR attempt** (`PRAttempt.Arm`, `MachineAction "PRArm"`, `ActiveRep.Cue`).
   - The tab only lights up when your working max beats your best.
   - The next tap starts a timing challenge: a mark sweeps every 0.9 s, and a tap within 0.12 s of it is a drive. The bar strains and tilts.
   - Three drives in 7 s = LOCKED OUT. The real rep then sets the PR, which fires the money session's PR pay and the PR banner.
   - A miss is a plain Working lift.
4. **60 s pump look.** Getting off after 3+ reps sets `PumpLookUntil` (+60 s). MuscleClient shows the pumped body until then.
5. **Head look** (`HeadLookClient`, `HeadLookRelay`, `ReplicatedStorage.HeadLook`).
   - Up to 70° yaw and 35° pitch, never backwards; Neck 65% / Waist 35% of the turn.
   - Sent 10 times a second, relayed with clamps.
   - Off on machines, poses, skating and arm wrestling.

#### Kid sims (short pass, no screenshots)
- **Impatient kid:** auto-lift and tapping stay exactly as before. The track appears only near lockout and never blocks a rep, and a missed tap costs nothing. The Working tab is the default load. Nothing new must be read before lifting.
- **Overstimulated kid:** one slim line, one short word, sound on PERFECT only, no popups and no numbers on the tabs. The intensity row is four words in one row, hidden during moments, and the PR attempt is the only "big" moment.
- Risk to watch: on phones the tab row adds a second row above CHANGE WEIGHT. It is checked on PC only.

#### Not done / follow-ups
- Not checked on a phone screen; no blind review of the new UI.
- The full PR attempt flow was not played end to end; only Hook / Arm / Cue were compile-checked.
- Fresh players move up a weight on almost every rep (the server's auto move-up). That can override a Light / Heavy pick in the first minutes.
- Animation pass (new lift animations, blind review) is still open.

## 2026-12-15 Opt-in events (Boulder drag, Farmer's walk)

### Opt-in events: Boulder drag + Farmer's walk (15 Dec 2026, v4090)
Owner: "do the silver's gym changes in our game". This is item 6 of [[Research/2026-12-15 Silver's Gym full study (1 hour)]] (section 9). Saved v4090. Checked in Edit only: it compiles, the LOADLINE parts build and the pay maths works. **Not play-tested. Not published.**

#### How it works
- **Invite card.** Every 15-20 minutes (the first one comes 4-6 minutes after a server starts) a LOADLINE card pops up at the bottom centre for everyone. It shows the event name, one line, "Up to 35K coins + muscle on every muscle", "Sign-up closes in 0:30 · n joined" and JOIN. After joining it says "You're in! (tap to back out)".
- **Opt-in is remembered.** JOIN is saved in `data.stats.eventOptIn`, so the next invite already counts you. Backing out clears it.
- **Solo runs too.** Any number of joiners starts the event. Silver's cancels with 1 player.
- **Two events take turns:**
  - **Boulder drag:** a stone on a rope behind you. You can drag your deadlift max x1.8. A heavier pick means a bigger stone.
  - **Farmer's walk:** two of the gym's hex dumbbells, scaled up, in your hands. You can carry your deadlift max x0.9.
- **No teleport to another place.** The lanes are in the starter gym's Yard, behind the gym: 4 lanes running along X from x=4 to 68, at z -181 / -177.5 / -174 / -168. Chalk start and finish lines appear only while an event runs. Afterwards everyone goes back to where they were.
- **Pick your weight (12 s).**
  - A slider plus presets: 30% / 50% / 70% / 85% / MAX of your max, shown in lb.
  - The line under it reads "x% of your max · green zone y% of the bar · muscle xN".
  - "Heavier = a smaller green zone and a faster line, but more muscle."
  - The zone shrinks from 32% to 10% of the bar and the line speeds up from 1.5 s to 0.9 s per sweep. The muscle multiplier goes from x1.0 to x2.5.
- **The run.**
  - 3-2-1, then PULL! or WALK!, then a 2:00 timer and a distance bar ("n / 64 studs").
  - The timing bar has a sweeping line, a green zone and a bright centre (perfect). Step with SPACE, W or gamepad A; phones get a big STEP button.
  - A good step moves 1.6 studs and a perfect one 2.4. The zone jumps after each step.
  - A side camera follows you.
  - The server moves you with `Humanoid:MoveTo` and takes at most one step every 0.22 s.
- **Result card.**
  - Title: OVER THE LINE! or TIME UP.
  - "% of the way · steps, perfect, missed".
  - Big "+X muscle (full body)" and "+coins" lines that count up, a per-muscle list, then NICE.
- **Pay** (`Config.Events.Reward`, coins x your coin boost). Lifting pays about 370 coins a minute.

  | Run | Coins | Muscle |
  |---|---|---|
  | Light pick, 20% of the way | 4.7K | +0.26 levels on every muscle |
  | Half weight, 60% of the way | 11.9K | +0.63 levels each |
  | MAX, finished | 35.9K | +1.5 levels each |

  Someone who joins but never steps gets 25% of the coins and no muscle. `stats.eventsDone` and `stats.eventWins` are counted for a future Profile "Event wins".
- **VFX and SFX, kept calm** (the North Star note):
  - Each step: one dust puff at the stone or dumbbells, plus a StoneThud (boulder) or ChainRattle (pair).
  - A perfect step: a soft flash on the bar and one tick.
  - A miss: a small shake of the bar and the Denied sound.
  - Countdown and start: ArmCountdown, then ArmGo.
  - The crowd (CrowdOoh) is heard only at the finish line. The result card plays RecordCheer or SetComplete, plus LevelUp.

#### Files (Studio)
- `ReplicatedStorage.Shared.Config.Events`: every number.
- `ServerScriptService.Server.EventService`: listed in Main's optional services. It creates `Remotes.OptEvent` and `Workspace.EventProps`.
- `StarterPlayerScripts.EventClient`: the screens, the minigame and the camera.
- To test in Studio: set the Workspace attribute `TestEventIn` = seconds to start the next invite that soon.

#### Not done / risks
- **Never played.**
  - The farmer's dumbbell grip angle and the boulder size are guesses.
  - The server's `MoveTo` on player characters still needs checking in Play.
- **No NPC crowd in stands.** The Yard is fenced, but nobody is watching yet. A real crowd would need NPC regulars placed along the fence.
- Players still in the tutorial also see the invite.
- Timing is graded on the client, like MAX OUT. A cheater can only get the best grade, never faster steps than 1 per 0.22 s.

## 2026-12-15 Secret ranks design

### Secret ranks (15 Dec, BUILT in v3973)

Owner, 15 Dec:
- "hold the secret ranks for now"
- "the secret ranks are just ranks with hidden lbs requirement and not like quests"
- "secret ranks are just normal ranks but higher strength requirements than all the normal ranks. Its just hidden like SECRET and then will be revealed later when ur still progressing the rank behind the secret rank"

This replaces both earlier drafts (the playstyle quests, then the hidden ranks between main ranks).

#### Rules
- **Above the top:** secret ranks are normal lift-total ranks, all above THE UNKILLABLE (8,700 today; 100,000 in the ladder review). They never sit between main ranks.
- **Locked:** in the RANKS list each shows as a dark "SECRET" row, with no name, wordmark, total or buff.
- **Revealed:** a secret rank's name, wordmark and total appear once it is the player's next rank. For example, after reaching THE UNKILLABLE the first secret rank is revealed. Only the next one ever shows; the ones after stay SECRET. The reveal gets a short moment (the wordmark fades in, "SECRET RANK REVEALED").
- **Ground like any rank:** after the reveal, the goal pedestal screen and the progress bar treat it as the normal next rank. Reaching it is a normal rank-up with a server shout.
- **Buffs:** they keep climbing past THE UNKILLABLE (+75% gains, +60% coins).
- **Saves:** appended to the end of `Config.LiftRanks`, so saved indexes don't move and no `SeenVersion` bump is needed.
- **Look:** ChatGPT wordmarks (same pipeline as `Art/RankWordmarks`) in dark colours no main rank uses (blood-black, bone, deep violet), so they read as different.

#### The 4 secret ranks (totals from ChatGPT's ladder review, not yet approved by the owner)
Source: `Progress/2026-12-15 Rank ladder review (ChatGPT).md`. The 16 normal ranks get new totals for the coming heavy bars and plates (THE UNKILLABLE at 100,000 lb, about 180 h). Nothing is applied to `Config.LiftRanks` until the owner approves.

| # | Name | Total | Step | ~Time |
|---|---|---|---|---|
| 17 | BLOODIRON | 138,000 | +38,000 | 240 h |
| 18 | GRAVEBORN | 180,000 | +42,000 | 305 h |
| 19 | HOLLOW KING | 230,000 | +50,000 | 380 h |
| 20 | THE NAMELESS | 290,000 | +60,000 | 470 h (about 16 months at 1 h a day) |

The time between ranks grows gently (+60, 65, 75, 90 h) instead of following the 1.5x curve, which would put THE NAMELESS at about 911 h. Buffs keep climbing past THE UNKILLABLE's; the exact numbers get set together with the approved totals.

These totals depend on the new bars and plates: with today's content the lift total tops out near the old 8,700 ladder. Calibrate against real gain rates before release.

#### When it's built
- `Config.LiftRanks`: 4 entries appended, with `secret = true`.
- Inventory RANKS tab: the SECRET row, revealed when the rank is next.
- GoalBoardsClient: shows the revealed next rank as normal.
- Reveal moment: the wordmark fades in with "SECRET RANK REVEALED".
- RankStyle and Wordmark entries for each.
- NameplateClient needs nothing new.

#### Built (v3973, owner: "build the secret ranks too")
- **Config.LiftRanks:** 4 entries added at the end (ids Bloodiron, Graveborn, HollowKing, Nameless; `secret = true`; totals 138k / 180k / 230k / 290k; gains +85 / 95 / 110 / 125%, coins +70 / 80 / 90 / 100%). Also `LiftRanks.Revealed(index, mine)`: true for a normal rank, or for a secret rank once it is the next one. Saves are unchanged, because the entries are added after the old ones.
- **Wordmarks:** ChatGPT sheet D (green key), `raw/gymarc_secretranks_D.png` → `out/`:

| Rank | Asset id | Size |
|---|---|---|
| BLOODIRON | 79037479657525 | 1024x166 |
| GRAVEBORN | 72158737070256 | 1024x158 |
| HOLLOW KING | 122505110588942 | 1024x221 |
| THE NAMELESS | 97921321243866 | 1000x189 |

- **RankStyle:** fallback fonts for the 4 ranks (used until the art loads).
- **RANKS window (LiftRankClient) and inventory RANKS tab (InventoryClient):** a hidden rank shows as "SECRET", "TOTAL ???", "HIDDEN", with no emblem. The YOUR RANK panel says "SECRET RANK: <name>" once it's next. A toast reads "SECRET RANK REVEALED: <name>" 4 s after the rank-up that makes it next.
- **Goal pedestal:** its head reads "SECRET RANK REVEALED" when the next rank is secret.
- **Over the head:** no change needed; a secret rank is worn like any other rank.
- **Today:** THE UNKILLABLE is still at 8,700 until the 16 normal totals are recalibrated for the heavy bars, so the secret ranks can't be reached yet. A player at THE UNKILLABLE already sees BLOODIRON revealed, at 138,000.
- **Backups:** `ServerStorage.SecretRanks_Before15Dec`.
- Not Play-tested (owner rule). Checked in Edit: all 6 scripts compile, there are 20 ranks, and the reveal rule is correct for ranks 15 and 16.

#### Part 2 (v4039): reachable thresholds + the look climbs (owner lifted the hold)
- **Real top total:** 16,009 squat + 13,435 Gem bench + 16,009 deadlift = **45,453** (heavier squat and deadlift steps don't fit the JUGGERNAUT sleeve). The earlier 56K-118K couldn't be reached.
- **Thresholds:** BLOODIRON **42,000** / GRAVEBORN **43,000** / HOLLOW KING **44,000** / THE NAMELESS **45,000**, just above THE UNKILLABLE (41,000). These are the last heavy-plate steps; THE NAMELESS needs nearly every top step. Buffs are unchanged. Each rank has `secretTier` 1-4.
- **Over the head:** a soft aura in the rank's tone behind the drawn word (the kit's SoftGlow). It is bigger and brighter at each tier, breathes from tier 2 (faster the rarer), and the word is 5% taller per tier.
- **Rank-up moment (LiftRankClient):** reaching a secret rank dims the screen, and the drawn word rises out of a glow in its tone with "SECRET RANK ◆…" (one ◆ per tier) and the buff. The dim gets deeper, the glow wider and the hold longer at each tier (3.6 s → 5.4 s). The "SECRET RANK REVEALED" toast is unchanged.
- **LOADLINE:** the inventory RANKS tab (LOADLINE look, the inventory session's) keeps the SECRET cards.
- **Backups:** `ServerStorage.SecretRanks_Before15Dec/*_part2`.
- **Checked:** compiles in Edit. Not Play-tested and not screenshotted (owner rule).

## 2026-12-15 Silver's core - push meter, numbers, pump, fatigue

### Silver's Gym core changes (15 Dec 2026), v4087 (saved, not published)

Source: `GYM ARC/Research/2026-12-15 Silver's Gym full study (1 hour).md`, items 1-4. Built on v4076. Checked in Edit only (all 9 scripts compile, Gains/Stamina require), no playtest. Backup: `ServerStorage.Silvers_Before15Dec`.

1. **PUSH meter** (new `Shared.UI.RepFeel`, hooked in MachineClient `registerTap` and `beginRep`).
   - Slim vertical meter right of the lifter: a tap adds 14%, it drains 55%/s once you stop. Brass in the top quarter, ember when it drains below 40%.
   - Word under it: READY > CLICK! > CLICK!! > NICE! (meter title PUSH, REP! at lockout). Top line "REP n · DON'T LET THE BAR DROP".
   - Shows only while you tap (2.5 s), never for AUTO reps or in the tutorial. Nothing fails.
   - Each lockout: a 0.24 s chalk fill + ember rim Highlight on the machine's muscle parts. Dumbbell moves: pale smear Trails on both hands (off with reduced motion).
2. **Numbers before the set** (`PlateRack.Numbers`, one line above the intensity tabs in IntensityClient):
   - "1RM n LB" (= Machines.OverTier, the TOO HEAVY line), "≈ N REPS" (stamina / the cost canAffordRep charges), green "RECOMMENDED ✓" at Working, else brass "RECOMMENDED n LB".
   - Over the 1RM: ember "TOO HEAVY · MAX n LB"; lifting it was already blocked (existing TOO HEAVY).
   - Silver's "8-12 reps" hint doesn't fit our stamina (~45-70 reps a tank), so the hint names the working weight instead.
   - Plates already update live on the bar.
3. **PUMP from reps** (Gains.Pump, MachineService `lift`/`tap`, MachineHud text):
   - Taps no longer fill PUMP. Each rep adds 8% x the intensity rate (Light 0.7, Working 1, Heavy 1.4, PR 1.8).
   - Full = "MAX PUMP! 1.5x GAINS" automatically (was a tap for PUMPED x2 for 8 s). Every rep while pumped restarts the 6 s hold; rest drains it (3 s delay, 4%/s). Pumped reps are no longer faster (Speed 1).
   - Tutorial keeps its old tap-to-pump flow.
   - **FATIGUE** (Gains.Fatigue): lifting past 8 min lowers gains up to -15% at 30 min; 5 min rest clears it. Not saved. Shown as "FATIGUE n%" on the numbers line from 2%.
   - **Stamina**: off the machine (Racked attribute, set in leave) stamina is full again in 3 s (Stamina.RackRefillSeconds).
4. **Coloured plate tiers**: already in (PlateTiers.List Bronze..Diamond colours, PlateLoad copies everyone's plates to every client). No change.

PR attempt with fanfare (v4076) is unchanged.

#### Watch
- Pay a minute changes: PUMP x2 (8 s every ~16 taps) became x1.5 held through a long set, and fatigue cuts long sessions. Pacing should re-sim.
- The 3 s refill off the machine makes stamina refill products weaker (told the money session).
- The fatigue % on the numbers line refreshes on the next rep after a rest, not while sitting.

## 2026-12-15 VIP barbell finish + rep glint

### 2026-12-15 VIP barbell finish + rep glint (v4062, saved, not published)

VIP is prestige-only (replan). Cosmetic only, keyed on the player attribute `Pass_VIP == true`.

- **Plates:** `GymAssets.PlatePrints.vip_<lb>` for 5/10/25/35/45/100. Satin charcoal `#26272B` with gold print, rim line, insert and code ring. They reuse the free plates' normal maps. Source: `Art/Plates/free/free_tex_vip.py`; ids are in `Art/Plates/free/vip_ids.txt`. `PlateClient` swaps `bumper_<lb>` prints for `vip_<lb>` when the lifter is VIP.
- **Bar:** `PlateClient` `VIP.TintBar` tints the gym bar (T1):
  - shaft, knurl and joints: black chrome `#2C2F35`;
  - sleeves, collars, end caps and clips: gold `#C9A045`.

  Bought bars (T2-T6) keep their own look.
- **Flourish:** `StarterPlayerScripts.VipFlourishClient`. On each counted rep (machine `Reps` attribute), both bar end caps get a gold star glint, gold dust and a warm light pulse. Every 10th rep is a bigger burst. Drawn within 120 studs. The first version's glint was too big and white; it is now gold, size 0.6 (0.95 on the 10th rep), with brightness halved.
- **Blind review** (temporary ChatGPT chat, "a game I found"):
  - plates render: 8.2;
  - in-game bar + flourish: 8/10.

  Its notes for later: more reflective black chrome, four-point glints, a small VIP emblem on the plates.
- The money session has been sent the hook names.

## 2026-12-16 Alter leftovers fixed

### Alter leftovers fixed (v4232, 16 Dec)

These are the full detail audit's ranks items 5, 6 and 11, plus REMOVE 5. Alters are off (`Config.Alters.Enabled = false`). Saved as v4232, not published; checked in Edit.

- **Maxed players' goal (StatsClient):** at the last Growth Spurt the % is now the full physique, not a dead alter goal. The line under it reads:
  - "MAXED · NEXT: ENTER THE HALL OF FAME" when they can enter;
  - "MAXED · NEXT: ★N ON THE STAR TRACK" for legends;
  - "% = YOUR FULL PHYSIQUE" otherwise.
  - The alter text comes back on its own if alters are turned on again.
- **Hall of Fame has a live path.** `HallOfFame.Qualified(data)` = Alter 15 (as before), or, while alters are off, the last Growth Spurt (25).
  - CanEnter and Training use it, so the next-goal card, the Hall screen and the auto invite follow on their own.
  - LEGEND entry resets nothing: the entry star, then endless training stars. So the Star Track, ★10 (Diamond Star aura) and the "Most stars" board can all be reached again.
  - The "Reach Alter 20/25" star sources are hidden while alters are off. Alter stars already earned still count.
  - Wording: "Reach the last Growth Spurt" (HallOfFameService, HallOfFameClient), "Spurt 25" (Star Track).
  - Edit check: a maxed save can enter; a save at Growth Spurt 10 can't; a ★3 legend lists 13 sources (plate tiers only).
- **Leaderboards:** the ALTERS board is now **LIFT TOTAL** ("Best lifts": the sum of your best lift on each machine, the TOTAL the bosses gate on). It uses a fresh store, LB2_LiftTotal, and shows as "12,345 lb".
  - Both panels changed: Town LeaderboardStand and ReplicatedStorage.IntroSet.
  - "Most stars" stays, because the Hall can be reached again.
- Backups: ServerStorage.AlterLeftovers_Before16Dec.

## 2026-12-16 Audit items - events, like board, leftovers

### 2026-12-16 Audit items: events, like board, leftovers (saved v4227, not published)

From `2026-12-16 Full detail audit.md` (planning session).

1. **Advent catch-up**: already OK. `Config.Advent.State` never returns "missed"; every past day is "ready", OPEN ALL claims them all at once, Restore is free. No change.
2. **Two more opt-in events**: Tire flip (Deadlift, maxShare 2.4) and Atlas stones (Squat, maxShare 0.8) added to `Config.Events.Types`. The rotation is now Boulder → Tire → Farmers → Atlas. Same flow as before (invite, weight pick, timing bar, per-muscle result card).
   - The tire lies flat ahead of the player and flips over on every good step, standing up on edge mid-flip. The stone is welded at the chest. Platforms sit at each lane's finish line, and the stone is set down on the platform when the player crosses.
   - New **winner banner** for the whole server when an event ends: the fastest finisher, or the one who got furthest (LOADLINE top strip, 6 s).
   - Models via the Blender skill: Gemini sheet `Art/EventProps/sheet_gemini.png` and spec `build_spec.json` → `build_event_props.py` (headless Blender), gate `render_gate.py`.
     - Silhouette IoU: tire top 0.947, stone 0.993, platform 0.931.
     - check_backfaces: `FLAGGED {}`.
     - Tris: tire 4,496, stone 1,224 + chalk 396, platform 104.
     - Assets: Tire 116038592001342, AtlasStone 115349631389015, AtlasPlatform 114594274731398.
     - Stored as `ServerStorage.EventKit`. Materials: Rubber, Granite, Concrete; the chalk cap is SmoothPlastic at 0.62 transparency.
3. **Like-goal board** `Workspace.Gym.Facility.LikeGoalBoard`: a mirror twin of the EventBoard on the other side of the spawn.
   - Shows "NEXT CODE AT 300 LIKES · LIKES n / 300" plus an ember progress bar.
   - Driven by `ServerScriptService.LikeGoalService`, which reads the votes API through games.roproxy.com every 2 min and sets the ReplicatedStorage attribute `LikeCount`. The goal is `Config.Codes.LikeGoal.likes`.
   - The Edit-mode HTTP probe is blocked by the Assistant allowlist, so the live fetch is NOT verified. If the fetch fails, the board shows only the goal.
4. **Leftover scripts**: NpcSantaHats, GoldenEraVisit and GemMineVisit were moved to `ServerStorage.Removed_16Dec_Leftovers`, disabled (this is the backup).

Not done: the Xmas_Enabled key in Creator Hub Configs needs the owner. Not Play-tested (Edit checks only, everything compiles).

**Update (v4230, money session's asks):**
- The like count's main source is now the Creator Hub Configs key `LikeGoal_Current` (number, added to LiveConfig.Defaults, read from `Live_LikeGoal_Current`), so the owner can set it by hand.
- roproxy is optional: polled at most every 5 min, only while that key is unset, and a failure keeps the last value.
- The goal is always `Config.Codes.LikeGoal.likes`.
- When the count is unknown, the board shows only "NEXT CODE AT <goal> LIKES" (no 0/goal, no bar).
- The events above were removed later the same day (v4229, see Decisions.md).

## 2026-12-16 Button finish (TRAIN redo)

### Button finish: TRAIN redo (16 Dec 2026, saved v4248)

Owner on the TRAIN button: "This looks so low effort and low quality" (a flat salmon slab with small black words).

#### What changed (one lever, every button)
- New `Loadline.Finish(button, kind, home)` + `Loadline.FinishWords(label, spec)` in `Shared.UI.Loadline`.
- `Theme.SetButtonStyle` (LOADLINE lever): primary / secondary / disabled all go through it; `Loadline.SetButton` too. `Kit.Button` no longer thins the stroke on finished buttons.
- Layers (9-slice, own ZIndex steps under the content): lip, a 3-stop lit face, a painted sheen, a painted rim light, a thin tinted outline; the main CTA (attribute `MainCTA`, or a button named `GoTo`) gets a slow shine every ~3.4 s (off under reduced motion).
- Words: Montserrat ExtraBold, #FFF9F2, a dark tinted stroke of 6% of the text size (1-2 px).
- Press: face and words sink 2 px into the lip. Hover: the rim lights up.
- Layers are sized to the button's real edges (Kit.Button's 12 px side padding used to inset the slab: the old TRAIN slab was 50x33 inside a 74x40 button).
- The words are centred on the face, not on face + lip.

| kind | face (top / mid / bottom) | lip | outline | text stroke |
|---|---|---|---|---|
| primary (ember) | #FFA078 / #F17852 / #DC5030 | #A63B23 | #3A160B | #783823 |
| secondary (carbon) | #56616D / #3B444E / #292F36 | #171C21 | #0E1114 | #171C22 |
| disabled | #2A2F35 / #23272C / #1D2024 | #0E1012 | #07080A | none |

Art (group 33151111), source `Art/UIKit/button_16dec/make_button.py`: outline 140521866876023, rim 134564293617836, sheen 136523223708895. SliceScale 0.3 (corner cut ~8 px, outline ~1.8 px).

#### Review (blind ChatGPT, phone shot, "a game I found")
| round | TRAIN | LATER | overall | main asks |
|---|---|---|---|---|
| 1 | 7.2 | 6.4 | 6.8 | muddy gradients, heavy outlines, oversized corner cut, heavy type |
| 2 | 8.1 | 7.7 | 7.9 | lighter text stroke, crisper top highlight, solid lip, livelier grey |
| 3 | 8.5 | 8.1 | 8.3 | words 4 px high (fixed), highlight could be a crisper 1.5 px line, 1 px bevel on LATER |

Target 8 met. Left for later: the crisper 1.5 px top line and the 1 px LATER bevel (both need a new rim PNG).

#### Checks (Edit only, not play-tested)
- Phone 844x390 and PC: TRAIN, LATER, BUY with coin, CONTINUE, LOCKED, and "GO TO OVERHEAD TRICEP EXTENSION": every label fits (TextFits true), no clipping.
- Loadline, Theme, Kit compile. Backups: `ServerStorage.ButtonFinish_Before16Dec`.
- Owner to test: press feel on phone, the GoTo shine, hover on PC, every shop or window button.

## 2026-12-16 GUI modern pass - group 1 HUD

### GUI modern pass: group 1, HUD (16 Dec, v4258, saved, not published)

Owner, via the parent session: "our GUI needs to look modern with ultra creativity unbiased". Group 1 = the HUD.

#### Method
- **Before shots:** `Art/UIKit/gui_16dec/before/`, from a screenshot-only Play on temporary data.
- **Concept 1 (ChatGPT, picked):** `Art/UIKit/gui_16dec/concepts/hud_chatgpt_1.png` + `hud_chatgpt_1_recipe.md`. It shows graphite plates with ONE clipped bottom-right corner, an ember edge glint, the boosts as icon badges, and a segmented growth gauge.
- **Concept 2:** asked for (powder-coated gym steel, tape labels, a barbell gauge), but the image never finished in that chat.
- **Gemini concept:** it errors on image requests in temporary chats, so it was used for blind scores only.
- **Blind reviews:** each round in a fresh temporary chat, "a game I found", phone + PC shots.

#### Scores (HUD)
| Round | ChatGPT | Gemini |
|---|---|---|
| Before | 5.4 | 4.2 |
| r1 (plates + badges) | 5.5 | 4.2 |
| r2 (bigger tiles, compact gauge, bigger badges) | 6.4 | 4.5 |
| r3 (v4263: ember-free badges, badges 34 tall, full existing-player HUD shown; reviewers told what is kept on purpose) | 7.5 (PC 7.8, phone 7.2) | 5.5 |
| r4 (v4278: phone badges 30 tall + low, gauge 18 tall + 12 segments + reward arrow, fold tab and pager on the HUD plate, top row gap 10, ! dots on the tile corners) | 7.8 (PC 8.0, phone 7.6) | 5.5 |
| r5 (v4281: boosts in a right column, owner's call) | 7.4 (PC 7.6, phone 7.2) | 6.2 |
| r6 (plate v2: grey outline, crisp ember, lighter face) | **7.7** (PC 7.9, phone 7.5) | **5.4** |

Not at 8 yet.

**Round 4 (done in v4278), from the r3 reviews:**
- Badges: 36 tall on phones, 10 px padding, 6 px gaps, the multiplier bolder.
- Growth gauge: 20 tall, 12 clear segments, a brighter fill, a reward icon at the end. The 0% stub stays (owner, 6 Dec).
- The round › and – buttons beside the growth card become clipped graphite plates.
- Top-right row: more spacing, and the red ! dots moved outside the icons.

**What r4 reviewers still want:**
- ChatGPT: plate face a touch lighter (#30353B → #191D21) with a 1 px #444A51 outline and a crisper 1 px ember edge; icons at a matched 52% of tile height; a stronger growth card.
- Gemini (flat at 5.5 for 2 rounds): its fixes clash with settled rules (boosts into a right column, lower-opacity glass plates, counts in the dots) or are already true (scale-based layout). Its scores are not moving with the work, so ChatGPT is the useful signal.

**v4281 (owner, 16 Dec: "the boosts in middle arent good ... it has to not bother mobile players"):** the boosts moved to a right-aligned column under the growth card (under the fold tab when folded). Phones show icon + number only (28 tall); PC keeps the words (32 tall); a second column starts before 2/3 of the screen height. Checked PC, phone and folded in a screenshot-only Play. Backup: `ServerStorage.HudModern_Before16Dec.ActiveBoostsClient_BeforeColumn16Dec`.

**r5 notes:** Gemini went up (5.5 → 6.2) with the boosts off the middle. ChatGPT's 0.4 drop is within run-to-run noise (fresh chat each time); its #1 is still the plate face ("muddy"), not the boost column. Next HUD fix if one more round is wanted: plate face #30353B → #23272C → #191C20, 1 px #444A51 outline, a crisper 1 px ember edge.

**r6 (built, not yet reviewed or saved):** plate v2 (`V2=1 make_hud_plate.py`): a grey 1 px inner outline (#4A5058) inside a thin dark edge, a softer shadow (0.42), a crisper ember (glow blur 5, 0.9), a white top bevel at 16%; trims 76967501397938 (ember) / 120218946588630 (plain); the HUD face gradient #353A40 → #262A2F → #1A1D21. Shots: `after/hud_pc_r6.jpg`, `after/hud_phone_r6.jpg`. save_place failed three times with Roblox "Internal server error" (edits sit in Team Create). Reviewed after Chrome came back: ChatGPT 7.7, Gemini 5.4.

**Owner, 16 Dec:** keep the round ends on the top-bar pills (Decisions.md).

#### What changed
**HUD plate:** `Loadline.HudPlate(frame)`.
- Two 9-slice images: face 106439945321811 and trim 114452555381522. Generator: `Art/UIKit/gui_16dec/hud_plate/make_hud_plate.py`.
- Graphite gradient #393D41 → #101214, one clipped bottom-right corner (~15% of the height), a dark outline, a light inner rim, a lit top bevel, a dark bottom lip, a drop shadow, and an ember edge on the clipped corner that fades along both edges.
- `Theme.SetPiece` routes `calm_hud` and `hud_box` to it. That covers side and top tiles, the hotbar, NEXT GOAL, HudBottom and the boost/event cards.

**Side tiles (`SideMenu`):**
- TileSize 52 → 60.
- Icon and word now sit INSIDE the plate (Shape Icon 0.7, IconTop 0.03, LabelBottom 0.07; was the TDS break-out).
- The old round Lip is hidden, because it showed past the clipped corner.

**Boosts (`ActiveBoostsClient`):**
- The plain white text line (both reviewers' #1 weakness) is now HUD-plate badges: 34 tall, a 3D icon (coin, zap, biceps, timer, heart, flame, dumbbell), the multiplier in white and the words in #ADB3BC.
- On phones the row sits 30 from the bottom instead of 58 when there is no item bar.

**Growth card (`ProgressClient` strip):**
- Title 14 px, bar 14 tall with 11 notches (a segmented gauge).
- The height fits the words (49, or 62 with a Needs line) instead of the quest card height, which left an empty band.
- The 0% stub stays (owner, 6 Dec).

**Other:**
- `RightColumn.Tracker` bars are 11 tall with 9 notches.
- TopBar coin/EXP pills have the same graphite gradient. Their round ends stay (owner, 4 Dec).

**Backups:** `ServerStorage.HudModern_Before16Dec` (Loadline, Theme, RightColumn, TopBar, SideMenu, ActiveBoostsClient, ProgressClient).

**Checked:** every module compiles, and two screenshot-only Plays ran on temporary data (IsPersistent false). Test switches were cleared and Studio left in Edit. No gameplay test.

#### What still holds the score down (both reviewers, both rounds)
1. **Mixed shapes:** round top-bar pills next to clipped-corner plates. The round ends are the owner's rule (4 Dec: "same corners with the roblox menu ones"), so they were kept. ChatGPT names this #1 every round.
2. **Icons** "look like different sets". These are the owner-approved 3D clay icons, so they were kept.
3. **Gemini wants colour:** rounded corners and saturated accents per badge. That conflicts with LOADLINE (graphite, ember only for actions).
4. ChatGPT also wants the ember glint only on tappable tiles, not on passive cards.

Phone shots: the phone layout is 2.16:1, so the r2 phone shot was cropped to the top 1220x564 of Studio's view (what a phone really shows).

#### HUD closed for now (16 Dec): the gap to 8
Not at 8 from both after 6 rounds: ChatGPT 5.4 → 7.7 (PC 7.9), Gemini 4.2 → 5.4-6.2 (it swings about 0.8 between fresh chats).
What stands between us and 8, for when we come back:
- **Growth card importance** (ChatGPT's #1 in r6, severity 9): it reads like a settings widget. Try a bigger, warmer card: a big % number, the next height as the reward, a short pulse on gains.
- **Notification dots:** one size and one anchor across the left and top tiles (Gemini).
- **Gemini misreads:** its r6 #1 (a stray "!") was the yellow quest marker over an NPC in the world, not the HUD. Its EXP · height split clashes with the owner's combined pill.
- **Save:** the r6 edits are in Team Create; save_place failed with Roblox "Internal server error". The next save from any session carries them.
Next: group 2 (cards, toasts, the growth-spurt card), then group 3 (windows). Return to the HUD with what those teach.

## 2026-12-16 Growth Spurt moment feel

### GYM ARC: Growth Spurt moment feel (v4237)

Owner brief (via the replan session): polish the core loop's feel, no new features. TAP TO GROW should be a moment you feel.

#### The moment (GrowthFX, ~4 s, skippable after 1 s)
| Beat | What happens | Sound |
|---|---|---|
| Build-up (~0.85 s) | camera pushes in on you, gold sparks pull in, a thin gold bar under the height fills (eases in) | heartbeat + swell + a low Riser climbing |
| Impact (frame 0 of the action) | impact frame (gold; the last spurt adds a white one 0.2 s later), gold shockwave ring(s) race out on the floor, FOV kick + short shake | FlashPunch + ImpactSub bass hit (+ FinaleBoom on the last one) |
| Grow | the gold figure (a clone of your body now) grows in 3 pushes, feet planted, the height ticks up inch by inch | ImpactPunch per push, Chime per inch |
| Card | "GROWTH SPURT n" slams in (Display font, gold, UIScale 1.6 -> 1), with one line under it: `4'4" -> 4'7" · GAINS x1.60 · NEW: BODY ALTERS` | TitleHit, FlashBoom, Sparkle, Cheer |

#### Escalation by spurt
| Spurts | Impact | Rings | Shake | FOV kick | Extra |
|---|---|---|---|---|---|
| 1-5 | soft gold wash | 1 | none | +5 | |
| 6-12 | gold impact frame | 1 | 0.35 | +7 | |
| 13-24 | gold impact frame | 2 | 0.55 | +9 | louder riser and bass |
| 25 (last) | gold, then white | 3 | 0.8 | +11 | FinaleBoom, "FINAL GROWTH SPURT", "MAX HEIGHT", card held +0.6 s |

#### Bodies
The figure is a clone of whatever body the player has, and the shot frames from the head, feet and accessories. It works the same with the coming body meshes, so the bodies session needs no change.

#### Throttles
- **Reduced Motion:** no shake, no FOV punch, and the impact frame is a 0.1 s soft wash. The camera push-in was already off.
- **No stacked popups:** every ScreenGui and world billboard stays hidden while it plays, and prompts are held. The unlock no longer has its own second card.
- **Phone:** the card line wraps to 2 lines, 12-22 px. The holder is up to 600 x 136 px.

#### Checked (Edit only)
- 764 scripts compile, and a fresh require of GrowthFX works. Kit.Bar was called for real.
- Two half-size screenshots of a static mock-up of the card and rings by the start bench, at desktop and phone width. The mock-up was removed afterwards.
- No leftover ColorCorrection, Test* attributes 0. Saved as v4237, not published.

#### Only a Play run can confirm (the owner decides)
- The whole timing feels like ~4 s, and the impact lands on the body turning gold.
- The camera punch doesn't fight the scripted grow camera on a phone.
- The impact frame on spurts 6+ isn't too harsh (Saturation -1 for 0.07 s).
- The last spurt (25) is the biggest.

## 2026-12-16 Labels only when close

### Labels only when close (v4185, 16 Dec)

Owner: "u see every title and text is displaying even when far away. its only suppose to display when ur close to it". Saved v4185, not published. Checked in Edit only: no Play test or screenshots (owner rule).

#### The rule now
- Boss tags (StoryClient bossTag) and Noodle Ned (BossGateClient):
  - sized in studs, so they don't balloon at range;
  - hidden behind walls (AlwaysOnTop off);
  - full tag (total, state, bar) within 25 studs, name only out to 45, nothing past that;
  - the gate taunt fires within 12 studs (was 14).
- NPC names: 25 studs. This covers the NpcService NameTag, the 11 static NameTags in Workspace and the 12 in ServerStorage.FutureWorlds. Also at 25:
  - story bubbles, Ned's bubble, rival bubbles and RIVAL tags (were 60 / 60 / 40 / 40);
  - the coach's speech (40, drew through walls);
  - trainer bubble and stage tag (40 / 60);
  - arm-ladder sign and plate (60 / 45).
- Other players at 40 studs:
  - name (StyleService, was 60);
  - rank wordmark (NameplateClient, was 80);
  - OLYMPIAN line (60);
  - TITAN tag (60);
  - max-out pop (was 140 and drew through walls).
- MobilePerfClient no longer pushes character tags back out to 60 on phones; they keep their own range, up to 40.
- Kept on purpose:
  - waypoints: StoryMarker, GuidePath GoToMark;
  - the KitPrompt (shows only when you're near);
  - your own rep and gain popups and the chore coin pop;
  - the posing-show judges' score cards (event stage);
  - VFX billboards (aura sparkles, Titan eyes, North Star);
  - world SurfaceGuis.
- Backups are in ServerStorage.BillboardDistance_Before16Dec. NpcService, StyleService, OlympianFX and TitanMode have no backup copy: v4181 in version history is the before.

## 2026-12-16 Leftover 55 lb plates removed

### Leftover 55 lb plates removed (16 Dec 2026), v4141 (saved, not published)

The owner saw a red "GYM-ARC 55 LB" plate on a squat rack's storage peg. 55 lb plates were dropped from the plate set on 15 Dec, but the rack decor plates (`Plate55` models with `Peg` / `Weight=55` attributes) were left behind.

- **Found: 19.**
  - 7 live: Gym SquatRack 2, ProGym ProSquatRack 2, Members SquatRack 1, VIP SquatRack 1, VIP SquatRack2 1.
  - 12 in stored worlds (`ServerStorage.FutureWorlds`): Beach 2, Gem Mine 3, Golden Era 3, Powerlifting 4.
  - The new pit racks (v4109) had none.
- **Fixed:** each was swapped for a clone of the same rack's own Plate45 (satin dark-grey #2B2E35), at the same peg position with `Weight=45`.
- **Source:** both `Plate55` templates (`ServerStorage.PlateTemplates`, `ReplicatedStorage.GymAssets.Plates`) were moved out. No script names Plate55 (script_grep), so nothing can rebuild it.
- **Backup:** the old plates and templates are in `ServerStorage.Plate55Sweep_Before16Dec`.
- **Left alone:**
  - the 55 lb hex dumbbells (a real dumbbell weight);
  - `GymAssets.PlateLooks.std_55`, a look PlateLook may still read for old loadouts; it is not a rack plate.
- **Check:** a re-scan finds 0 pegged 55s. Checked in Edit only.

## 2026-12-16 Lifting audit - Run Cards out, Muscle of the Day, golden plate

### Lifting audit items (16 Dec 2026), saved v4223, not published

From `2026-12-16 Full detail audit.md` (lifting items).

1. **Run Cards out of the rep loop.** MachineClient no longer requires `Shared.TalentInput` on each rep / tap / heartbeat, and the Unbreakable talent check in canAffordRep is gone.
2. **Muscle of the Day live.** It already gave 2x (Config.MuscleOfTheDay, Gains) and MuscleOfTheDayService writes the board at runtime and at the UTC reset. Added:
   - the HUD line in ActiveBoostsClient ("2x legs today (5h)");
   - the board's Edit text is today's group, not "coming soon".
3. **Golden plate drop.**
   - New `Server.GoldenPlateService` (in Main's OPTIONAL_SERVICES) and `StarterPlayerScripts.GoldenPlateClient`, plus `Remotes.GoldenPlate`.
   - Every 10 min (+-90 s; the first one 4 min after the server starts), one brass Plate45 drops on a random main-floor machine. It picks a machine kind first, then a spot, and never cardio.
   - Unclaimed, it leaves after 4 min.
   - The first finished set there (SetPay hook in MachineService) takes it: +150 cash and 1.5x strength + cash for 90 s (BoostService source "GoldenPlate").
   - Client: a slow turn + bob, a carbon/brass marker with a countdown, a 5 s top chip through UIBus.TopClaim (Notify toasts are muted game-wide), hidden in the tutorial.
- Edit check: all changed scripts compile; a test drop landed on OverheadPress, a set on another machine was ignored, and the claim cleared it.
- Not play-tested with real players.
- Backup: ServerStorage.LiftAudit_Before16Dec.

## 2026-12-16 Loading screen like Silver's Gym

### Loading screen like Silver's Gym (16 Dec, v4217)

Owner: "We need to make our loading screen like silver's gym".

#### Silver's Gym (from our study)
A plain black screen, a grey 3D figure bench-pressing on a loop, "LOADING..." with dots, a thin progress bar. Nothing else.

#### Ours (ReplicatedFirst.LoadingScreen, v4217)
- **Screen:** plain black. The old gradient is gone, and the big wordmark and tagline are hidden. It stays black until PLAY shows; before, it faded to the live map as soon as the flyover was ready.
- **Middle:** a graphite figure in a tee and shorts bench-pressing on a loop.
  - It's a rendered flipbook: 16 frames, 10 fps, on 4 sheets of 2x2 frames at 512 px each.
  - Why not a ViewportFrame: the owner's rule bans them ("laggy and theres no good lighting").
- **Under the figure:** "LOADING" in Montserrat Bold with animated dots (. .. ...), then a thin 4 px ember bar (#E66742 to #FF9C7B on #232327) driven by the same steps as before.
- **Bottom:** a small GYM ARC wordmark.
- **When ready:** PLAY takes the bar's place under the figure. Pressing it fades the screen out in 0.5 s, as before.
- **Unchanged:** the whole flow. Steps, preloads, music, SKIP after 2 s (owner rule, 28 Oct), the PLAY handoff (MenuReady, PlayPressed, MenuPlayed, HudUnderCover, LoadingDone), the GuiGuard cover and the safe-area scaling. Onboarding confirmed its tutorial change doesn't touch any of it.
- **Backup:** `ServerStorage.LoadingSilver_Before16Dec`.

#### Art
- Render script: `Art/LoadingBench_16dec/render_bench.py` (background Blender 5.2, Eevee, black world).
- Sheets, all Approved in group 33151111:
  - bench_sheet_0 = 97536851194635
  - bench_sheet_1 = 125426925660910
  - bench_sheet_2 = 90898363098457
  - bench_sheet_3 = 114390161655186

#### Checked
- Compiled.
- An Edit preview copy of the layout at a phone canvas (844x390) and a PC canvas (1920x1080), both clean: `Art/LoadingBench_16dec/preview_phone_pc.jpg`.
- Not play-tested.

#### Owner should test
- A join on phone and on PC: the figure loops, the dots move, the bar fills, then PLAY, then the fade into the game.

## 2026-12-16 R6 lifting rows

### R6 switch, lifting rows (16 Dec 2026), saved v4196, not published

- New `ReplicatedStorage.Shared.RigCompat` (vault copy `GYM ARC/Code/R6/RigCompat.luau`): Part / Grip / HandCFrame / FootCFrame / HeightScale, ApplyR6 (R15 pose record -> RootJoint, Neck, shoulders, hips; T6 = rot(C0)^-1 * R * rot(C1); arm = shoulder * half elbow; leg = waist^-1 * hip * half knee), ApplyR6Upper, AimLimb (straight-limb IK, iterates about the joint; tested alignment 1.000).
- Every script picks its path by the body's own Humanoid.RigType, so R15 runs exactly as before until StarterPlayer flips.
- MachineClient: setJoint mirrors to R6 motors, bars.frames / armIK / legIK R6 branches, 52 R15 part lookups via bars.rig.Part, height scale from R6 part sizes.
- HeldItemAnimClient (shoulders + neck on R6), LiftVibeClient, RepFeel (smear at arm end), LiftFX (leg bottom), Gear (belt low on Torso, knee sleeve mid-leg, wraps on arm), ItemService (tub size from arm), MealService (shaker at arm end), MachineService (sit / support / hang / lie heights from R6 motors).
- Backup: ServerStorage.LiftR6_Before16Dec. Not play-tested on an R6 body yet (the body session flips and checks).

## 2026-12-16 Rep feel pass - clank, timed hit, set beat, PR ladder

### Rep and set feel pass (16 Dec 2026), saved v4238, not published

Owner brief via Replan: polish the rep and set feel, no new features. Existing feedback was audited first and improved, not duplicated.

| Moment | How often | Already there | Added now |
|---|---|---|---|
| Each rep | every rep | rep tick, plate knock, bar clank deeper by tier and climbing through the set, pooled EXP pop, bar shake on heavy reps | Clank 2 -> 4 variants (two real gym plate clanks, cut to 0.9 s; ±5% pitch, never the same twice); the EXP pop in LOADLINE (ember, Montserrat Heavy Italic, square chip) |
| Timed lockout (ActiveRep) | when tapped on time | PERFECT: bell + word | GOOD: a clink + a small brass spark at the bar; PERFECT: a chalk spark too (LiftMoment.Hit) |
| Set done | every 10 reps | SetComplete / lift kit sting, chalk puff, steam, SET SUMMARY tally card | a soft bar-rack (PlateRack) 0.22 s after |
| New PR | at most one banner every 20 s | banner, PersonalRecord sound, a fixed gold burst | LiftMoment.PR, 4 bands by place on the weight list (plate colours green/yellow/blue/red): sparks 14-26, +floor chalk ring, +soft glow halo and light pulse, +second glint wave and a low bell |
| Heavier weight unlocked | rare | TierUnlocked clank | LiftMoment.TierUp at the bar, one step smaller |

- **Camera kick:** not added. MachineClient's fovPunch only runs with ReplicatedStorage LiftCamera = true (owner, 10 Dec: "no FOV punches"), and LiftCamera stays off.
- **Throttle:** one LiftMoment at a time (a 1.5 s gate, a PR wins); Emit-only particles, ≤ 26 per burst; Reduced Motion drops the halo's growth and the second wave; no shake anywhere.
- **Edit check:** all four scripts compile, and the halo was previewed (the stacked soft glow from Config.UI.SoftGlow; the first try with flat discs read as target rings, so it was replaced). Particles don't play in Edit, so the sparks still need a look in Play.
- **Backup:** ServerStorage.RepFeel_Before16Dec. Code: `GYM ARC/Code/RepFeel/LiftMoment.luau`.

## 2026-12-16 Train key on the machine

### TRAIN key always on the machine (16 Dec 2026), saved v4269, not published

Owner, on a screenshot: "Make train button always on the machine". The E / TRAIN key floated on the player's back beside a bench.

**Why:** MachineKeyClient drew the key at the machine's bounding-box top, then clamped it into the middle of the screen (where the player stands in third person) and snapped it to the screen centre whenever the machine was off screen. Most machines also hung their prompt on a floor-level Base or Platform part (0.2 studs off the floor).

**Fix:**
- **MachineService.setupMachine:** each machine prompt on a part moves to a new `PromptAnchor` attachment, 2.5 studs over its seat or bar. The first match in this order sets the spot: Pad, Seat, BackPad, Bar, FootPlatform, Console, Platform. It is clamped 3-7 studs off the floor, so every copy uses the same spot. `RequiresLineOfSight = false`. Dumbbell `PromptAt` and Strongman `PromptPart` spots keep their own.
- **MachineKeyClient:** the key's bottom sits on that anchor point. It only gets a small nudge clear of the menus, and when the machine is off screen there is no key.

**Check (live server):**
- 336 machine prompts: 256 on PromptAnchor, 68 on PromptAt, 12 on PromptPart;
- 0 on a character, 0 more than 4 studs off their machine.

On the client, the key's bottom matched the bench anchor's screen point (after the 58 px top-bar inset). One shot shows E / TRAIN on the flat bench's bar. Arm-wrestle tables go through the same key code.

**Slip:** a `--` comment in a one-line table broke MachineKeyClient during another session's Play. It was hot-fixed in that client and fixed in Edit before the save.

## 2026-12-17 Lifters face the room

### Lifters face the room (17 Dec 2026), saved v4360, not published

Owner, on a screenshot of the pit squat racks: "in this exercise, the player is facing the wall".

**Check:** for every machine with a standing or seated pose, I worked out where the lifter stands and which way they face (the model pivot × pose position × pose yaw) and cast a ray each way at chest height. A station is flagged when a wall is less than 8 studs in front and the room behind is at least 6 studs more open.
- The live map was checked in place.
- The stored worlds were cloned into a private WorldModel and checked there.
- Non-collide parts were checked too: none of these walls has a mirror.

**Fix:** each flagged machine model is turned 180° about its own bounding-box centre. The footprint stays the same, the bar stays on its J-hooks, and the stand spot moves under 0.5 studs (2.3 for the stone rear fly).

| Where | Turned |
|---|---|
| Pit (Gym.Machines + ProGym, placed by the map session in v4109) | SquatRack ×2, ProSquatRack ×2 |
| Members Gym, back brick wall | Deadlift, SquatRack, OverheadPress, BarbellRow |
| Golden Era Gym (stored world) | PLSquat, PLRow (1 each) |
| Powerlifting Gym, Strongman Yard (stored world) | StoneCalfRaise ×2, StoneRearFly ×2 (two copies stacked on the same spot) |

- **After:** the scan finds 0 wall-facing stations on the live map. The shot shows a test rig in a pit rack, facing the gym, with the bar behind its head.
- **Not changed:** benches and other lying poses. False positives from stored worlds raycast at live-map coordinates were dropped.
- **Follow-up for the map session:** the two Strongman stone stations are duplicated on the same spot.
