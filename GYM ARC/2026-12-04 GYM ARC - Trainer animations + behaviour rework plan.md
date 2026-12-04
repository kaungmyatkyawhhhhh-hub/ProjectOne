---
date: 2026-12-04
tags: [gymarc, trainers, plan]
status: plan
---
# GYM ARC - Trainer animations + behaviour rework plan (4 Dec)

Owner: "we should really rework the entirety of trainer animations and behaviors". Simple over complex.
Read-only review of the live place (80031260599632) plus a short Play test (Coach Rex + Atlas@3 following).
Back to [[GYM ARC - Personal Trainers]].

## 1. What exists today

**TrainerFollowClient** (StarterPlayerScripts, 995 lines). One client script draws every trainer.
- Clones `ReplicatedStorage.TrainerModels[id]` into `Workspace.LocalTrainers` (`makeTrainer`, L149-231). Anchored, no collisions, moved by `PivotTo`. Humanoid state machine off (L184).
- Bigger per stage (+3% a stage), stage Highlight, PointLight, stage tag billboard (L187-221).
- **Animations** (L52): Roblox default R15 only. Idle `507766388`, Walk `913402848`, Run `913376220`. Picked from his measured speed: idle under 0.5 studs/s, walk under 12 (`RUN_FROM`), run above (L53, L625-631). Playback rate = speed / (8 or 16 x his size) (L54).
- **Following** (`targetOf` L542-563): a spot 3 studs behind (`FollowBehind`) and 2.6 to the side (`FollowSide`). Slot 1 right, 2 left, 3-4 a row back. Big evolved trainers step back by their extra width.
- **Moving** (`step` L580-632): straight line to the spot. Walk speed 15, catch-up 26 when more than 10 studs away. One chest-height ray per step (`blocked` L106-111). Blocked = he waits. Stuck 2.5 s or more than 45 studs away = instant pop to the spot (L586-591). Feet from a down ray (`floorAt` L88-91, 4 up / 14 down).
- **Update rate**: yours 30 Hz, others 15 Hz, eased between steps (L61, L877-890). Others past 40 studs jump, past 60 studs freeze (`FarAnimation`), past 90 not drawn.
- **On a machine** (`machineSpot` L506-539): scores the machine's Hype_5..Hype_1 spots, then a ring round the lifter, by "how far behind the lifter". Re-picked every 1 s (L546). Faces the lifter.
- **Hand-made poses on the joints** (Stepped, L803-818). They overwrite `Motor6D.Transform` over the idle track:
  - `coachIdle` (L710-801): breathing, weight shift, and a stance per `Config/Trainers.idle`: crossed, hips, clipboard, chalk (Duke: clap + neck crack every 9 s), boxer (Volta jabs + bounce), watch (Shadow turns head to you), flex (front double biceps every 8 s).
  - `clap` (L635-648) and `fistPump` (L699-707).
- **Cheers** (`onRep` L436-459): every 3 reps (`CheerEvery`) a clap or fist pump, taking turns. Every 10 reps a clap + "Great set!". 35% chance of a line, at most one bubble per 10 s. PR = clap + "New record!" (L478-490).
- **Equip**: says his line in a bubble (`sayLine` L273-286). No movement.
- **Fade**: a RenderStepped loop fades your own trainer to 0.75 with SafeFade (L956-995), and hides him in the tutorial and 1v1 court.

**TrainerCameraFade** (StarterPlayerScripts, 95 lines): a SECOND fade loop, 8 times a second, fades your trainer to 0.9 when he is near the camera or on the camera-to-you line. It writes `LocalTransparencyModifier` on every part directly (L12-27), no SafeFade.

**TrainerService** (Server, `buildTemplates` L921-1023): builds the 23 templates with `NpcService.Build {animated = true}`. Height and widths, outfits, gear, marble, `MuscleG` with the new body type (L997). Each template carries a dead `Animate` LocalScript (it never runs in `LocalTrainers`).

