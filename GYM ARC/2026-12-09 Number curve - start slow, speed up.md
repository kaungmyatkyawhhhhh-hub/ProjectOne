---
tags: [gymarc, balance, design]
---
# Number curve: start slow, speed up (9 Dec 2026, design only)

**Owner:** "in other games the number changes slowly at start. for us its opposite."

**Live, from the research note:** the first rep showed +3.7K, there was 128K after one set and 172K after 9 minutes.

**Status:** design only. Nothing is built, and the founder OKs it before any Studio change.

**Sim:** `Calc/number_curve_sim.py`, output in `Calc/number_curve_sim_results.txt`. It is built from the live config (v3401, read-only).

## 1. The real curve (what a normal free player sees)
Formula (Config/Gains.PerRep): EXP per rep = 34 × 1.095 × step gains × (1 + spurt bonus − 1 + boosts) × quality × gym × alter ÷ (1 + level/50), shown × 98.

| min | level | stage | EXP per rep (shown) | rep as % of the HUD total |
|---|---|---|---|---|
| first rep | 0 | – | 6.4K (live 3.7K) | 179% |
| 1 | 2 | – | 6.2K | 8.8% |
| 5 | 9 | – | 9.0K | 2.2% |
| 10 | 17 | GS1 | 12.5K | 1.2% |
| 20 | 33 | GS3 | 25K | 0.8% |
| 30 | 55 | GS6 | 55K | 0.8% |
| 45 | 88 | GS6 | 57K (flat) | 0.35% |
| 60 | 122 | Alter 1 | 106K | 0.35% |
| 120 | 360 | Alter 2 | 1.4M | 0.56% |
| 480 | 1,640 | Alter 15 | 0.8M (falling) | 0.017% |

**What it shows:**
- **The EXP per rep does grow.** It goes from about 6K to 1.4M, roughly ×200, over two hours. The game doesn't actually slow down; it starts at the top.
  - The very first rep already shows thousands, because the screen shows muscle xp × 98.
  - Each rep is a big share of a tiny total at first (179%, then 9% after one minute), and that share collapses: 1% by 10 minutes, 0.35% by 1 hour, 0.02% by 8 hours.
  - The HUD number is all the player watches, so it feels like it slows from minute 1.
- **The slowdown cancels the growth twice:**
  - **GS6 → Alter 1 (27 to 52 min):** EXP per rep stays flat at about 55–57K for about 25 minutes. Nothing gets bigger.
  - **Alter 1 → Alter 2:** 65 minutes, the longest gap.
  - These plateaus sit right where the funnel loses players. GS2→GS3 losing 71% fits the same pattern: there, the share each rep adds falls from 1.2% to 0.8%, and the body barely changes.
