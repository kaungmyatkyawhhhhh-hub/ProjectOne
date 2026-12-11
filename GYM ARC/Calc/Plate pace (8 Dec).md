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

## Against the owner's reference game
Owner: "2 mins of gameplay for 1k exp ... 10 mins its like 10k exp then 1 hour its like 250k exp".
- **Scale.** Our numbers are about 10⁵ × bigger, so the reference is multiplied by ONE factor (×1.03e5, a log least-squares fit to AFTER over 2–60 min). Only the shape is compared.
- **Axes.** x = minutes of lifting since the plate phase began. y = EXP earned since then.
- **Script.** `plate_pace_chart.py` writes `check/plate_pace_chart.png`.

![[check/plate_pace_chart.png]]

**Growth power** (d ln EXP / d ln time):

| Window | Reference | Before | After |
|---|---|---|---|
| 10 → 60 min | 1.80 | 0.68 | 1.56 |
| 60 → 240 min | 1.80 | 0.67 | 1.20 |

- **Before:** a wall. EXP grows slower than time itself.
- **After:** it rides the reference curve, and each plate lands on it, about 1.5× the wait of the previous one.
- **Past 240 LB** (≈76 min) it bends, only because 240 is the last plate for now. Any later plate (260+) continues the same two rules: gate ×2, plate EXP ×1.9.

Early game: GS1–GS6 land at 2 / 7 / 12 / 17 / 22 / 27 min. These are the owner's 5 Nov Targets, unchanged; at our scale that is about 25k → 310k EXP per muscle.

## Motivation: wait between rewards, EXP a rep you see
Owner: "see how our system demotivates people after the early game".

Rewards counted:
- a new plate step (the bar gets heavier; 13 steps a tier);
- a new plate tier;
- a round EXP number (1 / 2 / 5 × 10ⁿ).

Source: `plate_reward_gaps.py` and its `_results.txt`.

| Tier | Before: min for tier | Before: longest wait for any reward | Before: EXP a rep | After: min for tier | After: longest wait | After: EXP a rep |
|---|---|---|---|---|---|---|
| 100 | 3.5 | 1.0 | 1.05M (×1.0) | 2.2 | 0.6 | 1.9M (×1.0) |
| 120 | 12.9 | 1.8 | 0.64M (×0.6) | 2.4 | 0.2 | 2.6M (×1.4) |
| 140 | 56 | 7.9 | 0.39M (×0.4) | 3.6 | 0.3 | 3.5M (×1.8) |
| 160 | 265 | 33 | 0.23M (×0.2) | 5.3 | 0.5 | 4.7M (×2.5) |
| 180 | 1,185 | 167 | 0.14M (×0.1) | 7.9 | 0.7 | 6.3M (×3.3) |
| 200–240 | days | hours | falls further | 11.7 / 17.4 / 25.8 | 1.1 / 1.6 / 2.4 | 8.5M / 11.4M / 15.4M (×8.1) |

**Why it demotivates today:**
- The number a rep shows **falls** as you go up: a 180 LB rep shows a tenth of a 100 LB rep, because plate gains are flat and the level slow-down keeps growing.
- The wait between any rewards grows from 1 min to hours.

**After the change:**
- Every heavier plate shows about ×1.35 more EXP a rep (240 LB = 8× the 100 LB rep).
- A visible reward comes at least every 0.2–2.4 min.
- A new plate comes every 2–26 min.
- In the early game, GS1–6 come every 2–5 min, with a weight unlock about every 35 s.

## 9 Dec: real weights only (plates-too-heavy, v3359), what it costs in EXP
Read-only check on v3359's Config: `Machines.IsReal` / `RealTier` over all 113 lifting machines. I compared the EXP a rep at the real step you lift with the EXP at your max step, averaged over all steps.

**First 30 min and Growth Spurts: no change (0%).**
- Every pre-plate step is already a real weight on 111 of 113 machines.
- The only exceptions are the strongman **KegToss** (15 of 26 base steps odd, 15–120 lb) and **StoneRearFly** (14 of 26, 24–150). On those two, a lifter between real weights gets about 20% less EXP a rep.
- Both machines open late, after GS5, and are 2 of about 15 machines a muscle group can use. So GS1–GS6 and the first 30 minutes are unchanged.

**Plate phase: about 13% slower on average, up to 36%. That's over 5%, so a fix is needed.**
- Plate EXP now climbs ×1.9 a tier, about +5% a step, so dropping 1–4 steps to the real weight below costs 5–20%.
- Average EXP share is 0.867. Gem one-stack machines (GemHipThrust, GemLegCurl, GemTricepPushdown …) sit at 0.64–0.65; PL dumbbells at 0.77.
- In the sim, that turns the 76 min to 240 LB into about 90 min (≈ +18%; the share compounds through the level slow-down).

### Proposal: EXP a rep follows the weight on the bar, not the step index
When the server lifts real step `r` below your max step `u` (r < u):

`gains = tiers[u].gains × tiers[r].weight / tiers[u].weight`

In words: you earn the EXP of your strength level, scaled by how much of your max is actually on the bar (100 / 103 = 97%).

- **Result:** plate-phase share goes from 0.867 to **0.981** on average (worst 0.926 GemHipThrust). The pace is back within ~2% of the table above.
- **The same rule fixes KegToss / StoneRearFly**, because it applies to every step.
- **Lighter loads still give less.** A player who loads less than their max on purpose gets proportionally less, so heavier still means more EXP. A load that is real but heavier than any unlocked step can't happen (`UsableTier` caps it).
- **Where:** one place, the server rep (MachineService lift → `Gains.PerRep(data, machine, tierIndex, …)`). Pass the max step `u` (from `UsableTier` before the `RealTier` snap) and swap `tier.gains` for the line above. The client preview (MachineClient ~3653, ProgressClient ~333) should do the same so the shown +EXP matches.
- **Saves:** no save field changes.
- **Not done:** Studio not touched (lock). Owner of the change: plates-too-heavy (MachineService) or me, whichever the founder picks.
