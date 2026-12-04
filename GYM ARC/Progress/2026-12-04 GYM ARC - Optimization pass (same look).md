---
date: 2026-12-04
tags: [gymarc, performance, fps, optimization]
---
# GYM ARC: optimization pass 3 (same look), 4 Dec

Goal (owner): "optimize the game so that the player doesnt lag in ping or fps... we are optimizing, not degrading quality".
Rule kept: only waste removed. No lighting, shadow, material, particle, animation, UI motion, sound or draw-distance change.
Studio: GYM ARC (place 80031260599632), Edit + Play (Server + Client). Nothing published, nothing committed, place **not saved** (the edits sit in the open Studio and go out with the next save / publish).

Earlier passes (27 Oct - 30 Nov: NpcCulling, WorldLod, LightArea, LowEnd, MuscleRig throttling, MegaLift, BossIdle, MachineSigns, BlobShadow, shadow pass) were already in place and were not redone or undone. Most "always-on" loops in the 4 Dec performance note turned out to be gated already (off-screen, distance, 5-10 Hz).

## How it was measured
- Play solo (1 player), 25 s per spot, main gym (spawn, 4.4, 4, -22) and Christmas yard (15, 4, -125).
- **Client script cost:** `ScriptProfilerService` (ClientStart, 1000 Hz sampling), per script and per function, in ms of Lua per second. Studio plugins (TagEditor, Assistant "Loader") are left out of the totals.
- Frame time (RenderStepped dt), Stats.PerformanceStats CPU / GPU, DataReceive / DataSendKbps, remote events received per second (OnClientEvent hooks), attribute changes per second (AttributeChanged hooks), instance / part counts, memory.
- **Server:** `ScriptProfilerService` ServerStart, Stats.HeartbeatTimeMs, server attribute changes.
- Studio's PC runs at the 60 FPS cap, so avg frame time can't move; the script ms/s is the number that matters for phones (a phone CPU is about 3-5x slower, so 1 ms/s on this PC is roughly 0.05-0.1 ms per phone frame). Run-to-run noise on totals is about +-15% (NPCs, events, offers change what runs), so the per-script numbers are the real comparison.

## Before / after
| Measure | Before (gym) | After (gym) | Before (yard) | After (yard) |
|---|---|---|---|---|
| Frame time avg / p90 (PC, 60 cap) | 16.79 / 18.29 ms | 16.85 / 18.74 ms | 16.78 / 18.32 ms | 16.78 / 18.32 ms |
| Client CPU (PerformanceStats) | 16.7 ms | 16.6 ms | 16.3 ms | 16.2 ms |
| Client GPU | 6.6 ms | 7.1 ms | 6.3 ms | 6.2 ms |
| Game-script Lua, total | 120 ms/s | 128 ms/s (noise: a posing round ran) | 126 ms/s | 123 ms/s |
| ShakeClient (gym cat) | 4.8 ms/s | **0.8** | n/a | **0.4** |
| CoachDialog.BottomClear | 1.3 ms/s | **0.06** | 1.5 | **0.08** |
| TourClient | 1.7-2.0 ms/s | **1.0** | 1.6 | **0.4** |
| MegaLiftClient statue turn (yard) | 11.6 ms/s | **9.4** (BulkMoveTo 8.2 of it is the engine moving the parts) | | |
| TalentClient phoneSpot (per frame) | ~1.0 ms/s | 0 off a machine without Iron Lungs | | |
| PlateClient | 3.2-3.7 ms/s | 3.7-4.0 (no gain: FAR = 320 studs covers 115 of 163 machines) | | |
| Data receive / send (solo) | 0.00 / 0.42 KB/s | 0.00 / 0.43 KB/s | 0.00 / 0.46 | 0.00 / 0.44 |
| Remote events received | 0.04-0.13 /s | 0.00-0.12 /s | | |
| Attribute changes seen on client | 1.2-3.6 /s | 1.7-2.8 /s | | |
| Server HeartbeatTimeMs / game Lua | 0.29 ms / ~5 ms/s | (unchanged, not touched) | | |
| Instances / Workspace parts / memory | 145,288 / 21,285 / 4.47 GB (Studio) | 146,469 / 21,709 / 4.57 GB (streaming: more of the map loaded after walking) | | |

