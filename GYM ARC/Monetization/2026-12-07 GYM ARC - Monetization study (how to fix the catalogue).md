---
tags: [gymarc, monetization, study]
updated: 2026-12-07
---
# GYM ARC: monetization study, and how to fix the catalogue (7 Dec 2026)

Why: payer conversion 0.24% (top 10% of games: 1.71%), while payers spend a lot (~500-600 R$). So the job is **more first-time payers**, not bigger prices. Owner (via founder): study it all before fixing the weak items.
Research notes (with every source URL): `Monetization/research/` — [[2026-12-07 Roblox official monetization research]], [[2026-12-07 Top games monetization research]], [[2026-12-07 F2P basics research]]. Catalogue being judged: [[2026-12-07 GYM ARC - Catalogue and weak items]]. First-purchase study: [[2026-12-07 GYM ARC - Payer conversion study]].

## 1. What proven practice says (short; sources in the research notes)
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

**Roblox features we're not using (Creator Hub settings, owner/founder only)**
- **Free pass trials** (live 2 Dec 2026): one session-long trial per pass, Try → Buy in Roblox's Shop. Off by default for each pass. Best fit: AUTO REP, 2x EXP, VIP.
- **Roblox's Shop button** (off by default; Roblox recommends on) and **Roblox-funded discounts** (Roblox pays the discount, we're paid full price; needs the Shop button on).
- **Roblox Plus prompt**: 250 R$/month per new Plus sign-up through `PromptRobloxSubscriptionPurchase`, for 3 months.

**Kid-safe rules (Roblox policy + FTC / UK Children's Code / EU)**
- Genuine discounts only, no permanent "sales", no fake stock, no restarting timers, no countdowns aimed at kids.
- Neutral words: "See Price", "View Item", "Open Shop" (never "GET IT NOW", "LAST CHANCE").
- Paid random: every outcome with % odds summing to 100% before purchase; PolicyService restricted players get a non-random path.
- Avoid chained "each step unlocks a pricier step" offers (the PS99 Forever Pack, called predatory).

## 2. The catalogue, item by item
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

## 3. Sim of the top changes
`Calc/revenue/catalogue_sim.py` on the high-ARPPU calibration (payer_potential 0.0045, wtp 700; base 0.25% payers). Output `catalogue_sim.txt`. See the table below (filled after the run).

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

## 4. Built (7 Dec)
- Round 1 (saved v2883): Starter Pack until bought + GS2/8 min card, first-buy bonus (+2 rolls + SUPPORTER), FirstPurchase / CoinShort / FirstBuySeal logging.
- Round 2 (saved v2900, NOT published; phone screens in `screens/`): AUTO REP locked button; Starter / Premium glass card (green price); Store passes (no white notch, benefit lines, MOST BOUGHT, bob + shine, detail-panel benefit lines); Shake Bundle + Endless Stamina out of the Store grid.
- Art worker (separate session): 8 pass icons (+3 cane packs), wired in v2900.

![[2026-12-07 store-passes-after.jpg]]
![[2026-12-07 auto-rep-locked-after.jpg]]
![[2026-12-07 starter-glass-after.jpg]]

## 5. Next (in order)
1. **Owner / founder, Creator Hub (no code):** turn on free pass trials (AUTO REP, 2x EXP, VIP first), the Roblox Shop button, Roblox-funded discounts.
2. Extra Trainer at the slots-full moment; 2x Coins as the CoinShort bar's second option.
3. The bundle ladder in the Store BOOSTS tab (needs bundle art).
4. Aura Pack TRY ON.
5. Ask the owner about alter skins back in the Store.
