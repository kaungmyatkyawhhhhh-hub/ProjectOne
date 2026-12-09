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

## New curve (v3, founder OK 10 Dec: max alter 25, GS1 head start 10%)
Drawn size share F, by progress x = stages done + this stage's share of its goal (min(r, 1)).
Stages: GS1..GS6 = 1..6, Alter k = 6 + k.
F is piecewise linear through the founder's points: x 0 -> 0, GS1 -> 10% (head start: every set shows), GS5 -> 20%, GS6 -> 25%, Alter 5 -> 40%, Alter 10 -> 60%, Alter 15 -> 80%, Alter 20 -> 90%, Alter 25 -> 100%.
- **Drawn g:** F(x) while under the goal; F(stage end) x LookG past the goal, so over-training toward the mass monster still shows, scaled the same.
- **Alter 25 and up:** F = 1, exactly today's look (the monster part is untouched; no dip to 0.65 after an alter).
- **Continuous:** x only goes up. A spurt resets r to 0 at the same x where the last stage ended, so the body never shrinks at a spurt (the 0.65 floor stays for the stats only).
- **Visual only:** the stats, posing, strength and boards keep `LooksFromLevels` / `LookG` as they are.

| stage (done) | x | NOW size % (stage start -> at goal) | NEW size % (at goal) |
|---|---|---|---|
| start 4'0" | 0 | 0 | 0 |
| GS1 | 1 | 0 -> 100 | **10** |
| GS2 | 2 | 65 -> 100 | 12 |
| GS3 | 3 | 65 -> 100 | 15 |
| GS4 | 4 | 65 -> 100 | 18 |
| GS5 | 5 | 65 -> 100 | **20** |
| GS6 | 6 | 65 -> 100 | **25** |
| Alter 1 | 7 | 65 -> 100 | 28 |
| Alter 2 | 8 | 65 -> 100 | 31 |
| Alter 3 | 9 | 65 -> 100 | 34 |
| Alter 4 | 10 | 65 -> 100 | 37 |
| Alter 5 | 11 | 65 -> 100 | **40** |
| Alter 6 | 12 | 65 -> 100 | 44 |
| Alter 7 | 13 | 65 -> 100 | 48 |
| Alter 8 | 14 | 65 -> 100 | 52 |
| Alter 9 | 15 | 65 -> 100 | 56 |
| Alter 10 | 16 | 65 -> 100 | **60** |
| Alter 11 | 17 | 65 -> 100 | 64 |
| Alter 12 | 18 | 65 -> 100 | 68 |
| Alter 13 | 19 | 65 -> 100 | 72 |
| Alter 14 | 20 | 65 -> 100 | 76 |
| Alter 15 | 21 | 65 -> 100 | **80** |
| Alter 16 | 22 | 65 -> 100 | 82 |
| Alter 17 | 23 | 65 -> 100 | 84 |
| Alter 18 | 24 | 65 -> 100 | 86 |
| Alter 19 | 25 | 65 -> 100 | 88 |
| Alter 20 | 26 | 65 -> 100 | **90** |
| Alter 21 | 27 | 65 -> 100 | 92 |
| Alter 22 | 28 | 65 -> 100 | 94 |
| Alter 23 | 29 | 65 -> 100 | 96 |
| Alter 24 | 30 | 65 -> 100 | 98 |
| Alter 25 | 31 | 65 -> 100 | **100** (= today's full look; past the goal: the monster as now) |

Size % = drawn g as a share of the full aesthetic look (g 1.0). Widths (BodyService.WidthFactors) and the stage meshes follow the drawn g, so the V-taper and the width slow down the same way. Height is unchanged.
Play time: GS1 ~2 min, 6'0" ~27 min, Alter 1 ~30 min more, alters ~17-75 min each, 16+ ~80-100 min.

## Proportions, not widths (owner, 10 Dec)
Owner: "the player would look skinnier at 4'4 than when he was 4'0 even with same exp because height can make ur muscles look longer".

**Today's bug:** widths are f = 1 + k (s - 1) (s = height / 4'0"), with k < 1. A taller frame gets relatively narrower, and the stage meshes stretch in Y with the height but only widen with f. On top of that the look drops to the 0.65 floor at a spurt.
Example, today at Growth Spurt 2: the visible shoulder ratio drops from 1.34 to 1.18 (-12%) at the moment of the spurt.

**New rule:** each region's visible girth / height ratio R(x) follows the curve, monotonic in x:
- R = 1 + (R_top - 1) x F(x), where 1 = the 4'0" starter.
- R_top = today's Alter 25 body: width factor 1 + Maxed k (s_top - 1) at 7'8", x the stage mesh girth at g 1.0.
- Width factor = s x R(x) / M(g(x)). M = the stage mesh girth at the drawn look over its g 0 girth (from Config.BodyStages: largest object width per stage, linear between stages).
- Over-training (mass monster) adds today's monster width on top: (k_monster - k)(s - 1), which also grows with s.
- From Alter 25 done: today's formula exactly. At Alter 25 the new widths equal today's (checked: shoulders 1.7792 = 1.7792, arms 1.4583, legs 1.4583, depth 1.4125, hips 1.5958).

**Why a spurt can't thin the body:**
- x doesn't change at a spurt, so R is the same right after as right before. The absolute width goes up, since it is s x R / M.
- Between spurts, training raises x, so R and the girth both grow: more mass on the bigger frame.
- The waist (hips) R goes DOWN on purpose (0.71 at the top): that is the V-taper tightening, not girth.

Checked for all 31 steps (GS1..6, Alter 1..25): ratio after >= ratio before, absolute width after > before (script: every step passes; R is monotonic in x for shoulders, arms, legs and chest depth).

| step | height before -> after | shoulders ratio (before = after) | arms | legs | chest depth | waist (V, tightens) | shoulder width before -> after |
|---|---|---|---|---|---|---|---|
| GS1 | 4'1.6" -> 4'4.0" | 1.026 | 1.006 | 1.010 | 1.007 | 0.971 | 1.024 -> 1.074 |
| GS2 | 4'5.6" -> 4'8.0" | 1.033 | 1.008 | 1.012 | 1.009 | 0.964 | 1.105 -> 1.154 |
| GS3 | 4'9.6" -> 5'0.0" | 1.040 | 1.009 | 1.015 | 1.011 | 0.956 | 1.185 -> 1.234 |
| GS4 | 5'1.6" -> 5'4.0" | 1.046 | 1.011 | 1.017 | 1.013 | 0.949 | 1.264 -> 1.314 |
| GS5 | 5'5.6" -> 5'8.0" | 1.053 | 1.012 | 1.020 | 1.015 | 0.942 | 1.344 -> 1.393 |
| GS6 | 5'9.6" -> 6'0.0" | 1.066 | 1.015 | 1.025 | 1.019 | 0.927 | 1.420 -> 1.469 |
| Alter 1 | 6'0.0" -> 6'0.8" | 1.074 | 1.017 | 1.028 | 1.021 | 0.918 | 1.466 -> 1.482 |
| Alter 5 | 6'3.2" -> 6'4.0" | 1.106 | 1.024 | 1.040 | 1.030 | 0.883 | 1.518 -> 1.534 |
| Alter 10 | 6'7.2" -> 6'8.0" | 1.159 | 1.036 | 1.060 | 1.045 | 0.825 | 1.574 -> 1.590 |
| Alter 15 | 6'11.2" -> 7'0.0" | 1.211 | 1.048 | 1.079 | 1.060 | 0.767 | 1.631 -> 1.646 |
| Alter 20 | 7'3.2" -> 7'4.0" | 1.238 | 1.054 | 1.089 | 1.067 | 0.737 | 1.697 -> 1.713 |
| Alter 25 | 7'7.2" -> 7'8.0" | 1.264 | 1.060 | 1.099 | 1.075 | 0.708 | 1.764 -> 1.779 |

(The stage mesh's own part width can dip a little between alters while the muscle mesh grows, but the visible girth = width x mesh always rises.)

## Risks to check
- **Early game:** 0 -> 10% over GS1 (~2 min), then ~2.5% per spurt; 6'0" = 25%. Founder chose the head start.
- **Existing players:** they follow the curve on their next body update. Mid-game alters look smaller (e.g. Alter 3 from 65-100% to 31%, Alter 15 from 65-100% to 80%); nothing is lost.
- **Fixed bodies:** the North Star stand Mannequin's fixed MuscleG is a Legend build (unchanged).

## Build (after OK)
- `Config.Muscles`:
  - `LookCurve` points;
  - `Muscles.DrawShare(data)` (x from growthSpurts, alter.highest, r);
  - `Muscles.DrawLooksFromLevels(levels, goal, alter, data)`.
- `BodyService`: MuscleG publish uses the drawn looks; WidthFactors uses the proportion rule above (width = s x R(x) / M(g)).
- Same in the save-built rigs (mirror, statue, Future You).
- Then compile-check and save. No Play tests (owner rule).
