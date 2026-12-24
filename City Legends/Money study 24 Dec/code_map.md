# Code map: where a player is refused, and what a Robux purchase there would take

24 Dec 2026. Read-only study of `src/`. **Nothing was run or tested.** Paths are relative to `Games/CityLegends/src/`.

How sure:
- **code** = read in the source at that line.
- **model** = the 19 Nov economy model (vault `City Legends/2026-11-19 Economy - fair car prices proposal.md`).
- **estimate** = my sum or judgement. The game is not public, so there is no live number for how often anything happens. Every "how often" below is an estimate.

## 0. Numbers everything else rests on

| Fact | Value | Sure |
|---|---|---|
| Start cash | $5,000; about $18,000 with the first goals | code / model |
| Playtime gifts, first hour | $500 + 1,000 + 1,500 + 3,000 = $6,000 | code |
| Income an hour, free player | casual $25k, mid $58k, grinder $124k. Made before delivery pay was cut (7 to 4 a stud), so mid is nearer $50k | model / estimate |
| Casual's cash after 1 hour | about $45-50k if nothing is spent | estimate |
| Dealer cars (`shared/CarMeta.lua`, `s = "L"`) | 78 rows, $0 to **$2.1M**. After the $18,000 Alfard the next is **$69,000**, then 9 more up to $110,000 | code |
| Import cars (crates only) | 86 rows, value $180,000 to $15M | code |
| Houses | $150,000 to $100M (`Config.lua:796`) | code |
| Crates | Basic $90,000, Premium $750,000 | code |
| One upgrade stage at the workshop, car under $500k | Chassis $4.6-8k, Exhaust $8-18k, Grip $14-37k, Body $12-35k, Boost $20-48k, Engine $49-91k, Drive $35-101k | estimate: price table, no per-car limits |
| Owner's rule | "no cash for Robux, so the two cash packs are gone" (`Config.lua:71`) | code |

The brief says cars run "$6,000 to $40M". The code says the dealer goes from $18,000 to $2.1M. The $40M item is a necklace (`Config.lua:969`).

## 1 and 2. Every refusal, and what could be sold there

"Gap shown" = does the screen already say how much is missing? That is the number an offer needs.

### A. Not enough cash

| Where | Server line | What the player sees | Gap shown | Usual gap | First hour / later (estimate) |
|---|---|---|---|---|---|
| **Dealer: a car** | `server/Main.server.lua:673` | "Not enough cash: $X more" (`client/DealerMenu.lua:1172`), grey BUY | yes | $20-45k at the end of hour 1; $50-200k later | often / often. **The strongest spot** |
| **Workshop: upgrade stage** | `server/CarLevels.lua:529` | button "NEED $X MORE" (`client/Workshop.lua:795`), toast at 713 | yes | $5-60k | sometimes / often. **Second** |
| Workshop: part, fitting fee | `server/CarLevels.lua:396`, `449` | "Not enough cash" (`Workshop.lua:988`) | no | $1-40k | rare / sometimes |
| House catalogue | `server/Houses.lua:1575` | "You need $X more", BUY does nothing (`client/HousingClient.lua:472`, `558`) | yes | $100k+ | sometimes / often |
| House: garage space | `server/Houses.lua:1516` | "You need $50,000" (the full price, not the gap) | no | up to $50k, then $100-800k | never / rare |
| Import crates | `server/Crates.lua:300` | "You need $X more" (`client/CrateShopUI.lua:136`) | yes | $40-90k Basic; $600k+ Premium | sometimes / often |
| Night Market | `server/NightMarket.lua:351`, `381` | "You need $X more" (`client/NightMarketUI.lua:149`) | yes | as the dealer | sometimes / often |
| Looks at Optima Werkz | `server/Customs.lua:226` | the button is only grey (`client/CustomsClient.lua:664`) | no | $1-15k | sometimes / rare |
| Plates | `server/PlateShop.lua:302`, `314` (roll $3,000), `354`, `361` (own number from $25,000) | grey button | no | $0-3k / $25k+ | rare / sometimes |
| Jewellery, VIP cards | `server/Luxe.lua:272`, `316` | grey BUY (`client/LuxeClient.lua:247-253`) | no | $15k to $40M | rare / sometimes |
| Hotel suite, penthouse | `server/Hotel.lua:1442`, `server/Towers.lua:1165` | "Not enough cash: this costs $X" | no | $750k to $25M | never / rare |
| Chauffeur, trailer ($5,500) | `server/Chauffeur.lua:266`, `server/Trailers.lua:247` | "Not enough cash" | trailer only | small | rare / rare |
| Service, fuel, wash | `server/Care.lua:516`, `565`, `594` | "Not enough cash" (`client/CareClient.lua:178`) | no | under $200 fuel, $40 wash, about $250-8,500 service | rare / rare |
| Bail | `server/Crime.lua:462-467` | "Not enough cash" (`client/CrimeClient.lua:65`) | no | 10% of cash at the arrest | rare / rare |
| Paid VIP bay | `server/Parking.lua:224` | "...your car is being towed" | no | under $75 | rare / rare |

