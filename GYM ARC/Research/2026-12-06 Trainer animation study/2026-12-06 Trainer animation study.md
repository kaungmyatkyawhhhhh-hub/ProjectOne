---
tags: [gymarc, research, animation, trainers]
created: 2026-12-06
---
# Trainer animation study (6 Dec)

Owner, 6 Dec: "also trainers animations still suck so rework all trainers animation" and "i think taking references from other game animations and real life animations would be alot good".

## What we had (found in Studio)
- `TrainerFollowClient`: walk / run / idle = Roblox's **stock 2017 R15** clips (the limp default set); the big moments = the stock **Cheer / Wave / Point** emotes. On top, per-trainer stances drawn on the joints: crossed arms, hands on hips, clipboard, Duke's chalk clap + neck crack, Volta's jabs, The Shadow watching, Atlas's flex.
- Problems: the stances are frozen arms with a sine breath (no weight shift in the legs, no overlap); every change snaps (no anticipation, no overshoot); the clap and fist pump are plain sine waves; the stock emotes look like 2017 Roblox; while you lift, the trainer just stands.
- Trainers screen (`TrainerTile` big tile, `TrainerPortrait`): a **still** 3D bust in the "Relaxed" pose. No motion at all.

## References
### Top gym game: Gym League (YouTube gameplay, `gymleague_*.jpg`)
- The trainer (Tung Tung, the bat) follows beside you in a heavy wide stance and barely moves; its store shows the trainer full-size on a wooden stage, also still.
- **Takeaway:** the top game sets a low bar. Personality and a reaction to YOUR lift are where we can clearly beat it.

### Real coaches (powerlifting hype session, `real_spotters_squat_burst.jpg`, 0.5 s per frame)
| Phase | What the coach / spotter does | Time |
|---|---|---|
| Lifter unracks + walks out | spotters step in, **hands open, palms up, elbows ~90°**, a hand-width under the bar | 0-2.5 s |
| Lifter braces | spotters still, knees soft, eyes on the bar | 2.5-6 s |
| Descent | spotters **sink with the lifter** (knees bend, hands follow the bar down) | ~1.5 s |
| Ascent / grind | spotters rise with him, hands hovering, lean in | ~1.5 s |
| Rerack | hands guide the bar in, then **one sharp clap** / slap on the back | after |
- Watching between sets (sheet): **hands on hips or arms crossed, weight on one leg**, head always on the lifter, a slow nod. Hype = one big clap with the hands thrown wide first, a point at the lifter, a fist pump.

### Animation craft (web: idle-animation guides, see Sources)
- An idle is layers: **breath** (chest and shoulders, the head floating a beat later), a **slow weight shift** foot to foot (4-8 s), and a **fidget every few seconds** (2-4 variants, random timing) so the loop never shows.
- Each character breathes at **its own rate** (a crowd never moves in sync).
- Every gesture: **anticipation** (a small move the other way), a fast action, **overshoot**, then settle. Secondary motion lags the main move (head after the chest, forearm after the upper arm).

