---
date: 2026-12-25
tags: [gymarc, monetization, study, history]
topic: our-history
---
# Our own monetization history (read on 25 Dec 2026)

From vault notes only. No web, Studio or Creator Hub was opened. "Robux" means the figure as each source note gives it. **Sim** means our revenue model, not real sales.

## 1. What matters most

1. **The live game is probably still the 10 Dec build (v3560).** The 15-16 Dec catalogue changes, aura rolls and new prices were not live when the last notes were written. The owner must confirm in Version History. ([publish plan](../../Progress/2026-12-23%20Christmas%20publish%20plan.md), [last check, 25 Dec](../../Progress/2026-12-25%20Last%20check%20before%20publish.md))
2. **The best 30 days on record is higher than 45K.** 45,414 was "everything since 15 Oct" as read on 6 Nov ([stats read](../2026-11-06%20GYM%20ARC%20Revenue%20-%2030%20day%20stats%20read.md)). The daily table for 1-30 Nov adds to **63,630**, and 1-14 Nov alone to **50,988** ([zero-sales note](../../Calc/2026-12-10%20Zero%20sales%20-%20cause.md); I added the days). Fee basis of that table is not stated.
3. **Revenue fell with players and with spend per player**: 3,642 a day (1-14 Nov, 5,534 DAU, 0.66 per DAU) to 241 a day (4-8 Dec, 1,314 DAU, 0.18).
4. **1M a month is 33,333 a day.** At 0.66 per DAU (our peak) that needs about 50,000 daily players. At 0.57 (28 days to 3 Dec) about 58,000. At 0.18 about 185,000. My arithmetic. No study of ours reaches 1M by catalogue changes; the biggest sim package was +67 to +82%, and doubling players beat it ([deep dive](../2026-12-04%20GYM%20ARC%20-%20Monetization%20deep%20dive%20%28100%2B%20ideas%2C%20ranked%29.md)).

## 2. What actually sold

**28 days to about 3 Dec** ([analytics snapshot](../../Progress/2026-12-04%20GYM%20ARC%20-%20Analytics%20snapshot%20%28system%20audit%29.md)): 48,082 spent (passes 26,779, products 21,071), payers 0.29%, 194 per payer, plus 14,055 Creator Rewards.

| Item | Price then | Sales | Robux | Now (in the unpublished build) |
|---|---|---|---|---|
| VIP | 299 | 38 | 7,942 | on sale, x1.2 strength removed |
| Auto Rep | 249 | 47 | 7,870 | on sale |
| 2x EXP | 249 | 21 | 3,654 | on sale |
| Premium Pack | 199 | 23 | 3,136 | 249 |
| Large Coin Pack | 249 | 13 | 2,275 | 129 |
| Extra Trainer | 99 | 32 | 2,166 | **retired** |
| Titan Serum x3 | 399 | 8 | 2,118 | **retired** |
| Endless Stamina | 49 | 55 | 1,869 | **retired** |
| DNA Tokens x3 | 249 | 10 | 1,750 | on sale |
| Rose Gold skin | 299 | 8 | 1,589 | on sale, has a perk |
| 4th Trainer | 149 | 14 | 1,456 | **retired** |
| Starter Pack | 29 | 55 | 1,114 | 79 |
| Monster Mix | 99 | 16 | 1,044 | **retired** |
| VIP 30% OFF | 209 | 6 | 876 | **retired** |
| 2x Coins | 149 | 8 | 832 | on sale |
| Aura Pack | 199 | 5 | 695 | **retired 16 Dec** |

The retired rows above total **10,224 of 48,082 (21%)**. Their effect on live revenue is unmeasured.

**Offer cards (shown to tapped, not bought):** record-moment supplement 14.8%, Starter sticky 7.6% (6-8 Dec), HUD slot 6.3-6.5%, Titan after alter 5.3%, out of stamina 2.5-3.8%, Auto Rep chip 3.3-3.8%. Interrupting pop-ups 0.2%; invite card 0.9% ([8 Dec data](../../Data%20-%208%20Dec%20%28after%20v2780%29.md)).

**Store reach:** about 3% of a week's players opened it (201), 22 tapped an item, 5 tapped Buy ([zero-sales note](../../Calc/2026-12-10%20Zero%20sales%20-%20cause.md)). Zero sales for about 28 h after the 9 Dec publishes: cause not proven.

## 3. Funnels: yes, we have done them