- **Past about 4 hours, EXP per rep falls** (1.2M → 0.8M), because the slowdown beats the weight steps. The plate fix (`Calc/Plate pace (8 Dec).md`, +×1.9 a tier) is what carries a player through that stage.
- **The body is flat between spurts.** Height only changes at a Growth Spurt. The muscles do grow with level, but a jump of 5–20 levels between spurts is hard to see (9 minutes at 4'0" showed nothing).
- **Model caveats:**
  - GS1 lands at 5 minutes in the model; the live target is 2. The model treats all 18 muscles as one average muscle, so absolute minutes are only rough.
  - Alters here need only the level; their other costs are not modelled.
  - Plates are not in this sim (see the plate sim).
  - The SHAPE of the curve is what this model gets right.

## 2. Proposal
### (a) STR per rep, display only
- Each rep shows **+STR = that rep's EXP ÷ 3,630**, rounded. 3,630 is the live first rep: 37 xp × 98.
  - The first rep reads **+1 STR**.
  - By the curve above: +2 at 10 min, +4 at GS3, +9 at GS6, +17 at 1 hour, about +200 at 2 hours. It starts slow and speeds up, like Power Lifters' +1 → +77.
- The HUD total becomes STR (the same number ÷ 3,630): about 35 after the first set instead of 128K.
- Plate gates and prices are shown in STR too (250M EXP shows as 69K STR).
- **Saves, the EXP economy, gates and coins stay exactly as they are.** Only the label and the divisor change on screen. Leaderboards divide by the same number.
- **The worked muscle, in cm, once per set (not per rep):** the set summary on leaving shows "+0.4 cm CHEST". The cm come from the body scale BodyService already applies, so they are true to what the avatar shows.
- **Gold BIG REP:** the ×3 rep shows "+3 STR" in gold, so the multiplier is felt as a bigger number, not a bigger K.

### (b) Make the speed-ups visible, and soften the early slowdown
**Visible multipliers (no economy change):**
- Under the rep number on the machine HUD, one line of plain outlined text lists what multiplies the player now. For example: `GROWTH x4.3 · GYM x2.5 · ALTER x3.25 · ★ x2`.
- Each new item flashes once when it arrives: a Growth Spurt, a gym, a plate tier, an aura, a star.
- The rep number really does jump at that moment (GS6: +4 → +9 STR), so the player sees why.
- Kit text only; no code-drawn chip.

**FADE (an economy change, small):**
- **The change:** the slowdown halves at level 100 instead of 50, but only up to level 150. Between 150 and 346 it blends back to the live curve.
- **What doesn't move:**
  - Plates start at 346, so plate pace and the Calc plate sim don't change.
  - Late game (Alter 15) is within ±3%.
- **Growth Spurt goals are retuned so every spurt keeps its live minutes:** 9 / 20 / 31 / 34 / 41 / 47 become **9 / 22 / 34 / 38 / 47 / 54**.

| | NOW | FADE |
|---|---|---|
| GS1 … GS6 | 5.3 / 11.9 / 18.7 / 20.5 / 24.3 / 27.0 min | same |
| EXP per rep at 30 / 45 / 60 min | 55K / 57K / 106K | 83K / 153K / 228K |
| STR per rep at 30 / 45 / 60 min | +9 / +9 / +17 | +13 / +24 / +36 |
| GS6 → Alter 1 | 24.6 min (flat plateau) | **15.3 min**, still rising |
| Alter 1 → Alter 2 | 65 min | **44 min** |
| Plates (L ≥ 346) | live | identical (slowdown 0.1263 = 0.1263) |

**Saves rule:** never take away what a player has.
- A spurt already done stays done.
- A save that already meets the OLD goal for its next spurt keeps the old goal for that spurt (a "goalsV" field, like Alters.GoalsVersion).
- A player mid-spurt with a higher goal gets faster reps, so it takes about the same minutes.

**Check before building:**
- Alter coin prices against the coin income at the new Alter 1 / Alter 2 times.
- The impatient-kid sim on the first 30 minutes.

### (c) Honest monetization, simple
- **The multiplier line makes what players paid for visible.** A 2× EXP pass shows as `PASS x2` in the line, and an aura as `AURA x1.1`. Nothing new is sold.
- **The Robux prompt shows the real STR per rep before and after the purchase** ("+17 → +34 STR a rep"): true numbers, no fake ones.
- **No item gets weaker.** STR is a label, and FADE only makes early reps faster.
- **The rule stays:** never take away what was earned, and no Robux skips.

## Order (one change per publish, measured on the 5-min stay and funnel step 09)
1. STR display plus the multiplier line (display only, reversible).
2. FADE plus the retuned GS goals with the goalsV grandfather rule, after the alter-coin check.
3. The cm-per-set summary, together with the set summary of the core-loop note.

## Status (9 Dec, founder)
- Plan and order approved: STR display + multiplier line first; FADE after the alter-coin check + impatient-kid sim.
- PARKED: the owner said nothing goes in until they say continue (bug wave + publish first). The founder will send the go.
- Build notes for then:
  - the multiplier line is plain outlined text (no pills);
  - "+STR" replaces the EXP rep pop: ONE number on screen per rep, never both. Test that they don't clash.

## STEP 1 build plan (9 Dec, owner GO; applies after the step-0 publish)
Items from the MASTER list STEP 1 "Numbers", plus the three worst tutorial steps. I'm 2nd in the step-1 Studio chain. Everything below is ready to apply.

### N1. Small numbers per rep, display only (MASTER: "+1 STR", "display-first")
**The unit.**
- One rep on the first weight = **1**. Add `Muscles.RepUnitXp = 37`: the first rep's raw xp, 34 × 1.095.
- Add `Muscles.Small(exp)` = shown EXP ÷ (37 × 98.04 = 3,627).
- Add `Muscles.FormatSmall(exp, digits)` = `FormatExpShort(Small(exp))`. It never shows "+0" on a rep: a main rep below 1 shows as "+1".

**The word is EXP, not STR.**
- The baked store art sells "2X EXP" (DoubleGains, AutoGainsPack, VIP tiles), and about 40 boost texts say "+% EXP".
- Rescaling the NUMBER keeps every one of them true. Renaming the unit would leave baked art saying EXP next to a STR number.
- The real unit comes from the cm pop (N2).
- If the founder or owner wants the word STR, it is one more pass over the strings, but the art would need a redo.

**Saves, the economy, gates, coins and the stored leaderboard values stay as they are.** Only the formatting call changes, at these display sites (Studio v3401 lines):

| Where | Now | After |
|---|---|---|
| MachineClient 2828 per-muscle rep pop | `FormatExpShort(amount)` | `FormatSmall(amount)`. **Main muscle only per rep**, so one number is on screen; helpers show their cm at set end (N2). Founder: one number only. |
| MachineClient 3743-3756 set / BIG / fallback popups | `FormatExp(shown)`, set total `FormatExpShort(setGain)` | `FormatSmall`; set end: "+12 CHEST · +0.4 cm" |
| MachineClient 3123-3128 goal line, 3424 levelFlash | EXP | small |
| TopBarClient 168 top pill | `FormatExpShort(TotalExp)` | `FormatSmall(TotalExp)` |
| TutorialTapsClient 134 | "+EXP" | "+1" (real value) |
| BodyMapClient 305, StatsLabelsClient, ProfileClient, CrewClient 234, NextGoalClient, ProgressClient, RoadClient, HallChoiceClient | EXP values | small |
| PlateForgeUI 121/307/325, PlateRack 379, AltersPanel 554, PumpShopClient 780 (gates and goals) | EXP values | small. The same divisor, so "needs 69K" matches the pill |
| Titles 19, Quests 15/25 (text), Leaderboards 62, ShowOffService 142, HallOfFameService 369, PlayerData 973 | EXP values | small (display only; the stored numbers don't change) |
| AdminService / AdminPanel | raw EXP | **unchanged** (an admin tool, raw units) |

### N2. "+0.4 cm CHEST" once per set
- At set end (MachineClient setDone), the cm come from the change in that muscle's body scale. Read it from the same Body module BodyService applies, before and after the set, so it is the avatar's true change.
- It shows as plain outlined text next to the set total.

### N3. Soften the diminish (FADE)
**The formula, in Config/Gains.PerRep, only while `alter.highest < 2`:**
- diminish = live × (1 − w) + soft × w
  - live = 1 / (1 + L/50)
  - soft = 1 / (1 + L/100)
  - w = 1 up to L150, falling to 0 at L346.
- The plates (L ≥ 346) and everything from Alter 2 on are identical to live.

**GS goals:** 9 / 20 / 31 / 34 / 41 / 47 become **9 / 22 / 34 / 38 / 47 / 54**, so GS1-GS6 keep their minutes.

**Grandfathering:** add `data.gsGoalsV = 2` for new saves. An old save keeps the OLD goal for any spurt whose old goal it already meets (like Alters.GoalsVersion). Nobody loses a spurt or waits longer.

**Sim with the alter reset (KeepShare 25%) modelled** (`Calc/number_curve_sim.py`):

| | NOW | FADE (until Alter 2) |
|---|---|---|
| GS1-GS6 | 5 / 12 / 19 / 21 / 24 / 27 min | same |
| GS6 → Alter 1 | 25 min | **15 min** |
| Alter 1 → Alter 2 | 82 min | **57 min** |
| Alter 2 → 3 … 14 → 15 gaps | 21-54 min | **identical** (everything is just 35 min earlier) |
| rep at 45 / 60 min (small units) | +9 / +12 | +16 / +26 |
| coins earned by 1 h / 2 h / 8 h | 19.0K / 59.6K / 504K | 20.4K (+7%) / 72.6K (+22%) / 529K (+5%) |
| plate pace | live | identical (the plate sim is unchanged; diminish at L346 = 0.1263 in both) |

**Economy check:**
- **Alters cost no coins** (Config/Alters: SkinsForCoins = false; goals only), so there is no alter-coin price to move.
- **Coin prices are fixed and coin income is per rep (step coins 2 → 30).** FADE gives up to +22% coins around the 2-hour mark, because players reach heavier steps sooner. It is +5-7% at 1 h and 8 h.
- That brings the Pump Shop, trainer rolls and plates about 35 minutes earlier, with no price change needed.

### N4. Show the speed-ups (MASTER: "gains x3!")
**The line:** one line of plain outlined text (Kit.Text, no pill) under the rep number on the machine HUD: `GROWTH x4.3 · GYM x2.5 · ALTER x1.3 · BOOST x2`.
- **Its parts are read from what PerRep already uses:**
  - GrowthSpurts.GetBonus;
  - the machine gym's gainScale;
  - Alters.Bonus × (1 + HallOfFame.ExpOf);
  - the GainsBoost attribute.
- A part at x1 isn't shown.
- A new part (or a bigger one) flashes once: scale bounce plus gold.

**The GROW moment:** the first rep after a Growth Spurt, a new gym, a plate tier or an aura shows "GAINS x3!" once, centre-high, through `UIBus.ClaimMoment`, so it never stacks on another popup.

### N5. The height in the top pill moves (MASTER: "stayed 4'0" for 9 min")
- Add `GrowthSpurts.LiveHeight(data)` = the spurt height + **40% of the gap to the next spurt × that spurt's bar share** (GrowthSpurts.Progress/Share).
- The pill shows it to one decimal: 4'0" → 4'0.4" → … → 4'1.6". At the spurt, the remaining 2.4" still jumps, so the spurt keeps its big moment.
- The pill and the avatar use the same value (BodyService height from LiveHeight at set end), so the number is true to the body. Settings' fixed heights are unchanged.
- At 6'0" or more (alters) it's unchanged.

### N6. Worst tutorial steps (from the data check: 03 = 20-24 points lost since 8 Dec; 09 = 8.9%; 10-12 = 4.8-8.7)

| Step | Fix |
|---|---|
| **03 walk to the Flat Bench** | A brand-new player's character spawns AT the Flat Bench: Onboarding.TutorialSpot, a CFrame in front of the bench seat, facing it. Placed by code from the bench's pivot; the owner's layout is not touched. The first step becomes "Tap TRAIN". This is placing the spawn, not a move during play (keeps the owner's 8 Dec "the game never moves you"). |
| **09 2nd muscle (Crunch)** | 5 → 3 reps, like the squat. The GO TO CRUNCH BENCH button shows at once (the "Tap STOP, then…" line goes). N2's "+cm CORE" at the end of the set is its reward. |
| **10-12 3rd muscle + goal** | The Pull-Up leaves the tutorial. Its 5 reps go into GO TRAIN, so the goal comes one walk sooner. The GS1 bar share at the goal stays about 62-73% (the same reps, on the lowest group). |

**Kid sim** (`Calc/number_curve_kidsim.py` on the calibrated earlygame model; output in `number_curve_kidsim_results.txt`):

| Version | 1 min | 5 min | 15 min | mean |
|---|---|---|---|---|
| live 8 Dec (walk to the bench yourself) | 68% | 52% | 12% | 6.7 min |
| + numbers (N1/N2/N5) | 67% | 52% | 17% | 6.9 min |
| + F03 start at the bench | 92% | 71% | 19% | 9.1 min |
| + F09 + F12 | 93% | 72% | 19% | 9.1 min |

- **F03 is the big one** (+21 points at 5 minutes alone). The numbers help later (+5 at 15 minutes). F09 and F12 are about +1 each.
- This is a model with guessed weights. The truth is the funnel steps 03 / 09 / 10-12 a week after the publish.

### Order inside the hold
1. N1 + N2 + N5 (display).
2. N4 (the line).
3. F03 / F09 / F12.
4. N3 FADE + gsGoalsV last.

Each part: patch-file check → Play on a fresh save and on a GS6 save → phone screenshots next to the Store → tick in MASTER with the version.

## Plate Shop wall check (9 Dec, founder: "72 taps → 1 plate", "NEED 237M MORE EXP")
**The cause: two different measures.** Read from Config/PlateTiers and PlayerData.BuyPlateTier, v3401.
- **BUY tier k** checks the **top-bar total**: all 18 muscles added up, against 12.4M / 250M / 500M / 1B / 2B / 4B / 8B / 16B.
- **USE a step** checks **one muscle's level** (the machine's main muscle): tier 1 step 1 = L390; tier 2 step 1 = L1631; up to L13,111.
- An Alter keeps 25% of every muscle's EXP, and the Alter goals stop at L880 (Alter 15). So a muscle never gets near L1631 while a player is altering.