**Config/Trainers** (L996-1012 follow values; L1038-1060 Builds / BuildOf). Body types by list order: Sam Arms, Nia Lean, Lou Back, Rex Legs, Duke Shoulders, Volta Classic, Shadow Arms, Atlas Chest, then the next ones take turns (Arms, Chest, Back, Legs, Shoulders, Classic). Each trainer also has a `pose` (MostMuscular, SideChest...) that the follower never uses.

**MuscleClient** (L298-307): trainers are kind "trainer": muscles like an NPC, no LOD. **TrainerClient** L2040-2056: on level up, a 0.9 s gold Highlight on him. Nothing else.

**Measured in Play** (Rex 68 parts, Atlas@3 67 parts + muscle meshes, each with a dead Animate script):
- Player walks at 16. The trainers drop to 8 studs behind and play the **RUN** cycle the whole time.
- When the player stops or turns, the trainers flick Idle > Walk > Idle for 1-2 s (they walk round the player to the new side spot).

## 2. Problems, ranked

1. **Always running.** The player walks at 16, `RUN_FROM` is 12. So a trainer runs whenever you walk. Looks frantic.
2. **Rubber band.** Trainer walk speed 15 is below the player's 16. He falls back, hits 10 studs, jumps to 26 (catch-up), then drops again. Surge-and-lag.
3. **Shuffle on every turn.** The follow spot is tied to your facing. Turn in place and he walks a half circle to stay "behind right". He also moves for any gap over 0.6 studs. Idle/Walk flicker.
4. **Two fade systems fight.** TrainerFollowClient fades to 0.75 with SafeFade. TrainerCameraFade fades to 0.9 without SafeFade, so the inner skin layers get 0.9 too. That is the exact "clothes vanish" problem from 27 Oct (moderation risk). They also overwrite each other: the tutorial hide can blink back on for up to 2 s.
5. **No reactions to the big moments.** Nothing on a Growth Spurt, MAX OUT (win or fail), level up (only a glow), evolve or equip (a bubble only). The trainer feels like decoration.
6. **Same idle for many.** 9 of 23 trainers use "flex", and `strike` hard-codes `FrontDoubleBiceps` (L772, L776). The new body types (Arms/Chest/Back/Legs/Shoulders/Lean) change nothing in how he moves or poses.
7. **Robotic cheers.** A clap or fist pump every 3 reps, exactly, forever. Hand-drawn joint angles only.
8. **Snap turns and pops.** He faces his new direction almost at once (lerp at rate 20). A pop (stuck 2.5 s or 45 studs) is an instant jump with no effect. He also pops in from nowhere after a respawn or coming back in range.
9. **Walks through low things.** The only wall ray is at chest height, so benches, plates and low machines are walked through. Blocked by anything = stands still 2.5 s, then pops. No side-step.
10. **Machine spot hops.** The spot is re-scored every second using the lifter's own facing, which moves with the lift animation. He can step between two hype spots mid set.
11. **Per-frame waste.** Every frame per trainer: `FindFirstChild` for Head, StageTag, UpperTorso, StageLight (L896-905). Up to 3 raycasts per step. Box queries for the machine spot every second. The dead Animate script and its ~27 Animation objects are cloned with every trainer.

## 3. TOP 10 simple fixes

Each one is small and on its own. Order = do them in this order.

### 1. Walk when you walk (no more running)
- `TrainerFollowClient` L53: `RUN_FROM` 12 -> **19**. L54: `WALK_PACE` 8 -> **14** (today the walk plays at 2x at 16 studs/s and looks like a jog; Roblox's own Animate plays it near speed 1 at 16. Tune 12-16 by eye so the feet don't skate).
- Result: he walks next to a walking player and only runs when the player sprints or he catches up.

### 2. Match the player's speed (no rubber band)
- `step` L597: replace the speed line with
  `local lead = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude`
  `local speed = math.clamp(lead + (distance - 1) * 4, Trainers.WalkSpeed, Trainers.CatchUpSpeed)`
