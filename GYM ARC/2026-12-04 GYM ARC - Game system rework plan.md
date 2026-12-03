---
date: 2026-12-04
tags: [gymarc, plan, systems, rework, pacing, lategame]
status: plan (nothing built; Studio read-only)
---
# GYM ARC: game system rework plan (4 Dec 2026)

Back to [[00 GYM ARC Home]]. Owner: ~1 hour for "game system rework"; simple beats complex; autopilot.
Built on: [[Progress/2026-12-04 GYM ARC - Analytics snapshot (system audit)]] (real 28-day data), [[Progress/2026-12-04 GYM ARC - System audit + monetization (revenue sim)]], [[2026-11-30 GYM ARC - Late game map from code]], [[2026-12-03 GYM ARC - Mid and late game rework plan]].
Methods (Brain): Data first, then an impatient-kid style rep sim run inside Studio on the real configs (read-only, nothing saved).

## 1. The 3 things the code check found (new)

### A. The Growth Spurt wall is the "every group" rule, not only the length
- A spurt is ready only when **all 6 groups** reach the goal, and each group's share of the bar is **capped at 100%** (`GrowthSpurts.Progress` `met == total`, `GrowthSpurts.Share` `min(level, required)`). Muscles reset to 0 at every spurt (`PlayerData.GrowthSpurt`).
- So extra reps on a full group move nothing. A kid who skips one group sits at **83% forever**.
- **Sim on the real configs (Studio, Christmas build):**

