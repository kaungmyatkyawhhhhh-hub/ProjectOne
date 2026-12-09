# Gene rework: revenue sim (10 Dec 2026)

Ask (founder): run the revenue sim for the gene rework. The design is [[2026-12-10 Gene rework - study + design]], and the prices are [[Decisions]] "10 Dec (late): gene roll prices":
- 99 / 249 / NEW 10-pack 699 R$;
- coin roll 8,000;
- free rolls ~0.8/h → ~3/h, plus 5 STARTER rolls after GS1;
- the offer only on the Genetics screen at 0 rolls.

Calibrate to 4-8 Dec, compare DNA Robux/day today vs after, and pick a coin price if free rolls cut paid rolls.
Files: `Calc/gene_rework_revenue_sim.py` (the model), `Calc/gene_rework_revenue_sim_results.txt` (the run). By payer-conversion.

## Answer
- **DNA Robux goes UP, not down: ~R$20/day → ~R$60/day** (mid habit). It goes up in every habit setting.
- **Free rolls do not cut paid rolls in this model.**
  - More free rolls mean more kids open Genetics, get the habit, and hit "0 rolls, want more". That is the only buy moment.
  - So the GET ROLLS card shows **about 2.2x as often (37 → 82 a day)**.
- **No coin-price change is needed. Keep 8,000.**
  - Across 8k / 12k / 16k / 25k, Robux/day moves only inside the noise (no trend). A higher coin price doesn't move Robux.
  - What it does change is how many rolls kids get from coins.
- **What 8,000 does change:** coin rolls go from ~21 to ~440 a day. It becomes a big coin sink, as the design wants.
  - Watch the coin packs: at parity (Huge 80,000 = 10 rolls = 699 R$) some kids may buy coin packs to roll. The model doesn't include coin-pack Robux.
  - That is upside, not a loss.
- **The money is small either way:** +R$40/day ≈ +17% on today's ~R$241/day total. The gene rework is a retention and habit feature first. It can't fix sales on its own: the Store and the buy points are the bigger lever ([[Calc/2026-12-10 Zero sales - cause]]).

## Calibration (today's build, 4-8 Dec level)
| | sim (median) | target (data) |
|---|---|---|
| DAU | 1,293 | 1,314 (4-8 Dec avg) |
| DNA Robux/day | R$20 | ~R$17-35: 28-day DNA ≈ R$875-1,000 of R$14,554 dev-product Robux, ~6-7% of R$241/day; or 875/28 = R$31 |
| DnaNeed (0-token buy card) shown/day | 37 | ~32: 4 Dec snapshot, 74/day at ~2.3x today's players |
| tokens bought with coins/day | 21 | ~17: 1,187 in 30 days at ~2.3x players |

Knobs after calibration:
- 5% would-be payers, wtp median 120 R$ (sigma 1.0);
- 13% buy chance when the card shows and the pack is worth it;
- a kid wants more at 0 rolls with chance 4% + 20% × habit;
- habit = rolls done / (rolls done + K).

## Today vs after (DNA Robux/day, median (p10-p90), 16 runs × 5 days)
| habit | today | after | buy card shown/day | rolls/day | coin rolls/day |
|---|---|---|---|---|---|
| weak (K=30) | R$0 (0-20) | R$20 (0-50) | 25 → 44 | 3,316 → 5,918 | 19 → 381 |
| **mid (K=10)** | **R$20 (0-50)** | **R$60 (0-119)** | **37 → 82** | 3,368 → 6,155 | 21 → 442 |
| strong (K=4) | R$25 (0-70) | R$80 (20-209) | 49 → 118 | 3,393 → 6,313 | 24 → 476 |

The 10-pack alone, with today's free supply, adds ~nothing: R$0 / 20 / 25. The gain comes from more kids reaching the buy moment, not from the new pack.

## Coin roll price sweep (after; DNA Robux/day, median)
| habit | 8k | 12k | 16k | 25k |
|---|---|---|---|---|
| weak | 20 | 20 | 0 | 20 |
| mid | 60 | 45 | 40 | 70 |
| strong | 80 | 55 | 89 | 70 |
No trend: the differences are smaller than the run-to-run noise (p10-p90 is ~0-120). **Keep 8,000** (the owner's parity rule). Only revisit after real data shows paid rolls falling.

## Honest limits
- It's a model. The habit strength (K) is the big unknown, so every result is shown for weak, mid and strong habit. Sales are tiny (a few a day), so single runs are lumpy.
- Retention is assumed (D1 20%, D7 6%, D30 2%): it only shapes the stage mix, and the gene rework is assumed not to change it. A better habit would likely help retention: upside not counted.
- Coin-pack Robux, Starter/Premium Pack tokens, the Store DNA cards and the shops' DNA LAB are not modelled. Only the Genetics-screen card is.
- The real check is the data after shipping: `Gene_Rolled`, `Offer_Shown/Tapped_GetRolls` and DNA product sales vs the R$20/day baseline. A Roblox price test on the packs comes after that.