- `Config/Trainers`: `WalkSpeed` 15 -> **10** (his own pace when you stand still), `CatchUpSpeed` 26 -> **30**.
- Result: he moves as fast as you plus a little for the gap. Steady distance, no surges.

### 3. Stand still when you stand still
- `step` L596: add a "settled" rule. If he arrived (gap under 0.6), set `state.settled = true`. While settled, only move again when the gap is over **2.5** studs:
  `local arrive = if state.settled then 2.5 else 0.6`, then `if distance > arrive then state.settled = false ... else state.settled = true end`.
- `targetOf` L558-562: when your flat speed is under 1, keep his last follow spot (`state.restSpot`) instead of rebuilding it from your facing. Clear it when you move.
- Result: no half-circle shuffle when you turn, no idle/walk flicker.

### 4. Turn smoothly
- `apply` L571-578: ease the turn slower than the move. Use `current.Rotation:Lerp(goal.Rotation, 1 - math.exp(-dt * 8))` for the rotation and keep the position ease (rate 20). Pass `dt` into `apply`.
- Result: he turns in about a quarter second, like a person, not a snap.

### 5. One fade system, safe for clothes
- Delete the RenderStepped fade block in `TrainerFollowClient` (L944-995). Keep only the tutorial / court check: set `model:SetAttribute("HideOwn", true/false)` twice a second.
- `TrainerCameraFade.setFade` L12-27: use `SafeFade.Value(part, amount)` instead of `amount`. If the model has `HideOwn`, fade to 1 and skip the camera checks.
- Result: one owner of `LocalTransparencyModifier`. No inner skin drawn over clothes. No blinking in the tutorial.

### 6. React to the big moments (Roblox default emotes, already in the game's Animate sets)
- `ANIM` L52: add `Cheer = "rbxassetid://507770677"`, `Wave = "rbxassetid://507770239"`, `Point = "rbxassetid://507770453"`. In `loadTracks` give them `Priority = Action`, `Looped = false`.
- New `emote(state, name)`: plays the track once and sets `state.emoteUntil = now + track.Length`. In the Stepped loop (L807-814) skip `coachIdle` / `clap` / `fistPump` while `now < state.emoteUntil`, so the hand-drawn joints don't fight the emote.
- Hooks (your own trainers only):
  - **Growth Spurt**: `ClientData.Changed`, `path[1] == "growthSpurts"` -> Cheer + bubble "YOU GREW!" (forced).
  - **MAX OUT**: `localPlayer:GetAttributeChangedSignal("MaxOutResult")`. Starts with "ok" -> Cheer + "WHAT A LIFT!". "fail" -> fistPump + "Next time!".
  - **Equip**: Wave with his line (`sayLine` L273).
  - **Level up**: Point at you + the existing glow (`TrainerClient` L2046, or listen in the follow script for the same event).
- Result: the trainer celebrates with you. Four hooks, three default animations.

### 7. Body type = his own pose and stance
- `strike` calls L772 / L776: use `Trainers.ById[state.id].pose` when PoseData has it. Fallback by body type (new `BUILD_POSE` table in TrainerFollowClient): Arms `FrontDoubleBiceps`, Chest `SideChest`, Back `FrontLatSpread`, Legs `AbsAndThigh`, Shoulders `MostMuscular`, Lean `AbsAndThigh`, Classic `FrontDoubleBiceps`. ("Guard" and "Crossed" are not in PoseData: they use the fallback.)
- `FLEX_EVERY` 8 -> random 8-14 s per trainer (`state.flexEvery = rng:NextNumber(8, 14)` in `makeTrainer`), so two flexers never pose in sync.
- Small walk flavour, one value per body type: Legs / Shoulders / Back walk anim speed x0.9 (heavy), Lean x1.1 (light). Multiply the rate in `step` L628.
- Result: Atlas, Goliath and Heracles stop doing the same double biceps at the same moment, and the body types show in how they stand.

