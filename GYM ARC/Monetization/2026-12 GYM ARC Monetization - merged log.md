---
tags: [log, merged]
created: 2026-12-23
---
# 2026-12 GYM ARC Monetization - merged log

Short notes from 2026-12 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-12-04 GYM ARC - Creator Hub products created

### GYM ARC - Creator Hub products created (4 Dec 2026)

Universe 10769199336, group Myanmar Builders Club. Done in Creator Hub as HEINHEIN1922. No duplicates existed before.

#### Passes and developer products

| Name | Type | ID | Price | Status |
|---|---|---|---|---|
| Holiday Pass | Game pass | 2107692413 | 399 | Created, on sale, managed (regional) pricing ON, image gift.png |
| Restore a present | Dev product | 3739284110 | 25 | Created, on sale, managed pricing ON, image gift.png |
| Server Boost | Dev product | 3739284258 | 99 | Created, on sale, managed pricing ON, image server_boost.png |
| Candy Canes x150 | Dev product | 3739284408 | 49 | Created, on sale, managed pricing ON, image candycane.png |
| Candy Canes x500 | Dev product | 3739284506 | 149 | Created, on sale, managed pricing ON, image candycane.png |
| Candy Canes x1600 | Dev product | 3739284574 | 399 | Created, on sale, managed pricing ON, image candycane.png |

Images were uploaded with each item; they may show blank until Roblox moderation approves them.

Regional pricing: there is no separate "Regional pricing" toggle any more; it is part of **Managed pricing**. It was turned ON for the Holiday Pass (all old passes already had it ON). Dev products have it ON by default.

#### Configs (ConfigService) - published

No keys existed before. All 20 were created and published together (publish note: "Add current game defaults (stops missing-key warnings)"):

| Key | Type | Value |
|---|---|---|
| Event_Coins | number | 1 |
| Event_EXP | number | 2 |
| Event_Enabled | boolean | false |
| Event_Name | string | DOUBLE EXP |
| FastStart_Enabled | boolean | true |
| HallOfFame_EXPScale | number | 1 |
| HallOfFame_Enabled | boolean | true |
| Halloween_Enabled | boolean | false |
| Launch_Christmas_Enabled | boolean | true |
| Launch_Christmas_Time | string | 2026-12-05 15:00 |
| Launch_Elements_Enabled | boolean | true |
| Launch_Elements_Time | string | 2026-11-14 15:00 |
| Launch_Gem_Enabled | boolean | true |
| Launch_Gem_Time | string | 2026-11-07 15:00 |
| Launch_HallOfFame_Enabled | boolean | true |
| Launch_HallOfFame_Time | string | 2026-10-31 15:00 |
| LoadingBadge_Enabled | boolean | false |
| LoadingBadge_Text | string | NEW: HALL OF FAME |
| Story_Enabled | boolean | true |
| Xmas_CaneMult | number | 1 |

#### Experience notification string

- Name: Advent Present
- Text: "Today's Christmas present is ready! 🎁"
- Asset ID: **6034ae2a-78fd-054e-a917-a72fd7013217**
- (Existing one: Daily Reward = c7200b38-2ab4-cc40-b4a3-8a0ab40d67fc)

#### Not done (by rule)

No API keys, no Secrets page, no place publish, no other settings changed, no Robux spent.

## 2026-12-07 GYM ARC - Honest tricks (rank, logic, API)

### payer-conversion → offer-design: the honest psychology tricks (7 Dec 2026, saved v2929)

The founder relayed the owner's ask: "use the best psychological tricks and marketing". Split: I built the logic and data
(Config.Monetization, PassSocialService, OfferClient). The LOOKS are yours: StoreClient, the cards, the world.
Everything below is live in v2929 and read-only for the client.
Ranking: `GYM ARC/Calc/revenue/tricks_sim.py` / `.txt`.

#### The line (please keep it in the looks too)
- no fake timers, stock or old prices;
- no crossed-out "was" prices: we write "Separately R$ 448";
- no paid random without odds;
- nothing blocking free play;
- no pressure in the first session;
- no shaming words.

#### Rank (sim, 30 days; noisy at ±10%, so read the order)
| # | Lever | Today | Ad peak | Your part |
|---|---|---|---|---|
| 1 | Need moments (TOO HEAVY, new gym) | +1..+23% | +7..+17% | none: done in OfferClient, using the existing card |
| 2 | Bundle 2: VIP + 2X COINS 329 | +12% | +8% | Store card like the AUTO+2X one + its art |
| 3 | Daily rotating deal | ±0 today | +5% at peak | a deal card in the Store |
| 4 | Keep it? (expiring boosts) | +2..+7% | +1..+7% | none: done |
| 5 | Gifting | +7..+9% today, noisy | | a GIFT button + a player picker |
| 6 | Real owner counts | 0..+12% | | one line on the pass cards |
| 7 | Ladder next step + collection shelf | within noise | | chips and a shelf (cheap, helps the Store read) |
| 8 | Huge coins anchor | +0..+1% | | Coins tab card (BEST VALUE follows the real rate) |
| 9 | North Star in the world | +0..+1% | | world stand / board with the live count |

