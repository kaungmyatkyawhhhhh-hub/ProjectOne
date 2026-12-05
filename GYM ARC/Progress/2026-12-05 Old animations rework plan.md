---
tags: [gymarc, animation, plan]
created: 2026-12-05
---
# Old animations rework plan (5 Dec)

Owner, 5 Dec: "i think all the old animations (not like the trainer animations cuz theyre new) should be reworked completely".

## What the game plays (found in Studio, 5 Dec)
Two kinds:
- **Animation assets** (Roblox ids, played with LoadAnimation): only Roblox's **stock default R15** set (idle 507766388, walk 507777826 / 913402848, run 913376220, jump, fall, cheer 507770677, wave, point, dance). 22 NPC `Animate` scripts (594 Animation objects) + 6 scripts pick these ids in code.
- **Code animations** (joint `Transform` every frame, no asset): every lift rep, poses, emotes, spotters, arm wrestling, Coach Dex, boss idle, court, skate, forge.

**Kept (new):** the trainer animations, `TrainerFollowClient` (4 Dec, body types + animations). Not touched, ids included.

## Ranked by how often a player sees it
| # | Animation | Where | Kind | What's wrong |
|---|---|---|---|---|
| 1 | **Lift reps, all ~45 machines** (bench, squat, deadlift, curls, pull-up...) | `MachineClient` POSE_ANIMS + `repDepth` + `animate` | code | One flat ease curve for every lift: no wind-up, no drive, no lockout "pop", no breath. Head frozen. Low-stamina shake is a 45 Hz buzz (reads as a glitch on a phone). Every rep looks the same from rep 1 to rep 1000. |
| 2 | **Player idle / walk / run** (default avatars) | Roblox default `Animate` | asset | Roblox's stock 2017 set: limp, no gym attitude. Players with their own packs keep them. |
| 3 | **Gym-goer NPCs idle / walk** (whole gym) | `GymGoerService` ANIM | asset | Same stock idle / walk on every crowd member. |
| 4 | **Story NPCs, Dex, shop clerk, Benny... base idle / walk** | 22 NPC `Animate` scripts, `StoryClient`, `IntroCutscene`, `RunwayClient`, `CourtService` | asset | Stock idle / walk / run, so the cast moves like default dummies. |
| 5 | Spotter "hype" (clap, point, fist pump) and "hands" | `SpotClient` | code | Old 8 Oct poses. |
| 6 | Bodybuilding poses + emotes (high five, wave, shake chug) | `PoseController`, `EmoteClient`, PoseData | code | Old poses, snap in / out. |
| 7 | Arm wrestling | `ArmWrestleClient` | code | 9 Oct; reworked camera/text 5 Dec, motion is old. |
| 8 | Coach Dex lean + clerk | `CoachDexClient` | code | 14 Oct; already has breathing / look / nod. |
| 9 | Boss heavy idle | `BossIdleClient` | code | 29 Nov, newish (added on top of stock idle). |
| 10 | Court, skate, forge hammer | `CourtClient` (prompt 71 rework), `SkateClient`, `PlateForgeClient` | code | Court was reworked in prompt 71; skate / forge are rare. |

## How (simple)
- **Asset animations, one place:** a new module `ReplicatedStorage.Shared.AnimIds` with one new set (Roblox's own free **Superhero** pack: strong chest-out idle, confident walk, run, jump, fall; it loads in any game, no upload, no Robux). Every script that picked a stock id reads it from there. Default-avatar players get it too; players who wear their own pack keep theirs.
- **Lift reps, one place:** `MachineClient`'s rep curve (`repDepth`) and `animate()` drive all ~45 lifts, so the rework is there: a wind-up dip, an explosive drive that slows at the sticking point on heavy tiers, a small lockout settle, the head driving back on the press and tucking on the way down, breathing between reps, and a slow readable strain tremble instead of the 45 Hz buzz. The per-machine IK stays (the bar must stay in the hands).
- `generate_animation` was not used for lifts: lifts are IK on each machine's bar, an asset can't follow the bar; and a generated clip needs an asset upload to play in a live game.
- Then 5-10 in order as time allows. Each one checked in Play from the player camera (`video_capture`).

## Done (5 Dec, Edit only, compiled; Play test waits for the main session's batch pass)
- #1 lifts, #2-4 walk / idle / run (Bold via `Shared.AnimIds` (Superhero run bowed the head) + `AnimSwapService`), #5 spotter hype, #6 emotes + poses, #7 arm wrestling.
- Left: #8 Coach Dex, #9 boss idle, #10 court / skate / forge (newer or rare; see Decisions).
- Test steps: [[2026-12-05 Worker log]] "Old animations rework".