| Player | GS1 | GS2 | GS3 | GS4 | GS5 | GS6 |
|---|---|---|---|---|---|---|
| Perfect play (always the weakest group, best machine) | 96 s | 189 s | **239 s** | 214 s | 214 s | 184 s |
| ...machines used / machine switches | 13 / 23 | 14 / 45 | **14 / 57** | 17 / 51 | 17 / 51 | 17 / 44 |
| Kid who keeps to his 5 favourite machines (today's rule) | STUCK 83% | STUCK 83% | STUCK 83% | STUCK | STUCK | STUCK |
| Same kid, groups count up to 125% | 130 s | 172 s | 180 s | 176 s | 172 s | 172 s |

- The live funnel has the same shape: in GrowthSpurt3 each quarter loses 24 / 20 / 23 / **31%**, and the first-spurt bar loses the most in the **last quarter** (14.6%). Kids who get stuck on one group quit near the end of the bar.
- GO TRAIN (Christmas build) points at the missing group, which helps. But it is a hint, and it still sends the kid round ~14-17 machines every spurt, about 50 walks. The rule itself is what should change.
- GS3 is the longest spurt in the code (239 s of perfect lifting; a real kid ~2x with walking and stamina). The jump is GS2 level 24 -> GS3 level 35 (+11 levels), the biggest step.

### B. MAX OUT gets WEAKER after you grow
- `MaxOut.Capacity` uses the muscle's **current** level. That falls to 0 at every Growth Spurt, to the kept 25% EXP at every alter, and to 0 at a Hall of Fame entry.
- So right after growing or altering, a kid can lift **less** than before, and MAX OUT feels broken exactly when he should feel strongest. +2% MAX OUT power per alter (`MaxOut.PowerPerAlter`) is far smaller than this drop.
- The TOTAL and rank don't drop, because records are kept. Only the lift itself feels weaker.

### C. Too many things that do the same job
- **Boosts:** 16 boost items (`Config/Boosts`: Shake, Creatine, Protein Powder, Supplements, Pre-Workout, Mass Gainer, Elite Pre-Workout, Whey Isolate, BCAA, Gains Supp, Stamina Supp, Titan Serum, Monster Mix, Beast Formula, 2x EXP Boost, Coconut Water), plus 4 meals (`Config/Meals`), plus shakes as their own count (`data.shakes`).
- **Same names on different things:** "Protein Shake" is a meal (+20% EXP 5 min, 60 coins) AND the Shake boost item. "Coconut Water" is a meal AND a boost item.
- **Resources:** coins, DNA tokens, shakes, trainer snacks, candy canes (Advent), free rolls.
- **Progress numbers on screen:** spurt bar, alter bar, Hall of Fame goal, STRENGTH, TOTAL + rank, membership tier, coach level, trainer levels, quests, Progression Road, playtime chip, LIFT-OFF chip.

## 2. Every system: job, real use, problem, verdict, change
Real use = 28 days to 2 Dec, live build, per day (~3,000 players a day). Effort S/M/L. Risk = could it break the launch.

| System | Job | Real use | Problem | Verdict | Change (where) | Eff | Risk |
|---|---|---|---|---|---|---|---|
| Training / reps | the loop | 797K rep payouts / 28 d; 400M coins | fine | KEEP | none | - | - |
| Pump (PUMPED / BIG REP) | tap rhythm on top of reps | part of reps | fine | KEEP | none | - | - |
| Stamina | pace the tapping | stamina card 2.5% tap | a wall in the first session (fixed in the Christmas build) | KEEP | none now | - | - |
| Weights & plate tiers | heavier = more EXP; plate tiers = coin sink | 672 forge buys = 83M coins (2nd sink) | plate steps give no EXP (`gains = top.gains`), only +9% coins | KEEP | later: each plate tier +5% EXP | S | low |
| **Growth Spurts** | the early ladder | GS2 -> GS3 loses 59.5%, GS3 -> GS4 61.1% | every-group rule + cap (1A); GS3 the longest | **SIMPLIFY** | TOP 1 + 2 | S | med |
| Body Alters | mid ladder + skin | 687 alters / day | the same every-group rule; alters 2-15 = skin + 15% | SIMPLIFY | TOP 3 (same rule) | S | low |
| Hall of Fame / rebirth / stars | late prestige | 103 open the choice, 1 enters / day | almost nobody gets there; stars 7-9 and 11-14 give nothing you can see | KEEP | later: each star a visible line (+5% MAX OUT is already in code: show it on the star card) | S | low |
| Trainers (roll / evolve / follow) | gacha + EXP | 10,626 rolls; biggest sink 153M | evolve = 3 copies a stage (81 for Limitless) | KEEP (best system) | TOP 4: use rolls as the reward inside the wall; later: `Trainers.EvolveCount` 3 -> 2 | S | low |
| Genetics / DNA | reroll your base | 1,495 rerolls; 1,187 token buys | fine | KEEP | none | - | - |
| Talents / Run Cards | a pick on odd alters | 496 used / 363 picked | 10 types + 18 talents is a lot for kids, but it's used | KEEP, watch | none | - | - |
| Supplements / boost items | paid + free boosts | SuppPR card 14.8% (the best card) | 16 items + 4 meals that overlap (1C) | MERGE (later) | TOP 9 now (names); later: the shop shows 4 families (EXP, Stamina, Coins, TITAN) | S / M | low |
| Meals | small coin boosts at stands | not in the sinks table (tiny) | duplicates boosts, same names | MERGE (later) | TOP 9 renames the 2 clashes; later: fold into boosts | S | none |
| Pump Shop skins | coin sink + look | 31K buys = 54M coins | fine | KEEP | none | - | - |
| Auras | look + small perks | locked tile 41 / day | fine (opens at GS3) | KEEP | none | - | - |
| Titles | collection | 68 titles | off the head now (4 Dec); fine | KEEP | none | - | - |
| Story bullies / arm wrestling | the early goals + a duel | 1,790 wrestles; 78M coins | the board counts NPC wins (a farm) | KEEP | later: count only PvP wins on the board | S | low |
| Posing show | social event every 5 min | 267 / day | prize depends on CURRENT spurts, so Hall of Famers get smaller prizes | KEEP | TOP 10 | S | low |
| Strongman Showdown | yard event every 15 min | small | score ignores strength (reps x a constant) | KEEP | later: score = reps x your rank's gains | S | low |
| Court (basketball) | side game | hidden | - | KEEP HIDDEN | none | - | - |
| Spotting | co-op bonus | small | fine | KEEP | none | - | - |
| Crews | social | 121 locked taps / day; no use event (Crew_Joined added 4 Dec) | opens at GS3 in `Progression` but the fallback text says GS1; players tap it locked | SIMPLIFY | TOP 8: open at GS1 | S | low |
| Quests / Coach Dex | guide + daily return | 3 daily quests | fine | KEEP | none | - | - |
| Daily / Advent / playtime / come-back | daily return | gifts 4,786; come-back 17% claimed | come-back reward is small (500 coins + a roll) | KEEP | later: come-back gift = 15 min 2x EXP (`Economy.ComeBack`) | S | low |
| **MAX OUT** | make strength real and used | new (event added 4 Dec) | gets weaker after growing (1B); new players don't know it exists | **FIX** | TOP 5 + 6 | S | low |
| LIFT-OFF | server event every 10 min | new | fine; flat 5,000 / 2,500 / 1,000 coins | KEEP | later: prizes = minutes of your own coin rate (M2) | S | low |
| Ranks / TOTAL | one number that never drops | new; on the player list already | rank-up gives +3% to +50% EXP; kids may not know it | KEEP | TOP 7 | S | low |
| Leaderboards (8 + walls) | show-off | - | Tallest / Alters / Biggest tie at the cap; nothing pays | KEEP | later: weekly record board per lift (L3) | M | low |
| Codes | marketing | - | fine | KEEP | none | - | - |
| Members / VIP gym | pass value | VIP = #1 seller | fine | KEEP | none | - | - |
| Gem Mine | the gym after Alter 15 | few players | all 7 weights open on entry (no weight progress) | KEEP | later: Gem weights gated by alter 16-20 | M | low |
| Golden Era | gym at Alter 8 | few | fine | KEEP | none | - | - |
| Winter Yard (Christmas) | seasonal place | launches 5 Dec | - | KEEP | none | - | - |

**Remove:** nothing. No system is a quit point in the data. The pop-ups under 1% tap were already removed on 4 Dec.

## 3. Special focus

**(1) The Growth Spurt 2 -> 4 wall.**
- The Christmas build already shortens the first 10 minutes: beach 70 -> 40 reps, GO TRAIN always on, no stamina wall, gifts every 2 min.
- The GS3/GS4 numbers themselves are unchanged in that build (levels 35 / 37), and so is the every-group rule.
- More is needed: TOP 1-4.

**(2) Overlap.**
- Rename the two name clashes now (TOP 9).
- Merging 20 boost and meal items into 4 families is a shop and inventory rework: after launch.
- Progress bars: no new bar or currency in any change below. The free roll uses the existing free-roll counter.

**(3) After Alter 15.**
- Keep the simplified 4 Dec list: rewards grow with you (M2), weekly record board (L3), then duels.
- Add: Gem Mine weights gated by alter, and plate tiers +5% EXP. Both are one-number changes, after launch.

**(4) Strength visible and used.**
- The TOTAL is already the player-list number (`LeaderboardClient` reads LiftTotal).
- The holes: MAX OUT gets weaker after growing (TOP 5), nobody is shown that MAX OUT exists (TOP 6), and rank perks aren't explained (TOP 7).

## 4. TOP 12 to build now
Ranked by effect / effort. All are safe before Sat 5 Dec 15:00 UTC, and simple: no new screens, currencies or bars.

| # | Change | Exact change | Why | Eff | Risk |
|---|---|---|---|---|---|
| 1 | **Spurt bar: a full group keeps counting, up to 120%** | `Config/GrowthSpurts`: add `GrowthSpurts.Overflow = 1.2`. In `Share`, cap each group at `Muscles.LevelFromXp(Muscles.CumXp(progress.required) * GrowthSpurts.Overflow)` instead of `progress.required`, and divide by 6 x the goal (unchanged). In `Progress`, `result.ready = GrowthSpurts.Share(result, groups) >= 0.999 and not result.maxed` (keep `met` for GO TRAIN). The server (`PlayerData.GrowthSpurt`), the HUD and milestones all read these 2 functions. | No more "stuck at 83%". Sim: the 5-machine kid goes from never finishing to 3 min a spurt; perfect play unchanged | S | med: test in Play (bar, GROW button, GO TRAIN, a milestone) |
| 2 | **GS3 and GS4 a bit shorter** | `GrowthSpurts.Stages[3].requiredLevel` 35 -> **31**, `[4]` 37 -> **34** (bonuses unchanged) | The wall spurts: sim 239 -> 210 s and 214 -> 193 s (-12% / -10%). Saves that now meet the goal get the spurt on their next join (existing batch code) | S | low |
| 3 | **Same 120% rule for alters** | `Config/Alters.Progress`: `ready = open and not locked and share >= 0.999`, where share = average of `min(CumXp(level), CumXp(required) x 1.2) / CumXp(required)` over the 6 groups. Leave the ALTER SKIP check as it is. | Same stuck feeling for ~7 h of alters; one rule for both bars | S | low |
| 4 | **The 50% mark of every spurt = a FREE TRAINER ROLL** | `SpurtMilestoneService.Check`: when milestone 2 (50%) is passed, `TrainerService.AddFreeRolls(player, 1)` and send `roll = true` in the FireClient table. `GrowthSpurts.MilestoneCoins[2]` 100 -> 0. The client toast says "FREE TRAINER ROLL". | Rolling is the most used thing (10.6K a day). The bar's middle loses 8-11% per quarter, and 100 coins next to a 22K wallet is nothing | S | low |
| 5 | **MAX OUT never gets weaker after you grow** | `MaxOut.Capacity`: per machine, `level = math.max(currentLevel, unlockLevel of machine.tiers[data.machines[machine.id].best])`. That is the heaviest weight you ever trained, saved and never lower; it comes from training, not MAX OUT, so there's no record loop. | Right now a spurt / alter / Hall of Fame drops what you can lift. Growing must feel stronger | S | low (Config only; server + client share it) |
| 6 | **Show new players MAX OUT once** | `MaxOutClient`: from Growth Spurt 2, the MAX OUT button pulses with a small "NEW" tag until the first attempt (`settings.maxOutSeen`, set by `MaxOutService` on the first Finish). No popup. | Strength used. The `MaxOut` event measures it | S | none |
| 7 | **Rank-up says what it gives** | The rank-up moment (`LiftRankService.Refresh` -> client) adds one line from `LiftRanks.Ranks[i].gains / coins`, e.g. "+8% EXP · +5% coins forever" | Ranks give real EXP, but nothing says so. A kid only chases a reward he can see | S | none |
| 8 | **Crews open at Growth Spurt 1** | `Config/Progression`: move "Crew" from the spurt 3 stop to spurt 1 (and the matching gate in `CrewService` / SideMenu tile, same number). | 121 locked-tile taps a day: kids want it. Playing with friends is what's missing (co-play 0.03 days per user) | S | low |
| 9 | **No two things with one name** | `Config/Meals`: `ProteinShake.name` -> "Gym Smoothie", `CoconutWater.name` -> "Coconut Juice" (ids unchanged, no save change) | "Protein Shake" and "Coconut Water" are each two different items today | S | none |
| 10 | **Posing prize by your best, not your current spurts** | `PosingCompService`: `PosingComp.ShowFor(math.max(data.growthSpurts, peak spurts))`. Peak = 6 once `data.alter.highest > 0` or `data.fame.stars > 0`. | Hall of Famers and alters get SMALLER prizes after a rebirth: it punishes progress | S | low |
| 11 | **Count the new events in the funnel note** | No code. Add `MaxOut`, `LiftOff` and the free roll (`TrainerRoll` source "Milestone") to the 1-week-after-launch check list in `Current State.md` | So the next audit can judge changes 1-6 | S | none |
| 12 | **Re-test the first 30 minutes in Play after 1-6** | Fresh save: GS1 -> GS4 with GO TRAIN, then once training only 4 machines. Expect GS3 + GS4 under ~8 min of lifting, never stuck. Phone-size screenshot of the milestone toast and the MAX OUT pulse | The launch gate | S | none |

Expected effect (sim, not real kids): GS2 -> GS4 time down ~10-25% for good players, and no more endless stuck bar for kids who skip a group, so the GS3 / GS4 quarter losses (24-31%) should fall the most. Check it in the Progression funnel 1 week after the publish.

## 5. LATER (after launch, one a week, data first)
1. Rewards grow with you (M2): posing, Strongman, arm wrestling, LIFT-OFF and quests pay N minutes of your own coin rate.
2. Weekly record board per lift + a crown (L3).
3. Boosts into 4 families in the shop and the inventory (EXP / Stamina / Coins / TITAN); meals folded in.
4. `Trainers.EvolveCount` 3 -> 2 (Limitless 81 -> 16 copies): only if the roll sink stays above 40% of coin sources.
5. Plate tiers +5% EXP each (today 0), so the late game coin sink also speeds you up.
6. Gem Mine weights gated by alter 16-20 (a heavier weight opens again in the late game).
7. Each Hall of Fame star card shows "+5% MAX OUT" (already in code); stars 7-9 and 11-14 get a visible line.
8. Arm wrestling board: PvP wins only. Strongman score uses your rank.
9. Come-back gift: + 15 min 2x EXP (17% claim today).
10. Duels (L1), only if 1-2 don't lift session length.

## Honest limits
- The sim is reps only: no walking, stamina or menus. Real times are longer (about 2x), but the comparisons hold.
- The "5 favourite machines" kid is a model of a kid who doesn't follow GO TRAIN, not measured behaviour.
- The live funnel is the old build. The Christmas build's own effect on GS2-4 is unknown until about 12 Dec.