### B. Level, CP, space, time, stock

| Where | Line | Message | First hour / later (estimate) |
|---|---|---|---|
| Class X car | `Main.server.lua:668` | "Class X opens at level N" | Probably never: class X starts at $8.7M and the dealer stops at $2.1M |
| House level | `Houses.lua:1572` | "Unlocks at level N" (1 to 30) | sometimes / sometimes |
| CP for parts or looks | `CarLevels.lua:393`, `526`; `Customs.lua:222` | "Not enough CP: level this car up" | rare: the CP button is hidden until it can pay (`Workshop.lua:797`) |
| Garage full size | `Houses.lua:1512` | "This garage is full size" | never / rare |
| Plates full (20), parts full | `PlateShop.lua:306`, `350`; `NightMarket.lua:292`, `326` | "You own too many plates..." | never / rare |
| Heist bag full | `Crime.lua:424`; also in Bank and GemShowcase | bag full | rare / sometimes |
| **No spins left** | `Rewards.lua:1092` | "No spins left: buy one, or wait for the free spin" | once a day |
| Playtime gift not open | `Rewards.lua:895` | "this gift opens at N minutes" | often / rare |
| Fast travel, teleport home | `Main.server.lua:1014`, `Houses.lua:1215` | "again in N s" (30 s) | sometimes / sometimes |
| Lockup | `Crime.lua:96-97` | 60 s, bail, or 3 lock picks | rare / sometimes |
| Crate car waits at the airport | `Crates.lua:338` | must drive there | never / after every new crate car |
| Night Market sold out, wait for new stock | `NightMarket.lua:353`, `370` | "New stock comes when the clock ends" (3 h) | rare / sometimes |
| Import-only car | `Main.server.lua:658` | "Import only: from crates" | often / often |
| Test drive | `Main.server.lua:730-760` | one per car per visit | sometimes / rare |

**There is no limit on how many cars a player owns** (BuyCar has no space check). Garage Space only adds a spot at the house, so it never unblocks anything. That makes its pull weak.

### C. What fits, what grants it, what goes wrong

Rule for all of these: **sell a saved counter, not an instant action.** Spin already works this way (`Store.lua:115`): the receipt adds 1 to a number, which cannot fail. The game uses it at once if it can, and otherwise keeps it. This settles "bail ended while the buy window was open", "he is in a race" and "it sold out meanwhile" in one go.

| # | Offer | Needs a new product? | Granted by | What can go wrong | Lines (estimate) |
|---|---|---|---|---|---|
| 1 | **Starter Pack inside the dealer's "$X more" message**, when the gap is $50,000 or less | no | exists, `Store.lua:125` | offered in the tutorial: keep the `Guide`, `Claimed` and `StarterPack` checks from `Offers.lua:90-95` | 45 |
| 2 | **2x Cash link** under the same messages at the dealer, workshop, house and Night Market | no | exists | nagging: one shared limit for all links. Not beside crates | 40 more |
| 3 | **R$ price beside the cash price** on the house's GARAGE row (`HousingClient.lua:784`) | no | exists, `Store.lua:159` | house removed meanwhile: already pays $50,000 | 15 |
| 4 | Airport delivery: crate car comes to you | yes | new counter + `Crates.pickUp` (local, line 338) without the `isThere` check | nothing waiting: keep the counter. Hold until the reveal is over (`hold`) | 60 |
| 5 | Bail card | yes | new counter + `Crime.release` (local, line 108: export it) | freed already: keep the card. Weak: 60 s, and free ways out exist | 45 |
| 6 | Own plate number | yes | new counter used in `PlateShop.lua:336` claim | number taken: the claim runs when the counter is used, so nothing is lost | 40 |
| 7 | Cash packs | yes, **and the owner must undo his rule** | `PlayerData.addCash` | see below | 15 server + a shop row |