**All levers together:**
- Today: +21..+31% (26.5K → 32-35K R$ / 30 days).
- Ad peak: +19..+54% (111K → 131-170K).

#### The API (Config.Monetization unless said)
1. **Pass ladder.**
   - `Monetization.Ladder` = Pumped, DoubleCoins, DoubleGains, AutoLift, VIP, AuraPack (cheapest to biggest).
   - `Monetization.NextStep()` returns the first pass on sale you don't own, or nil.
   - Idea: on each OWNED pass card, a small chip "Next: 2X COINS".
2. **Collection shelf.**
   - `Monetization.Collection()` returns `{ {pass, owned} }` and the number owned.
   - Owned passes lit, missing ones as dark silhouettes, with a "3 / 6" count.
   - Real ownership only: Pass_<key> attributes, bundles included.
3. **Bundle 2.** Pass `VipCoinsPack` "VIP + 2X Coins" at 329.
   - `grants = { "VIP", "DoubleCoins" }`.
   - Same helpers as the first bundle: `BundleParts`, `Separately` (448, or the live sum) and `BundleOpen` (hidden if you own any part).
   - It has no id yet: the founder creates it in the Creator Hub.
   - Art is a placeholder (`pass_vip`). It needs its own "VIP + 2X Coins" art in the bundle style.
4. **Daily deal.**
   - `Monetization.DailyDeal()` returns `deal, secondsLeft`. secondsLeft runs to 00:00 UTC, so it is a REAL countdown and safe to show.
   - `Monetization.DealSeparately(deal, livePrices)` gives the real sum of the parts you could buy today.
   - Deals: Gym Rat Day 229 (separately 347), Titan Day 349 (498), Power Day 99 (148), Stamina Day 99 (148).
   - Each is its own product. `deal.items` says what goes into ITEMS; `deal.text` is a line.
   - They have no ids yet (the founder creates them). While none has an id, DailyDeal returns nil: hide the card.