## Plan (built to this)
| Moment | Motion | Length |
|---|---|---|
| Standing (each style) | breath 3.2-4.2 s per trainer (own rate), weight shift 6-8 s through hips + knees + counter-tilt, head floats after the chest, own fidget every 5-9 s (crossed: re-fold + shoulder roll; hips: look round + neck stretch; clipboard: page flip + nod; watch: glance away and back) | loop |
| You lift (each rep) | **spotter**: palms up, elbows 90°, knees soft, leaning in, **sinking with your rep depth** (your lift's own depth curve) | the rep |
| Between your reps | watching stance with a nod each rep | - |
| Clap (cheers, records) | hands thrown wide (anticipation 0.12 s) -> slap (0.06 s) -> rebound, 2 claps, a little bounce | 0.9 s |
| Fist pump | small crouch -> fist up past the top (overshoot) -> 2 pumps -> settle | 0.9 s |
| Cheer (set done, spurt, max out) | crouch, then both arms up in a V with a hop, back down | 1.3 s |
| Point (his level up) | lean, arm out at you, a double tap | 1.0 s |
| Wave (equip) | arm up, forearm waves with the elbow lagging | 1.4 s |
| Walk / run | Roblox's Bold pack (the NPC set in `Shared.AnimIds`) instead of the 2017 stock | - |
| Trainers screen | the big trainer is **live**: his own idle + fidgets in the tile | loop |

## Sources
- [Idle Animation for Games: Designing Character Presence at Rest (MoCap Online)](https://mocaponline.com/blogs/mocap-news/idle-animation-game-dev-guide)
- [Idle Animation: Tips to Animate Your Characters (GarageFarm)](https://garagefarm.net/blog/idle-animation-tips-to-animate-your-characters)
- [AnimSchool blog: idle loop](https://blog.animschool.edu/tag/idle-loop)
- [The deceptively complex art of just standing around (GamesRadar)](https://www.gamesradar.com/deceptively-complex-art-doing-nothing-standing-around)
- Videos: YouTube fumjPREwxZE, uWxqmCnZhlc (Gym League trainers), BNJBRXmnmxU (powerlifting hype session with spotters).

## Checked (6 Dec, Studio Play, fresh player)
- In the world, MoneyCoach (clipboard style) was sampled every 0.5 s for 8 s:
  - root roll ±2.2° and hip slide ±0.10 studs, swinging on a ~6 s cycle;
  - the free knee bends to −14° and swaps legs with the shift;
  - waist ±3° and the arm breathing ±1.3° on top.
  - Matches the plan (weight shift 6-8 s, breathing on top). No console errors from the trainer scripts.
- Not yet seen in Play: the spot on your reps (the fresh test player never got onto the deadlift in the 5-min slot), the gestures, and the live Trainers-screen tile. Those were checked only by a 900-frame Edit run on an R15 clone (every style and gesture, no errors, no frame snaps apart from the 29°/frame fist-pump punch).

## Checked, round 2 (6 Dec, owner: "do all of them and play run at the end")
Play run (fresh player, ~4 min) plus Edit checks:
- **Spot on the overhead press:** at rest he holds palms up, elbows ~90° and knees soft. Each rep his hips sink 0.77 studs with the bar (about 0.4 s down, 0.3 s up), then settle back. Screenshot: `play_trainer_spotting_ohp.jpg`. Side by side with the real spotters and Gym League: `compare_reference_vs_ours.jpg`.
- **Rep clap / record cheer:** the error at TrainerFollowClient line 560 is gone. The four clap/pump calls ran before the `TrainerMotion` require, so the require moved to the top of the script. No console errors in the second run.
- **Crunch bench:** the trainer held his deepest spot crouch, because curl, crunch and other "contract" lifts rest at full depth. MachineClient now feeds the spot only on press, squat and hinge lifts (real spotters don't spot curls). On other lifts he watches and nods.
- **Clap during a spot:** the hip flipped between the spot's legs and the gesture's every frame (14 -> 35 -> 9 -> 46°). Now the spot owns the legs and hip drop, and the gesture keeps the arms and chest. In an Edit run of 240 frames the biggest hip change per frame is 0.75°.
- **Walk / run:** the Bold run clip plays at 0.82-0.91x while he moves at 16-18 studs/s (the speed follows his velocity). Not checked frame by frame for foot slide.
- **Trainers screen live tile:** the screen stays hidden for a brand-new player, so it was tested in Edit with a stand-in R15 model. It renders in a WorldModel and the joints move (breathing, shoulder 40 -> 42° in 1.5 s). Screenshot: `edit_live_portrait_tile.jpg`. Not yet seen with a real trainer in Play.

## Checked, round 3 (6 Dec, owner: "check the trainers screen tile and walk foot slide in play")
- **Walk foot slide: found and fixed.**
  - In Play, the trainer's planted foot slid 12.1 studs/s (median; 9.6 on the slowest quarter of frames) while he moved at 16.5 studs/s. The player's own feet, measured the same way, gave 8.2 / 3.7, which is about this method's noise floor at Studio's low frame rate.
  - **Cause:** Edit gait measurement on a stock R15 rig (stride = the foot's back-and-forth range against the root; ground per cycle ≈ 2 × stride). Both Bold clips are 0.65 s long. Walk stride 1.60 studs (about 5 studs/s at speed 1), run 1.85. The stock walk's stride is 3.33 (about 10 studs/s). So the paces tuned for the stock clips (WALK_PACE 14, RUN_PACE 16) played the Bold legs at half the speed they need.
  - **Fix:** WALK_PACE 7, RUN_PACE 9, RUN_FROM 14 (was 19). Beside a walking player (16 studs/s) he now jogs with the run at 1.5-1.7x; the walk would need 2.3x and look frantic. Edit simulation: planted-foot slide 10-14 -> 5-8 studs/s.
  - **Play re-check:** median 9.5, slowest quarter 4.3 (was 12.1 / 9.6), close to the player's own 8.2 / 3.7.
- **Trainers screen tile: still not seen in Play.** The window is locked behind the story for a new player (console: `Locked_Tap_Trainers`). It opens after beating Benny and visiting the agency; setting Growth Spurt 1 with the admin tool didn't unlock it. The Edit test (live bust, joints moving) stands.
  - To see it in Play, use a test save past the agency step, or the owner's account in a normal session.