### 8. Cheers with rhythm, not a metronome
- `Config/Trainers.CheerEvery` 3 -> **5**, and in `onRep` L449 add a random skip (`rng:NextNumber() < 0.7`).
- Set done (L443-446): play **Cheer** (fix 6) instead of the hand clap. Keep the hand clap for PRs.
- Between cheers, a small nod: on each rep, `Neck.Transform = Angles(rad(-8), 0, 0)` for 0.25 s (inside coachIdle, a `state.nodUntil`).
- Result: alive but calm. One big moment per set, small nods in between.

### 9. Smarter blocked / pop
- `step` L601: before waiting, try two side-steps (the move turned 45 degrees left, then right). Take the first one that is not blocked.
- Add a knee-height ray next to the chest ray: `blocked(pos - Vector3.new(0, state.rootHeight - 0.8, 0), ...)`, so he walks round benches instead of through them.
- `Config/Trainers.StuckSeconds` 2.5 -> **1.5**.
- On every pop (L586-591) and every pop-in (L871-874): a short chalk puff at his feet (12 particles, `ParticleEmitter:Emit`), reuse one emitter per trainer.
- Result: no long freezes at walls, no silent teleports.

### 10. Stable machine spot + cheaper loop
- `targetOf` L546: re-pick the spot only when the machine changes, or every **3 s** if the current spot is no longer `clearAt`. In `machineSpot` L514-517 use the machine's pivot direction first (it doesn't move), the lifter's facing only as a fallback.
- `makeTrainer` L153: `local animate = model:FindFirstChild("Animate") if animate then animate:Destroy() end` (dead script, ~27 objects per clone).
- Cache in `state` once (in `makeTrainer`): `head`, `tag`, `torso`, `light`. Replace the four `FindFirstChild` calls a frame (L896-905).
- `step` L582: reuse the last floor height when the target moved under 0.2 studs (one raycast less most frames).
- Result: no spot hopping mid set. Less work every frame for every trainer.

## 4. Not in this plan (on purpose)
- Real pathfinding (PathfindingService). Too heavy for 4 trainers x a full server; fix 9 covers most cases.
- New custom animations. Everything above uses Roblox's default R15 ids already in the game, plus the poses already in `ReplicatedStorage.PoseData`.
- Other players' trainers keep the current 15 Hz / 40 / 60 / 90 stud rules.

## 5. How to check after building
- Walk, sprint, stop, spin in place: walk anim at walk speed, no surge, no shuffle when spinning.
- Camera right behind the trainer: clothes never vanish, no blinking (fix 5).
- Lift a full set on the Flat Bench and a squat rack: one spot all set, nods + one Cheer at 10 reps.
- Growth Spurt and a MAX OUT: Cheer + bubble.
- Two flex trainers side by side: different poses, not in sync.

## Built 4 Dec
All 10 fixes are built in the Studio place (Edit). Not published, not saved to the cloud. Every changed spot has a `(4 Dec rework)` comment.