**Do not sell:**
- CP, parts, or a random part: speed for races, and `CarLevels.givePart` picks at random, which makes it a paid random item.
- More delivery time, or anything in races or duels.
- A Night Market restock: the file's own rule says no reroll, ever.
- Skipping the 30 s travel wait: that would sell relief from a small annoyance.
- Repair or fuel: under $200 most times, the first service and first tank are free, and roadside help is free when broke.

**If the owner ever allows cash packs:**
- The price is already set by accident. $50,000 costs R$ 49 in two places (section 6, bug 6), about $1,020 a Robux. A pack that gives less looks bad beside the Starter Pack.
- $50,000 covers the usual dealer gap of hour 1 and most workshop stages. $250,000 covers the first house.
- Do not make a pack of exactly $90,000 or $750,000: that is a crate sold for Robux.
- Cash already counts as "bought" for the crate rules because of the Starter Pack, and the block is in place: `CratesOff` (`Crates.lua:383-396`, closed until Roblox answers) and `PlateShop.lua:294`.

## 3. The receipt pattern, and exact steps

### How it works today (`server/Store.lua:182-214`)
1. Player here and save loaded? If not: `NotProcessedYet`, Roblox asks again later.
2. PurchaseId already in `profile.Rewards.Receipts` (last 50)? Then `PurchaseGranted`, nothing given.
3. `grants[ProductId](player, profile, d)` changes the save and returns `undo, after`. Returning nil means "not now".
4. PurchaseId is added, then `PlayerData.save`. If the save fails: `undo()`, id removed, `NotProcessedYet`.
5. `after()` shows the message or rebuilds the house. `PurchaseGranted`.

This is a sound pattern. Two small holes are in section 6.

### Add a product
1. Owner makes it in Creator Hub and gives the id.
2. `Config.lua:89` `Config.Products.<Name> = id`.
3. For the shop and for measuring: a row in `Config.Menu.Store` (`Config.lua:72-78`). `Offers.lua` only measures items in that list. A new row also lights the SHOP "!" again.
4. New saved counter: add it in **both** places in `Rewards.lua`: the type (up to line 606) and the builder `data()` (627-683). A field missing there is wiped at load.
5. `Store.lua`: `grants[Config.Products.<Name>] = function(player, profile, d) ... return undo, after end`. Another module it needs goes in the `Store.init` table (`Main.server.lua:449`).
6. `client/MenuShop.lua`: `CARDS` (42), `ART` (28), `ART_ICON` (34), `status()` (62). There are 4 cards with fixed widths, so a fifth needs a new layout.
7. A new place to offer it: add the name to `WHERE` (`Offers.lua:29`), or the server refuses the event.
8. English and Burmese text in `shared/Strings.lua`.
9. A case in `tools/store_test.luau`: same id twice, failed save, save not loaded. In Studio: `ServerStorage.StoreTestReceipt`.

`Config.lua` is 125,010 bytes now, so its old size limit is no longer the problem. A comment in it (line 159) still warns about the constant limit, so put big new tables in a function or their own module.

### Add a pass
1. Id in `Config.Passes` (`Config.lua:83`). Ownership at join and the player attribute of the same name then work by themselves (`Store.lua:86-105`, `229`).
2. Row in `Config.Menu.Store`, card in `MenuShop`, name in `PASS_ATTR` (`MenuShop.lua:50`).
3. Read the attribute where the effect is. Pay goes only through `Store.earnMult` (32), never in races or duels.

### Gift to another player in the server
Our code only buys for the buyer, and the receipt does not say who a gift is for. So each giftable item needs a **twin product** with its own id.

1. **Owner:** one product for each gift: Gift 2x Cash, Gift Double Pay, Gift VIP, at the pass's price.
2. **Saved fields** (type and `data()` in `Rewards.lua`): `Gifted = { Cash2x = true }` for the receiver; `GiftTo = { [productId] = { id, at } }` and `GiftCredit = { [item] = n }` for the buyer.
3. **Remote `GiftCall("choose", item, userId)`, before the buy window.** Server checks: receiver is in this server, not the buyer, save loaded, doesn't own it (attribute). Saves `GiftTo`, then answers yes. Only then does the client open the window.
4. **Receipt:** `grants[twin]` reads `GiftTo` and writes the gift into a new DataStore `<store>_Gifts`, key = receiver's UserId, entry = PurchaseId, with `UpdateAsync`. The same id written twice changes nothing. The write fails: return nil. No `GiftTo`: `GiftCredit + 1`.
5. **Deliver** (at once if the receiver is here, else at their next join): PurchaseId already in their `Receipts`? Skip. Else set `Gifted[item]`, add the id, save, and only then remove the entry. Using one path for "here" and "left" removes the hardest bugs.
6. **`checkPasses`:** attribute = owns the pass OR `Gifted[item]`.
7. **Already owns it by then:** the buyer gets `GiftCredit[item] + 1`, one free gift for somebody else. Never leave the receipt at `NotProcessedYet` for good.
8. **Screen:** list of players here with OWNED on those who have it, then "Gift 2x Cash to <name>?", then a thank-you for both. No public list of who gave, no "ask for a gift" button.

