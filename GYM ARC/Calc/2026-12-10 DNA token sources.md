---
date: 2026-12-10
tags: [gymarc, economy, dna, audit]
---
# DNA token sources: then vs now (10 Dec 2026, read-only audit)

Owner: "i used to get lots of DNA tokens when the GUI was messy".
Read from the Studio sources (v3569, Edit, read-only) plus the feature notes ([[GYM ARC - Genetics]], [[GYM ARC - Economy and Daily Rewards]]). Typical-player times come from the pace notes: GS1-6 take ~30 min, Alters 1-15 take ~8 h, and a LEGEND training star takes ~10 min.

| Source | Then (to 14 Oct) | Now (live code) | How often now, typical player | Removed / changed |
|---|---|---|---|---|
| Growth Spurt | +1 each | **live**, +1 each (`DNA.PerGrowthSpurt`) | 6 in the first ~30 min (~12/h), then none | n/a |
| Front desk / Shop buy | **400 coins** a token, E prompt at the desk | 25,000 coins a token (Shop Items, Genetics screen); +10% a week rule removed | at 179-328 coins/min, one token costs ~75-140 min of coins (was 1-7 min) | 14 Oct: desk prompt removed, price 400 → 25,000 |
| Legend challenges (visits) | gave tokens | **gone** (legends pay coins only) | 0 | 14 Oct |
| Quest "Do 200 reps" | gave a token | **gone** (no quest pays DNA) | 0 | 14 Oct |
| Login streak | old auto streak: every 7th day; then day 7 | **live**: day 4 +1 and day 7 +1 (`Economy.Login.DnaTokens`) | 2 a week | 13-14 Oct: 7th-day kept, day 4 added |
| Alter tier (every 5th alter) | none | **live**: Alter 5 +1, 10 +1, 15 +2, 20 +2, 25 +3, 30 +3 (`Alters.TierRewards`) | ~4 over Alters 1-15 (~0.5/h) | added later |
| Talents / Run Cards | none paid DNA; only "Legacy collected" +1 | `RunCardService` LegacyCollected +1, but Legacy cards are off under LEGEND (`TrackLegacy` only when Legend = false) | 0 for new players | talents cut 9 Dec; LEGEND 9 Dec |
| Popups / offers | DnaNeed offer → Robux product | the same: an offer to buy, never a free token | 0 free | n/a |
| Robux | DNA Token 99 R$, x3 249 R$, Starter Pack 1, Premium Pack | **live**, the same | paid only | n/a |
| Advent calendar | none | **live**: 3 days give 1 / 1 / 2 (4 in total) | ~1 a week in Dec | Christmas, ends with the event |
| Frost Present (100 canes) | none | **live**: 10% chance of +1 | ~1 per 1,000 canes | Christmas |
| Christmas Pass | none | **live**: free row 6 tokens (Lv 10, 19, 25, 33, 39×2), premium row +8 (Lv 7, 17×2, 28×2, 35×3) | ~6 over the season for a free daily player | Christmas |
| Every 5th star (new) | none | **built v3569, not published**: +1 at ★5, 10, 15 … | ~1 per 50 min of LEGEND play (~1.2/h) | 10 Dec (post-hof) |

## Tokens per hour, then vs now (typical free player)
| Stage | Then (to 14 Oct) | Now (live v3532) | Now + v3569 stars |
|---|---|---|---|
| GS1-6 (first ~30 min) | ~12/h from spurts + **as many as you could buy at 400 coins** (~20-40/h from coins alone) | ~12/h | ~12/h |
| Alters 1-15 (~8 h) | 400-coin desk: ~25-45/h from coins | ~0.5/h (tier rewards) + ~0.3/h (login) | same |
| LEGEND / Hall of Fame | n/a (resets) | ~0.3/h (login only) | ~1.5/h |

**Why "lots then":** the 400-coin front desk token. At early coin rates (55-328 coins/min) one token cost 1-7 min of coins, so a player could reroll Genetics almost freely. The same 14 Oct cleanup removed the legend and quest tokens and raised the price ~60x. Since then the only steady free source after the spurts is 2 a week from login, plus about 4 from alter tiers. The "messy GUI" era the owner remembers matches this (early-mid Oct, before the 14 Oct DNA cleanup).

**Smallest levers if tokens should flow again** (not built): the shop price 25,000 → ~5,000 (S, one number), or +1 token per alter instead of per tier (S), or a token on the daily-quest ALL 3 bonus (S).
