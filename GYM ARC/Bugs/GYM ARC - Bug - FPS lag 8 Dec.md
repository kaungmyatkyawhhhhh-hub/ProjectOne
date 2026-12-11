---
date: 2026-12-08
tags: [gymarc, bug, performance, fps, network]
status: fixed in Studio (saved v3236, NOT published)
---
# GYM ARC - Bug - FPS lag 8 Dec (Christmas update)

Back to [[00 GYM ARC Home|GYM ARC Home]] · [[GYM ARC - Bugs index|All bugs]]

- **Owner, 8 Dec:** "we need to reoptimize the game, players are still lagging in fps".
- **Biggest cause (new with the Christmas update):** `ServerScriptService.NpcSantaHats` was stuck in a loop. `fit()` destroys the old hat and puts on a new one, and that removal fired its own `ChildRemoved` watcher, which queued another `fit()` 0.5 s later, forever. Every hatted template (the 8 `StoryBullies`) was rebuilt twice a second: **~176 new instances a second (528 in 3 s)**, each hat a skinned mesh with bones, a SurfaceAppearance, a weld and attachments. All of it replicated to every player: **10-15 KB/s of downloads per player with nobody else in the server**. On a phone, every one of those instances is built, skinned and handed to every DescendantAdded listener.
- **Fix:** the hat being swapped is marked `Refitting` before it is destroyed, and the watcher ignores it. A real re-dress (an accessory added, a hat taken off by another script) still re-fits. Same hats, same fit.

## Measured (Studio Play, solo, same spots, 5 s each)
The Studio PC holds the 60 FPS cap (16.7 ms frame) everywhere, so FPS alone can't show a gain here. The numbers that move are network, client heartbeat time and instance churn. Phones pay those several times over.

| Spot | Net before | Net after | Client heartbeat before | after | Render CPU / GPU before | after |
|---|---|---|---|---|---|---|
| Spawn | 14.6 KB/s | 1.6 | 2.87 ms | 2.68 | 9.35 / 5.18 | 9.68 / 5.62 |
| Starter hall | 8.7 | 1.5 | 3.19 | 2.33 | 9.99 / 5.47 | 9.29 / 4.94 |
| Coach Dex | 10.9 | 0.9-1.4 | 3.05 | 2.46 | 10.00 / 6.07 | 9.42-9.70 / 5.92-6.10 |
| North Star stand | 14.9 | 1.3 | 2.87 | 2.26 | 10.46 / 6.94 | 10.13 / 6.50 |
| Winter yard | 12.3 | 0.7 | 2.80 | 2.24 | 9.97 / 6.10 | 9.69 / 5.96 |
| Street | 12.1 | 1.9 | 2.81 | 2.26 | 9.95 / 6.00 | 9.70 / 5.99 |
| Gem Mine gym | 15.2 | 3.1 | 2.75 | 2.19 | 9.32 / 5.01 | 9.11 / 5.44 |
| Beach gym | 11.3 | 1.5 | 2.79 | 2.38 | 8.84 / 5.95 | 8.82 / 5.50 |

- Server: instances added to ReplicatedStorage 528 / 3 s → **0 / 5 s**; server DataSendKbps 14.0 → **1.2**.
- Client: instances added 176/s → about 5/s (normal VFX).
- Render CPU/GPU moves within noise (±0.5 ms) on this PC, both ways.

## Smaller fixes in the same pass
- **`Shared.UI.Theme` (Theme.Pulse):** a pulsing button only tweens while its whole screen shows (every parent Visible, ScreenGui Enabled). The closed Christmas calendar's 8 ready tiles were tweening every frame (8 × ~42 value changes a second) behind a disabled gui.
- **`LiftViewClear`:** the "decor at the lens" check (10×/s) looked at all ~2,400 small Xmas/Decor parts. It now only looks at the 27 grid cells (16 studs) around the camera; a part farther than 11 studs could never count anyway. Same result.
- **`HatWiggleClient`:** a hat at rest (idle sway under 0.6°) rests once and skips its 3 bone writes per frame; each write re-skins the hat. It wakes on the next step, turn or jump. Same look.

## Ruled out (measured, not the cause)
- Hiding the Xmas decor (2,460 parts), NPCs, Starter Gym props, Pro Gym or Powerlifting gym, all UI, all 206 particles/beams/trails, or all 5 post effects: each within ±0.5 ms of render CPU on this PC.
- GlobalShadows off: −1.3 ms render CPU on PC. Phones already have no world shadows (MobilePerfClient). Not changed.
- World size: 28,168 parts, 567 lights (20 cast shadows), 349 SurfaceGuis, about the same as the 4 Dec census (28,240 / 713 / 17 / 407).
- North Star dragon aura (measured for north-star): 31 MeshParts (17 Neon), ~3.4k triangles (v4 build), **0.18 ms/frame idle, 0.58 ms on reps, 0.42 ms on a crit** (Studio PC), under its own 1 ms phone guard. Render CPU/GPU no change with it on.

## Not done / open
- 3 new shadow-casting StageSpot lights in the North Star showroom (light shadows 17 → 20). PC only; phones turn light shadows off. Left on (look).
- Real phone FPS can only be checked live after publish: Creator Hub > Performance, P10 frame rate on phone, compared with V2376 (44 FPS).
- Backups of the 4 scripts: `ServerStorage.PerfPass_Before8Dec`.