Effort (estimate): server 150, screen 150, tests 60. This is the biggest job in this file.

## 4. Offers shown today

| Offer | When | How often | What stops it |
|---|---|---|---|
| Starter Pack card | 3 s after a finished race or a job paycheck (`Offers.lua:107`) | once a session | not claimed yet, in the guide, bought, or **closed twice = gone for good** (`MAX_CLOSED`, line 28) |
| Double Pay link | 1.5 s after a paycheck, 6 s long (`OffersClient.lua:161-185`, `216`) | every 10 min at most | owns it, the card is up, a menu is open. Never stops for good |
| SHOP "!" | an unseen shop item | until the shop is opened | `StoreUnseen` |
| Shop page | opened by the player | always | 5 fixed offers + the IMPORT CRATES button |
| Spin's R$ button | on the spin page; first tap opens the odds | always | hidden where paid random items are not allowed (`Rewards.lua:809`) |
| Skyfreight | never | never | `SkyfreightRules.Enabled = false`, no product. `Crates.giveSkyfreight` is ready |

Gaps:
- **None of the refusals in section 1A leads to an offer.**
- 2x Cash, the dearest and widest pass, is never offered outside the shop.
- The Starter card's once-a-session turn is used when the server sends it (`Offers.lua:98`). If a menu stays open for 90 s, the player never sees it and still loses the turn (`OffersClient.lua:149-157`).

## 5. Analytics

**Today, 3 calls:** 5-step first-minutes funnel (`Guide.lua:41`), `GuideSkipped` (`Guide.lua:70`), `OfferSeen` / `OfferPrompted` / `OfferBought` with item and place (`Offers.lua:64`).

**Missing, most useful first:**
1. **"Can't afford"**: place, item, size of the gap in steps (under 10k, 50k, 200k, more). It says what to sell and at what size. About 25 lines at the refusals in 1A.
2. **Spin sales.** Spin is not in `Config.Menu.Store`, so `byId` (`Offers.lua:32-36`) drops it: every Spin sale is invisible to our events.
3. **Buy window closed without buying.** Only `ok == true` is logged (`Offers.lua:165-175`).
4. **Bought = really granted.** `OfferBought` fires when the window closes, not on the receipt. Log it in `Store.processReceipt`.
5. **Cash in and out** (`LogEconomyEvent`). `PlayerData.addCash` (`PlayerData.lua:867`) is the one gate, but its 73 uses in `src/server` give no reason. Add an optional third argument and name the 10 biggest first.
6. Crate opens by type, first car bought, first house, first workshop stage, minutes played at the first purchase.

## 6. Bugs and ways to cheat

Left out here on purpose: this vault is public. The list with file and line is on the owner's PC in `Games/CityLegends/build/swarm/money/code_map.md`, section 6. What was closed: [[2026-12-24 Money plan - passes, products, prices]], "Free money that was closed first".

## What this means for us

1. **First build: offers 1 to 3** (about 100 lines, no new product, no change to the owner's rule). They put the 3 things we already sell where players are refused. The dealer gap at the end of hour 1 ($20-45k) fits the Starter Pack's $50,000 almost exactly.
2. **Before opening on 31 Dec:** bugs 1 to 3 (about 20 lines), since money a cheater makes for free makes 2x Cash and Double Pay worth less, and the "can't afford" and Spin events (about 30 lines). Without them the first week tells us nothing about what to sell.
3. **Second:** gifts for the three passes (about 360 lines), the only new thing here that sells passes a second time to the same buyer.
4. **Prices:** R$ 49 = $50,000 is fixed by what is live. Garage Space is weak: it needs a $150,000 house first, low houses have one free space, and nothing is blocked without it.
5. **Owner decides:** cash packs (his 18 Nov rule says no), and bug 6.

Not covered: how often each refusal really happens (no players yet), and Roblox's current rules on gifts and faked signals (web study needed).
