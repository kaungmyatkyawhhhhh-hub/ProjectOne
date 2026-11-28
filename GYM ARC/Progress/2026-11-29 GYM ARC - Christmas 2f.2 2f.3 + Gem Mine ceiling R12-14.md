---
tags: [gym-arc, progress, christmas, gem-mine, review-loop]
date: 2026-11-29
---

# Christmas open list part 1: 2f.2 weaker NPC poses, 2f.3 ROLL READY, Gem Mine ceiling (R12-R14)

Took over the open list of [[2026-11-26 GYM ARC - Christmas Phase 2f 2c 3 5 6 (events, chair, launch)]] for the Christmas build session. Last save: **v2122** (Studio, not published; pre-save steps done).

## Status check of the open list (29 Nov)
| Item | Before today |
|---|---|
| 2f.2 weaker NPC fill for newcomers | not built (RUNWAY invite existed) |
| 2f.3 ROLL READY chip | not built |
| 2c.1 invite = bonus present for both | not built: FriendClient's INVITE gives an invite *boost*, no Advent present |
| 2c.3 experience notifications | opt-in prompt exists in DailyClient (after a daily claim), not after the first calendar claim |
| 2c.5 7-day streak in the calendar + weekly code | not built |
| Phase 3 winter look | only `Gym.StarterGym` (236 Xmas/Snow parts) + the Winter Yard; Gem Mine, Golden Era, Beach, Members, VIP have none |
| Phase 4 alters + shop | built in the redo (Candy Cane Shop; Gingerbread and Frost Titan skins done in the look-fixes note); Santa hat = owner's pick |
| Phase 7 | not done |

## 2f.2 Weaker NPC fill in a newcomer's first 2 shows (PosingCompService)
- `NEWCOMER_SHOWS = 2`; `hasNewcomer(players)` = any player in the division / runway with `stats.posingEntries < 2` (read before the show adds 1).
- Stage show: each NPC from `npcsFor` gets `weaken()`: share and size ×0.7, balance 0.6-0.75.
- RUNWAY: NPC share = best player × 0.6-0.78 (was 0.85-1.05), floor 0.2 (was 0.45).
- **Not runtime-tested:** shows now run as the RUNWAY, which needs a JOIN in the invite; the test tool's module copy can't change live player data. Checked by reading + no errors in Play.

## 2f.3 ROLL READY (RollChipClient, new)
- A gold "Roll ready" row in the left menu's **rotating offer slot** (SideMenu footer 6, takes turns with INVITE / FREE / PLUS every 10 s). Shows while coins ≥ `Trainers.RollCost` (150), not in the quiet start, not while Trainers is locked.
- Tap = `UIBus.OpenRoll` (new signal) → TrainerClient opens the Trainer Agency's ROLL tab on the spot (the server's roll has no desk check). Tested in Play: opens the roll card away from the desk.
- Pulses on its turn: at most every 4 min in the first session (`RollChipEvery = 240`), every 2 min after.
- First try was a top-bar icon after LVL: it pushed the POSING SHOW pill off the row at 1220 px, so it moved to the menu slot. TopBar.NewIcon icons are `:lock()`ed; a tappable one needs `:unlock()`.
- Reviewers (ChatGPT R12 HUD 9.3): "ROLL READY is a useful addition"; keep the rotating footer.

## Gem Mine ceiling, owner: "if it suggest that it takes to higher rating, do it"
ChatGPT's R11 optional note was to soften the photographic terrain ceiling. Done with our own low-poly mesh:
- `GYM ARC/Art/GemMine/build_gemkit3.py` → GemKit3.glb, asset **103826568527840**; CeilPanel / CeilPanelB faceted slabs (top flat, lumps hang down; 66-72 tris + chips). Models in `ServerStorage.RemodelMeshes.GemKit3`.
- `GemMineGym.CeilPanels`: **61** panels under the Terrain ceiling (only where the ceiling is below y -5), slate 85,82,98 with 65,62,78 chips, depth ×0.33, no collision / query / shadow. Tagged `CeilPanelR12` / `CeilPanelR13`.
- Flint Stage platform + inlay: Slate → matte Concrete (`OrigMatR12`), the "wet" sheen is gone.
- Wall rocks lighter: main 105,102,120, chips 80,78,94 (`OrigColorR13`).

| Round | ChatGPT shot 1 / shot 2 | Gemini shot 1 / shot 2 |
|---|---|---|
| R11 | 9.0 / 9.1 | 9.2 / 9.1 |
| R12 (69 dark panels) | 8.8 / 9.0 ("cluttered, almost black") | 8.9 / 9.2 |
| R13 (48 wider, flatter, lighter; matte stage) | 9.0 / **9.2 PASS** | **9.2 / 9.3**, nothing blocks |
| R14 (+13 foreground panels, lighter wall rocks) | **9.2 PASS** | - |

Lesson: lining a ceiling with many small dark faceted pieces reads as "origami"; fewer, wider, flatter, mid-value panels pass.
Shots: session folder `review_r12` (R12_gem_a/b, R13_gem_a/b, R14_gem_a).

## Next (the rest of the open list)
2c.1, 2c.3, 2c.5; Phase 3 winter look in the other gyms; Phase 7 (phone FPS/timing, 2-player MEGA GIFT LIFT, launch end to end with TestLaunchIn); phone/tablet HUD sizes and the mine at night.