**Sim** (`Calc/plate_wall_check.py`; normal free player, 10 h of lifting):

| Plate | can BUY at | can USE step 1 at | wait |
|---|---|---|---|
| 100 LB | 39 min (before Alter 1) | 184 min (Alter 3) | **145 min of owning a plate that does nothing** |
| 120 LB | 161 min (Alter 2) | **never in 10 h** (needs L1631) | – |
| 140 / 160 / 180 LB | Alter 7 / 13 / 15 | never | – |
| 200-240 LB | never in 10 h | never | – |

- "NEED 237M MORE" is the 120 LB buy check (250M total) seen by a player at about 13M: 2-3 hours away, with nothing on the button to say so.
- FADE moves each of these about 35 minutes earlier, but doesn't fix the mismatch.

### Fix A: honest shop (small, safe, in my step-1 hold)
- **One measure for buying:** the shop and the server check your **best machine's main-muscle level** against **that tier's step 1** (the same thing the machines check). The top-bar total is no longer used. "Bought" then always means "usable".
- **The button shows how far, not a big number.** A kit bar (Kit.Bar) shows the muscle's EXP toward step 1, with "~25 MIN" from your EXP per minute over the last 5 minutes. A tier past the alter cycle reads "OPENS AFTER ALTER 15" in plain text, with no BUY tap.
- **No save loses anything.** Owned tiers stay owned. A save whose top-bar total already met the old buy check keeps that tier buyable (grandfathered).