Saved in the gym: about **5.5 ms of Lua per second** (ShakeClient 4, CoachDialog 1.2, TourClient 0.7-1, TalentClient ~1 off-machine), in the yard about **2-3 ms/s more** (statue). That is roughly 4-6% of all game script time on this PC; small, because the earlier passes already took the big pieces.

## Changes (each one small, compiled with loadstring, saved with UpdateSourceAsync; backups in `ServerStorage.PerfPass_Before4Dec`)
| Script | What | Why it's invisible |
|---|---|---|
| `StarterPlayerScripts.ShakeClient` (Heartbeat, line ~94) | Plates the gym cat's tail wag + head look now run only while the cat is on screen (with a 6-stud margin round it; beside / behind the camera only if within 6 studs). Was every frame within 60 studs, including PivotTo of the head group. | The pose comes from `os.clock()`, not from the previous frame, so the cat is in exactly the right pose the frame it comes on screen. Nothing changes while it is visible. |
| `StarterPlayerScripts.MegaLiftClient` (statue turn, line ~234) | The FROST TITAN statue's turn uses `Workspace:BulkMoveTo` on its 18 anchored pieces (offsets from the pivot, refreshed every 2 s and when a part is added / removed) instead of `PivotTo` on all 75 parts. Same angle, same rate, same "only when seen" rule. Falls back to PivotTo if the statue has no PrimaryPart. | Checked in Play: 15.2 deg per second (expected 15), every one of the 75 parts 0.0000 studs off its place relative to the pivot. The 58 jointed parts follow their anchored root as before. |
| `StarterPlayerScripts.PlateClient` (step) | A machine with no Plates folder, or whose PlateRest is past FAR (320 studs), skips `wanted()` (its plate list). | Those machines got key = nil before too (no plates drawn); the result is the same. Little gain today because FAR is large. |
| `StarterPlayerScripts.TalentClient` (update, every Heartbeat) | Off a machine, the talent bar's phone spot (`phoneSpot`: a require + a recursive search for the jump button) is worked out only when the bar can show (a talent held, nothing covering, IRON LUNGS held). | The bar is invisible in every other case (`bar.Visible` is set later in the same update); the frame it becomes visible its spot is worked out first. |
| `StarterPlayerScripts.TourClient` (tour picker, every 0.4 s) | The Quests screen's GetDescendants search for a waiting CLAIM runs only while that screen is open. | Its result was only used when the screen is open (the tour can't start on a closed screen). |
| `ReplicatedStorage.Shared.UI.CoachDialog` (BottomClear, every frame) | The stamina group is found once and searched again only once it leaves the PlayerGui (respawn) or is renamed. Was a recursive `FindFirstChild("StaminaGroup", true)` of the whole PlayerGui each frame. | Same instance, same numbers. |