**What changed, and where**
- **TrainerFollowClient**
  1. `RUN_FROM` 19, `WALK_PACE` 14.
  2. In `step`: speed = your flat speed + (gap - 1) x 4, kept between WalkSpeed and CatchUpSpeed.
  3. `state.settled`: once he arrives, he only moves again past 2.5 studs, and only while you stand still. `targetOf` keeps `state.restSpot` while your flat speed is under 1. It's dropped when you move, get on a machine, or are more than 12 studs away (teleport).
  4. `apply(state, alpha, turn)`: the position eases at rate 20, the turn at rate 8.
  5. The RenderStepped fade block is gone. A 0.5 s loop now sets `hideOwnTrainer` and the model attribute `HideOwn` (tutorial, 1v1 court; it skips the update while the menu is open).
  6. `ANIM` has Cheer / Wave / Point, with `EMOTES` = Action priority, not looped. `play()` never stops an emote. New `emote()`: if he isn't in the Workspace yet it waits (`pendingEmote`, played in `step`). The Stepped hand poses skip while `emoteUntil` runs. Four hooks:
     - Growth Spurt: Cheer + "YOU GREW!" (only when the number goes up).
     - MAX OUT ok: Cheer + "WHAT A LIFT!".
     - MAX OUT fail: fist pump + "Next time!".
     - Level up: Point (`Remotes.Trainers` "LevelUp").
     - Equip: Wave in `sayLine`.
  7. `BODY.pose` / `BODY.gait` tables. `state.build`, `state.gait`, `state.flexEvery` (8-14 s) are set in `makeTrainer`. Flex uses his Config `pose` when PoseData has it, otherwise his body type's pose (Guard / Crossed use the fallback). The walk rate is x gait (Legs / Shoulders / Back 0.9, Lean 1.1).
  8. In `onRep`: cheer every CheerEvery reps, 70% of the time. A 0.25 s neck nod on every rep (in the Stepped loop). A finished set = Cheer emote (the hand clap stays for PRs).
  9. `wayBlocked()`: the chest ray, plus a knee ray at floor + 0.8. A knee hit doesn't count when the floor ahead is at most 1 stud higher (stairs / ramps). If blocked, he tries a 45° side-step left, then right, before he waits. `puff()`: one ParticleEmitter per trainer (`HumanoidRootPart.PuffAt.Puff`), Emit(12), deferred until after the jump on every pop and pop-in (not while he's hidden).
  10. The machine spot is picked when the machine changes and once more 1 s later (the lifter is in place by then). After that, only when his spot is no longer `clearAt`, checked every 3 s. **Changed from the plan:** I kept the lifter's facing for scoring instead of the machine pivot. The 27 Oct owner fix ("trainer in front of the player") chose the lifter's facing on purpose, and the hopping is already fixed because the spot is no longer re-picked mid set. Also: the dead `Animate` script is destroyed in `makeTrainer`; head / StageTag / StageLight are cached in `state` (no FindFirstChild every frame); the floor ray is reused while his spot moves under 0.2 studs.
- **TrainerCameraFade**: now the only fade.
  - Every part goes through `SafeFade.Value`, and the MuscleMeshes skin layer stays at 1.
  - `HideOwn` fades him to 1.
  - Nothing happens while the menu is open. When the menu closes it re-applies, because MenuClient resets every part to 0, skin layers included.
  - The stage glow (Highlight) stays off while he is faded: TrainerFollowClient checks `FadeWasOn` (before, the two scripts fought over it).
- **Config/Trainers**: WalkSpeed 10, CatchUpSpeed 30, StuckSeconds 1.5, CheerEvery 5. No other gameplay numbers changed.

**Checked in Play** (Coach Rex/PumpCoach + AeonCoach@3, TrainersShown 2; no script errors in the output)
- Walking at 16: both trainers play **Walk** (rate 0.7-0.8) at a steady 6-8 studs, with no surge. Run only showed for a moment on a sharp turn.
- Stopping: Idle within 0.5 s, no flicker. Spinning in place (8 x 45°): the trainers moved 0.00 studs.
- Camera next to the trainers: the body is at 0.90 and all 13 inner skin / skin layer parts are at 1.00, so the clothes fade with him and no bare skin shows (screenshot).
- Flat Bench, 2 sets: one spot the whole set (same X/Z for 30 s), a Cheer emote + "Great set!" at each set end, one cheer line in between.
- Fake MAX OUT ok -> Cheer + "WHAT A LIFT!". Fake fail -> "Next time!". Fake Growth Spurt -> Cheer + "YOU GREW!". Fake level up -> Point (507770453) on that trainer. The emote ids load (Cheer is 2.5 s long).
- Player 44 studs away: the trainers popped back beside him and the puff emitters were made.

**Not checked**
- Two flex trainers side by side, by eye (the rhythm is random per trainer, so it should hold).
- The side-step round a bench, by eye.
- The equip Wave (no equip was done in the test).
- A real MAX OUT / real Growth Spurt (both were faked from the client / server).
- A squat rack set.
- The walk pace by eye: WALK_PACE may need 12-16 if the feet skate.
- Side effect of the test: the fake MAX OUT fail showed the TITAN offer card once in that Play session (Studio only).
