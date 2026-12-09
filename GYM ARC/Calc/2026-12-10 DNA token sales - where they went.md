---
date: 2026-12-10
tags: [gymarc, monetization, dna, audit]
---
# DNA token SALES: where the buy points went (10 Dec 2026, read-only audit)

Owner (via founder): "dna token SALES". He used to sell lots of DNA tokens (Robux) when the GUI was messy.
Read from the Studio sources (v3569, Edit, read-only), [[Decisions]] and the analytics snapshot [[Progress/2026-12-04 GYM ARC - Analytics snapshot (system audit)]]. Free sources: [[Calc/2026-12-10 DNA token sources]].

**Data point:** the 4 Dec snapshot (30 days) has DNA Tokens x3 at #9 by Robux (10 sales, 1,750 R$). The DnaNeed offer (the Genetics buy panel) was shown ~74 times a day. 1,187 tokens were bought with coins. The single 99 R$ token was not in the top list.

## Every place a DNA purchase is or was offered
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

## Taps from the HUD to a DNA Robux buy
| Path | Then | Now |
|---|---|---|
| Genetics | GENETICS tile on the side column → REROLL (no tokens) → R$ button: **3 taps** | MENU → GENETICS → REROLL → R$ button: **4 taps** (and the player must think of opening MENU first) |
| Store | SHOP → BOOSTS → DNA card → BUY: 4 taps | the same 4 taps; DNA x3 is no longer the big card |
| Shops | Store → OTHER SHOPS → PUMP SHOP → DNA LAB → buy | walk to the counter, then 3 taps |
(+1 Roblox confirm every time.)

## Why sales fell (ranked, my read)
1. **GENETICS left the HUD (8 Dec).** The only place that sells DNA at the moment of need (out of tokens on REROLL) is now behind MENU. Fewer opens = fewer DnaNeed panels.
2. **DNA x3 lost the Store's big card (7 Dec)** to the 4 daily deals.
3. **The policy-wait bug** (to 9 Dec live) hid DNA from the Store for players whose answer came late.
4. **The Store footer to Coach Dex / Pump Shop went (10 Dec)**, so the DNA LAB needs a walk.
5. Free tokens are scarcer (2 a week from login after the spurts), so a player who wants to roll should need to BUY more. This would help sales, but only if the player opens Genetics at all.

## Smallest fixes (not built)
| Fix | Size |
|---|---|
| Put GENETICS back on the side column (6th tile, or replace ITEMS/STATS for players with ≥1 spurt) | S |
| After a Growth Spurt's free token: a one-time "ROLL YOUR GENES" card that opens Genetics (the 10 Dec gene rework already plans the "first free roll after Growth Spurt") | S |
| Store BOOSTS: DNA x3 right after the Starter/Premium Pack (before the deals) | S, one list |
| A DNA chip on the Genetics tile/badge when the player has tokens to spend, or 0 tokens + a fresh spurt | S |
| Bring back the Store footer link to the Pump Shop DNA LAB (kit art) | S |

Side note: the free sources (spurt +1, login days 4 and 7, alter tiers, Christmas, the new every-5th-star) are in [[Calc/2026-12-10 DNA token sources]].
