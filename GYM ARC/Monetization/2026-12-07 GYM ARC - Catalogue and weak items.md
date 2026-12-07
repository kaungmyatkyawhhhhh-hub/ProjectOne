---
tags: [gymarc, monetization]
created: 2026-12-07
---
# GYM ARC: every pass and product, and what's weak (7 Dec 2026)

Source: `Config.Monetization` in the live Studio (config prices; the Store shows Roblox's live prices, which differ with managed / regional pricing, e.g. 2x EXP 225). Sales: the 30-day read to 6 Nov ([[2026-11-06 GYM ARC Revenue - 30 day stats read]]) plus the 4 Dec deep dive. Per-item sales after 6 Nov are NOT known: the owner can read them in Creator Hub > Monetization > Sales (by item, last 30 days).

## Game passes (store)
| Pass | Price | Sales (30 d to 6 Nov) | Verdict |
|---|---|---|---|
| Auto Rep | 249 | 57 (best) | strong; its locked button is plain (fix in progress) |
| VIP | 299 | 32 | strong |
| 2x EXP | 249 | 27 | good |
| 2x Coins | 149 | not in top 4 | weak for a "forever x2" |
| Aura Pack | 199 | ~3 a week | weak: picture only, no try-on |
| Holiday Pass | 399 | new (4 Dec) | uses the Aura Pack picture; most expensive pass |
| Extra Trainer | 99 | not in top 4 | weak: clipboard icon, benefit unclear |
| 4th Trainer | 149 | not in top 4 | same icon as Extra Trainer |
| VIP 30% OFF | 209 | hidden deal after Starter Pack | depends on Starter sales |
| Iron Lungs, Fast Recovery, Shake Fridge, Gene Lock | no id | not for sale | never made |

## Products
| Product | Price | Where | Verdict |
|---|---|---|---|
| Starter Pack | 29 (once, first 24 h) | HUD card + Store | key first-buy item; old gold card (rebuild in glass) |
| Premium Pack | 199 (once, after Starter) | same spot | only reachable by Starter buyers |
| DNA Token x3 | 249 | Store, genetics | strong (27 sales) |
| DNA Token | 99 | Store, genetics | weak next to x3 |
| Coins S / M / L | 25 / 99 / 249 | Store COINS | not in top 4; fixed coins = small at late game |
| Shake Bundle | 49 | Store | weak |
| Endless Stamina | 49 | Store | weak (stamina is rarely a wall; Recovery was set to {} on 7 Dec) |
| Instant Stamina Refill | 5 | tutorial treadmill | tiny |
| Server Boost | 99 | Store | unknown |
| Quest Reroll | 19 | Quests window | almost never seen |
| Restore a present | 25 | Advent calendar | new |
| Candy Canes 150 / 500 / 1600 | 49 / 149 / 399 | Christmas window | 1600 sold (owner saw a 400 R$ buy) |
| Supplements x1 / x5 (Gains, Stamina) | 25 / 99 | Pump Shop only | weak: 0 sales on 5 Nov, still outside the top |
| Titan Serum x1 / x3 | 149 / 399 | Pump Shop only | x3 sold 8 (~2.1K R$) |
| Monster Mix, Beast Formula | 99 each | Pump Shop only | unknown, hidden in the Pump Shop |
| Power Hour / Gym Rat / Titan Pack bundles | 45 / 179 / 549 | Pump Shop only | not in the Store |
| Old supplements (Mass Gainer, Pre-Workout, Whey, BCAA) | 25 / 99 | off sale | kept only for old receipts |
| Alter skins (Rose Gold, Zombie, Inferno...) | 149-299 | Inventory > Alters only | sold from a hidden tab (Rose Gold 8 in 7 days): should be in the Store |

## Weak patterns
1. Hidden: the bundles, Titan, alter skins and supplements are only in the Pump Shop or Inventory, so most players never see them.
2. Same pictures: Holiday Pass = Aura Pack art, 4th Trainer = Extra Trainer art, cane packs = the DNA token art.
3. No benefit shown: cards show a name and a price, not what you get.
4. Too many small consumables (shakes, stamina, single DNA, reroll) that solve problems players don't feel.
5. Cheap first buys exist (Starter 29, Small Coins 25, supplements 25), but they aren't shown at a need moment.

## New items created on the Creator Hub (7 Dec, creator-hub-ids worker)
Created in the owner's Chrome (Creator Hub, Myanmar Builders Club, GYM ARC). Open Cloud could read passes but had no `game-pass:write` scope, so the browser was the route.

| Item | Type | Id | Price | Managed pricing | Icon | Config |
|---|---|---|---|---|---|---|
| Pumped | Game pass | 2111505516 | 39 | ON (like every pass) | `Art/StorePasses/out/pumped.png` (icon asset 115766401687325) | `Config.Monetization` Passes `Pumped` |
| Auto + 2X EXP | Game pass | 2107959690 | 349 | ON | `out/bundle_auto_2x_square.png` (square diagonal version for the circle crop, `bundle_square.py`; icon asset 93014017586169) | `Config.Monetization` Passes `AutoGainsPack` |
| North Star (Limited) | Developer product | 3740940585 | 799 | **OFF** (numbered limited) | `out/north_star.png` by store-pass-hero (gold-core ice star + red bow; in-game asset 86847383026581), uploaded to the product 7 Dec (was in moderation review) | `Config.Limiteds` `NorthStar` |

Creator Hub pages:
- https://create.roblox.com/dashboard/creations/experiences/10769199336/passes/2111505516/configure
- https://create.roblox.com/dashboard/creations/experiences/10769199336/passes/2107959690/configure
- https://create.roblox.com/dashboard/creations/experiences/10769199336/developer-products/3740940585/configure

## v2 icons set on the Creator Hub (7 Dec, creator-hub-ids worker)
The v2 Gym League-style badges (`Art/StorePasses/v2/out/<key>.png`, see ids.md "v2 REDO") were uploaded as the Roblox icons of 22 items. Each save showed the "updated successfully" toast; Open Cloud confirms new icon assets on all 11 passes with prices and sale state unchanged.
- **Passes (11):** Auto Rep, 2x EXP, 2x Coins, VIP, VIP 30% OFF (VIP art), Aura Pack, Holiday Pass, Extra Trainer, Extra Trainer 2 (4th Trainer art), Pumped, Auto + 2X EXP.
- **Dev products (11):** North Star (Limited), Starter Pack, Premium Pack, Small / Medium / Large Coin Pack, Shake Bundle, DNA Token, DNA Tokens X3, Candy Canes x150 / x500 / x1600.
- **Not changed** (no v2 art): Server Boost, Restore a present, Endless Stamina, Instant Stamina Refill, Quest Reroll, the supplements / serums / Pump Shop bundles, the alter skins.
- **Creator Hub tip:** the Save button's ref changes between pages; clicking the button whose text is "Save" by script after the file upload works on every page.

## 11 more items created (7 Dec, founder GO, creator-hub-ids worker)
Specs from Decisions "7 Dec: Honest psychology tricks" / `Config.Monetization`. Created in the owner's Chrome; every save confirmed in the Creator Hub list.

| Config key | Type | Id | Price | Managed pricing |
|---|---|---|---|---|
| VipCoinsPack ("VIP + 2X Coins") | Game pass | 2109704809 | 329 (on sale) | ON |
| CoinsHuge ("Huge Coins") | Dev product | 3741030429 | 699 | ON |
| Deal_GymRatDay ("Gym Rat Day") | Dev product | 3741030522 | 229 | **OFF** |
| Deal_TitanDay ("Titan Day") | Dev product | 3741030546 | 349 | **OFF** |
| Deal_PowerDay ("Power Day") | Dev product | 3741030630 | 99 | **OFF** |
| Deal_StaminaDay ("Stamina Day") | Dev product | 3741030667 | 99 | **OFF** |
| Gift_Pumped ("Gift: Pumped") | Dev product | 3741030752 | 39 | ON (matches the pass) |
| Gift_DoubleCoins ("Gift: 2x Coins") | Dev product | 3741030779 | 149 | ON |
| Gift_DoubleGains ("Gift: 2x EXP") | Dev product | 3741030851 | 249 | ON |
| Gift_AutoLift ("Gift: Auto Rep") | Dev product | 3741030873 | 249 | ON |
| Gift_VIP ("Gift: VIP") | Dev product | 3741030897 | 299 | ON |
| Gift_AuraPack ("Gift: Aura Pack") | Dev product | 3741175863 | 199 | OFF |
| Gift_HolidayPass ("Gift: Holiday Pass") | Dev product | 3741176287 | 399 | OFF |
| Gift_ExtraTrainer ("Gift: Extra Trainer") | Dev product | 3741176505 | 99 | OFF |
| Gift_ExtraTrainer2 ("Gift: 4th Trainer") | Dev product | 3741176711 | 149 | OFF |
| Gift_AutoGainsPack ("Gift: Auto + 2X EXP") | Dev product | 3741177032 | 349 | OFF |
| Gift_VipCoinsPack ("Gift: VIP + 2X Coins") | Dev product | 3741177258 | 329 | OFF |

Icons: requested from store-pass-hero (v2 badges: bundle_vip_2x_coins, coins_huge, the 4 deals, 5 gift badges); uploaded when they land.

## Wired in Studio (saved v3007, 7 Dec) + Create Crew
- The 11 ids above are in `Config.Monetization` (Store checked: VIP + 2X Coins 297 "Separately 405", Huge Coins 630, the 4 deals, gifts; Studio prices are regional).
- New: **Create Crew** dev product 3741042787, 99 R$, managed pricing OFF, v2 icon `create_crew`. Paid crew create (JOIN free). See [[GYM ARC - Crews]].

## Gift everything (saved v3059, 7 Dec, NOT published)
- Every pass has a gift twin (the 6 above added 7 Dec, same price + badge). Products are gifted as themselves (pick a player, then the normal prompt; the server grants to the recipient).
- Not giftable: StaminaRefill, QuestReroll, AdventRestore, ServerBoost, CreateCrew (`Monetization.NoGift`), VIPDeal (hidden). North Star gift uses up a stock unit.
- Gift buttons: Store hero + every Store card (`GiftPicker.OpenItem`), Pump Shop, Christmas shop. See Decisions 7 Dec "Gift everything".
