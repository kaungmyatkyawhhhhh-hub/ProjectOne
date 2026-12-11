---
date: 2026-12-10
type: calc
game: GYM ARC
status: done (offline model; batch 3 not built)
by: progress-bars worker for the founder
---
# Batch 3 kid sims: overstimulated + impatient kid, the whole set on top of batch 1+2

Code: [[batch3_kidsims.py]]. Results: `batch3_kidsims_results.txt`. 2,000 kids per version and scene, ages 6-12. Attention slots: 2 at age 6, 3 at ages 7-9, 3.5 at ages 10-12. Reading speed runs from 1.2 words/s (age 6) to 3 words/s (age 10+).

Kids are BLIND: a message counts only if its on-screen words can be read in time (words / speed + 0.5 s).

There are two 10-minute scenes:
- **EARLY:** from joining the game. The tutorial runs 0-3 min. Growth Spurts land at about 1:50 (GS1, inside the tutorial), 3:30 (GS2), 7:00 (GS3) and 9:40 (GS4). There are 4-6 new personal bests.
- **MID:** Alter era. 2 Alters, 3 daily quests, 1 Blizzard and 2-3 new personal bests.

The moment gate is modelled as the live UIBus code: one popup at a time, a 1.5 s gap after each, and none in a set's first 2 s. A popup the player starts never waits.

**This is a model.** The weights, reading speeds and how often things fire are estimates from the specs. Everything is offline, and nothing was Play-tested (owner rule). The owner's own play is the real check.

## Sources and specs used
- **Perfect rep + needed muscle:** `Art/PerfectRep/README.md`.
- **Flex moment:** shared note `flex-moment-plan.md`.
- **STARTER DNA:** playtime's note `playtime - STARTER DNA ready.md`.
- **Gene spin:** `2026-12-10 Gene rework - study + design.md`, section 5, step 4 (2.5 s spin, names flash in rarity colours).
- **PR attempt:** plates-too-heavy's `pr_sim2.py` (5 s tap meter, +0.18 per tap, banner + NEW PR word, floor crack). The written spec wasn't in the vault. I asked plates-too-heavy to confirm these numbers; no reply yet.
- **Next small win:** my own plan (it replaces the needs text in the NEXT card, text only, holds ≥ 20 s, not in the first 3 min).
- **All 3 daily quests:** +1 gene roll.

## Versions (each adds one change on top of the previous)
| Version | Overload s/10 min (early / mid) | KEY missed, age ≤7 (early / mid) | Kids with a flash fail | Un-asked block s (early) | Blocks longer than the kid's patience, per kid (early / mid) | Longest gap with nothing new, s (mid) |
|---|---|---|---|---|---|---|
| V0 batch 1+2 only | 7.8 / 0.7 | 35% / 32% | 0% | 16.0 | 0.00 / 0.67 | 136 |
| **V1 + batch 3 as specced** | **30.7 / 4.0** | **53% / 42%** | **100%** | 28.1 | 0.65 / 0.89 | 75 |
| V2 PR attempt = one beat: holds the gate, the rank line sits in its result, no perfect window during it | 24.2 / 1.1 | 33% / 17% | 100% | 28.1 | 0.66 / 0.89 | 75 |
| V3 all-3 quests: "+1 ROLL" on the claim line, no FREE ROLL card | 24.2 / 1.1 | 33% / 12% | 100% | 28.1 | 0.66 / 0.90 | 76 |
| V4 gene spin: names change on a steady backdrop, spins 2-5 at 1.0 s, a tap skips | 23.5 / 1.1 | 33% / 12% | **0%** | 25.4 | 0.51 / 0.90 | 76 |
| V5 PR attempt: never in the first 3 min, at most 1 per 3 min, only at a new plate tier | 20.1 / 0.8 | 40% / 21%* | 0% | 25.5 | 0.55 / 0.91 | 75 |
| V6 needed-muscle marker and glow OFF in the tutorial | **6.9** / 0.8 | 32% / 21% | 0% | 25.5 | 0.55 / 0.91 | 75 |
| V7 STARTER DNA line 4 s (was 2.4 s) | 6.7 / 0.8 | 30% / 21% | 0% | 25.3 | 0.50 / 0.91 | 75 |
| V8 RANK UP folds into EVERY new PR (one line, not a 3.5 s card) | 6.1 / 0.7 | **19% / 11%** | 0% | 25.4 | 0.54 / 0.89 | 76 |
| V9 no perfect window for 2 s after a NEW PR | **6.0 / 0.7** | **19% / 10%** | 0% | 25.4 | 0.49 / 0.89 | 75 |

\*V5 goes up because personal bests that are no longer attempts bring back the old RANK UP card. V8 fixes that.

