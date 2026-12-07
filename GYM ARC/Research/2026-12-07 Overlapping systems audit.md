---
tags: [gymarc, performance, audit]
date: 2026-12-07
---
# Overlapping systems audit (7 Dec 2026)

Owner: "check if theres any systems overlapping like old system and new system overlapping and 2 things doing the same thing because it lags the game and old systems should be removed comepletely to reduce lag."

## How it was checked
- Every script in the place listed (880): class, path, disabled or not, size. Every live script searched for loops (Heartbeat / RenderStepped / BindToRenderStep / `while true`), for who uses what (require, names), and for the old systems the Decisions note says are gone (titles, Progress Mirror, old tags, spotting, AnimSwap).
- Workspace scanned (parts, hidden parts, emitters, lights, guis per top folder), ServerStorage listed, remotes listed.
- Play: frame time and counts measured before and after the removals (numbers below).

## Short answer
- **No two copies of the same big system run at once.** No disabled scripts outside ServerStorage. Remotes are already one set of 8 (no duplicate remotes). Snow is one emitter (BlizzardClient). Leaderboards are one drawer (WorldBoardsClient). LiftFX is one module.
- **The one big lag found was not two systems but one fighting itself:** the machine sign above each machine (MachineSignsClient) was hidden and redrawn every frame while the sign was hidden (menu, window, cutscene, camera close), so the body icon was rebuilt ~30 times a second (~1,600 new UI objects a second). Fixed.
- The overlaps that DID still run were smaller: old head tags built for every player and then hidden by the new nameplate, a dead Progress Mirror window, the old boost-timer row under the new boost tiles, and two light-culling scripts on the same lights.
- Removing dead code gives a small but real gain; it is not where most of the frame time goes (see "Where the lag really is").