### Fix B: plates on the alter ladder (the "one session at each stage" ask; owner's call, because it moves the 4 Nov / 8 Dec plate gates)
**The ladder.** Tier k's 13 steps run between Alter goals: 100 LB 346→380, 120 LB →426, 140 →473, 160 →534, 180 →581, 200 →632, 220 →767, 240 →880. So every tier opens in the Alter climb you're on. A step once lifted stays usable after an Alter (MaxStep keeps progress.best, 9 Dec).

**Tier open times (NOW / FADE):** 100 LB 159 / 124 min, 120 LB 182 / 147, 140 LB 201 / 166, 160 LB 231 / 196, 180 LB 253 / 219, 200 LB 278 / 243, 220 LB 290 / 255, 240 LB 294 / 259. That is one tier every 1-2 Alters (20-45 min), so the next plate is always within one session.

**EXP a tier must be small here, or the Alters collapse:**

| Gains a tier | Alter 8 | Alter 12 | Alter 15 |
|---|---|---|---|
| ×1.9 (live rule, smoothed per level) | −31 | −80 | **−179 min** |
| ×1.15 | −13 | −36 | −93 |
| **×1.10 (pick)** | −9 | −26 | **−70 min (−15%)** |
| ×1.05 | −5 | −15 | −41 |