**What's left at V9:**
- **Login streak card at join (batch 1+2):** 64% missed by kids aged 7 and under. It is 10 words and lands on the tutorial.
- **STARTER DNA line:** 58% missed by kids aged 7 and under, even at 4 s. It should wait for a tap.
- **Grow cutscene:** 31% missed by kids aged 7 and under. GS1 happens in the tutorial, and the guide arrow stays up during the cutscene.

The first and third are batch 1+2 issues, not batch 3.

## Each item: pass or fail
| Item | As specced | With the fixes | The fix (must ship with the item) |
|---|---|---|---|
| **Gene rework: the spin** | **FAIL (hard).** Names "flash in rarity colours": about 8 colour changes in 2.5 s, which is more than 3 flashes a second (photosensitivity rule). | PASS | The names change on a steady backdrop: no backdrop or full-screen colour flashes. It slows down at the end, and only the final gene gets one colour bloom. Spins 2+ take 1.0 s, and a tap skips. |
| **STARTER DNA after GS1** | FAIL (impatient + missed). The 2.4 s line, "STARTER DNA! 5 free rolls", is too short: 100% missed by kids aged 7 and under. The forced Genetics screen costs the kids who wanted to lift about 11-17 s (0.5 blocks longer than their patience, per kid). | PASS (borderline) | The line waits for a tap (or at least 4 s). The first roll auto-spins. Then **ROLL 4 MORE** or **LATER**: the rolls stay, with a count on the Genetics button. It opens only off-machine, at a calm moment (already in the spec). |
| **Perfect rep** | PASS on its own. It is the best impatient-kid item: in the MID scene it cuts the longest gap with nothing new from 136 s to 75 s. It FAILS together with the PR attempt (two tap rules on one machine: 500-650 overlaps per 2,000 kids). | PASS | No window while a PR attempt is up or for 2 s after a NEW PR word. The window also checks the PR attempt, not only UIBus.MomentBusy. |
| **Needed muscle** | FAIL in the first 3 min. In the tutorial its gold marker and body glow are a second pointer next to the guide arrow: early overload goes from 20 to 7 s / 10 min once it's off. | PASS | Off during the tutorial and the first 3 min (the guide arrow owns that). After that it's a steady glow: no new popup, no weight. |
| **PR attempt** | **FAIL.** It isn't a moment, so it isn't gated. The same lift fires the RANK UP card (LiftRankUp) on top of the meter. 71% of PR attempts are missed by kids aged 7 and under (early). It can fire in the first 3 min (owner rule). | PASS | (1) It is a moment the player starts himself: it never waits, but holds the gate until its result has shown. (2) The RANK UP line goes inside its result: "NEW PR! 135 LB · RANK 12". (3) No perfect window during it. (4) Never in the first 3 min, at most once per 3 min, only at a new plate tier. Other personal bests keep the plain NEW PR word. |
| **Next small win** | PASS. It is text in the existing NEXT card, with no weight and no collisions. | PASS | Keep: it holds ≥ 20 s, never shows in the tutorial or the first 3 min, and is hidden while any moment is up. |
| **Flex moment** | PASS if it is in UIBus's moment list (the plan says it is). Without that, the Favorite prompt lands on it (the first run of the model had flex × like prompt). | PASS | Keep the FlexMoment GUI in the moment list. 1.6 s, any tap skips, no card in v1 (the plan's own kid-sim result). |
| **All 3 daily quests = +1 gene roll** | FAIL if it also brings up the FREE ROLL card: toast + card for one reward, 77% missed by kids aged 7 and under. | PASS | Give a DNA token (gene roll), never `freeRolls` (trainer), so RollNowClient's card never opens for it. Show it as one line on the claim toast ("ALL 3 DONE! +1 ROLL", 4 s). |

## Collisions with the moment gate (UIBus)
1. **PR attempt × RANK UP:** the attempt isn't in `MomentBusy`, and LiftRankUp fires from the same lift, so the meter and the card stack. Fix: PR attempt fix (1) and (2) above.
2. **Perfect window × PR attempt:** the perfect window checks only `UIBus.MomentBusy()`, and the attempt isn't in it. Fix: the attempt counts as busy for the window.
3. **Genetics screen (STARTER DNA) × gated cards:**
   - `MomentBusy` doesn't count the Genetics window.
   - A MiniOffer (FREE ROLL, roll heartbeat) or the next Blizzard banner could open over it.
   - The Favorite prompt waits for windows, so it is fine.
   - Fix: while Genetics is open for STARTER DNA, it counts as a moment (`MomentOn`).
4. **Flex × Favorite prompt:** fine only while FlexMoment is in the moment list.
5. **RANK UP × Blizzard start:** both are gated, but the old path fires RANK UP straight from the lift. Folding RANK UP into the NEW PR line (V8) removes it.
6. **Set-start hold:** none of the batch-3 items waits on it. The PR attempt and perfect rep are the player's own actions, and the others are text. OK.