## Findings, ranked by lag cost
| # | What | Old vs new / evidence | Lag cost | Verdict | Done |
|---|---|---|---|---|---|
| 1 | MachineSignsClient hide/refill loop | hide step let go of the machine each frame, `fill` rebuilt the BodyFigure next frame | **big**: ~1,600 new objects/s, ~8 ms avg frame | SAFE (fix, not removal) | fixed: same machine + same lock state keeps its drawing |
| 2 | 41 old backup copies in ServerStorage (Nov to 5 Dec: `*_Before29Nov`, `*_Before30Nov`, `*_Before4Dec`, `*_Before5Dec`, `_Backups_12Nov_*`, `Plates_v4_Backup`, `RemodelBackup`, `_Retired`...) | nothing requires or clones them (searched) | memory + load: 11,038 objects | SAFE | deleted |
| 3 | Old head tags: TitleTag (OverheadTitleClient), AlterBadge, LiftRank tag (LiftRankClient) | built for every player, then hidden by the new Nameplate (NameplateClient) | small: 2 extra BillboardGuis per player + their loops | SAFE | build code removed; only TitanTag/RankTag stacking kept |
| 4 | Progress Mirror (MirrorService open/save/wire, MirrorClient) | the mirror was removed earlier; server still wired remotes, client still listened | ~0 | SAFE | removed; only `IntroPotential` (still used by the intro) kept |
| 5 | Old boost-timer chips + "items added" popup (BoostsClient) | replaced by ActiveBoosts tiles; old row ran a 0.5 s loop | small (0.5 s loop + hidden UI) | SAFE | removed |
| 6 | Trainer portrait chips (TrainerFollowClient) | old HudBottom chips, replaced by Trainers panel | small | SAFE | removed |
| 7 | OwnTagClient TitleTag hide | hid a tag that no longer exists | ~0 | SAFE | removed |
| 8 | UIBus cover list "ProgressMirror", TitanPreview old-module comment | dead names | 0 | SAFE | removed |
| 9 | Config.GeneticsX, Config.__BT, Config.StageMeshBackup, Workspace.TrianglePluginDebris, Workspace.TerrainGraph (empty) | unused (searched) | load only | NEEDS CARE then SAFE | held in `Removed_7Dec_Overlap`, Play test clean, deleted |
| 10 | LightAreaClient + GymLightsClient | both switch the same gym lights by distance | small | NEEDS CARE | left (one must absorb the other; needs a lights test) |
| 11 | TitleService.updateTag | server still has tag-building code for TitleTag | ~0 (rarely called) | NEEDS CARE | left (TitleService also gives titles/badges) |
| 12 | MuscleRig.SetMirrorMode mirror branch | Progress Mirror leftover | 0 | NEEDS CARE | left (skin-textures worker's file today) |
| 13 | TalentService/TalentClient "ProgressMirror" focus lookups | dead name | 0 | NEEDS CARE | left (harmless) |
| 14 | 22 NPC `Animate` LocalScripts in Workspace | LocalScripts in Workspace never run | 0 | SAFE but cosmetic | left |

## Where the lag really is
Script time per second in Play (Studio profiler, 10 s, standing in the gym, after the fix). Total game scripts ~287 ms per second of play, spread wide; no single system dominates now:
- SideMenu 27 ms/s (a 30 Hz loop per tile, could be event-driven)
- StandV5Client 17 ms/s (north-star's stand; v6 rebuild is coming)
- MenuClient 13, TrainerFollowClient 12, ActiveBoostsClient 11, PlateClient 10, MuscleRig 10, MachineSignsClient 9 (was the top before the fix)
- PlateClient also rebuilds plates on the 5 Starter machines (~15 new parts/s).
- AeonCoach trainer aura keeps adding attachments/beams/emitters with no removes (possible leak; check).

## Before / after numbers
Same place, same spot, Studio Play (Studio numbers are noisy; trend matters):

| | Before | After |
|---|---|---|
| Avg frame | 31.5 ms (~32 FPS) | 23.2 ms (~43 FPS) |
| p95 frame | 56.7 ms | 40.5 ms |
| Heartbeat | 5.4 ms | 4.2 ms |
| New Workspace objects | ~1,640 / s | ~12 / s |
| Head tags per player | 4 | 2 + Nameplate |
| ServerStorage backup objects | 11,038 | 0 |

Street outside, after: 20.9 ms avg, 34.3 ms p95. Play path (join, Play button, gym, Leg Press reps, Stop, Store open/close, street): 0 game errors. All 715 scripts compile. Saved v3056, not published.

## Left for the owner / founder
- Items 10-14 above (NEEDS CARE).
- Phone-size Play check not done: the Studio MCP cannot fake touch input, so the HUD stays in PC layout. The changes touched no layout code, but a phone check in the device emulator is still owed.
- Next lag wins (not overlaps, so not done here): SideMenu 30 Hz loop, PlateClient rebuilds on Starter machines, AeonCoach aura leak check.

## Follow-up: MegaLiftClient "Infinite yield possible" (v3068 Play)
- Founder saw `Infinite yield possible on Workspace.Gym:WaitForChild("StarterGym")` from MegaLiftClient.
- Cause: not a removal. `Workspace.Gym.StarterGym` is still there (Model, ModelStreamingMode = Persistent, Xmas inside); neither this audit nor any other worker removed or renamed it. With StreamingEnabled the Persistent model can arrive more than 5 s after join, and the wait had no timeout, so Roblox printed the warning.
- Fix (v3069): every wait in that line now has a timeout (Gym 60 s, StarterGym 60 s, Xmas/Yard/LiftRig 30 s); a missing piece ends the script quietly. It was the only no-timeout wait on StarterGym (all other scripts use FindFirstChild). Compiled; not Play-tested (one-line change).

## Follow-up: "AeonCoach (Atlas) aura keeps adding effects" (checked 7 Dec, v3101)
- **No leak.** My first note came from a counter that only saw adds: TrainerAura's Destroy path wasn't caught by the DescendantRemoving filter, so it looked like "adds, no removes".
- Measured in Play, descendants of the trainer model every 5 s:

| Case | Before fix | After fix |
|---|---|---|
| Atlas, gym, idle 85 s | 358 flat | 358 flat |
| Atlas, 6 teleports of 120 studs (in/out of range) | 358 flat | 358 flat |
| Atlas, re-equipped 3x | 374 flat after (adds = removes: 387 attachments, 15 beams, 16 emitters each way) | - |
| Atlas + Blaze (Duke/Volta auras), 4 teleports | 368/372 -> 369/372 | - |
| Atlas, camera wobbling +-1.5 studs at the 30-stud edge, 8 s | +1, no rebuild | - |
| Menu (camera flies its path) | 329 -> 357 -> 329 every ~20 s (aura built when the path passes within 30 studs, destroyed after) | same, every ~30 s, back to 329 |
| workspace.AuraLocal / character | 68 / 440 flat | - |

- The only real churn: the menu camera path rebuilds Atlas's aura (~28 objects) once per pass. Small, and nothing is left behind.
- Hardening added anyway (v3101):
  - TrainerAura.Build: if a build errors halfway, the pieces it already made are destroyed and nil is returned. Before, a failed build would have orphaned them, and TrainerFollowClient would retry every frame.
  - TrainerFollowClient: a failed or skipped build retries after 5 s, not every frame. The aura stays on until 6 studs past AURA_RANGE (30 on, 36 off), so a camera near the edge doesn't rebuild it.
- Suspects ruled out: TrainerStories (Atlas meteor) only runs on a roll reveal; the RollReveal "clouds" run only in the reveal; `ServerStorage.AnimRework_Before6Dec.TrainerFollowClient` is in ServerStorage, so it never runs.
