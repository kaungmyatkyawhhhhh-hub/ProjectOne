---
date: 2026-12-04
tags: [gymarc, monetization, revenue-sim, ideas, ranked]
status: proposal (nothing built from this note yet)
---
# GYM ARC: monetization deep dive (100+ ideas, ranked)

Owner (4 Dec): "find a million ways to make monetization better, and im not exaggerating ... u can take 1 hour long for monetization".
Based on: [[2026-12-04 GYM ARC - Analytics snapshot (system audit)]] (real 28-day data), [[2026-12-04 GYM ARC - System audit + monetization (revenue sim)]] (what changed today), [[GYM ARC - Monetization]], [[2026-10-29 GYM ARC Prices - every coin and Robux item]], [[K04 Monetization and economy]], the Tap / Tizzy notes ([[Roblox Playbook/Research notes/2026-12-04 YouTube - AI Roblox dev and revenue (30dev, Tap, Tizzy)/00 INDEX]]), the live catalogue read in Studio (placeId 80031260599632, read-only) and the revenue sim (`GYM ARC/Calc/revenue/gymarc_real_calibrated.json`).

**Jump to:** [[#TOP 15: build now in code (no new Creator Hub products)]] · [[#TOP 10: need the owner (Creator Hub)]] · [[#Sim results]] · [[#All ideas]]

## The situation in 6 lines
1. **R$48K / 28 days**, payer conversion **0.29%** (genre band ~0.5-2.2%; sim-genre median 0.39%), ARPPU **194** (genre median ~62-79, so our payers already spend well).
2. **The problem is how few people buy, not how much payers spend.** Most of the gain is in getting more kids to make a first purchase, plus more players (traffic + retention).
3. **What sells:** Auto Rep, VIP, 2x EXP, Premium Pack, Large Coins, Extra Trainer, Titan x3, Endless Stamina. Passes are 56% of the money, dev products 44%. In Tizzy's hit game, dev products were 64%.
4. **Offer cards that work are moment cards:** record supplement 14.8%, HUD slot 6.3%, Titan after alter 5.3%. Pop-ups that interrupt are ignored (0.2%) and were removed today.
5. **The top of the shop is 549 R$** (Titan Pack), and bundles and Titan items are **not in the STORE at all** (`store = false`, Pump Shop only).
6. **Christmas (Sat 5 Dec 15:00 UTC) has two money hooks already coded but switched off, waiting for owner products:** the Holiday Pass (`Pass_HolidayPass` doubles Candy Canes in `AdventService`) and the Advent RESTORE (`Config/Advent.RestoreProduct = 0`, so the button is hidden).

## Found in the code (read-only check, 4 Dec)
- **Paid power in a competition:** TITAN SERUM's +10% MAX OUT power (`MaxOutService` line ~75) also counts inside a LIFT-OFF. This breaks the owner rule "no paid power in competitions" (K04), and the "LIFT-OFF soon: go TITAN?" card sells exactly that. **Fix first:** no Titan power inside a LIFT-OFF round (TOP 15 #1).
- **Products coded but with no id:** Server Boost (`ServerBoost`, the whole board and chip code exists), Fast Recovery, Iron Lungs, Shake Fridge and Gene Lock passes, the Holiday Pass and the Advent Restore.
- **`PaidRandom` flags** are set on the coin packs, DNA and the Starter and Premium packs (coins and tokens buy rolls). Where `PolicyService` restricts paid random items, those are hidden. Keep this.
- `StarterPack.WasPrice = 250` / `VipDeal.WasPrice = 299` are still in Config. The client only crosses out VIP's **real** live price (honest), but never show `WasPrice` anywhere.
- Roblox Plus prompt row: 586 prompts a day; Roblox pays 250 R$ a month for 3 months per new subscriber who joins through our prompt. The subscribe event isn't counted in the dashboard yet.

## Rules every idea was checked against
- **Kids (9-15):** no fake timers or "only N left"; real end dates are allowed ("ends 6 Jan"). No crossed-out prices that were never real. No public spending leaderboards. Calm words.
- **Roblox rules:** paid random items only with the odds shown + PolicyService (owner, 18 Nov). Never block free play behind a skip (everything stays reachable for free). Grant only in ProcessReceipt, save first, never twice.
- **Owner rules:**
  - simple beats complex;
  - a pop-up tapped by fewer than 1% is banned;
  - one prompt at a time;
  - never in the tutorial;
  - calm until Growth Spurt 3;
  - coin prices and rewards are FIXED numbers;
  - Robux luck for trainer rolls was rejected on 29 Oct;
  - no paid power in competitions;
  - the owner publishes.

## Sim results
Model: `gymarc_real_calibrated.json` (real 28 days: 2,600 new players a day, D1 7.1%, D7 1.36%, payers ~0.46% in the sim, ARPPU ~192; earned p50 **49,056 R$** per 30 days with p10-p90 36-65K). One change per run against that base.
**Column A:** one 200-run forecast (seed 1). **Column B:** the mean of four 100-run forecasts with different seeds, which shows the noise. Scripts and outputs: `GYM ARC/Calc/revenue/deepdive_whatifs.py`, `deepdive_seeds.py`, `deepdive_whatifs.txt`.

| # | What-if (one change vs base) | A: earned p50 (p10-p90) | A vs base | B: mean p50 | B vs base |
|---|---|---|---|---|---|
| 0 | BASE | 49,056 (36,298-64,862) | +0% | 47,501 | +0.0% |
| 1 | Holiday Pass 399 (x2 canes + title + gold tiles) | 54,362 (41,270-68,074) | +11% | 54,489 | +14.7% |
| 2 | Holiday Pass 199 | 53,585 (39,525-66,280) | +9% | 53,409 | +12.4% |
| 3 | Advent Restore 25 (missed day) | 48,810 (35,299-62,827) | -1% | 47,979 | +1.0% |
| 4 | Bundles+Titan in the STORE (bundles x2 looks) | 49,827 (36,561-64,862) | +2% | 47,868 | +0.8% |
| 5 | Whale pack 999 (new product) | 49,317 (37,791-65,795) | +1% | 47,684 | +0.4% |
| 6 | Whale pack 1,999 (new product) | 48,422 (36,695-62,308) | -1% | 48,107 | +1.3% |
| 7 | Pass bundle 'All the Gains' 599 (Auto Rep+2x EXP+VIP perks) | 50,800 (35,312-65,358) | +4% | 49,331 | +3.9% |
| 8 | Server Boost 99 (whole server x2, name on board) | 48,913 (35,312-64,642) | -0% | 48,375 | +1.8% |
| 9 | Gift a pass to a friend (249 avg) | 48,448 (35,211-63,975) | -1% | 48,044 | +1.1% |
| 10 | Private servers 100/mo | 48,918 (35,211-63,149) | -0% | 48,690 | +2.5% |
| 11 | Experience subscription 'Gym Club' ~500 R$-eq/mo | 49,397 (35,404-62,827) | +1% | 48,358 | +1.8% |
| 12 | Trainer Roll x10 for Robux 99 (odds shown) | 52,486 (39,339-65,116) | +7% | 51,572 | +8.6% |
| 13 | Auto Rep free trial (Auto Rep looks x1.5) | 53,716 (41,209-67,570) | +9% | 52,930 | +11.4% |
| 14 | Titan cards after MAX OUT fail / LIFT-OFF (supps x1.4) | 50,504 (38,158-66,423) | +3% | 49,240 | +3.7% |
| 15 | Starter Pack 29->49 | 51,016 (35,737-63,201) | +4% | 49,968 | +5.2% |
| 16 | Starter Pack 29->49 + worth more (value 2.4) | 50,736 (38,521-67,382) | +3% | 49,955 | +5.2% |
| 17 | 2x Coins 149->199 | 49,516 (37,611-65,548) | +1% | 48,532 | +2.2% |
| 18 | VIP 299->399 (+chest) | 52,202 (37,426-64,126) | +6% | 50,151 | +5.6% |
| 19 | More would-be payers +25% (better first-buy flow) | 61,197 (47,018-75,605) | +25% | - | - |
| 20 | Retention D1 9.5 / D7 2.0 (Christmas build) | 51,470 (40,023-65,984) | +5% | - | - |
| 21 | Session 9 -> 12 min (Creator Rewards / premium minutes) | 49,154 (36,392-64,951) | +0% | - | - |
| 22 | TOP 15 code package (no new products) | 67,261 (53,305-85,155) | +37% | 68,959 | +45.2% |
| 23 | TOP 10 owner package | 60,968 (44,967-77,164) | +24% | 59,356 | +25.0% |
| 24 | TOP 15 + TOP 10 | 82,020 (64,910-100,170) | +67% | 81,374 | +71.3% |
| 25 | TOP15+TOP10 + Christmas retention | 85,875 (65,716-105,085) | +75% | 86,570 | +82.2% |

**How to read it:**
- The sim's p10-p90 band is about ±30%, so any change under ~±4% is noise.
- The sim has no cannibalisation: a new offer never steals from an old one, so new products look a little better than they are.
- It has no "annoyance": a card that drives kids away costs nothing in the model.
- It can't see social effects (Server Boost, gifting) or Christmas-only timing.
- What it does show well: **getting more kids to buy for the first time beats any single new product** (+25% would-be payers ≈ +25%).
- The biggest single items:
  - Holiday Pass 399 (+11 to +15%);
  - the Auto Rep trial (+9 to +11%, already built);
  - Robux trainer rolls (+7 to +9%, but the owner said no);
  - VIP 399 with a chest (+6%);
  - Starter Pack 49 (+4 to +5%);
  - the Full Gym bundle (+4%).
- Whale packs (999 / 1,999), Server Boost, gifting, private servers and a subscription each add only 0 to +2.5% while so few people pay.
- **All TOP 15 + TOP 10 together: ~81K vs ~48K (+67 to +71%); with the Christmas retention: ~86K (+75 to +82%).** Doubling the players (ads after the publish) still does more than all of these together (109K in the earlier run).

## TOP 15: build now in code (no new Creator Hub products)
Ordered by expected gain per hour of work. Each uses products that already exist. All of them: one card at a time, never in the tutorial, nothing before Growth Spurt 3 unless the player opens it.

| # | Build | Exact numbers | Where | Why (data) |
|---|---|---|---|---|
| 1 | **Fairness fix: TITAN gives no MAX OUT power inside a LIFT-OFF round.** The LIFT-OFF card sells Titan's EXP instead ("x2.5 EXP for 15 min") | `MaxOut.TitanPowerInLiftOff = false`; MAX OUT records outside LIFT-OFF keep +10% | `MaxOutService` (~line 75: skip when the attempt is in a LIFT-OFF), `OfferClient` LIFT-OFF card text | Owner rule "no paid power in competitions"; protects the game's clippable fair contest |
| 2 | **Put the bundles and Titan items in the STORE**: a DEALS strip at the top of BOOSTS with Titan Serum 149, Titan x3 399, Power Hour 45, Gym Rat 179, Titan Pack 549 (BEST VALUE, true: saves 48) | `store = true` + `tab = "Boosts"` on those 5; order: Titan Pack, Titan x3, Gym Rat, Power Hour, Titan Serum | `Config/Monetization` ProductByKey, `StoreClient` tab order | Today only the Pump Shop sells them; Titan x3 still sold 8 (2,118 R$). Sim: bundles x2 looks, 0 to +2% (small but free) |
| 3 | **Coin-shortage card at the 3 big coin sinks:** tapping a trainer roll, a plate tier or a DNA token without enough coins shows one card with the exact pack that covers it ("Large Coins: +54,000 coins, enough for SILVER") | Shows the smallest pack whose amount (`PackMinutes` x CoinRate) covers the gap; once per sink per session | `TrainersPanel` roll button, the plate forge client, `GeneticsClient`; card in `OfferClient` (`CoinShort`) | Trainer rolls are the most used system (10.6K/day, 153M coins); plates 83M. The moment of need, like the 14.8% record-supplement card |
| 4 | **Ghost boost icons:** in the boost row, a dim 2x EXP / AUTO / VIP icon for players who don't own them; tap = that pass's card | Max 2 ghosts; after GS3; hide after 3 closes | `ActiveBoostsClient` (same place as the HudSlot "+" slot) | The HUD slot is the second-best card (6.3%) and never interrupts |
| 5 | **2x EXP free trial:** once per player, 5 min of 2x EXP right after their 3rd Growth Spurt celebration; at the end, one card "Trial over: keep 2x EXP forever?" | `TRIAL_2X_SECONDS = 300`, `FROM_SPURT = 3`; saved `settings.exp2TrialUsed` | `BoostService` (source "Trial2x"), `OfferClient` (`Exp2TrialEnd`), mirror of today's Auto Rep trial | Same pattern as the Auto Rep trial (sim Auto Rep x1.5 looks: about +9%) |
| 6 | **VIP daily chest** in the VIP GYM (promised in the 29 Oct plan): every 20 h a chest with 2,500 coins + 1 GAINS + 1 Energy Shake. Non-VIPs see it locked with "VIP" (tap = VIP card) | Fixed numbers; once per 20 h | New `VipChestService` + a chest model in `workspace.Town.VipGym`; `MembersService` checks Pass_VIP | VIP is the #1 earner (7.9K). A daily reason makes it worth 299 and brings VIPs back (D1). Sim VIP 399 + chest: +6% |
| 7 | **VIP GYM peek:** once per player, a non-VIP can train 60 s inside the VIP GYM; leaving shows "VIP: +25% gains here, +25% coins, a daily chest" | 60 s; once | `MembersService` (temporary attribute `VipPeek`), `MembersClient` exit card | The door already opens the VIP prompt. A free taste beats a locked door (same logic as the Auto Rep trial) |
| 8 | **One offer queue for the whole game:** at most 1 card on screen, at least 4 min between any two paid cards, a card closed 2 sessions in a row stops showing for that player | `OfferGap = 240`, `CloseLimit = 2` | New `Shared/UI/OfferQueue` used by `OfferClient`, `StarterPackClient`, `PumpShopClient`, `PlusClient` | Owner rule "one prompt at a time"; keeps tap rates high |
| 9 | **A switch for every offer in Creator Hub Configs:** `Offer_<id>_On` (true/false), so a card under 1% can be turned off in a minute with no publish | One LiveConfig key per card | `OfferQueue` reads LiveConfig (same as `LiveEvents` does) | Lets the owner act on the dashboard the same day |
| 10 | **Instant Stamina Refill (5 R$) as the second button** on the out-of-stamina card: "Refill now R$5 · Endless 15 min R$49" | Existing products 3726399101 / 3718306417 | `OfferClient` stamina card | SuppStamina card 2.5%; a 5 R$ choice is the easiest first purchase in the game |
| 11 | **First-purchase thank-you gift:** the first Robux purchase of any kind also gives 1 free trainer roll + the "SUPPORTER" title (said honestly in the Store: "Your first purchase also gets a free trainer roll") | 1 roll; once per player | `MonetizationService` ProcessReceipt (data.firstBuyGift) | First purchase is the bottleneck (0.29%). Sim: +25% would-be payers = +25% revenue, so even a small lift here is worth more than any new product |
| 12 | **Purchase celebration everyone sees:** a buyer gets a 3 s gold burst over their head and the server feed says "<name> got AUTO REP!" (passes and bundles only) | Max 1 feed line per 60 s per server | `MonetizationService` -> PlayerEvent; `NameplateClient` burst; Notify feed | Social proof; other kids learn the item exists (owner: "people only know auto train exists from the shop") |
| 13 | **CHRISTMAS deals tab (5 Dec to 6 Jan):** the Store opens on a CHRISTMAS strip (Titan Pack, Premium Pack, Starter Pack in Christmas art, Advent RESTORE and the Holiday Pass once they have ids); the end date "until 6 Jan" is shown (real, not a timer) | Strip only while `LiveEvents` Christmas is on | `StoreClient` (tab "Christmas" first), `Config/UI` DealBackgrounds Christmas art | The update brings back old players; they open the Store first (506 opens a day) |
| 14 | **Alter skins in the STORE** (today only in Inventory > Alters): a SKINS tab with the 6 Robux variants and a 3D try-on (turn your own body), plus a weekly "featured skin" | Prices as now (149-299); featured = one per week, by week number | `StoreClient` new tab + viewport; `AltersPanel` reuse | Rose Gold 8 sales (1,589), Zombie 616, Inferno 210 in 7 days, all from a hidden tab. Cosmetics = no power, safe |
| 15 | **Measure it:** every `Product_Bought` gets a `source` (store / card id / pump shop / world) and a value; A/B half of new players by UserId parity for each new card (e.g. #3 on/off) | `Analytics.ShopEvent` with source; `ABGroup = UserId % 2` | `Analytics`, `MonetizationService`, `OfferQueue` | Product_Bought rounds to 0 a day in the dashboard today; without a source we can't tell which card sells |

**Sim of the TOP 15 package:** earned p50 **~68K vs ~48K, +37 to +45%** (row 22).
- Inputs (assumed): bundles x2 looks, Auto Rep x1.5, supplements x1.4, 2x EXP x1.3, VIP x1.2, would-be payers +15%.
- About half of the gain is that +15% more first-time buyers (from #3, #10, #11). It is an assumption: check it with the payer % after the publish.

## TOP 10: need the owner (Creator Hub)
Each line is exactly what to make. The code for #1, #2 and #3 already exists and only needs the id pasted (Claude does that once the id is sent).

| # | Make this | Type | Price | What's inside / does | Code status | Sim |
|---|---|---|---|---|---|---|
| 1 | **Holiday Pass** (do it before Sat 15:00 UTC) | Game pass | **399** | x2 Candy Canes until 6 Jan + gold "SANTA'S STRONGEST" title (kept forever) + gold present tiles in the calendar. Description must say that x2 canes ends 6 Jan | `Config/Advent` + `AdventService` ready: key `HolidayPass` in `Config/Monetization.Passes` | **+11 to +15%** (54.4K vs ~48-49K); 199 gave +9 to +12%, so 399 |
| 2 | **Restore a present** | Dev product | **25** | Claims one missed (past) advent day | `Advent.RestoreProduct = 0`, set to the id | +1% (noise), but the cheapest first purchase during the whole event |
| 3 | **Server Boost** | Dev product | **99** | 2x gains for everyone in the server for 30 min; your name on the board | `ServerBoost` key exists with no id; the board and chip are coded | +2% (the sim can't model buying for the whole server); a Grow a Garden-style social buy, best during Gift Rush |
| 4 | **Candy Cane packs** | 3 dev products | **49 / 149 / 399** | 150 / 500 / 1,600 Candy Canes (Frost Titan skin = 750, Gingerbread = 200, Santa Hat = 40) | New: `AdventService` grant + a CANES row in the Christmas tab | not simmed (Christmas-only); the most-wanted event items become buyable, no randomness |
| 5 | **Starter Pack price test** | Price test | **29 vs 49** | Same pack; Creator Hub > Monetization > price testing, 2 weeks | none | 49: +4 to +5%; only a real Roblox test can say |
| 6 | **VIP 299 → 399**, after TOP 15 #6 (daily chest) ships | Pass price | **399** (the VIP 30% OFF deal 209 → 279) | Same perks + daily chest | none | **+6%** with the chest |
| 7 | **"Full Gym" pass bundle** | Dev product (bought once) | **599** | Grants Auto Rep + 2x EXP + VIP (797 separately, saves 198); hidden if you own any 2 of them | New: `MonetizationService` sets the 3 pass attributes from data.bundlePasses | +4% |
| 8 | **Mega Titan Pack** (big-spender top shelf) | Dev product | **999** | 8 TITAN SERUM + 10 GAINS + 10 STAMINA + 3 DNA Tokens (1,709 R$ separately, saves 710) | New bundle row in `Config/Monetization` (same as Titan Pack) | 0 to +1% (big spenders are rare while payers are 0.29%; it still raises the top of the shop, Tap's ARPPU point) |
| 9 | **5th Trainer slot** | Game pass | **199** | +1 trainer slot after the 4th | Pattern of `ExtraTrainer2` | not simmed separately; trainers are the most used system |
| 10 | **Gift a pass** | 3 dev products | **249 / 299 / 249** | "Gift Auto Rep" / "Gift VIP" / "Gift 2x EXP" to a player in your server (they get it, you get a GIFTER title) | New: `MonetizationService` gift flow (target chosen before the prompt, checked again in ProcessReceipt; refused if they already own it) | +1% (the sim can't see friends); Christmas is the gifting season |

Also for the owner (settings, no product): turn **managed / regional pricing ON for every pass** (the Pump Shop products already have it; Russia + Brazil + Indonesia + Philippines + Mexico ≈ 23% of players); make sure the **private server price is 99 R$**.

## All ideas
Legend:
- **Gain:** sim number where tested, otherwise H / M / L with a reason.
- **Effort:** S (under 2 h), M (half a day), L (1+ days).
- **Safe:** passes the kid and Roblox rules (notes where careful).
- **Hub:** needs the owner in Creator Hub.

### A. Game passes
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| A1 | Holiday Pass 399 (x2 canes, gold title, gold tiles) | **+11 to +15%** sim | S | yes, real end date 6 Jan | yes | `Config/Monetization.Passes` key HolidayPass |
| A2 | VIP daily chest (2,500 coins + GAINS + Shake every 20 h) | M-H: VIP #1 earner; daily return | M | yes | no | new VipChestService, VipGym |
| A3 | VIP 299 → 399 after the chest | **+6%** sim | S | yes | yes | Creator Hub price |
| A4 | 2x Coins 149 → 199 | +1% sim (noise) | S | yes | yes | Creator Hub price; low priority |
| A5 | Gene Lock pass 199 (reroll keeps your best grade): already in Config, no id | M: 1,495 rerolls a day | S | yes | yes | PassByKey.GeneLock + GeneticsService |
| A6 | 5th Trainer slot 199 | M-H: trainers = most used system | S | yes | yes | ExtraTrainer3 like ExtraTrainer2 |
| A7 | Multi-roll pass 149: roll 3 trainers in one tap (coins still paid, same odds) | M: 10.6K rolls a day, saves taps | S | yes (no luck) | yes | TrainersPanel, TrainerService |
| A8 | Offline Coins x2 pass 99 | M: 1.1K offline claims a day | S | yes | yes | OfflineCoins grant |
| A9 | Fast Recovery + Iron Lungs merged into one "Big Lungs" pass 149 | L: Christmas build removed the stamina wall early | S | yes | yes | PassByKey (exists) |
| A10 | Shake Fridge pass 149 (free shake every 10 min) | L | S | yes | yes | PassByKey (exists) |
| A11 | Legend Look cosmetic pass 499 (Legend Form colours + star aura style) | M: whale cosmetic, no power | L | yes | yes | Config/Auras, Alters |
| A12 | Aura Pack 2 (5 new auras) 199 | L-M: Aura Pack 3 sales / 7 days | M | yes | yes | Config/Auras |
| A13 | Pass perks visible to others (VIP crown on the nameplate, gold rack glow for Auto Rep owners) | M: other kids see what a pass is | S | yes | no | NameplateClient, MachineClient |
| A14 | Pass card says each perk as a number ("+25% coins, +10% EXP") everywhere | L-M | S | yes | no | StoreClient hero text |
| A15 | Thank-you screen after a pass lists what changed right now ("Your reps now give 2x EXP") | L | S | yes | no | MonetizationService PlayerEvent |

### B. Developer products
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| B1 | Advent Restore 25 | +1% sim; easiest first buy in the event | S | yes (past days only) | yes | Advent.RestoreProduct |
| B2 | Server Boost 99 (whole server x2, name on board) | +2% sim; the social side can't be modelled | S | yes | yes | ServerBoost key (coded) |
| B3 | Candy Cane packs 49 / 149 / 399 (150 / 500 / 1,600) | M-H in December | M | yes | yes | AdventService |
| B4 | Mega Titan Pack 999 (8 Titan + 10 GAINS + 10 STAMINA + 3 DNA) | 0 to +1% sim | S | yes | yes | ProductByKey bundle |
| B5 | Ultimate pack 1,999 | -1 to +1% sim: not now | S | yes | yes | later, at 1%+ payers |
| B6 | Titan Serum x10 for 1,099 | L-M: repeat buyers | S | yes | yes | SupplementPacks.TitanSerum |
| B7 | DNA Token x10 for 699 | M: DNA x3 is top-10 (1,750) | S | yes (odds already shown on Genetics?) check | yes | ProductByKey |
| B8 | Huge Coins 499 (400 min of your coins) | M: Large Coins is #2 in 7 days | S | yes | yes | PackMinutes.CoinsHuge = 400 |
| B9 | Trainer roll x10 for 99 R$ (odds shown) | **+7 to +9%** sim, but the owner rejected Robux rolls (29 Oct) | S | allowed only with odds (18 Nov rule) | yes | **ask before building**: conflicts with the 29 Oct rule |
| B10 | Robux-only Christmas skin "Snow Globe" 199, sold until 6 Jan (real date) | M | M | yes | yes | Config/Alters.Variants |
| B11 | One new Robux alter skin every update (Obsidian, Chrome, Neon) 199-299 | M: skins sell steadily | M each | yes | yes | Alters.Variants + Products |
| B12 | "Finish the spurt" product: +25% of the current Growth Spurt bar, 49 R$ | M | S | careful: it's a skip, but every spurt stays free; never in the first 3 spurts | yes | ProgressService |
| B13 | Offline x2 claim on the come-back screen, 25 R$ | M: 212 come-back claims + ~1.1K offline claims a day | S | yes | yes | ComeBackClient |
| B14 | Trainer snack bundle 49 (10 L snacks) | L: snacks are a small sink | S | yes | yes | TrainerService |
| B15 | Quest Reroll surfaced on the quest card (exists, 19) | L | S | yes | no | Quests window |
| B16 | Endless Stamina 30 min for 89 | L | S | yes | yes | EndlessStaminaMinutes |
| B17 | "Second Titan" discount: 2nd Titan in the same session 99 instead of 149 (real, shown up front) | L-M | M | careful: no "was" wording | yes | separate product |
| B18 | Crew chest 149: the whole crew online gets x2 coins for 20 min | L-M: crew usage not measured yet | M | yes | yes | Crew service |

### C. Bundles
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| C1 | Bundles + Titan in the STORE (TOP 15 #2) | +1 to +2% sim | S | yes | no | Config store flags, StoreClient |
| C2 | "Full Gym" 599 (Auto Rep + 2x EXP + VIP) | **+4%** sim | M | yes | yes | MonetizationService |
| C3 | Starter Pack 29 → 49 with more inside (+1 Titan Serum) | +4 to +5% sim | S | yes | yes (price) | price test first |
| C4 | Pro Pack 149, once, at Alter 1 (3 Titan + 5 DNA + 25,000 coins) | M: a second once-only pack for mid game | S | yes | yes | StarterPackClient pattern |
| C5 | Santa's Sack 299 (500 canes + 2 Titan + Christmas title) | M in December | S | yes | yes | AdventService |
| C6 | "400 Robux fits" row in the Store: 2x EXP + 2x Coins 398, VIP + Extra Trainer 398 (2 taps, 2 prompts) | L-M: kids buy 400 R$ bundles | S | yes | no | StoreClient |
| C7 | x5 / x3 cards always show "SAVE n R$" (only true savings) | L | S | yes | no | StoreClient |
| C8 | Power Hour (45) offered on the out-of-stamina card for owners of Endless Stamina | L | S | yes | no | OfferClient |
| C9 | Supplement starter set (1 of each, 99) for players who never used one | L-M | S | yes | yes | ProductByKey |

### D. Offers and moments (cards; existing products)
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| D1 | Titan card after a failed MAX OUT (built today) | supplements x1.4 = +3 to +4% sim | done | careful: K04 said "never after a fail"; keep only if tap ≥1% after 7 days | no | OfferClient |
| D2 | LIFT-OFF Titan card sells EXP only (TOP 15 #1) | fairness | S | **required** | no | OfferClient |
| D3 | Coin-shortage card at rolls / plates / DNA (TOP 15 #3) | H: the moment of need | M | yes | no | TrainersPanel, forge, Genetics |
| D4 | 2x EXP trial 5 min after GS3 (TOP 15 #5) | about the same as the Auto Rep trial (+9 to +11% sim) | S | yes | no | BoostService, OfferClient |
| D5 | VIP GYM 60 s peek (TOP 15 #7) | M | S | yes | no | MembersService |
| D6 | Auto Rep free trial (built today) | **+9 to +11%** sim | done | yes | no | MachineClient |
| D7 | 2x EXP card after a spurt (built today) | +7% (earlier run) | done | yes; watch tap ≥1% | no | OfferClient |
| D8 | Holiday Pass card once, on the day-7 big present ("x2 canes from now on") | M | S | yes | after A1 | AdventClient |
| D9 | "Not enough canes" in the Cane Shop shows the cane pack that covers it | M | S | yes | after B3 | AdventClient |
| D10 | Ghost boost icons (TOP 15 #4) | M-H (HudSlot 6.3%) | S | yes | no | ActiveBoostsClient |
| D11 | DNA Need card: log its taps (74 shown a day, taps not logged) | measure | S | yes | no | GeneticsClient |
| D12 | After the first purchase: StarterPack hidden, the Store hero becomes the next best item for them | L-M | S | yes | no | StoreClient |
| D13 | Server Boost card when a Gift Rush starts ("make it x2 for everyone") | M | S | yes | after B2 | AdventClient |
| D14 | Record-supplement card (14.8%) also after a new MAX OUT record | M | S | yes | no | OfferClient SuppPR |
| D15 | Endless Stamina card for Auto Rep owners when Auto Rep stops for stamina | M | S | yes | no | MachineClient |
| D16 | Card shown only to players who opened the Store at least once (shown intent) | L-M: fewer wasted shows | S | yes | no | OfferQueue |
| D17 | Never show a paid card in a player's first session (calm until GS3 already; add "and not before minute 10") | retention | S | yes | no | OfferQueue |

### E. Shop UX
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| E1 | Store opens on "FOR YOU" with a reason ("You tapped 1,200 reps today: Auto Rep does it for you") | M-H | M | yes | no | StoreClient hero |
| E2 | DEALS / CHRISTMAS strip at the top of the Store (TOP 15 #13) | M | S | yes | no | StoreClient |
| E3 | Skins tab with 3D try-on (TOP 15 #14) | M | M | yes | no | StoreClient |
| E4 | "3 / 7 passes owned" line in the PASSES tab | L | S | yes | no | StoreClient |
| E5 | Phone check: the hero's buy button reachable by thumb at 375 px, text ≥14 px | M: 86% phone/tablet | S | yes | no | StoreClient + Kit.Modal |
| E6 | Store tile pulse only when something new / a deal is on | L | S | yes | no | SideMenu SHOP tile |
| E7 | Item cards say exact numbers; no vague "boost" | L | S | yes | no | Config text |
| E8 | One-tap "buy again" for the last product bought (supplements, coins) | L-M: repeat buyers | S | yes | no | StoreClient |
| E9 | Coins tab shows the exact coins each pack gives YOU right now (already for Starter; extend) | L-M | S | yes | no | StoreClient |
| E10 | Remove dead tabs / items nobody buys (Shake Bundle in Store when shakes are free) | L: less clutter | S | yes | no | Config tabs |
| E11 | Gamepad: Store fully usable with a controller (B closes, cursor on hero) | L (console ~0%) | S | yes | no | Kit.Modal (done for windows) |
| E12 | Pump Shop and Store share one product list (no product only in one place) | M | M | yes | no | PumpShopClient, StoreClient |

### F. Store visibility in the world
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| F1 | A glowing "AUTO" machine near spawn that shows Auto Rep lifting by itself (tap = card) | M | M | yes | no | Town map + MachineClient |
| F2 | VIP GYM window / glass visible from the spawn path | L-M | S | yes | no | VipGym model |
| F3 | Server Boost board in the main gym with the buyer's name | M (with B2) | S | yes (name only, no amount) | after B2 | exists in code |
| F4 | TITAN aura + tag already show; add a short "TITAN!" pop when it starts | L-M | S | yes | no | ActiveBoostsClient |
| F5 | Purchase feed + burst (TOP 15 #12) | M | S | yes | no | MonetizationService |
| F6 | Pass statues in the Starter Gym lobby (one per pass, plaque says what it does) | L-M | M | yes | no | Town |
| F7 | NOT doing: a "top spenders" board | - | - | **no**: pushes kids to compete with money | - | - |

### G. Social and gifting
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| G1 | Gift a pass (Auto Rep / VIP / 2x EXP) to a player in the server | +1% sim (gifting can't be modelled); Christmas | M | yes (receiver must be in server, not owning it) | yes | MonetizationService |
| G2 | Gift a Titan Serum (149) | L-M | S | yes | yes | same |
| G3 | Co-play bonus: +10% gains while a Roblox friend is in your server | M (co-play also feeds recommendations) | S | yes | no | BoostService source "Friends" |
| G4 | Friend invite = bonus present for both (built in Christmas) | done | - | - | - | AdventClient |
| G5 | Spot-me: a friend near your MAX OUT adds +2% (free) | L-M (clips, co-play) | M | yes | no | MaxOutService (not in LIFT-OFF) |
| G6 | Crew chest product (B18) | L-M | M | yes | yes | Crew |
| G7 | Check Roblox's native gifting (DevForum "Update on Roblox Plus, Transfers, and Community Gifting", 28 Sep 2026) before building G1 | - | S | - | read | - |

### H. Events and limited items
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| H1 | Holiday Pass (A1) | +11 to +15% | S | yes | yes | - |
| H2 | Cane packs (B3) | M-H | M | yes | yes | - |
| H3 | Robux Christmas skin until 6 Jan (B10) | M | M | yes (real end date) | yes | - |
| H4 | Weekly featured skin in the Store (TOP 15 #14) | M | S | yes (rotation, no timer) | no | StoreClient |
| H5 | Step ladder (PS99 "Forever Pack" idea): 5 deals in a row, each opens after the one before: 49 / 99 / 199 / 399 / 799, each a fixed bundle | M-H for repeat payers | M | yes (no timer, contents shown) | yes (5 products) | new LadderClient |
| H6 | New Year "Resolution Pack" 99 (1 Jan to 7 Jan) | L-M | S | yes | yes | LiveEvents |
| H7 | Server Boost during Gift Rush (D13) | M | S | yes | after B2 | - |
| H8 | Each update = 1 new Robux skin + 1 new coin sink + 1 limited-by-date cosmetic (a fixed recipe) | M long-term | M | yes | yes | process |

### I. Subscriptions
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| I1 | Roblox Plus: log `PlusOn` as a custom event, move the PLUS row to after GS3 | measure; Roblox pays 250 R$/month x 3 per new subscriber | S | yes | no | PlusService, PlusClient |
| I2 | Experience subscription "Gym Club" (~$4.99/mo: 1 Titan + 2 GAINS a day, daily trainer roll, CLUB tag) | +1 to +2% sim | M | yes | yes | later: needs more payers first |
| I3 | Private servers 99 R$/month | 0 to +2.5% sim; 11% of Tizzy's money (friend groups) | S | yes | yes | Creator Hub setting |
| I4 | Plus perks shown in numbers on the PLUS row (exists) | L | - | - | - | - |

### J. Prices and price tests
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| J1 | Starter Pack 29 vs 49 (Roblox price test) | +4 to +5% sim | S | yes | yes | Creator Hub |
| J2 | VIP 299 vs 399 (after the chest) | +6% sim | S | yes | yes | Creator Hub |
| J3 | 2x Coins 149 vs 199 | +1 to +2% sim | S | yes | yes | low priority |
| J4 | Titan Serum 149 vs 99 (impulse price) | unknown | S | yes | yes | price test |
| J5 | Managed / regional pricing ON for all passes | M: ~23% of players in lower-price countries | S | yes | yes | Creator Hub |
| J6 | Holiday Pass 399 vs 199 | sim says 399 (+11 to +15% vs +9 to +12%) | - | - | yes | - |
| J7 | Keep Auto Rep / 2x EXP at 249 (earlier sweeps flat) | - | - | - | - | - |
| J8 | Never type prices: always read GetProductInfo (exists, ShopPrices) | - | - | - | - | - |

### K. Economy and sinks that create demand
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| K1 | More wanted coin sinks: plate tiers past DIAMOND (3.2M, 6.4M), Legend gear 200K, gym agencies (planned) | M: sinks are only 46% of sources; rich wallets don't buy coins | M | yes (fixed prices) | no | Config plates, gear |
| K2 | NEXT GOAL chip shows the coin goal ("SILVER plates: 61,000 / 100,000") | M: makes coin packs make sense | S | yes | no | HUD NEXT GOAL |
| K3 | Offline coins: free 2 h, VIP 8 h | M: VIP value | S | yes | no | OfflineCoins |
| K4 | Coin packs scale (already) + show "enough for X" | L-M | S | yes | no | Store |
| K5 | Christmas cane shop gets 2 more items (pose, plate skin) so canes keep value | M (cane packs) | M | yes | no | Advent.Shop |
| K6 | Watch DNA token prices / supply (DnaTokens tab not read yet) | measure | S | - | read | dashboard |

### L. MAX OUT / LIFT-OFF tie-ins
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| L1 | No Titan power in LIFT-OFF (TOP 15 #1) | fairness | S | **required** | no | MaxOutService |
| L2 | Gold record plates cosmetic (only look) 149 | M: flex in a clippable moment | M | yes | yes | MaxOutWorldClient |
| L3 | Lift emotes pack 99 (3 victory / fail poses after a MAX OUT) | M: clips | M | yes | yes | Emotes |
| L4 | LIFT-OFF CHAMP pill stays free and earned only | - | - | yes | - | - |
| L5 | After a NEW RECORD: record-supplement card (D14) | M | S | yes | no | OfferClient |
| L6 | MAX OUT "warm-up" Titan-free practice is always free (no paid retries) | rule | - | yes | - | - |

### M. Christmas tie-ins (launch Sat 5 Dec 15:00 UTC)
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| M1 | Holiday Pass 399 | +11 to +15% sim | S | yes | **yes, before 15:00 UTC Sat** | key HolidayPass |
| M2 | Advent Restore 25 | first buys | S | yes | **yes** | Advent.RestoreProduct |
| M3 | Calendar tiles say "+15 canes (30 with Holiday Pass)" | M | S | yes (true numbers) | no | AdventClient |
| M4 | CHRISTMAS strip in the Store (TOP 15 #13) | M | S | yes | no | StoreClient |
| M5 | Starter Pack in Christmas art during the event (same product) | L-M | S | yes | no | Config/UI DealBackgrounds |
| M6 | Cane packs, Santa's Sack, Robux skin (B3, C5, B10) | M-H | M | yes | yes | - |
| M7 | Server Boost at Gift Rush (D13) | M | S | yes | after B2 | - |
| M8 | Day 24 Legendary reveal: the Frost Titan alter; the CHRISTMAS strip shows the cane shop the same day | L-M | S | yes | no | AdventClient |
| M9 | Gift a pass (G1) for Christmas | M | M | yes | yes | - |

### N. Big spenders vs first-time buyers
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| N1 | First-purchase thank-you gift (TOP 15 #11) | +25% payers = +25% (sim, upper bound) | S | yes (said up front, no pressure) | no | MonetizationService |
| N2 | Cheapest first buys visible: Refill 5, Restore 25, Starter 29, Power Hour 45 | M | S | yes | no | Store DEALS strip |
| N3 | Step ladder 49 → 799 (H5) | M-H for repeat payers | M | yes | yes | - |
| N4 | Mega Titan Pack 999 (B4) | +1% | S | yes | yes | - |
| N5 | VIP chest (A2) rewards loyal payers daily | M | M | yes | no | - |
| N6 | NOT doing: public "spent R$" ranks or supporter tiers by money | - | - | **no** | - | - |
| N7 | Payers' own "SUPPORTER" title (private choice to wear) | L | S | yes | no | Titles |

### O. Creator Rewards (engagement payouts)
Creator Rewards fell from ~2,000 R$ a day (11 Nov) to ~100 a day, because there are fewer players and shorter sessions.
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| O1 | Publish the Christmas build (sessions + D1 up) | +5% sim on sales alone (D1 9.5%, D7 2%) | - | yes | owner publishes | - |
| O2 | Session 9 → 12 min (AFK chair, gifts to 60 min: built) | +0% in the sim (its Premium-minute pay is tiny); the real gain is Creator Rewards + recommendations | done | yes | no | - |
| O3 | Co-play bonus (G3) | M | S | yes | no | BoostService |
| O4 | Experience notifications (built): "present ready", "Gift Rush in 10 min" | M (return days) | done | yes (opt-in) | no | - |
| O5 | Invite prompt from the calendar (built) → new users = Audience Expansion pay | M | done | yes | no | - |

### P. Ads to revenue
| # | Idea | Gain | Effort | Safe | Hub | Where |
|---|---|---|---|---|---|---|
| P1 | Ads only after the Christmas build is live + a game-page video; run 19-23 Dec | x2 players ≈ x2 revenue (sim 109K) | - | yes | owner | Ads Manager |
| P2 | Ad players get no paid card in session 1 (they retain 9x worse; first impression) | retention | S | yes | no | OfferQueue (join source isn't known in game → use "first session") |
| P3 | Rewarded video ads (if eligible, 13+ only): watch = 5 min x2 canes | L-M | M | yes (13+ only, Roblox handles it) | yes | check eligibility |
| P4 | Purchase source tracking (TOP 15 #15) | measure | S | yes | no | Analytics |
| P5 | 100 thumbnails, keep the 4-7% CTR ones (Tap) | traffic | L | yes | owner | - |

### Q. Measurement (so every idea above can be judged)
| # | Idea | Effort | Where |
|---|---|---|---|
| Q1 | Product_Bought with source + value | S | Analytics |
| Q2 | A/B by UserId parity per new card | S | OfferQueue |
| Q3 | LiveConfig switch per card (TOP 15 #9) | S | OfferQueue |
| Q4 | Weekly read: payer %, ARPPU, per-card shown → tapped → bought | - | dashboard |
| Q5 | Kill rule: any card under 1% tapped after 7 days is switched off | - | rule |

**Count:** A15 + B18 + C9 + D17 + E12 + F7 + G7 + H8 + I4 + J8 + K6 + L6 + M9 + N7 + O5 + P5 + Q5 = **148 ideas**.

## Honest limits
- The sim is calibrated on one 28-day window of the live (older) build. Value and impulse for new items are guesses from similar items, and the seeds show ±4% noise.
- No Creator Hub product was made and nothing was built from this note. It was a Studio read-only check.
- B9 (Robux trainer rolls) ranks well in the sim, but it is left out of the TOP lists because the owner said no on 29 Oct. It needs the owner's word.
- The real test is the dashboard 1-2 weeks after the Christmas publish: payer %, each card's tap rate, and Product_Bought by source.
