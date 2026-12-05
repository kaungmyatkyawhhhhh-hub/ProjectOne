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
