---
tags: [gymarc, monetization, study]
updated: 2026-12-07
---
# GYM ARC: payer conversion and the catalogue (7 Dec 2026)

**Problem:** payer conversion **0.24%** (top 10% of games 1.71%, 7x; an owner Creator Hub benchmark with no public source found, platform-wide ~1.25-1.4% of DAU pay), average playtime 9 min ([[2026-12-07 GYM ARC - Benchmarks vs top games (owner numbers)]]), while payers spend a lot (owner: "500-600 R$ average"). So the job is **more first-time payers**, not higher prices: reach, and the first buy.

**State (7 Dec):** round 1 saved v2883, round 2 saved v2900, **NOT published**.

Related: [[Decisions]] (7 Dec "Payer conversion", section 4b for round 2), [[Monetization/2026-12-04 GYM ARC - Monetization deep dive (100+ ideas, ranked)]], [[Progress/2026-12-04 GYM ARC - Analytics snapshot (system audit)]] (28-day data), [[2026-12-07 GYM ARC - Catalogue and weak items]]. Research with every source URL in `Monetization/research/`: [[2026-12-07 Roblox official monetization research]], [[2026-12-07 Top games monetization research]], [[2026-12-07 F2P basics research]]; side-session note `first-purchase-research.md`. Owner (via founder): study it all before fixing the weak items.

## What is built
**Round 1 (v2883)**
1. **Starter Pack (29 R$) on sale until bought** (no 30-min expiry; "One time only"); side card from **Growth Spurt 2 + 8 min of play**, 12 s a session, never in the tutorial or over a moment/window. Premium Pack 199 stays the next step.
2. **First-purchase bonus:** first Robux buy of anything (even the 5 R$ refill) gives **+2 free trainer rolls** (restricted paid-random players: +2 GAINS boosts) and the **SUPPORTER** title; gold seal on the Store hero card and the Starter Pack's first line; permanent, no timer. It waits for the thank-you note and a calm screen: "FIRST BUY BONUS!" / "+2 FREE ROLLS · SUPPORTER title", 8 s.
3. **Logging:** `FirstPurchase` (product, Robux, spurt, minutes played), `Offer_Shown/Tapped_CoinShort`, `Offer_Shown/Tapped_FirstBuySeal`.

