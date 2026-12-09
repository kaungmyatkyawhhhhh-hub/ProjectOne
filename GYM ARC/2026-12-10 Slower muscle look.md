---
tags: [gymarc, body, look]
---
# Slower muscle look (10 Dec 2026)

Owner: "wanna make muscles looks grow slower because rn people muscles look very jacked quickly".
Scope: only the LOOK (muscle level / stage -> drawn size: MuscleG, BodyService widths, stage meshes, V-taper). EXP, levels, stats, posing, strength: unchanged.

## How it works now (real config, v3495)
- `Muscles.LookG`: r = the muscle's EXP / the CURRENT goal's EXP (Growth Spurt goal, then the next alter's goal).
  g = r up to 1 (1 = the full aesthetic look), then log2 on to the mass monster at 4x the goal.
- So **every stage ends at the full aesthetic look (g 1.0)**. That includes Growth Spurt 1, about 2 minutes in.
- A Growth Spurt resets EXP; the look floor keeps 0.65 (`SpurtKeep`). At 6'0" there are no more spurts, so **the 0.65 floor holds forever**: an alter player is never under 65%.
- After an alter, 25% of the EXP is kept (r about 0.03-0.23 vs the next goal), so the 0.65 floor is what shows.
- Result: from minute 2 on, every player is 65-100% of a Legend's (aesthetic) look.

## New curve
Drawn size share F, by progress x = stages done + this stage's share of its goal (min(r, 1)).
Stages: GS1..GS6 = 1..6, Alter k = 6 + k.
F is piecewise linear through the founder's points: x 0 -> 0, GS5 -> 25%, Alter 5 -> 50%, Alter 10 -> 80%, Alter 15 -> 100%.
- **Drawn g:** F(x) while under the goal; F(stage end) x LookG past the goal, so over-training toward the mass monster still shows, scaled the same.
- **Alter 15 and up:** F = 1. The max look is exactly as now (the monster part is untouched); a Legend no longer dips to 0.65 right after an alter.
- **Continuous:** x only goes up. A spurt resets r to 0 at the same x where the last stage ended, so the body never shrinks at a spurt and the 0.65 floor isn't needed for the drawing (stats keep it).
- **Visual only:** the stats, posing, strength and boards keep `LooksFromLevels` / `LookG` as they are.

| stage (done) | x | play time to reach (typical) | NOW size % (stage start -> at goal) | NEW size % (at goal) |
|---|---|---|---|---|
| start 4'0" | 0 | 0 | 0 | 0 |
| GS1 4'4" | 1 | ~2 min | 0 -> 100 | 5 |
| GS2 4'8" | 2 | ~7 min | 65 -> 100 | 10 |
| GS3 5'0" | 3 | ~12 min | 65 -> 100 | 15 |
| GS4 5'4" | 4 | ~17 min | 65 -> 100 | 20 |
| GS5 5'8" | 5 | ~22 min | 65 -> 100 | **25** |
| GS6 6'0" | 6 | ~27 min | 65 -> 100 | 29 |
| Alter 1 | 7 | +~30 min | 65 -> 100 | 33 |
| Alter 2 | 8 | +~17 min | 65 -> 100 | 38 |
| Alter 3 | 9 | | 65 -> 100 | 42 |
| Alter 4 | 10 | | 65 -> 100 | 46 |
| Alter 5 | 11 | | 65 -> 100 | **50** |
| Alter 6 | 12 | | 65 -> 100 | 56 |
| Alter 7 | 13 | | 65 -> 100 | 62 |
| Alter 8 | 14 | | 65 -> 100 | 68 |
| Alter 9 | 15 | | 65 -> 100 | 74 |
| Alter 10 | 16 | ~27 min each | 65 -> 100 | **80** |
| Alter 11 | 17 | | 65 -> 100 | 84 |
| Alter 12 | 18 | | 65 -> 100 | 88 |
| Alter 13 | 19 | | 65 -> 100 | 92 |
| Alter 14 | 20 | | 65 -> 100 | 96 |
| Alter 15+ | 21 | ~75 min | 65 -> 100 | **100** (same max; past the goal: the monster as now) |

Size % = drawn g as a share of the full aesthetic look (g 1.0). Widths (BodyService.WidthFactors) and the stage meshes follow the drawn g, so the V-taper and the width slow down the same way. Height is unchanged.

## Risks to check
- **Early game is very thin:** GS1 = 5%, 6'0" = 29%. The STEP 1 "body grows every set" step at GS1 is 0 -> 0.05 g over ~2 min, which is hard to see.
  Option: a small head start, e.g. GS1 = 10%, GS5 = 25% (same later points). Founder's call.
- **Existing players:** they follow the curve on their next body update. Mid-game alters look smaller (e.g. Alter 3 from 65-100% to 42%); nothing is lost.
- **Fixed bodies:** the North Star stand Mannequin's fixed MuscleG is a Legend build (unchanged).

## Build (after OK)
- `Config.Muscles`:
  - `LookCurve` points;
  - `Muscles.DrawShare(data)` (x from growthSpurts, alter.highest, r);
  - `Muscles.DrawLooksFromLevels(levels, goal, alter, data)`.
- `BodyService`: MuscleG publish and WidthFactors use the drawn looks.
- Same in the save-built rigs (mirror, statue, Future You).
- Then compile-check and save. No Play tests (owner rule).
