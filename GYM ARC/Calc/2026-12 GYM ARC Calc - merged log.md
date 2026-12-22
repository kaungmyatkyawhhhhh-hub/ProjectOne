---
tags: [log, merged]
created: 2026-12-23
---
# 2026-12 GYM ARC Calc - merged log

Short notes from 2026-12 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-12-10 DNA token sales - where they went

### DNA token SALES: where the buy points went (10 Dec 2026, read-only audit)

Owner (via founder): "dna token SALES". He used to sell lots of DNA tokens (Robux) when the GUI was messy.
Read from the Studio sources (v3569, Edit, read-only), [[Decisions]] and the analytics snapshot [[Progress/2026-12-04 GYM ARC - Analytics snapshot (system audit)]]. Free sources: [[Calc/2026-12-10 DNA token sources]].

**Data point:** the 4 Dec snapshot (30 days) has DNA Tokens x3 at #9 by Robux (10 sales, 1,750 R$). The DnaNeed offer (the Genetics buy panel) was shown ~74 times a day. 1,187 tokens were bought with coins. The single 99 R$ token was not in the top list.

#### Every place a DNA purchase is or was offered
| Buy point | Then (the "messy GUI", to ~8 Dec) | Now (v3569 code) | What changed, when |
|---|---|---|---|
| **Genetics screen, out of tokens** (DnaNeed panel: coins 25,000 · R$ x1 · R$ x3) | live; GENETICS was often **a tile on the HUD side column** (new / guide-pinned tiles pushed in) | **live**, the same panel (`GeneticsClient` L1678-1747). But GENETICS now **always sits in the MENU drawer** | **8 Dec, v3271** (published in v3291): side column fixed to SHOP, TRAINERS, ITEMS, STATS, MENU; GENETICS, POSES, MUSCLES, CREW in MENU |
| Tutorial GENETICS tip | pointed at the GENETICS tile on the HUD | says "Open MENU" and spotlights MENU | 8 Dec, same change (v3271) |
| **Store BOOSTS tab** (DNA Token + DNA Token x3 cards) | live; FEATURE (big card) list = Starter, Premium, **DNA x3** | live, but FEATURE list = Starter, Premium, 4 daily deals, **then** DNA x3 (`StoreClient` L1843), so DNA x3 is almost never the big card | **7 Dec, store-design v4** (the daily deals went in front of DNA x3) |
| Store list dropped DNA for a whole session (policy wait) | **bug**: the Store list was built once after an 8 s PolicyService wait. A late or failed answer dropped Small, Medium, Large, **DNA**, Starter and Premium for the session (owner on v3491: "i only see huge coins") | **fixed**: up to 3 tries on the server; the Store rebuilds when the answer arrives | **9 Dec, v3499** (live since the v3506 publish) |
| Policy restriction (all buy points) | the same | DNA x1 / x3 are `Monetization.PaidRandom`: hidden while `PaidRandomRestricted` is not `false`. A failed policy call (3 tries) = restricted all session. Restricted regions/ages never see a DNA Robux button | prompt 108 (~29 Oct); the 3-tries fix 9 Dec |
| **Coach Dex shop** (Robux row: Shake Pack, DNA, DNA x3) | live; reachable from the Store's OTHER SHOPS footer | live (`Config.PumpShop` Coach robux), only by walking to Dex | **10 Dec, v3519**: Store "OTHER SHOPS" footer (COACH DEX / PUMP SHOP links) removed |
| **Pump Shop DNA LAB tab** (DNA x1 / x3 for Robux, coin token) | live; reachable from the Store footer | live, only by walking to the Pump Shop counter | 10 Dec, v3519 (footer removed) |
| Front desk prompt (F at Dex's desk) | sold a token for 400 coins (coins, not Robux) | gone | 14 Oct (DNA cleanup) |
| Growth Spurt card / popups after a roll | never sold DNA (the Spurt card shows the free "+1 DNA Token"; no post-roll offer exists in code) | the same | n/a |
| Starter Pack (1 token) / Premium Pack (3 tokens) | live | live | n/a |

#### Taps from the HUD to a DNA Robux buy
| Path | Then | Now |
|---|---|---|
| Genetics | GENETICS tile on the side column → REROLL (no tokens) → R$ button: **3 taps** | MENU → GENETICS → REROLL → R$ button: **4 taps** (and the player must think of opening MENU first) |
| Store | SHOP → BOOSTS → DNA card → BUY: 4 taps | the same 4 taps; DNA x3 is no longer the big card |
| Shops | Store → OTHER SHOPS → PUMP SHOP → DNA LAB → buy | walk to the counter, then 3 taps |
(+1 Roblox confirm every time.)

#### Why sales fell (ranked, my read)
1. **GENETICS left the HUD (8 Dec).** The only place that sells DNA at the moment of need (out of tokens on REROLL) is now behind MENU. Fewer opens = fewer DnaNeed panels.
2. **DNA x3 lost the Store's big card (7 Dec)** to the 4 daily deals.
3. **The policy-wait bug** (to 9 Dec live) hid DNA from the Store for players whose answer came late.
4. **The Store footer to Coach Dex / Pump Shop went (10 Dec)**, so the DNA LAB needs a walk.
5. Free tokens are scarcer (2 a week from login after the spurts), so a player who wants to roll should need to BUY more. This would help sales, but only if the player opens Genetics at all.

#### Smallest fixes (not built)
| Fix | Size |
|---|---|
| Put GENETICS back on the side column (6th tile, or replace ITEMS/STATS for players with ≥1 spurt) | S |
| After a Growth Spurt's free token: a one-time "ROLL YOUR GENES" card that opens Genetics (the 10 Dec gene rework already plans the "first free roll after Growth Spurt") | S |
| Store BOOSTS: DNA x3 right after the Starter/Premium Pack (before the deals) | S, one list |
| A DNA chip on the Genetics tile/badge when the player has tokens to spend, or 0 tokens + a fresh spurt | S |
| Bring back the Store footer link to the Pump Shop DNA LAB (kit art) | S |

Side note: the free sources (spurt +1, login days 4 and 7, alter tiers, Christmas, the new every-5th-star) are in [[Calc/2026-12-10 DNA token sources]].

## 2026-12-10 Gene rework revenue sim

### Gene rework: revenue sim (10 Dec 2026)

Ask (founder): run the revenue sim for the gene rework. The design is [[2026-12-10 Gene rework - study + design]], and the prices are [[Decisions]] "10 Dec (late): gene roll prices":
- 99 / 249 / NEW 10-pack 699 R$;
- coin roll 8,000;
- free rolls ~0.8/h → ~3/h, plus 5 STARTER rolls after GS1;
- the offer only on the Genetics screen at 0 rolls.

Calibrate to 4-8 Dec, compare DNA Robux/day today vs after, and pick a coin price if free rolls cut paid rolls.
Files: `Calc/gene_rework_revenue_sim.py` (the model), `Calc/gene_rework_revenue_sim_results.txt` (the run). By payer-conversion.

#### Answer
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

#### Calibration (today's build, 4-8 Dec level)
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

#### Today vs after (DNA Robux/day, median (p10-p90), 16 runs × 5 days)
| habit | today | after | buy card shown/day | rolls/day | coin rolls/day |
|---|---|---|---|---|---|
| weak (K=30) | R$0 (0-20) | R$20 (0-50) | 25 → 44 | 3,316 → 5,918 | 19 → 381 |
| **mid (K=10)** | **R$20 (0-50)** | **R$60 (0-119)** | **37 → 82** | 3,368 → 6,155 | 21 → 442 |
| strong (K=4) | R$25 (0-70) | R$80 (20-209) | 49 → 118 | 3,393 → 6,313 | 24 → 476 |

The 10-pack alone, with today's free supply, adds ~nothing: R$0 / 20 / 25. The gain comes from more kids reaching the buy moment, not from the new pack.

#### Coin roll price sweep (after; DNA Robux/day, median)
| habit | 8k | 12k | 16k | 25k |
|---|---|---|---|---|
| weak | 20 | 20 | 0 | 20 |
| mid | 60 | 45 | 40 | 70 |
| strong | 80 | 55 | 89 | 70 |
No trend: the differences are smaller than the run-to-run noise (p10-p90 is ~0-120). **Keep 8,000** (the owner's parity rule). Only revisit after real data shows paid rolls falling.

#### Honest limits
- It's a model. The habit strength (K) is the big unknown, so every result is shown for weak, mid and strong habit. Sales are tiny (a few a day), so single runs are lumpy.
- Retention is assumed (D1 20%, D7 6%, D30 2%): it only shapes the stage mix, and the gene rework is assumed not to change it. A better habit would likely help retention: upside not counted.
- Coin-pack Robux, Starter/Premium Pack tokens, the Store DNA cards and the shops' DNA LAB are not modelled. Only the Genetics-screen card is.
- The real check is the data after shipping: `Gene_Rolled`, `Offer_Shown/Tapped_GetRolls` and DNA product sales vs the R$20/day baseline. A Roblox price test on the packs comes after that.

## 2026-12-10 Xmas reward overlap

### Christmas reward overlap (10 Dec 2026)

**Owner bug:** "some items in christmas rewards, climb, present, saturday are same as the ones in pass"

**Source:** the place's `Config.XmasPass` and `Config.Advent`, read in Edit on 10 Dec.

**Rule (founder):**
- Every item has ONE home.
- The Pass keeps its items.
- A duplicate somewhere else is swapped for something of the same value; nothing is removed without a replacement.
- Players who already own a duplicate keep it.

#### Every Christmas reward, by source

**"Value"** = its cane price in the Christmas shop (an unlock you already own pays this back, AdventService.PayReward).

##### Christmas Pass (40 levels: a free row and a premium row)
- **Cosmetics:**
  - Santa Hat (premium, level 10) ⚠ DUP
  - Frost Scarf (premium, level 15) ⚠ DUP
  - Gingerbread skin (free, level 20) ⚠ DUP
  - Candy Cane Aura (premium, level 25) ⚠ DUP
  - FROST GRIP and CHRISTMAS CROWN capstones (level 40): only in the Pass
- **Consumables:**
  - coins, canes, DNA;
  - Gains/Stamina Supp, Shake;
  - Titan Serum, Monster Mix, Beast Formula.

##### Advent calendar (24 days, free)
- **Cosmetics:**
  - day 14 Gingerbread skin ⚠ DUP (Pass + Shop)
  - day 21 Santa Hat ⚠ DUP (Pass + Shop)
  - day 24 Frost Titan skin: also in the Shop (750). Not a Pass item; it pays 750 canes back if you already own it.
- **Consumables:**
  - coins, canes, DNA;
  - Protein Powder, Shake, Pre-Workout;
  - Beast Formula, Monster Mix, Creatine, Titan Serum, Elite Pre-Workout.

##### Candy Cane Shop
- Santa Hat (40) ⚠ DUP (Pass + Advent)
- Gingerbread (200) ⚠ DUP (Pass + Advent)
- Frost Titan (750): see Advent day 24

##### Blizzard Climb
- step 1: Frost Scarf (400) ⚠ DUP (Pass)
- step 2: Blizzard Aura (1,500): only here
- step 3: Blizzard Crown (5,000): only here

##### Frost Present (100 canes, random)
- coins, Pre-Workout, Beast Formula, DNA, Titan Serum, Elite Pre-Workout + coins
- No cosmetics, so no dup.

##### Saturday drops
- 12 Dec: Candy Cane Aura (800) ⚠ DUP (Pass)
- 19 Dec, 26 Dec and 2 Jan: no item yet

**Consumables** (coins, canes, DNA, supplements, shakes, serums) are currencies that stack. Being in several sources is how they're meant to work, so they're not counted as duplicates.

**The 4 duplicated cosmetics** (Santa Hat, Frost Scarf, Gingerbread, Candy Cane Aura) appear in 7 places outside the Pass.

#### Swaps (the Pass keeps all 4)

| Where | Was | Becomes | Value | Status |
|---|---|---|---|---|
| Advent day 14 | Gingerbread skin + 50 canes | **250 CANDY CANES** (big day) | 50 + 200 = 250 | done v3601 |
| Advent day 21 | Santa Hat + 60 canes | **2 DNA + 60 CANDY CANES** (big day) | hat 40 ≈ 1 DNA* | done v3601 |
| Shop | Santa Hat (40) | out of the Shop (Advent.Retired; owners keep, not buyable) | | done v3601 |
| Shop | Gingerbread (200) | out of the Shop (Advent.Retired) | | done v3601 |
| Climb step 1 | Frost Scarf (400) | **Blizzard Board** (back item, +4% EXP) | 400 | done v3604 |
| Saturday 12 Dec | Candy Cane Aura (800) | **Fairy Lights Aura** (+5% EXP) | 800 | done v3604 |

\* **DNA vs canes:** in the Frost Present (100 canes), DNA comes 1 time in 10. A hat worth 40 canes is less than 1 DNA token, so 2 DNA is generous; that's fine for a "big" day.

**Every Christmas cosmetic in the game is already used.** These are:
- the Santa Hat, Frost Scarf and Blizzard Crown accessories;
- the Gingerbread and Frost Titan skins;
- the Blizzard and Candy Cane auras.

So a buy slot can't be swapped for "another item" without new art. A buy slot also can't take canes back (it's a cane spend). The options are in the report to the founder.

#### Applied (v3601, founder picked (b))
- Advent days 14 and 21 swapped as in the table.
- Santa Hat and Gingerbread moved to `Advent.Retired`. They stay in ShopById, so owners keep and wear them, the Pass refund still works, and `buy()` refuses them.
- The Shop now has Frost Titan only. A single card is a centred 46% card; no divide by 0.
- Texts: the Gingerbread skin card says "Christmas Pass"; the update notes no longer list the Santa hat or Gingerbread as shop items.
- Not changed: Frost Titan is still in both the Shop (750) and Advent day 24. It's not a Pass item, and anyone who already owns it gets the 750 canes back on day 24 (by design).
- v3605: the 'how to get' texts for the Santa Hat, Frost Scarf and Candy Cane Aura now say Christmas Pass (premium level 10 / 15 / 25). **Every overlap is closed.**
