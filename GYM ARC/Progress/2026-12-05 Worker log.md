---
tags: [gymarc, progress]
---
# 2026-12-05 Worker log

Parallel sessions log their changes and test steps here; the main session runs one Play pass for all.

## Weight card rework (session: gym-arc-weight-card)
**Files (Studio 85eafaa7, Edit only, each compiled):** `ReplicatedStorage.Shared.UI.MachineHud`, `StarterPlayer.StarterPlayerScripts.MachineClient` (refreshTier), `StarterPlayer.StarterPlayerScripts.MaxOutClient`. Backups: `ServerStorage.WeightCard_Before5Dec` (MachineHud, MachineClient, MaxOutClient).

**What it should look like (right column, on any machine):**
- Card is always 184x106 (card px), 5 fixed rows: [FLAT BENCH + CHEST tag] [- / big "45 LB" / + or the blue PLATES button] [goal line "Train CHEST to lift 65 LB"] [gold bar] [zone word "GOOD WEIGHT" / "HEAVY" / "TOO HEAVY?" / "LOCKED" left, LOAD BEST right only when you're off your best].
- Gone: "NEXT: 65 LB", "WEIGHT 2/12", "GOLD PLATES 3/13", "· MAX 45", the EXP numbers line, the 6-dot plate ladder, the 2-line "Needs ..." line.
- Plates missing: goal line is gold "Get GOLD PLATES at Coach Dex" and a tap opens the Plate Shop. Nothing heavier: "TOP WEIGHT!". Treadmill: "Run to grow STAMINA (120) · +1 per N m" (teal).
- Red button above the card: **RECORD LIFT**, second line "YOUR BEST: 65 LB" (white), or gold "NEW! SET YOUR BEST" before the first try (the old NEW tag is gone). Same red kit button, 36 high, the card's width, always right above the card (never beside it).
- The card never moves or resizes while you're on the machine: MachineHud keeps the RECORD LIFT room in the stack (slot attribute `RecordRoom`) and stays under the right drawer's "<" tab.

**How to test (844x390: TestPhoneSize 844,390 + TestInput Touch; FreshPlayer + TestExisting; also once with TestSpurts 3 + TestMuscleShare 0.3):**
1. Play > GO TRAIN (Flat Bench). Look: 5 rows as above, nothing cut, RECORD LIFT clear of the "<" tab, card in the right column above AUTO REP / PUMP / REP (not beside REP).
2. Paste a RenderStepped logger of `MachineHud...Panel` AbsolutePosition/AbsoluteSize, then tap plates (rack strip) up/down, REMOVE, LOAD BEST, a few REPs: the log must show ONE entry.
3. Strong save: add plates past your best → zone word turns HEAVY (orange), LOAD BEST appears in row 5, card size unchanged. Take plates off below best → LOAD BEST shows, zone GOOD WEIGHT.
4. A dumbbell machine (has - / +): press + onto a locked weight → goal line shows that weight ("Train ARMS to lift ..."), no extra line appears.
5. Treadmill: goal line is the teal stamina line.
6. Tap RECORD LIFT → the window title says RECORD LIFT; after one try the button's 2nd line says "YOUR BEST: X LB".
7. PC size (clear TestPhoneSize / TestInput): same card, same order, nothing overlapping.

**Tested so far:** phone size, fresh save, Flat Bench: card + RECORD LIFT looked right; position/size logged as ONE value across the visit. Steps 3-7 not run yet (Play was stopped for the batch rule).

## Old animations rework (session: gym-arc-old-animations)
Owner, 5 Dec: "all the old animations (not like the trainer animations cuz theyre new) should be reworked completely". Plan and ranked list: [[2026-12-05 Old animations rework plan]]. Trainer animations (`TrainerFollowClient`) not touched.

**Files (Studio 85eafaa7, Edit only, each compiled with loadstring and re-checked):**
- `StarterPlayerScripts.MachineClient`: new rep curve (`repDepth` in a do block, `startRep`), head layer in `animate()` (`Neck` added to JOINTS), breathing between reps, `bars.rep` per machine (rep loop + cleanup). Applied on top of the weight-card worker's MachineClient edits (both kept).
- NEW `ReplicatedStorage.Shared.AnimIds` (the one place for walk / idle / run / jump / fall / climb ids: Roblox's free Superhero pack, loads without upload, checked with AnimationClipProvider).
- NEW `ServerScriptService.AnimSwapService` (Script): players still on Roblox's stock animations get the AnimIds set; players with their own pack keep theirs.
- Now read AnimIds instead of stock ids: `Server.GymGoerService`, `Server.CourtService`, `StoryClient`, `RunwayClient`, `Shared.VFX.IntroCutscene`.
- `EmoteClient` (HighFive, VictoryWave), `SpotClient` (hypePose), `ArmWrestleClient` (body lean / head by score, result slump), `PoseController` (pose hit + flex pulse).
- Backups of every changed script: `ServerStorage.AnimRework_Before5Dec` (10). To undo one: copy its Source back.

**What it should look like:**
1. **Lifts (every machine):** the weight comes DOWN slow and smooth with a short pause at the bottom, then goes UP fast (snappy). The head tucks on the way down and pushes back on the way up, a small nod at the top. Between reps the lifter breathes (the bar dips a hair), never frozen. Curls / raises (contract machines): the lift is the fast part, the return is slow. ORANGE / RED zone or low stamina: the push slows to a grind halfway up, then finishes; the tremble is a slow wobble, not a fast buzz.
2. **Walk / idle / run (your default avatar, gym-goers, story NPCs, intro, runway, court):** chest-out Superhero idle and a strong stride instead of the floppy stock walk. Trainers unchanged.
3. **High five:** arm cocks back, swings up, slap, follow-through; the chest leans in. **Victory wave:** right arm waves, left fist pumps, chest turns, head looks out.
4. **Spotter hype:** clap / point / fist pump blend into each other (no snapping); chest and head bob on the beat.
5. **Arm wrestling:** whoever is winning leans in, chin up; the losing side sinks back, head down; after the result the loser slumps and drops the head, the winner sits up tall for the fist pump.
6. **Bodybuilding poses:** the pose snaps in with a small overshoot, and every ~3 s a short harder squeeze.

**How to test (844x390: TestPhoneSize 844,390 + TestInput Touch; FreshPlayer + TestExisting, console says "temporary data"):**
1. Spawn: look at your own idle and walk with the stick (third person). Expected: Superhero idle / stride. Look at a gym-goer walking and one idling. Console: no "Failed to load animation".
2. GO TRAIN (Flat Bench), tap REP 5 times slowly, then hold still 5 s. `video_capture` from the player camera: slow down + pause, fast up, head moves, small breath at rest. Then a curl machine (Bicep Curl / DB Curl): fast up, slow down.
3. Set a heavy weight (ORANGE / RED zone) or drain stamina, tap REP: the push slows halfway, slow wobble.
4. Leave the machine: your body goes back to normal walk (no stuck head tilt).
5. Emotes window: High Five, Victory Wave (video). Then a bodybuilding pose (pose hit + squeeze).
6. Arm wrestle the practice opponent at the starter table: lean / head by score, slump on a loss.
7. Spotting needs 2 players (Test > 2 clients): hype spotter blends between moves.
8. Intro cutscene (ReplayTutorial) and a story bully: they walk / idle with the new set, BossIdle layer still works on the bully.
**Tested:** compiles only (no Play, batch rule). Not seen in motion yet.

## Plate gloss worker (session "GYM ARC plates glossier", 5 Dec)
Owner note (5 Dec): "plates arent glossy enough".

**Why they looked flat:** normal plates were SmoothPlastic + the `GymArc_GlossPaint` variant (roughness 0.055, no metal). A MaterialVariant ignores `Part.Reflectance`. With a near-mirror roughness in a dark gym, the flat faces only reflect dark walls, so the plates came out a flat colour. Tests: 60% metal makes them dark; 35% looks the same as now; the plate mesh has no UVs, so a painted highlight is impossible. What works: no variant + Reflectance 0.25 (sheen bands on the rims and faces), with the colour deepened so the reflection doesn't wash it pastel.

**Changes (Edit, compile-checked, re-read):**
1. `ReplicatedStorage.Shared.PlateLook`: new `PlateLook.GlossReflect = 0.25` and `PlateLook.GlossDeepen = { 1.12, 0.86 }` (saturation x1.12, value x0.86). In `Specs` (v6 branch), the Body of a normal plate (tier 0) is now `steel = false, gloss = true, reflect = GlossReflect`, so it gets no variant. Forged plates (tier > 0) keep `steel = true` (GlossPaint) and their V6Shine. `Apply` deepens the colour when `spec.gloss`.
2. Static plates in Workspace (racks, trees, storage pegs): all **377** plate meshes that were GlossPaint + 0.14 are now no variant + 0.25, with colour HSV s x1.12, v x0.86. Rollback: variant `GymArc_GlossPaint`, Reflectance 0.14, colour HSV s / 1.12, v / 0.86.
3. `ReplicatedStorage.Shared.UI.PlateArt` (plate rack / plate shop pictures): a white `Gloss` sheen over the top half of the face (transparency 0.5 at the top, gone by the middle) and a white `Spec` streak on the rim at top-left. Both are hidden on dark (locked) plates.
4. `MaterialService.GymArc_GlossPaint` maps: **back to the originals**: RoughnessMap `rbxassetid://137622016018305`, MetalnessMap `rbxassetid://126805671576085`. The test maps that were in it for a while (Roughness `rbxassetid://123196443752984`, Metalness `rbxassetid://114061732288255`) are no longer used. Other unused test uploads: 129199026087580 (rough 0.10), 106897325849407 (rough 0.30), 130232651180438 (metal 0.35), 102246139988746 (metal 0.80).

**Cost:** parts 27,289 before and after; 388 plate meshes before and after; no new parts, textures or lights. 377 parts use one MaterialVariant fewer. No overlapping faces added.

**What it should look like:** bumper plates on bars and racks show bright sheen bands along the rim and a soft reflection on the face, like lacquered competition plates, in slightly deeper blue / yellow / green / orange. Forged plates (100-200 LB) look the same as before. Rack-window plate pictures have a glossy top half and a white glint at the top-left rim.

**How to test (844x390; FreshPlayer + TestExisting, console says "temporary data"):**
1. Starter gym: walk to the plate trees by the south-west wall (about -36, -86). Look at the plates from 3-6 studs. Expected: sheen bands on the blue and green plates, colours still strong. **Watch the orange 35 LB:** it read a little salmon in Edit. If it looks pink in Play, lower `GlossDeepen[2]` to 0.82, or give orange its own deeper colour.
2. GO TRAIN on the Flat Bench, load plates (45 / 25 / 10), lift: the bar plates shine the same way, with no flicker while the bar moves.
3. Open the plate rack (tap the weight): the plate pictures show the glossy top half and the rim glint; the locked 100 LB is dark with no gloss.
4. Gem Mine Forge rack / a forged load (100+ LB): unchanged metal look, glints still there.
5. Compare FPS with the bench view before and after: no part or texture was added.
**Tested:** Edit screenshots only (no Play, batch rule).

### Weight card follow-up: machine prompts (session: gym-arc-weight-card)
- **File:** `StarterPlayer.StarterPlayerScripts.MachineClient` `promptText` (compiled; backup is the same `ServerStorage.WeightCard_Before5Dec.MachineClient`).
- **Change:** a machine's ProximityPrompt ObjectText is now just the name and its muscle group: "Flat Bench · CHEST", "Crunch · CORE"; cardio machines show only the name. The old "next 135 lb at Mid Chest 65,294 exp" / "next +25 lb at Abs ..." / "· max weight" lines are gone. ActionText was already "Train" (MachineService).
- **Test:** walk up to the Flat Bench, Incline and Crunch (and a treadmill): the prompt says "Train" with "Flat Bench · CHEST" etc., no numbers. It refreshes every 2 s, so wait a moment after joining.

## Batch test 1 (main session, ~15:40 UTC, 844x390, FreshPlayer + TestExisting, TestSpurts 3 + MuscleShare 0.3)
- Console: "temporary data", 0 errors, no "Failed to load animation".
- **Weight card: PASS** (steps 1-2): 5 rows, RECORD LIFT + "NEW! SET YOUR BEST" above, the Panel logged ONE position/size through 45 LB taps and reps. Bug sent back: the machine prompt still says "Flat Bench · next 135 lb at Mid Chest 65,294 exp" (old system).
- **Animations:** lifts move, leaving the bench resets the neck (idle -2°). Bug sent back: running bows the head ~37° (run = old Superhero 616117076, walk/idle = 10921xxxxx set).
- **Plates:** bar and tree plates show sheen, colours strong (orange not pink in this view).
- **Main session fixes:** boost words for forever boosts (PASS / TALENT / PLUS / ON) and the Hall of Fame card wording are in (not visible on this save). Own name tag still showed in the lift view (NameplateClient hides it on "Enter"; to debug in the re-test).
- New worker job: whole-gym material pass (owner: metal glossy, smooth matte, sharp bricks) → plates worker.

### Old animations: fix after the batch test (session: gym-arc-old-animations)
- **Bug (main session's pass):** while running, the head looked bowed (Neck ~37°); the run was Superhero 616117076 while the test avatar's walk / idle were its own Rthro pack (10921xxxxx).
- **Cause:** (1) the Superhero run itself: its clip moves the Head pose 0..+38° (the whole body leans far forward too). My lift head layer is not involved (it resets on leaving; the main session measured -2° after the bench). (2) AnimSwapService swapped single values, so an avatar with its own walk but the stock run got a mixed set.
- **Fix (Edit, compiled):** `Shared.AnimIds` now uses Roblox's free **Bold** pack for Idle / Idle2 / Walk / Run / Fall (head pose in the clips: run -6..0°, walk -2..0°, idle 0..16°); Jump and Climb stay Superhero (Bold's are +51..+58°). `AnimSwapService` is all or nothing: it swaps only when BOTH walk and run are stock, so packs never mix.
- **Checked (one short Play, stopped after, test attributes cleared):** the test avatar now keeps its whole own set (no swap; Neck -2..-1° while running). With the AnimIds set forced onto the character: Neck -2..-1° running, idling and jumping; tracks loaded, no load errors. The player was on the menu screen, so the video showed the menu, not the body: **re-check by eye** in the next pass: run in third person with a default avatar (or a test avatar with no pack) and look at the face from the side.

## Material pass worker (session "GYM ARC plates glossier", 5 Dec, second job)
Owner (5 Dec): "glossy makes the game feel more premium so every thing that is suppose to be a metal or reflecting material needed to be glossy and smooth parts should be like matte and bricks and things like bricks should have texture that is not blurry at all".

**Tool:** `ServerStorage.Tools.MaterialPass` (ModuleScript, compile-checked). `Run(true)` = dry run (counts), `Run(false)` = apply, `Rollback()` = undo. Each changed part keeps its old look in attributes `MP_Mat` / `MP_Var` / `MP_Refl`; Rollback restores them and clears the tags.

**Rules (applied once to every part already in Workspace):**
- **METAL -> glossy:** Material Metal (no variant) becomes SmoothPlastic + Reflectance by the part's brightness: dark (HSV value < 0.35) **0.05** = black powder coat, mid **0.15**, bright **0.3** = chrome. Each part keeps its own colour. Metal-named SmoothPlastic parts (hook, bolt, handle, pole, barbell display, trophy shelf ...) and gold / silver SmoothPlastic with shine get the same, and keep a higher shine if they already had one.
  - Why not a MaterialVariant: tested on the bench frames in Edit, a polished-metal variant (roughness 0.2, metalness 1) looks identical, because a metal's reflection takes the part's own (near-black) colour. A clear-coat reflection on SmoothPlastic is what reads glossy. 0.18 washed black to blue-grey, and 0.07 tinted the Beach frames navy, so dark is 0.05.
- **MATTE:** other SmoothPlastic / Plastic / Leather / Fabric / Rubber with accidental Reflectance go to 0 (pads, rollers, bottles, a lamp shade).
- **SKIPPED:** plates and the Plate Forge (incl. my plate gloss), mirrors, glass, screens, windows, skylights, icicles, solar panels, storefronts, ornaments, the Hall of Fame (marble / gold look), podiums, doors, weight stacks (MachineService sets their shine live), floors / ramps / decks / grates (SkateClient plays metal sounds by floor material), water / river / pool / ice, Neon, transparent parts, parts with a MaterialVariant or SurfaceAppearance, characters (Humanoid), NPCs, vehicles (VehicleSeat, car / traffic / vehicle models).
- **Counts (applied):** metal 6,478, metal-named smooth 64, matte 10 = **6,552 parts** tagged.
- **Brick / concrete / wood / tile:** no change needed. There are no Texture objects in the game; walls use the built-in Brick / Concrete / Wood / WoodPlanks materials, which are crisp at 4 studs in Edit (brick wall, concrete window head, beach planks, pebble floor all checked). If they look blurry on a phone, it's the phone's graphics quality lowering texture resolution; a custom map would be lowered the same way.
- **Mirrors:** untouched (SmoothPlastic, Reflectance 0.2).

**Cost:** parts 27,289 before and after; no new parts, lights, MaterialVariants or textures (the test variant `GymArc_PolishedSteel` was deleted). Fewer Metal-material parts = less material texture work.

**Not covered:** props built by scripts at runtime (trainers' gear, MachineService handles, GeneticsClient bars, IntroCutscene bar) still use Metal. Changing those means editing those scripts (other workers' files).

**Rollback:** `require(game.ServerStorage.Tools.MaterialPass).Rollback()` in Edit (returns the number restored, should be 6,552).

**What it should look like:** machine frames, racks, posts, rails, J-hooks, lamp shades are smooth glossy charcoal that shows soft reflections of the room (no knitted metal grain); silver bars / sleeves / handles shine like chrome; gold trims shine. Outdoors (Beach) black frames get a slight blue sky sheen on their top faces. Pads and benches stay matte.

**How to test (844x390; FreshPlayer + TestExisting, console says "temporary data"):**
1. Starter gym bench row: stand 3-6 studs from a flat bench / squat rack. Frames should be glossy charcoal, not grey-blue and not flat black. Bench pads matte.
2. Walk past the dumbbell rack and the J-hooks on a rack: chrome-like handles, no flicker on any frame while the camera moves.
3. Beach gym (after GROW / teleport): pull-up frames and machines look dark navy-glossy, not bright blue. If too blue, lower `MP.Gloss.dark` and re-apply only the dark ones: rollback, edit, `Run(false)`.
4. Skate over a metal floor or ramp, if one exists: the skate sound is unchanged (floors were skipped).
5. Hall of Fame, the Plate Forge, mirrors: unchanged.
6. FPS on the bench row is the same as before (nothing was added).
**Tested:** Edit screenshots only (bench row, bench upright close-up, Beach gym, starter mirror wall, brick, concrete, wood). No Play (batch rule).