- **Built:** Onboarding, FirstMinutes, Loading, Intro, GrowthSpurt2-6, Progression, Store, Plate Shop, FirstSession (15 steps, 15 Dec; it replaced FirstGrowthSpurt). Coin and DNA economy events. ([analytics events](../../Features/GYM%20ARC%20-%20Analytics%20events.md), [Decisions](../../Decisions.md) 15 Dec)
- **Limit:** Roblox shows 10, so retire one before adding one (Decisions, 15 Dec).
- **Gap:** I found no per-item Seen, Prompted, Bought Robux funnel, though [K04](../../../Brain/Knowledge/K04%20Monetization%20and%20economy.md) asks for it. `Product_Bought_*` rounds to 0 a day in the dashboard. Check the live code before calling this missing.
- **Where players leave:** 37% gone within 3 minutes (28 days). Growth Spurt 2 to 3 keeps 28.7% (8 Dec read).

## 4. Removed, and why

| Removed | Why | Source |
|---|---|---|
| Titan, Monster, Beast, Endless Stamina, trainer passes, Lucky Auras, deals, VIP 30%, Holiday Pass, cane packs, paid reroll | ChatGPT review: pay-to-win, paid fixes for made-up friction, 50+ variants; owner approved | [review](../../Progress/2026-12-15%20ChatGPT%20monetization%20%2B%20marketing%20review%20%28unbiased%29.md) |
| Bundle passes, old supplements, Power Hour | duplicates; sim with overlap +23% (the other model said -15%) | Decisions, 15 Dec P2 |
| Aura Pack | replaced by 10 rolled auras | Decisions, 16 Dec |
| Offline coins; Run Cards; timed events | owner | Decisions, 15-16 Dec |
| Robux luck for trainer rolls (rejected) | owner, 29 Oct | deep dive |

**Kept against that review (owner):** aura rolls 75/199/799, DNA products, perks on auras and North Star, Create Crew 99, high prices.

## 5. Ranked high, no build record found

| Idea | Our evidence |
|---|---|
| Free pass trials, Roblox Shop button, Roblox-funded discounts (owner settings) | first item on the 7 Dec open list; whether switched on: not found |
| Plate skins at 99 | sim +12% today |
| VIP daily chest, then test VIP 399 | sim +6% |
| "All passes" 999 anchor card | sim +6% |
| Price tests (VIP, 2x EXP, 2x Coins) | planned for after ads |
| Offer at each new gym (9-19 R$), starter ladder | top-game study |
| Ghost boost icons, VIP gym peek | deep dive Top 15 |
| Experience subscription | sim +1 to +2% |

Built from those lists: PUMPED 39, AUTO REP button, Starter fixes, first-buy bonus, gifts, skins tab with perks, Christmas Pass, 15 R$ boost, 2x EXP trial, coin-short card, Roblox Plus prompt, North Star.

## 6. Do microtransactions work for us?

Yes. Dev products were **44%** of the 28 days to 3 Dec (21,071, 314 sales) and 52% of the last 7. The unpublished build still has about 31 dev products. So "almost 0 microtransactions" is not right by count. The weak part is reach and first purchase. More cheap items alone simmed at +0% (same few micro-buyers, [store patterns](../2026-12%20GYM%20ARC%20Monetization%20-%20merged%20log.md)).

## 7. Contradictions to settle

| Topic | A | B |
|---|---|---|
| Payer rate | 0.21-0.29% (early Dec) | 0.09% (15 Dec, 7-day) |
| Spend per payer | 500-600 (owner, 7 Dec) | 194 (28 days), 385 (15 Dec) |
| Problem | "payers, not prices" (7 Dec study) | "retention, not monetization" (15 Dec) |
| Prices | ChatGPT and Roblox guidance: lower | owner: higher than sim anchors |
| Sim base | about 22K per 30 days (7 Dec calibration) | about 48K (4 Dec calibration) |

Sim ranges are about plus or minus 35%. It cannot see dislikes, and often not cannibalisation.

## 8. Do not use (found in our history)

- Crossed-out "was" prices (`WasPrice` 250/299 sat in config; deep dive: never show).
- Countdown pressure deals (the 24h VIP deal and daily deals are retired; keep them off).
- Titan's paid power inside LIFT-OFF contests (found 4 Dec, broke our own rule).
- A boost that took Robux and gave nothing ("2X EXP 15 Min", unpublished build, fixed in v4703; [health check](../../Progress/2026-12-23%20Money%2C%20saves%20and%20place%20health%20check.md)).
- The old cash-grab peak: owner says it cost "so much like ratio" and died fast ([bundle note](../2026-12-07%20GYM%20ARC%20-%20Bundle%2C%20PUMPED%20entry%20pass%2C%20ads%20%28sim%20%2B%20decision%29.md)). Like ratio 68%.

## Not found
- Any item-level sales after 8 Dec, aura roll sales, North Star sales count.
- Whether free trials, the Shop button or discounts were switched on.
- A measured result for PUMPED, the Christmas Pass or the first-buy bonus.