## What I checked
- Console in Play after the patches: no errors or warnings from the touched scripts (only the old "No ShakeMachine" / "Missing PosePrompt" warnings).
- All 6 scripts compile (loadstring) and carry a "(4 Dec, fps pass 3)" comment.
- Statue turn speed and rigidity (above). Cat: on-screen test checked against the live camera.
- 4 fixed camera spots, before and after, same clock (13.5) and outdoor fill, FOV 70: `Art/perf_4dec/`
  - ![[Art/perf_4dec/compare_1_main_gym.jpg]] main gym: identical (the top-right card is the live event of the moment).
  - ![[Art/perf_4dec/compare_2_xmas_yard.jpg]] Christmas yard: identical world; the statue sits at another angle because it turns; an offer card happened to show.
  - ![[Art/perf_4dec/compare_3_machine_lifter.jpg]] ProGym bench: same machine and plates; Kira (server NPC) had walked to another station in the after run.
  - ![[Art/perf_4dec/compare_4_hud.jpg]] HUD: identical. The small white disc on the floor in the after shot is a `LoosePlate` (RetentionService's random re-rack plates), not from this pass.
  - Singles: `before_1_main_gym.jpg` ... `before_4_hud.jpg`, `after_1_main_gym.jpg` ... `after_4_hud.jpg`.

## What I didn't touch, and why
- **MuscleRig (12-18 ms/s, the biggest script):** already throttled (off-screen 5 Hz, far 15 Hz, stage meshes 10 Hz). Its cost is spread over many small calls (LimbStages / BodyStages updates for bodies on screen): real, visible work. No safe single cut.
- **BossIdleClient, TrainerFollowClient, BlobShadowClient, MachineSignsClient, NpcLookClient, TrainerAura:** already gated by screen / distance / rate in the earlier passes; what's left is animation you can see.
- **CourtClient:** the court is NOT disabled (`Config/Court.Enabled = true`); its loops are 1.4-1.7 ms/s and skipping `onChanges` while far away would replay old score changes as a fist pump when you walk up. Left as is. (The 4 Dec note's "court is hidden" is out of date.)
- **15 Christmas SurfaceGuis with no MaxDistance:** 6 are 0.7-stud signpost labels, the rest are big banners and arch signs (2.2-3.8 studs). Any MaxDistance that saves work would make text visibly pop off; one far enough to be invisible (about 560 studs for the labels) saves nothing. StarterGym is Persistent, so streaming never removes them. Left as is.
- **UIBus.CoverOpen (1.9-2.5 ms/s across callers):** a per-frame cache could be one frame stale when a window opens; not exact, so not done.
- **TalentClient's other per-frame UI writes (~5 ms/s):** chips, edges and the REP ring can show without the bar; no exact gate without restructuring.
- **CastShadow / CanTouch / CanQuery on decor:** CanQuery off would let the camera pass through walls (the camera popper raycasts them); shadow changes are visible. Not touched. No stray unanchored parts (1 awake assembly: the player).
- **Network / server:** solo, the client receives ~0 KB/s, under 0.15 remote events/s and 1-4 attribute changes/s (machine Reps from NPC lifters, the coach's Flexing flag); the server's Heartbeat is 0.29 ms and its game Lua ~5 ms/s. No redundant sets or chatty remotes found to cut. A 12-player server was not tested.
- Player and traffic car models, graphics settings, streaming radius, lighting: untouched (owner rules).

## Risks
- BulkMoveTo skips the per-part CFrame of the 57 non-anchored statue parts (they follow their anchored root through the joints). If someone later unjoints or un-anchors statue parts, a free part would stop turning; the 2-second refresh picks up re-anchored parts, and a statue with no PrimaryPart falls back to PivotTo.
- The cat now freezes while off screen: anything that reads the cat's head / tail CFrame while it's off screen (nothing does today) would see a stale pose.
- CoachDialog keeps the first StaminaGroup it finds; if a second StaminaGroup is ever added to the PlayerGui, the old one stays in use until it leaves.
- Gains are modest on PC; the phone effect (86% of players, P10 44 FPS) should show as a small drop in "Scripts" in Creator Hub > Performance after the next publish. Compare P10 phone FPS a week after.

## Next (if more FPS is needed)
The remaining big costs are visible work: MuscleRig body stages, the statue's 75-part turn, trainer / boss idles, and rendering (1,113 draw batches, 2.7 M indices, 3,700 shadow casters in the gym view). Further gains need a look-preserving rebuild (e.g. merging the statue into fewer meshes, fewer stage-mesh parts per body), not more throttling.
