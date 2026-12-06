---
tags: [gymarc, monetization, payer-conversion, study]
created: 2026-12-07
---
# GYM ARC: payer conversion study (7 Dec 2026)

Owner data (Creator Hub, 7 Dec): **payer conversion 0.24%**, top 10% of games **1.71%** (7x). Average playtime 9 min ([[2026-12-07 GYM ARC - Benchmarks vs top games (owner numbers)]]).
Worker: payer-conversion. Read with [[Monetization/2026-12-04 GYM ARC - Monetization deep dive (100+ ideas, ranked)]] (the 100+ ideas) and [[Progress/2026-12-04 GYM ARC - Analytics snapshot (system audit)]] (real 28-day data).

## 1. How top games get the FIRST purchase (study)
Live prices pulled 7 Dec from Roblox's public APIs (game passes + developer products per universe). The APIs don't show WHEN or WHERE an offer pops up; that part comes from guides and Roblox's own docs. Full report with sources: side-session note `first-purchase-research.md` (copied below in short).

| Game | Starter pack | Cheapest entry | Hero / VIP | Need-moment / limited |
|---|---|---|---|---|
| Pet Simulator 99 | **3-step ladder: 79 → 399 → 799** (one-time each) | "Zone 15 Offer" **4 R$**, zone offers climb with progress (9, 12, 15 ... 249), A/B price-test arms | VIP 400 | offers fire on reaching a new zone |
| Gym League | Divine 149, Hero 199, Temple 199, Starter 262 (limit 1-2) | "Pumped" pass **30**, +1 Spin 30 | VIP 262, Auto Train 450 | "Launch Offer" 99 with each new area |
| Gym Star Sim | "Starter Pack - Garry" 399 | Move Speed pass **9** | VIP 399, Double Power 599 | spins 30-39, Premium Pass 399 |
| Muscle Legends | none ("Lifter Pack" 99) | energy/protein bars **15** | Auto Lift 499, no VIP | Special Offer Pack 99 |
| Untitled Gym Game | none | Coffee **15** | Auto Train 499, VIP 299 | "Ultra Energy" 39 when out of energy, Streak Saver 39 |
| Grow a Garden | none | seeds from **7** | no VIP, 1 pass | Daily Deals 89, event eggs 149+ |
| Blox Fruits | none | EXP boost **25** | 2x Money 450 | discounted perm fruit |

