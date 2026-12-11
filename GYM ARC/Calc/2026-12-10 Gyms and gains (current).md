# GYM ARC: gyms and gains in the current build (10 Dec 2026, saved v3521)

These numbers were read from the live Studio code (Edit mode, read only). Nothing was changed.

## Gyms

There is **no new winter gym with its own machines or multiplier**. "Winter" in the build means:
- an `Xmas` decor folder in every gym (Starter, Beach, Pro, Powerlifting, Golden Era, Gem Mine, Members, VIP);
- the **Winter Yard** (`Gym.StarterGym.Xmas.Yard`: Cane Shop, Frost Titan statue), which is decor and event content with no machines;
- **Sled Pull**, which is only built while Winter Lifts runs (10 Dec – 6 Jan).

The real "new" gyms since the old sims are the **Members Gym and the VIP Gym** (6 Dec).

| Gym | Unlock | EXP mult (per rep) | Coin mult | Machines | Weight range (lb): first → base top → plate top | Tier gains (base → plate top) | Coins / rep |
|---|---|---|---|---|---|---|---|
| Starter | Growth Spurt 0 | x1 | x1 | 10 + treadmill | 0 → 455 → 825 | 1 → 8.2 → 1,393 | 2–15 |
| Dumbbell rack (starter) | GS 0 | x1 | x1 | 11 | 10 → 100 → 204 | 1 → 8.2 → 1,393 | 2–15 |
| Beach | GS 1 | x1 (copies of the real machines + 3 bodyweight) | x1 | 27 + 5 deck | 0 → 100 → 204 (bodyweight) | as starter | 2–15 |
| Pro | GS 3 (story: "Beat Coral") | **x1.25** | x1 | 33 | 0 → 665 → 1,189 | 8.2 → 21.7 → 3,685 | 2–28 |
| Powerlifting (+ Strongman Yard) | GS 5 | **x1.5** | x1 | 33 (+22 stations) | 0 → 15,000* → 27,000* | 21.7 → 57.8 → 9,816 | 2–40 |
| Golden Era | Alter 8 (or Hall of Fame) | **x2** (1.5 × 4/3) | x1 | 15 (Powerlifting copies) | as Powerlifting | as Powerlifting | 2–40 |
| Gem Mine | Alter 15 (or HoF; LiveEvents gate) | **x2.5** (1.5 × 5/3) | x1 | 33 | 0 → 1,085 → 1,953 | 57.8 → 154 → 26,140 | 2–52 |
| **Members Gym** (NEW, 6 Dec) | in group 33151111 | **best gym unlocked × 1.1** (max 2.75) | x1 | 8 | copies: same as the machine copied | same | same |
| **VIP Gym** (NEW, 6 Dec) | VIP | **best gym unlocked × 1.2** (max 3.0) | x1 | 16 | copies | same | same |
| Seasonal: Sled Pull | only while Winter Lifts runs | x1 | season x1.25 | 1 | 45 → 455 → 819 | as starter | 2–15 |

\* The Powerlifting max includes the Strongman stations (truck pull / atlas), counted in lb.

**Event layers on top (not per gym):**
- Winter Lifts: **coins x1.25** for everyone (`BoostService` "Season").
- Advent **Blizzard**: 60 s every 10 min, +50% EXP and x3 canes. That averages about **+5% EXP**.
- Golden Hour: x3 coins for 30 s (run cards).
- Coin boosts are capped at x4 (`Economy.CoinBoostCap`).

**No gym multiplies coins.** Coins/rep come only from the weight tier (`tier.coins`), run cards, Golden Hour and the season. The gym multipliers are EXP only.

## Where the numbers live (ReplicatedStorage.Shared.Config)

- `Machines`:
  - top of the file: `GymUnlock = { Starter 0, Beach 1, Pro 3, Powerlifting 5 }` and `GymNames`;
  - `Progression` / `ProProgression` / `PowerliftingProgression`, plus the Gem progression at about line 680 (gains, unlockLevel, coins per tier);
  - `GymGains = { Pro 1.25, Powerlifting 1.5 }` at about line 784;
  - plate tiers at about lines 809-872.
  - **There are two `Machines` ModuleScripts in Config.** `FindFirstChild` returns the newer one, which has the 10 Dec `plates.total` rule. Delete the stale one later.
- `GoldenEra`: `UnlockAlter 8`, `Gains 2/1.5`.
- `GemMine`: `UnlockAlter 15`, `Gains 2.5/1.5`.
- `Members`: `Gains 1.1`, `VipGains 1.2`, `BestGymGains`, `ClubGains`.
- Applied in `ServerScriptService.Server.MachineService` at about line 842: club → `ClubGains`, otherwise `GymGains[gym]`, × the GoldenEra / GemMine factor.
- `PlateTiers`: `TotalGate = {140e3, 210e3, 860e3, 2e6, 3.2e6, 4.1e6, 5.2e6, 6.4e6}`, `StepNeedExp`.
- `HallOfFame`: `StarPointsBase 80000`, `StarPaceRef 46.2`, `StarPace` and `StarCost` (at about line 136).
- `Monetization`: `PackMinutes = {Small 15, Medium 66, Large 180, Huge 580}`, `PackCoins` = max(fixed, minutes × CoinRate).
- `CoinRate` = coins actually earned per minute, smoothed, in `PlayerData` (at about line 895).
- `Muscles`: `LookCurve` (at about line 394, stage-based x = Growth Spurts + alters done), `LookG`, `LookGoal`.
- `Seasons` (Winter coins 1.25) and `Advent.Blizzard`.

## The four assumptions

**(a) Endless star ≈ 10 min (80,000 × Pace): it holds for Gem Mine players and drifts for Members/VIP.**
- `StarPace` = best tier gains × alter bonus / (1 + avg lvl / 50) / 46.2. It **does not include the gym multiplier**.
- The sim it was tuned on (`endless_stars_sim.py`) assumed Gem Mine x2.5.
- Members Gym players earn x2.75, so a star takes about 9.1 min. VIP Gym players earn x3.0, about 8.3 min.
- Blizzard during the event adds about 5%.
- Fix if it matters: multiply Pace by (the player's best club mult / 2.5).

**(b) Plate gates 140K…6.4M total EXP: they hold (the coins are still the wall).**
- The sim (`plate_gate_total_exp.py`, `number_curve_sim.gym()`) uses the ladder 1 / 1.25 / 1.5 / 2.5 by level.
- It leaves out Golden Era x2, Members x1.1 of best, and VIP x1.2 of best. The VIP clubs are open from day 1, so x1.2 even at the starter level.
- VIP and Members players reach each EXP gate about 10-20% sooner. Gym bonuses never touch coins, so the coin price still decides when the plate can be bought.
- The x0.85 margin already covers the rest.

**(c) Coin packs = minutes × CoinRate: they hold.**
- `CoinRate` is measured from the coins the player really earns, so every gym and boost is already inside it.
- One side effect: during Winter Lifts the measured rate is about 25% higher (season coins x1.25), so packs pay about 25% more coins per Robux until 6 Jan, then settle back.
- It does not break anything.

**(d) Muscle look curve: it holds.**
- `LookCurve` runs on stages done (Growth Spurts + alters) plus the current goal's share.
- Gym multipliers only change how fast a player gets there, not what each stage looks like.