## The worst 3 moments (V1, before the fixes)
1. **Mid-set PR at a new plate (early, ~4-5 min).**
   - The PR ATTEMPT meter is up (5 s, tap to fill).
   - The RANK UP card comes in on top.
   - A perfect window glows on the chest one rep later, asking for a different tap.
   - Then the NEW PR word.
   - Load 3.5-4 for a 3-slot kid. This is the 71% missed case.
2. **GS2 then the chapter (early, ~3:30-4:00).**
   - Grow cutscene, then flex.
   - The FREE ROLL card (25% step).
   - The STARTER DNA line, then the Genetics screen with 5 spins whose names flash in colours (a flash fail).
   - The like prompt is waiting behind them.
3. **Third quest done (mid).**
   - QUEST DONE toast, claim toast, "+1 ROLL" toast and a FREE ROLL card, all for one reward.

## The impatient kid
- **Gaps:** batch 3 doesn't add dead time. Perfect rep fills the MID scene: the longest gap with nothing new goes from 136 s to 75 s. Next small win (text) gives the kid a goal in view, which the model doesn't count.
- **New waiting:**
  - the flex, about 1.2 s per spurt or alter (a tap skips);
  - the STARTER DNA screen, for the ~40% of kids who'd rather lift. The LATER button fixes that.
- **Not fixed by batch 3:** the EARLY scene still has a ~100 s gap between GS2 and GS3 for every kid (batch 1+2 pacing).

## Recommendation for the founder's gate
- **Ship all 7 items, each with its fix.**
- **Don't ship as specced:**
  - the PR attempt (needs all 4 fixes);
  - the gene spin colour flashes (hard fail);
  - STARTER DNA without LATER and with the 2.4 s line.
- **Workers to tell:**
  - ui-polish: the spin;
  - playtime: STARTER DNA's line, LATER, and the Genetics screen as a moment;
  - lift-vfx: the perfect window rules and the needed marker off in the tutorial;
  - plates-too-heavy: all 4 PR attempt fixes;
  - progress-bars: the all-3 roll as a DNA token on the claim line.
- **Batch 1+2 notes (not batch 3):**
  - the RANK UP card (3.5 s, 5 words) is missed by 88% of kids aged 7 and under: V8 fixes it;
  - the login streak card at join lands on the tutorial;
  - the tutorial guide arrow stays up during the GS1 cutscene.

## Update: PR attempt real spec (plates-too-heavy, 10 Dec; code `GYM ARC/Patches/PRAttempt/PRAttempt.luau`)
The built PR attempt already covers fixes (1), (4) and most of (2):
- It starts only if `UIBus.MomentFree("PRAttempt", true)`, and it holds `TakeMoment` every frame while it runs.
- It adds no new piece: the card's Reps line reads "LOCK IT OUT! N%".
- It never fires in the first 3 min, the tutorial, or under Auto. It fires once per new plate tier, so at most 7 in the whole game (about 0-1 per 10 min).
- A success leads to the existing NEW PERSONAL RECORD banner (TopClaim "Record"). At most 2 stings in 2 s and 1 flash.

That is the sim's V5 behaviour or calmer, so **PR attempt: PASS as built**, with two checks left:
1. **The perfect window must not open during an attempt.** PowerRing checks `UIBus.MomentBusy()`, and MomentBusy does NOT see a moment *claim* (`TakeMoment`). So the window can still open on the attempt's tap meter (two tap rules). Fix in lift-vfx's patch: skip the window while `not UIBus.MomentFree("PerfectRep", true)`, or while the player's `PRAttempt` flag is on, and for 2 s after a NEW PR.
2. **RANK UP card vs the NEW PERSONAL RECORD banner on the same lift.** If LiftRankUp still opens its own card, fold the rank into the PR banner line (V8), or let it wait behind TopClaim "Record". plates-too-heavy should confirm which it does.

**Closed (plates-too-heavy, later 10 Dec):**
- The attempt sets `UIBus.MomentOn` from its start until its result has shown (+4.6 s after a lockout, +2.2 s after a miss), so the perfect window waits through `MomentBusy` (check 1).
- A RANK UP within 3 s of any NEW PR folds into the banner line "135 LB · RANK X", with no card (check 2).
- It never fires in the first 3 min, at most once per 3 min, and only at a new plate tier.
- All 4 PR attempt fixes are in.

**Login streak card (correction):** the live card already waits for the tutorial and its chapter to end, then 3 s off the machine (DailyClient ~l.924). The sim put it at join, so its 64% miss is a model artifact. Hold #8 adds `UIBus.MomentFree("Streak")` to its condition, so it also waits for the moment gate.