5. **Gifting.**
   - `Monetization.GiftProduct(passKey)` returns the gift product (nil = no id yet).
   - Send: `Remotes.PlayerAction:FireServer("GiftPass", { pass = key, to = userId })`. The server checks the target, keeps the pick and opens the prompt.
   - Gift credits: if the target left, the buyer keeps a credit, shown in player attribute `GiftCredit_<key>` (a number). Show "1 gift ready to send".
   - Events (OfferClient already shows the notes): GiftSent, GiftReceived, GiftShout (others in the server), GiftCredit, GiftFailed {reason}.
   - Your part: a GIFT button on each pass card (only when GiftProduct isn't nil), and a player picker with server players' avatars + names, greyed out if they own the pass (their Pass_<key> attribute replicates).
6. **Real owner counts.**
   - `Monetization.Owners(key)` returns a number, or nil when under 100.
   - Source: ReplicatedStorage `Owners_<key>`, counted once per user from today, so it is never higher than the truth.
   - A line on the pass card: "1,204 lifters own this". Show it only when it isn't nil.
7. **Huge coins.**
   - `CoinsHuge` 699 R$ for 80,000 coins (no id yet).
   - `best` (BEST VALUE) is now set by code on the pack on sale with the most coins per Robux, so keep reading `product.best`; don't hard-code it.
   - The Large text no longer says BEST VALUE.
8. **North Star in the world.** The live attributes already exist: `Limited_NorthStar_Left / _Stock / _State` on ReplicatedStorage. A world stand or board near spawn could show the aura on a mannequin + "412 of 500 left".

#### Seen in the v2929 test (yours)
- The offer card's close X showed as an empty red square in my screenshot. It may be the fade-in frame; please check.
- The PUMPED art didn't load in my test, but that was a network DnsResolve error here, not a missing id.

## 2026-12-09 Proposal - Store patterns + Christmas Pass (from Winter Arc)

### Proposal: Winter Arc's Store patterns that fit GYM ARC + a Christmas season pass (9 Dec 2026, payer-conversion)
Proposal only, nothing built. Source: [[2026-12-09 Competitor - Winter Arc (Hypertrophy Studios)]] (Their Store, Winter Arc Pass). Sim: `Calc/revenue/store_patterns_sim.py` / `.txt`. The base is the v2929 levers plus the lift boost (15 R$). Each pattern was added alone. Totals are noisy (about ±20% today); read the order, not the R$.

#### The 4 patterns that fit (ranked)
| # | Pattern | Our honest version | Price | Sim, today / ad peak |
|---|---|---|---|---|
| 1 | Season pass | **Christmas Pass** (below) | Premium **399** (Holiday Pass folded in) or 299; +1 level 49, +5 levels 199 | 399: +30% / +17%; 299: +17% / +9%; 199: +14% / +6% |
| 2 | Cosmetic plate skins everyone sees on your bar | Robux plate skins on our plate system: Candy Cane, Frost, Gold Chrome. Look only, seen by the whole gym. They sit below the lift-FX sets (149-999) as the cheap cosmetic. | **99** (149 for the rarest) | 99: +12% / +5%; 149: +14% / +6% |
| 3 | Cheap timed boost at the moment of lifting | The **lift boost** (in progress): 2X EXP 15 min above PUMP | **15** | built in now |
| 4 | "Every pass" bundle as the anchor | **ALL PASSES**: every pass in one, priced at what you're MISSING (the price drops by what you own; never pay twice). Shown first in PASSES. | **999** (sum ~1,260) | +6% / +5%, almost all from the anchor effect (single passes look cheaper). Few buy it: most payers buy PUMPED 39 first. |

**Dropped:**
- **More 2-9 R$ consumables** (e.g. a 5-9 R$ FULL PUMP): +0%. They share the same few micro-buyers as the lift boost.
- **Their Starter Pack 79:** we already have a Starter Pack.
- **Cash packs:** we have coin packs.

#### Christmas Pass (our version of a season pass)
##### Points: only from playing (rolling quests from our systems)
- **4 quest slots, always full.** A finished quest is replaced at once. One free SWAP every 10 min (never paid).
- **The quests** (our machines, muscles, plates, LIFT-OFF, Christmas):

| Tier | Points | Examples |
|---|---|---|
| Easy | +5 | 30 reps on any machine; PUMP x2 once; train 5 min |
| Medium | +12 | 100 reps on LEGS (a muscle group); load your BEST weight 3 times; earn 50 candy canes |
| Hard | +25 | train 4 muscle groups; enter a LIFT-OFF; reach a new plate on any machine |
| Extreme | +50 | win a LIFT-OFF; 500 reps; finish all 3 daily quests |

- **One DAILY CHALLENGE at x2 points:** open today's Advent present + 15 min of training = +50.
- **Christmas tie-in:**
  - canes from reps also give pass points (1 point per 10 canes);
  - the Saturday Drop and the community goal give a one-time +50;
  - the pass ends with the event (6 Jan).

##### Levels and pace
- **Pace** (our numbers: about 9 min per active day; few kids stay a week):
  - **40 levels.** Level 2 = 15 points, rising to about 70 points per level by level 30 (about 2,200 points in all).
  - **Points per minute:** about 2 from quests, plus the daily challenge (~50 a day).
- **What each kind of player reaches by 6 Jan** (about 28 days left):

| Player | Play | Level reached |
|---|---|---|
| Daily | ~20 min/day | about 40 (the whole free row) |
| Regular | ~15 min every other day | about 20 |
| Casual | a few short visits | about 6-8 |

- **Tuning rule:** a daily player must finish the FREE row without paying. If the live data says they can't, lower the level costs. Never sell the fix.

##### Rows
- **FREE row (worth having by itself):**
  - coins;
  - Gains and Stamina Supplements;
  - candy canes;
  - DNA Tokens;
  - Shakes;
  - an earned Christmas skin at level 20;
  - a free capstone at level 40.
- **PREMIUM row:**
  - double the coins and canes;
  - Titan Serum and Monster Mix;
  - 2 Robux-only plate skins (Candy Cane, Aurora);
  - an aura at level 30;
  - the premium capstone at level 40.
  - It includes the current **Holiday Pass** (x2 canes): Holiday Pass owners get Premium automatically.
- **No titles** (owner removed titles on 7 Dec). No random crates without odds; better, no crates at all, so every reward is shown.

##### Capstones (permanent) against the EXP curve
- **Free level 40:** "Frost Grip", **+10% EXP forever**.
- **Premium level 40:** "Christmas Crown", **+20% EXP forever** + the crown look.
- **Curve check** (reference pace 1k at 2 min, 10k at 10 min, 250k at 1 h):
  - **+20%:** 250k at about 50 min.
  - **Both (+30%, they add):** about 46 min.
  - Smaller than one 2X EXP pass (+100%: about 30 min) and in line with PUMPED (+15% for 39).
  - **No cap is needed:** the boosts add, and there is no gains cap since 29 Oct. The curve stays in the range the passes already make.
- **Honest limit:** level skips can buy the premium capstone. That's fine if the card says so ("skip levels: 49"). The capstone is the chase, so don't price skips to make that the main way.

##### Robux and honesty
- **What's for sale:**
  - Premium (399 with the Holiday Pass folded in; price-test 299);
  - +1 level for 49;
  - +5 levels for 199.
- **Not for sale:**
  - no "restart season";
  - no paid swaps or quests;
  - points never for Robux.
- **The countdown** is the event's real end (6 Jan). No fake timers. The free row is shown in full, next to premium.
- **Sim:** with skips 299 = +17%, no skips 299 = +28% today (noise). Skips aren't the money; Premium is.

#### Order if the owner says yes
1. **Plate skins:** small; uses existing plates and the skin pattern.
2. **Christmas Pass:** biggest upside, but only ~4 weeks of the event left. Worth it only if it ships this week.
3. **ALL PASSES anchor card:** Store only.