- With ×1.10, 240 LB pays ×1.95 a rep. It shows in the multiplier line as `PLATE x1.9`, and each tier flashes "GAINS x1.1!".
- **Legends keep what they own.** Above L880, a plate step pays the max of the new ladder and the live 8 Dec formula (×1.9 a tier at its old gates). So a Hall of Fame / LEGEND save on big plates never gets less EXP a rep.

**Order.** Fix A goes in my step-1 hold. Fix B waits for the owner's OK on the gates, then a full plate + alter pace re-sim (`plate_pace_sim.py` + this file) before building.

### Fix B gate (founder approved Fix B at ×1.10, with the gate: no EXP/min or owned plate gets worse, and Alter 15 moves ≤ 15%)
Source: `Calc/fixb_gate.py`; output in `fixb_gate_results.txt`.

**The pay rule per step.** Step i pays the live 8 Dec gains (×1.9 a tier) once the muscle meets its OLD gate. Below that it pays the new ladder's gains, and it is usable from the NEW (lower) gate. The best liftable step is never under live.

**Checks 1 and 2: no EXP/min or owned plate gets worse.**
- **Every level 346-20,000, all tiers owned: new < old nowhere.**
- Players in the alter cycle gain: ×1.10 at L380, ×1.36 at L600, ×1.52 at L880, ×1.02 at L1,700.
- At L2,500 and above it is identical to live: ×1.00 at L5,000 / 13,111 / 18,058.
- Owning fewer tiers: each step is usable from the lower of the two gates and pays the better of the met rules, so it is never worse.

**`plate_pace_sim.py` re-run:** live (8 Dec AFTER: 240 LB in 76 min for the late player) is unchanged above L1,700. Below that the new ladder only adds. So that player is the same or faster.

**Check 3: Alter 15 against TODAY** (live with the free 100 LB owned: Alter 15 at 440 min; no plates: 473 min). FADE ships in the same step, so it counts.

| Gains a tier | Fix B only | FADE + Fix B |
|---|---|---|
| ×1.10 | −8.3% | **−16.2% ✗ (over 15%)** |
| **×1.07** | −4.5% | **−12.4% ✓** |
| ×1.05 | −1.7% | −9.6% |

**→ Build ×1.07 a tier, not ×1.10.** ×1.10 only passes without FADE. 240 LB pays ×1.72 a rep on the ladder; legends keep ×1.9 a tier.

The multiplier line shows `PLATE x1.7`, and each new tier flashes "GAINS x1.07!" (shown as "+7%").