**Roblox's own guidance** (Creator Hub docs, starter-pack design + Bundles package): the starter pack is the best-value item, made of things players can also earn; show it **the moment a new player spawns** (not after the tutorial); a timer may count in-game time; typical lift **2-10% revenue**. DevForum: most devs pick a first price **under 100 R$**. Roblox's guidelines forbid fake scarcity; paid random needs odds + PolicyService.
New (Sept 2026): **Roblox-funded discounts** in the native Shop button (Creator Hub > Monetization > Shop): Roblox pays for a one-time discount to eligible users, creator still gets full price.
Benchmark note: I found no public source for "top 10% = 1.71%" (it is the owner's Creator Hub benchmark). Platform-wide ~1.25-1.4% of DAU pay.

**Patterns (strongest first):**
1. Every game has an **always-visible item under 100 R$** (4-30 R$ is common).
2. A **cheap one-time starter pack** (79-199), and a **ladder** of bigger packs for whoever bought it (PS99, Gym League).
3. **Progress-triggered offers** (new zone / new area) instead of time-triggered pop-ups.
4. **Need-moment consumables** at 15-39 R$ (out of energy).
5. A cheap VIP (262-400) as the first pass.
6. Event pass 399-749.
None of the 7 games sells a "first purchase x2" (that's a mobile-game pattern, not common on Roblox), so a first-buy bonus is a differentiator, not a copy.

## 2. Audit: every offer, when a new player first meets it (v2872)
Read from the code (`Config/Monetization`, `OfferClient`, `StarterPackClient`, `StoreClient`, `CoinOffer`, `UIBus.CalmOffers`).

| Offer | Price | First possible moment | Real reach | What a kid feels then |
|---|---|---|---|---|
| **Starter Pack** | 29 | side card 12 s once a session, only after Growth Spurt 1 + chapter 1 + **Growth Spurt 3** (calm-offers gate, ~min 18 in a good run), and **only inside the first 30 min of total play**, then gone forever | almost nobody: average session 7.4 min, playtime 9 min, 37% gone in 3 min | never sees it; at 30 min it's replaced by the 199 Premium Pack |
| Premium Pack | 199 | after the Starter Pack, from Growth Spurt 4, or after the 30 min ran out | GS4 players | the first deal they ever see costs 199 |
| Store (button) | - | after the tutorial + 5 min; opens on PASSES with **Auto Rep 249** as the hero (Starter Pack takes turns while open) | 506 opens/day | "everything costs 249+" |
| Stamina out card (refill **5** / Endless 49) | 5 / 49 | when stamina runs out, not in the tutorial; first session has a free refill | ~1,000 shows/day | the one real cheap buy; 2.5% tap |
| Coin shortage bar (coins 25/99/249) | 25+ | any "Not enough coins" (trainer roll, DNA, aura...) | unknown: **not logged** | a real need moment, but blind |
| AUTO chip on REP / "Tired of tapping?" | 249 | on a machine; after 150 hand reps | 1,378 / 529 shows/day | chip 3.8%, pop-up 0.2% |
| HUD "+" slot / record-supplement card | 25-99 | after GS3 | 2,652 / 1,928 shows/day | 6.3% / 14.8% tap: the best cards |
| 2x EXP after spurt, Titan cards, trials | 149-399 | after GS3 | GS3+ only | good moments, big prices |
| Holiday Pass, cane packs | 399 / 49-399 | Christmas window | event players | a 399 ask |

## 3. The 5 biggest reasons a would-be payer doesn't pay
1. **The cheap first buy is practically invisible.** The 29 R$ Starter Pack can only be bought in the first 30 minutes of total play, but its card waits for Growth Spurt 3 (~18+ min) and shows 12 s. With 9 min average playtime almost no one meets it, and after 30 min the cheapest deal jumps to 199. Top games keep a <100 R$ entry visible all the time (pattern 1-2). Real data agrees: Starter Pack 55 sales/28 days, its old pop-up 0.2% tap (wrong moment).
2. **Most players leave before any offer.** Paid cards wait for GS3; 37% leave in 3 min and the median session is ~7 min. This is the playtime worker's lever (the sim shows it is the biggest one), not something to fix by showing offers earlier in the first minutes.
3. **Every price a new player sees is 249-299.** The Store opens on Auto Rep 249; the 5-49 R$ items appear only at stamina-out or inside the Pump Shop. A kid with 80 R$ has nothing to say yes to.
4. **Nothing makes the first purchase special.** No first-buy reward, no "your first buy gets X". The Starter → Premium ladder exists but only for the rare Starter buyers.
5. **We can't see what converts first-time payers.** `Product_Bought_*` rounds to 0/day in the dashboard, the coin-shortage card logs nothing, and there's no "first purchase" event (what, when, at which spurt).

## 4. What was built (see [[Decisions]] 7 Dec "Payer conversion"); **saved v2883, NOT published**
Top 3 from the sim + study, kid-safe:
1. **Starter Pack on sale until bought** (no 30-min expiry; "One time only" instead of "30 min only"), its side card from **Growth Spurt 2 + 8 min of play** (still 12 s a session, never in the tutorial, never over a moment/window). Premium Pack stays the next step.
2. **First-purchase bonus:** a player's first Robux purchase of anything (even the 5 R$ refill) also gives **+2 free trainer rolls** (players where paid random is restricted: +2 GAINS boosts instead) and the **SUPPORTER** title. Shown honestly on a gold seal on the Store's hero card and on the Starter Pack's first line. Permanent, no timer.
3. **Logging:** `FirstPurchase` (what, Robux, spurt, minutes played), `Offer_Shown/Tapped_CoinShort`, `Offer_Shown/Tapped_FirstBuySeal`.

## 5. Sim (robux-revenue-sim, `Calc/revenue/payer_conv_sim.py`, output `payer_conv_whatifs.txt`)
Calibrated to the 4 Dec real item sales at today's traffic (7-day DAU 1,469). Per-offer sales match within a few (Starter 24 vs ~29, Auto Rep 28 vs ~25, VIP 20 vs ~23, Endless 28 vs ~29, Premium 12 vs ~12); sim payer conversion 0.32% (real 0.24-0.28%); sim earned is ~22K/30 days, below the real ~31K (our payers spend more per head than the sim's), so read the **% changes**, not the totals. 100 runs per row; p10-p90 is about ±35%, so anything under ~±8% is noise.

| What-if (vs today) | Payer conversion p50 (p10-p90) | Earned vs base |
|---|---|---|
| Base (v2872) | 0.32% (0.23-0.40) | 0 |
| A: Starter Pack until bought + card from GS2 | 0.28-0.37% (x0.9-1.2) | -8 to -2% (noise) |
| B: first-purchase bonus (first buy worth x1.15-1.3) | 0.32-0.33% | +2 to +4% |
| C: cheap need-moment buys seen more | 0.34% | +4% |
| **A+B+C (what was built), mechanics only** | **0.30-0.39% (x0.95-1.23)** | **0 to +11%** |
| A+B+C if it turns 15% more kids into payers (assumption) | 0.44% (x1.36) | +30% |
| A+B+C if +35% more payers (Roblox's starter-pack guidance band) | 0.48% (x1.50) | +43% |
| Playtime push alone (more players reach the moments, D1 8.5%) | 0.39% (x1.21) | +36% |
| **Build + payers x1.25 + playtime push** | **0.57% (0.43-0.67), x1.8** | **+81%** |

**What the sim says, honestly:**
- The sim's "would-be payers" are a fixed share; it can only move WHEN they buy, not make new payers. So the build's mechanics alone show x1.0-1.2. Whether a cheap, always-there first buy + a first-buy bonus creates NEW payers (the x1.15-1.35 rows) is a guess the live data must answer.
- **Realistic range for this build: payer conversion 0.24% → ~0.27-0.35%** in 3-7 days; with the playtime work landing too, **~0.4-0.55%**. That's roughly a quarter of the way to 1.71%. The rest of the gap is mostly reach (players leave before any moment) and the 9-minute session.
- Starter Pack at 49 instead of 29: no gain (+2%, noise). Keep 29; a Roblox price test can say more later.

### 5b. Re-calibrated to the owner's numbers (7 Dec, 2nd pass): few payers, high spend
Owner: payers spend "500-600 R$ average" but only 0.24% pay. So the problem is HOW MANY buy, not how much. Sim re-calibrated with a low reach and a high willingness to pay (`payer_potential 0.0045`, `wtp_median 700`, sigma 1.0; `Calc/revenue/calib_high_arppu.py`, output `payer_conv_whatifs_high_arppu.txt`): base payer conversion 0.25% (0.17-0.33), matching the dashboard.
- The sim's 30-day spend per payer tops out near 320 R$ because a payer runs out of things worth buying within 30 days. The owner's 500-600 is likely lifetime spend. Either way, more spend per payer is not the lever.
- On this calibration: A+B+C (what was built) gives **0.28% (0.21-0.38), earned +10%**. If the cheap first buy turns 15-35% more kids into payers: **0.33-0.37%, +26 to +42%**. With the playtime push too: **0.42%, +84%**.
- Conclusion (unchanged, sharper): every lever that matters is about REACH and the FIRST buy. Kids must see an offer they want at a need moment (cheap Starter, AUTO REP when tapping gets tiring, a Store that sells benefits). Raising prices or adding expensive items is not the job.

## 6. Kid checks (overstimulated + impatient, `Calc/payer_conv_kid_sim.py`)
Kids start blind (only the on-screen text). 2,000 kids aged 6-12 around Growth Spurt 2 (~min 10), where the Starter card can now appear.
- The Starter card waits for a calm screen (no moment, top card, other offer, Coach Dex talking; 3 s free): overload 0.95 s → 0.01 s per kid; no collisions with the GS2 card, READY line or the playtime gift.
- **Found:** a first-buy reward toast 2.5 s after buying lands on the purchase's own thank-you note: both missed by ~83% of kids. **Fix built:** the bonus waits for the thank-you note + a calm screen, and is short ("FIRST BUY BONUS!" / "+2 FREE ROLLS · SUPPORTER title", 8 s): missed 0%.
- Also found (not this change, already in the live game): the GS2 card and the 10-minute playtime gift arrive together for ~28% of kids, so GS2 is missed. Passed to the playtime worker.
- Impatient kid: nothing new blocks play. The card is on the right edge, 12 s a session, tap = the pack window, X closes; free progress is unchanged; no new pop-up in the tutorial or the first 8 minutes.

## 7. What to read after 3 days (Creator Hub > Analytics)
1. **Monetization > Payer conversion**: 0.24% before. Up to ~0.27-0.35% = working. Compare paying users / day (was 4).
2. **Custom events > `FirstPurchase`** (fields: product key, `GS<n>`, minutes played bucket): how many first purchases a day, WHICH product (expect StarterPack and StaminaRefill on top), and at which Growth Spurt. If most first buys are at GS4+, the Starter card still comes too late for most players.
3. **`Offer_Shown_StarterSticky` / `Offer_Tapped_StarterSticky`** and **`Product_Bought_StarterPack`**: shows/day should rise a lot (it was ~0 for non-new players); tap rate ≥ 3% = good, < 1% = move it to a better moment.
4. **`Offer_Shown/Tapped_CoinShort`** (new): the coin-shortage bar's real tap rate. Under 1% after 3 days = owner rule says remove it.
5. **`Offer_Shown/Tapped_FirstBuySeal`** (Store seal tap = kid read it).
6. Guard rails: 5-min stay of new players (was 39%), D1 (7.1%), average session (7.4 min) must not drop. If they drop, switch the Starter card back to GS3 (`Monetization.StarterPack.CardFromSpurt = 3`).

## 8. Not built (next, in order)
- **Roblox Shop button + Roblox-funded discounts** (Creator Hub > Monetization > Shop): free conversion from Roblox's own discounts; a Creator Hub setting the owner/founder should switch on (a setting change, so not done by this worker).
- **Always-visible tiny entry** (PS99 "Zone offer" pattern): a 9-19 R$ offer at each new gym unlock (Beach, Pro...), needs a new Creator Hub product.
- **Starter ladder step 2 for non-buyers:** keep Premium 199 only after the Starter Pack (today it also opens at GS4 for non-buyers).
- 2x EXP free trial earlier, ghost boost icons (deep dive TOP 15 #4).

## 9. Round 2 (7 Dec, owner feedback via founder): make the paid things TEMPTING (saved v2900, NOT published)
Owner: the locked AUTO REP button "doesnt look tempting"; the Store PASSES "look really basic and not tempting to buy"; the old ornate STARTER PACK card vs the new glass NEXT BOSS card: "the new style really looks so much better".

**Study (how top games make a pass tempting; Roblox creator docs, DevForum, wikis; PS99 / Muscle Legends details from memory, to re-check live):**
- The locked button sits where it's needed (Auto Clicker / Auto Train beside the action), with a padlock AND the R$ price, and says the benefit as a number or a plain promise ("trains while you're away"). After buying, the same button is the ON/OFF toggle.
- Every pass card: hero art, a one-line benefit, and the price in a fixed high-contrast spot (green/gold). No click needed to learn the price or what it does.
- Honest emphasis: one BEST / MOST BOUGHT label only where true; glow or gradient on the key card; a shine sweep and a gentle bob on the art (hero card at least).
- The detail panel sells: big art, 2-3 benefit lines, the price, one buy button.
- **New (2 Dec 2026): Roblox's official pass "Try" button.** One free trial per pass, for one session. A creator setting turns it on: Creator Hub > Monetization > Shop > Free Trials, off for new passes. `MarketplaceService:GetPassOwnershipAsync` tells a trial from a real owner. Biggest lever for AUTO REP: founder/owner to switch it on (we can't from Studio).
- Don'ts (Roblox policy): no fake discounts or restarting timers, no "GET IT NOW / LAST CHANCE", no offer on first load or mid-action.

**Built (see section 4b in Decisions):** AUTO REP locked button = a gold repeat loop that turns by itself (the pass working) with the lock on it, "AUTO REP" + "Reps for you, hands-free", and the real price on the kit's green price tag, plus a soft shine every 5 s. Starter/Premium card = the glass hud_box card: label, big words "4 FREE trainer rolls" (2 + the 2 first-buy bonus, only when that's true), 3 "what's inside" chips (coins, shakes, 2x EXP), the pack picture breaking out of the top-right corner and bobbing, a full-width green price button (red buttons for buying are gone, the offer window's too). Store passes = the stray white corner notch removed, a benefit line on every pass card, MOST BOUGHT on AUTO REP (the real best seller), a gentle art bob, a shine on pick/hover, and the detail panel shows a yellow hook + 3 benefit lines. New hero art per pass: a separate art worker (brief in the founder's notes folder) to replace the shared or flat icons.
