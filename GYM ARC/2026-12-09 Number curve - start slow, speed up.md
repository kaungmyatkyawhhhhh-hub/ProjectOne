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