**Round 2 (v2900).** Owner: the locked AUTO REP button "doesnt look tempting"; the Store PASSES "look really basic and not tempting to buy"; glass NEXT BOSS card vs the old ornate Starter card: "the new style really looks so much better".
- AUTO REP locked button: gold repeat loop that turns by itself with the lock on it, "AUTO REP" + "Reps for you, hands-free", real price on the green price tag, soft shine every 5 s.
- Starter / Premium card: glass hud_box card, label, "4 FREE trainer rolls" (2 + 2 bonus, only when true), 3 "what's inside" chips (coins, shakes, 2x EXP), pack picture breaking out top-right and bobbing, full-width green price button (no red buy buttons, offer window's too).
- Store passes: white corner notch removed, benefit line on every card, MOST BOUGHT on AUTO REP (real best seller), art bob, shine on pick/hover, detail panel with yellow hook + 3 benefit lines.
- Shake Bundle and Endless Stamina out of the Store grid. 8 pass icons (+3 cane packs) by a separate art worker, wired in.

![[2026-12-07 store-passes-after.jpg]]
![[2026-12-07 auto-rep-locked-after.jpg]]
![[2026-12-07 starter-glass-after.jpg]] (phone screens in `screens/`)

## Open, in order
1. **Owner / founder, Creator Hub (settings, no code):** turn on **free pass trials** (live 2 Dec 2026, one session-long trial per pass, Try -> Buy; off by default; AUTO REP, 2x EXP, VIP first; `MarketplaceService:GetPassOwnershipAsync` tells a trial from an owner), the **Roblox Shop button** (off by default) and **Roblox-funded discounts** (Roblox pays, creator gets full price; needs the button).
2. Extra Trainer "+1 SLOT" offer when a roll lands with every slot full; 2x Coins forever as the CoinShort bar's second option.
3. Bundle ladder (Power Hour / Gym Rat / Titan Pack 45 / 179 / 549) in the Store BOOSTS tab (needs bundle art).
4. Aura Pack TRY ON.
5. Ask the owner about alter skins back in the Store.
6. Not built: a 9-19 R$ offer at each new gym unlock (needs a Creator Hub product); Premium 199 only after the Starter Pack (today it also opens at GS4 for non-buyers); 2x EXP free trial earlier, ghost boost icons (deep dive TOP 15 #4). Roblox Plus prompt (250 R$/month per new Plus sign-up via `PromptRobloxSubscriptionPurchase`, for 3 months) is unused.

## What to read 3 days after publish
1. Payer conversion (0.24% before; ~0.27-0.35% = working) and paying users / day (was 4).
2. `FirstPurchase`: how many a day, which product (expect StarterPack and StaminaRefill), at which spurt. Mostly GS4+ = the Starter card still comes too late.
3. `Offer_Shown/Tapped_StarterSticky`, `Product_Bought_StarterPack`: shows should rise a lot (was ~0 for non-new players); tap ≥ 3% good, < 1% move it.
4. `Offer_Shown/Tapped_CoinShort`: under 1% after 3 days = owner rule says remove it.
5. `Offer_Shown/Tapped_FirstBuySeal` (kid read the seal).
6. Guard rails: new players' 5-min stay (was 39%), D1 (7.1%), average session (7.4 min) must not drop; if they do, `Monetization.StarterPack.CardFromSpurt = 3`.

## Study: how games get the first purchase
Live prices pulled 7 Dec from Roblox's public APIs (they don't show when an offer pops up; that is from guides and Roblox docs).

| Game | Starter pack | Cheapest entry | Hero / VIP | Need-moment / limited |
|---|---|---|---|---|
| Pet Simulator 99 | **3-step ladder: 79 → 399 → 799** (one-time each) | "Zone 15 Offer" **4 R$**, zone offers climb with progress (9, 12, 15 ... 249), A/B price-test arms | VIP 400 | offers fire on reaching a new zone |
| Gym League | Divine 149, Hero 199, Temple 199, Starter 262 (limit 1-2) | "Pumped" pass **30**, +1 Spin 30 | VIP 262, Auto Train 450 | "Launch Offer" 99 with each new area |
| Gym Star Sim | "Starter Pack - Garry" 399 | Move Speed pass **9** | VIP 399, Double Power 599 | spins 30-39, Premium Pass 399 |
| Muscle Legends | none ("Lifter Pack" 99) | energy/protein bars **15** | Auto Lift 499, no VIP | Special Offer Pack 99 |
| Untitled Gym Game | none | Coffee **15** | Auto Train 499, VIP 299 | "Ultra Energy" 39 when out of energy, Streak Saver 39 |
| Grow a Garden | none | seeds from **7** | no VIP, 1 pass | Daily Deals 89, event eggs 149+ |
| Blox Fruits | none | EXP boost **25** | 2x Money 450 | discounted perm fruit |

**Patterns:** (1) every game has an always-visible item under 100 R$ (4-30 common); (2) a cheap one-time starter pack (79-199) and a ladder for buyers (PS99, Gym League); (3) offers triggered by progress (new zone), not time; (4) need-moment consumables 15-39 R$; (5) a cheap VIP (262-400) as first pass; (6) event pass 399-749. A cheap first buy at 39-149 R$ in 6 of 7 (PS99 Starter 79, Grow a Garden gear 39-99, Adopt Me eggs 99, DTI 55, Anime Vanguards potions 99). None sells a "first purchase x2", so our first-buy bonus is a differentiator.
Roblox starter-pack docs: best-value item made of things players can also earn; show it when a new player spawns (never on the first-ever loading screen); a timer may count in-game time; typical lift 2-10% revenue. DevForum: most first prices under 100 R$. New Sept 2026: Roblox-funded discounts.

**First purchase**
- Payers repeat: 28.8% of first-time payers buy again, almost all within 30 days (Unity 2024). Churn drops after a first buy (Google Play / Kongregate). So the first buy is the most valuable event in the funnel.
- Starter packs: under $10 (96% of 54 pros, Deconstructor of Fun), shown in sessions 3-5 for a few days (Google Play). Roblox: a first offer within the first minutes after spawning, but **never on the first-ever loading screen**. It "may" add +2-10% revenue (Roblox's old starter-pack page; partly unverified).
- Top Roblox games: a cheap first buy at 39-149 R$ in 6 of 7 (PS99 Starter 79, Grow a Garden gear 39-99, Adopt Me eggs 99, DTI 55, Anime Vanguards potions 99).

**Where and when (need moments)**
- Roblox's "right item, right time": in-play only at natural pauses, pre-play before a run, complementary after a buy, never stacked modals. Shops easy to find and easy to leave.
- Top games put every Robux offer where the need happens: a locked item on the rack (DTI), a Robux price next to the in-game price in the shop you're already in (Grow a Garden, Blox Fruits, Adopt Me), a sign at the spot (PS99). 7 of 7.
- Problem-solving items only sell when the problem is **felt** (GameRefinery, Roblox). An offer seen before the player understands the item doesn't sell.

**Presenting it**
- A player who sees only a name and price can't judge value: say **what it does** (Roblox). Hero art + one benefit line + the price in a fixed high-contrast spot. Honest emphasis: one BEST VALUE / MOST BOUGHT only where true.
- Each item has its own icon, key detail inside the circle crop, 512 px (Roblox).

**Price, ladder, bundles**
- "Most creators price too high" (Roblox, price optimization: median +4%, Slap Battles +15% after LOWERING prices). Price tests need ~60k transactions / 30 days (we're far below), so test by hand.
- Bigger pack = better value per Robux; a bonus on the top tier (PS99, TTD). A 3-step ladder (cheap / mid / big).
- Show the free price next to the Robux price: the grind anchors the value (6 of 7 top games).

**Consumables vs permanent, catalogue size**
- Passes = permanent perks; products = repeatable (Roblox). Consumables convert inside gameplay; permanents sell in a curated store (Meta).
- Choice overload is real when buyers are unsure (new kids): a small featured row up front, the full catalogue behind it. Roblox gives no number; it says rotate and refresh.

**Kid-safe rules (Roblox policy + FTC / UK Children's Code / EU)**
- Genuine discounts only, no permanent "sales", no fake stock, no restarting timers, no countdowns aimed at kids.
- Neutral words: "See Price", "View Item", "Open Shop" (never "GET IT NOW", "LAST CHANCE").
- Paid random: every outcome with % odds summing to 100% before purchase; PolicyService restricted players get a non-random path.
- Avoid chained "each step unlocks a pricier step" offers (the PS99 Forever Pack, called predatory).

## Audit: when a new player meets each offer (v2872, before the build)
Read from `Config/Monetization`, `OfferClient`, `StarterPackClient`, `StoreClient`, `CoinOffer`, `UIBus.CalmOffers`.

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

## Why would-be payers did not pay
1. **The cheap first buy is practically invisible.** The 29 R$ Starter Pack can only be bought in the first 30 minutes of total play, but its card waits for Growth Spurt 3 (~18+ min) and shows 12 s. With 9 min average playtime almost no one meets it, and after 30 min the cheapest deal jumps to 199. Top games keep a <100 R$ entry visible all the time (pattern 1-2). Real data agrees: Starter Pack 55 sales/28 days, its old pop-up 0.2% tap (wrong moment).
2. **Most players leave before any offer.** Paid cards wait for GS3; 37% leave in 3 min and the median session is ~7 min. This is the playtime worker's lever (the sim shows it is the biggest one), not something to fix by showing offers earlier in the first minutes.
3. **Every price a new player sees is 249-299.** The Store opens on Auto Rep 249; the 5-49 R$ items appear only at stamina-out or inside the Pump Shop. A kid with 80 R$ has nothing to say yes to.
4. **Nothing makes the first purchase special.** No first-buy reward, no "your first buy gets X". The Starter → Premium ladder exists but only for the rare Starter buyers.
5. **We can't see what converts first-time payers.** `Product_Bought_*` rounds to 0/day in the dashboard, the coin-shortage card logs nothing, and there's no "first purchase" event (what, when, at which spurt).

## The catalogue, item by item
("done" / "next" as of 7 Dec.)

| Item | Call | Why (study) | What exactly |
|---|---|---|---|
| Auto Rep 249 (best, 57) | **FIX** | need moment = the locked button on every machine; the benefit must be visible | Locked button rebuilt: it SHOWS the auto loop turning, "Reps for you, hands-free", green R$ tag, shine (round 2). Turn on the **free trial** (setting). |
| VIP 299 | keep | strong | Benefit lines in the Store (done). Free trial on (setting). |
| 2x EXP 249 | keep | good | Benefit line + new art (art worker). |
| 2x Coins 149 | **FIX** | weak for a forever x2: no felt need, flat art | New art + "2x coins forever" line. Need moment: when the CoinShort bar shows (coins short for a plate), its second option can be 2x COINS forever. (next) |
| Aura Pack 199 | **FIX** | picture only; cosmetics sell when seen on you (DTI racks, Store TRY ON for skins) | New art + "5 auras to wear" + detail lines (done). TRY ON for the pack's auras (next). |
| Holiday Pass 399 | **FIX** | shares the Aura art; most expensive pass; real end date | Own art (art worker); "x2 Candy Canes" line, real end date "Until 6 January" (done). |
| Extra Trainer 99 | **FIX** | clipboard icon, benefit unclear; sells when slots are FULL | Own art + "+1 trainer slot" line (done/art worker). Need moment: when a roll lands with every slot full, offer "+1 SLOT" (next). |
| 4th Trainer 149 | **FIX** | same icon as Extra Trainer | Own art (art worker), "Your 4th trainer" line (done). |
| VIP 30% OFF 209 | keep | complementary after Starter; real discount off VIP's real price | none |
| Starter Pack 29 | **FIX** | THE first-purchase item; was nearly invisible | Round 1: on sale until bought, card from GS2 + 8 min, first-buy bonus. Round 2: glass card with what's inside at a glance, green price button. |
| Premium Pack 199 | keep | complementary step after Starter | Glass card (same card) |
| DNA Token x3 249 | keep | strong (27) | none |
| DNA Token 99 | keep as **anchor** | the single makes the x3's honest "SAVE n%" true | none |
| Coins S / M / L 25 / 99 / 249 | keep, **FIX** S | Small 25 = the cheapest first buy; coins already scale with your spurts (PackCoins) | CoinShort need-moment bar (already) + logging (round 1). |
| Shake Bundle 49 | **CUT from the Store grid** | solves a problem nobody feels; dilutes the Boosts tab | Hidden from the Store (kept in config, Coach Dex shelf and old receipts). |
| Endless Stamina 49 | **CUT from the Store grid** | stamina is rarely a wall (Recovery {} on 7 Dec); the 5 R$ refill covers the felt moment | Hidden from the Store; the stamina-out offer keeps working. |
| Stamina Refill 5 | keep | the tiny felt-need buy on the tutorial treadmill | none |
| Server Boost 99 | keep, measure | social, unknown | none |
| Quest Reroll 19 | keep | sold only at its need moment | none |
| Restore a present 25 | keep | need moment (advent calendar) | none |
| Candy Canes 150/500/1600 | **FIX** art | they reuse the DNA token art | Own art (art worker, optional set) |
| Supplements x1 / x5 | **MERGE** into the bundles | 0 sales; 6 tiny SKUs dilute | Kept in the Pump Shop; the Store shows the bundle ladder instead (next). |
| Titan Serum x1 / x3 | keep in Pump Shop | x3 sold 8 | in the Titan Pack bundle |
| Monster Mix, Beast Formula | keep | unknown; Pump Shop | none |
| Power Hour / Gym Rat / Titan Pack 45 / 179 / 549 | **FIX: show in the Store** | a real 3-step value ladder with a true BEST VALUE, hidden in the Pump Shop | Store BOOSTS row (next, needs their art). |
| Old supplements | CUT (already off sale) | — | none |
| Alter skins 149-299 | **ASK OWNER** | sold 8 in 7 days from a hidden tab; the study says show it where kids look | The owner REMOVED the Store SKINS tab on 27 Oct (`SKINS_TAB = false`, "do 3 so we can remove skins from the shop menu"). Not overturned: asking. |

## Sim: first purchase (`Calc/revenue/payer_conv_sim.py`, output `payer_conv_whatifs.txt`)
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

### Re-calibrated: Re-calibrated to the owner's numbers (7 Dec, 2nd pass): few payers, high spend
Owner: payers spend "500-600 R$ average" but only 0.24% pay. So the problem is HOW MANY buy, not how much. Sim re-calibrated with a low reach and a high willingness to pay (`payer_potential 0.0045`, `wtp_median 700`, sigma 1.0; `Calc/revenue/calib_high_arppu.py`, output `payer_conv_whatifs_high_arppu.txt`): base payer conversion 0.25% (0.17-0.33), matching the dashboard.
- The sim's 30-day spend per payer tops out near 320 R$ because a payer runs out of things worth buying within 30 days. The owner's 500-600 is likely lifetime spend. Either way, more spend per payer is not the lever.
- On this calibration: A+B+C (what was built) gives **0.28% (0.21-0.38), earned +10%**. If the cheap first buy turns 15-35% more kids into payers: **0.33-0.37%, +26 to +42%**. With the playtime push too: **0.42%, +84%**.
- Conclusion (unchanged, sharper): every lever that matters is about REACH and the FIRST buy. Kids must see an offer they want at a need moment (cheap Starter, AUTO REP when tapping gets tiring, a Store that sells benefits). Raising prices or adding expensive items is not the job.

## Sim: catalogue (`Calc/revenue/catalogue_sim.py`, output `catalogue_sim.txt`)
High-ARPPU calibration (payer_potential 0.0045, wtp 700; base 0.25%).

| Change (one at a time vs base) | Earned 30 d p50 (p10-p90) | vs base | Payer conv |
|---|---|---|---|
| Base (hidden items as today) | 19.2K (12.8-29.2K) | 0 | 0.25% |
| 1 Alter skins in the Store (impulse 0.04 -> 0.2) | 20.7K | +8% | 0.25% |
| 2 Bundles + Titan in the Store | 20.1K | +5% | 0.25% |
| 3 Cut weak SKUs from the grid (others seen 8% more) | 20.8K | +9% | 0.26% |
| 4 Tempting passes (benefit lines, art, AUTO REP button: worth x1.1, seen x1.15) | 22.4K | +16% | 0.25% |
| 5 Extra Trainer at the slots-full moment | 20.7K | +8% | 0.26% |
| **All 1-5** | **24.9K (17.1-31.6K)** | **+30%** | **0.28%** |

Honest read: p10-p90 is about +-35%, so single changes under ~10% are inside the noise; the guessed effect sizes (impulse, value) are assumptions, not data. The sim says catalogue fixes raise **spend** more than **payer conversion** (0.25% -> 0.28%); the payer-count lever is still the first-purchase work (Starter, first-buy bonus, free trials) and reach (playtime). Read the real numbers 3 days after publish.

## Kid checks (overstimulated + impatient, `Calc/payer_conv_kid_sim.py`)
Kids start blind (only the on-screen text). 2,000 kids aged 6-12 around Growth Spurt 2 (~min 10), where the Starter card can now appear.
- The Starter card waits for a calm screen (no moment, top card, other offer, Coach Dex talking; 3 s free): overload 0.95 s → 0.01 s per kid; no collisions with the GS2 card, READY line or the playtime gift.
- **Found:** a first-buy reward toast 2.5 s after buying lands on the purchase's own thank-you note: both missed by ~83% of kids. **Fix built:** the bonus waits for the thank-you note + a calm screen, and is short ("FIRST BUY BONUS!" / "+2 FREE ROLLS · SUPPORTER title", 8 s): missed 0%.
- Also found (not this change, already in the live game): the GS2 card and the 10-minute playtime gift arrive together for ~28% of kids, so GS2 is missed. Passed to the playtime worker.
- Impatient kid: nothing new blocks play. The card is on the right edge, 12 s a session, tap = the pack window, X closes; free progress is unchanged; no new pop-up in the tutorial or the first 8 minutes.

## Making a pass tempting
**Study (how top games make a pass tempting; Roblox creator docs, DevForum, wikis; PS99 / Muscle Legends details from memory, to re-check live):**
- The locked button sits where it's needed (Auto Clicker / Auto Train beside the action), with a padlock AND the R$ price, and says the benefit as a number or a plain promise ("trains while you're away"). After buying, the same button is the ON/OFF toggle.
- Every pass card: hero art, a one-line benefit, and the price in a fixed high-contrast spot (green/gold). No click needed to learn the price or what it does.
- Honest emphasis: one BEST / MOST BOUGHT label only where true; glow or gradient on the key card; a shine sweep and a gentle bob on the art (hero card at least).
- The detail panel sells: big art, 2-3 benefit lines, the price, one buy button.
- **New (2 Dec 2026): Roblox's official pass "Try" button.** One free trial per pass, for one session. A creator setting turns it on: Creator Hub > Monetization > Shop > Free Trials, off for new passes. `MarketplaceService:GetPassOwnershipAsync` tells a trial from a real owner. Biggest lever for AUTO REP: founder/owner to switch it on (we can't from Studio).
- Don'ts (Roblox policy): no fake discounts or restarting timers, no "GET IT NOW / LAST CHANCE", no offer on first load or mid-action.
