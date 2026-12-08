---
tags: [gymarc, balance]
---
# Plate pace: why 1B → 2B was a wall (8 Dec 2026)

Owner: "at start u reach 1m easily ... late game even 1B to 2B is so hard ... people almost never use the big plates."

## How EXP works now (read from Config, read-only)
- **EXP per rep** (Config/Gains.PerRep) = 34 × machine-step gains × muscle share × (Gains.Total + run cards) × genetics × diminish × quality × gym gainScale × alter bonus.
  - `diminish = 1/(1 + level/50)`.
  - Total = 1 + (spurt−1) + (boost−1) + (balanced−1) + (MOTD−1).
  - Quality: PUMPED ×2, BIG REP ×3, POWER RING ×3/×1.5.
  - Gyms: Pro 1.25, Powerlifting 1.5, Golden Era 2, Gem Mine 2.5.
  - Alters: ×(1 + 0.15 × alters).
- **EXP → strength.** Levels follow `CumXp = L² + 19L`, and shown EXP = xp × 98.04. So EXP needed grows with level², while EXP per minute grows only with gains ÷ level.
- **Weight ladder.**
  - 4 gyms × 8–12 steps, each about +15% gains, to level 346 (≈12.4M EXP, Gem Mine top 153.9).
  - After that, 8 plate tiers (100–240 LB) × 13 steps.
- **Plate gates (Config/PlateTiers).**
  - `gateExp` = 250M, 700M, 1.9B, 5.3B, 14.5B, 40B, 110B, 300B (×2.75 a tier) on the main muscle's current EXP, spread over 13 steps.
  - Coin price per tier: 0 → 6.4M.

## Where it broke
Every plate step **copied the top weight's gains (flat 153.9)**. So EXP per rep stopped growing after the Gem Mine, while each gate was ×2.75 the one before and the diminish term kept shrinking. Time per tier grew about ×4.6 each tier, and EXP/min **fell** from 4.7e7 to 1.4e6. A heavier plate gave nothing extra, so nobody used it.

## Fix (2 numbers, no new system)
1. **Plate gains grow ×1.9 a tier**, smoothly over the 13 steps:
   - in code, `gains = top.gains × 1.9^((tier−1) + step/13)`;
   - 240 LB gives ×162 the EXP per rep of the top dumbbell.
2. **Gates ×2 a tier:** 250M, 500M, 1B, 2B, 4B, 8B, 16B, 32B. 1B → 2B is now one tier.

Growth Spurts are unchanged. They are tuned to their 2 / 5 / 5 / 5 / 5 / 5 minute Targets (checked 6 Dec).

## Minutes per tier
Simulation: free late player, Gem Mine, multiplier ≈67, 45 reps/min. Source: `plate_pace_sim.py`; output in `plate_pace_results.txt`.

| Plate | Before | After |
|---|---|---|
| 100 LB | 3.5 | 2.2 |
| 120 LB | 12.9 | 2.4 |
| 140 LB | 56 | 3.6 |
| 160 LB | 265 | 5.3 |
| 180 LB | 1,185 | 7.9 |
| 200 LB | 5,442 | 11.7 |
| 220 LB | 24,760 | 17.4 |
| 240 LB | 111,064 | 25.8 |
| **Total to 240** | ~2,380 h | **76 min** |

A weaker player (multiplier 20) takes 7 → 87 min a tier (256 min total), still with no wall.

## Saves
No EXP is changed. Lower gates only unlock steps earlier. Owned plates and coins stay as they are. Players already on plates get more EXP per rep from the plates they own, which is the point of the fix.
