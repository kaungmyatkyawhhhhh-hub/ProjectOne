# Our shop today (25 Dec 2026)

Read from files only; nothing changed. "New" = `Config.Monetization` of 23 Dec, not yet published when [the publish sheet](<../../Progress/2026-12-24 Publish sheet for the owner.md>) was written. The live game (thought to be v3560, 10 Dec) has older code, not read here, and Roblox's live prices on 24 Dec were still the old ones (shown "old > new").

## Offers in the new version
| Offer | R$ | What it really does | First met | Repeat | Solves |
|---|---|---|---|---|---|
| Pumped pass | 39 | +15% EXP | Store; card after a rank-up | once | slow growth |
| 2x Coins pass | 149 | double coins | Store; card after a bar change | once | coins |
| 2x EXP pass | 249 | double EXP | Store; need cards | once | slow growth |
| Auto Rep pass | 249 | lifts for you (auto reps earn half set pay) | Store, lift panel | once | tapping |
| VIP pass | 299 | +25% coins, +10% EXP, VIP lounge, 1 trainer roll a day, tags, Royal aura, barbell | Store (big card); card at 20 min | once | status |
| Coins 15K / 45K / 150K | 99/249/699 > 49/129/349 | fixed coins | top-bar coin pill, Store; card after first gear | yes | gear, bars, rolls |
| Starter Pack | 29 > 79 | 10K coins, 3 shakes, 30 min 2x EXP, title | side card from Growth Spurt 2 or 10 min; Bundles | once | first buy |
| Premium Pack | 199 > 249 | 50K coins, 5 trainer rolls, 3 DNA, 6 shakes, 1 h 2x EXP, 24 h +100%, title | after Starter or later spurts; card at 60 min | once | second buy |
| 2X EXP 15 Min | 15 | 2x EXP, stacks to 60 min | lift panel after 10 min; card at 15 min | yes | speed now |
| Gains / Recovery / Pump (x1, x5) | 25, 99 > 19, 79 | 30 min: +60% EXP / -35% stamina cost / +30% rep speed | Store supplement shelf; also free from quests | yes | speed, stamina |
| Shake Bundle | 49 | 3 shakes, 30 s each | Boosts | yes | stamina |
| DNA x1 / x3 / x10 | 99/249/699 | gene rolls (coins buy them too: 10,000, max 10 a week) | Genetics, Boosts | yes | better genes |
| Aura rolls 3 / 10 / 50 | 75/199/799 | random aura, odds shown, pity | Aura window | yes | auras with perks |
| Server Boost | 99 | 2x gains for the server, 30 min | Store; card at 30 min | yes | social |
| Create Crew | 99 | own crew (join is free) | Crew window | per crew | social |
| Christmas Premium | 399 > 299 | premium pass row, +20% EXP crown at level 40 | Christmas window; card after a free reward | once, ends 7 Jan | event |
| North Star aura / gauntlets / pack | 799/799/1,299 > 499/399/699 | strong permanent perks, 100 copies, ends 27 Dec | gym stand, Store, Winter Yard card | once | rare power |
| 6 skins | 149-299 | look plus a perk while worn | Store Cosmetics, Inventory | once each | looks |
| Gifts (5 passes + most products) | same | gives to another player | item page | yes | gifting |
| Roblox Plus button | Roblox's price | +20% EXP, +10% coins, +15% stamina | button under left menu | monthly | Roblox pays the game 250 R$ a month for 3 months per new subscriber (code comment) |

Every first purchase also gives 2 trainer rolls and a title. Rules for cards: none on the first visit, none in the first 10 minutes, once per session each, 8 minutes apart, never at a fail moment.

## Weak or broken for the price
1. **Starter Pack at 79 loses to buying the parts.** 15K coins (49) + two 2X EXP 15 Min (30) = 79 R$: 15,000 coins and 30 min 2x EXP, against 10,000 coins, 3 shakes (750 coins' worth), 30 min 2x EXP and a title.
2. **Shake Bundle.** 49 R$ = 3 shakes. A shake costs 250 coins, and 49 R$ of coins (new price) = 15,000 coins = 60 shakes.
3. **Aura roll packs.** A roll costs 1,000 coins (no coin cap found in config). 49 R$ of coins = 15 rolls; 75 R$ of rolls = 3. 349 R$ of coins = 150 rolls; 799 R$ of rolls = 50. Both routes show odds.
4. **VIP.** +25% coins for 299, while 2x Coins gives +100% for 149. Its lounge gym is x1.0; the free group Members Gym is x1.1. A daily trainer roll is worth 150 coins.
5. **Christmas Premium for a late buyer.** The config's own pace: 20 minutes a day (~170 points) finishes 3,734 points on about day 22. From 25 Dec there are about 13 days: **my estimate is level 29 of 40**, so no crown. Level skips are off sale. Points already earned count, so earlier players differ. Check before pushing it.
6. **Coin packs for top players.** On 15 Dec, 29 of the top 40 saves owned all 4 bars ([audit](<../../Progress/2026-12-15 Money system audit.md>)); coins have little use there.

## Offers few will see
- Timed cards: 2X EXP (15 min), VIP (20), Server Boost (30), Premium (60). Average playtime on 15 Dec was 7.0 min.
- No cards on a first visit, and D1 was about 5%: most new players can never be shown one. They can only open the Store themselves. The limit is "nothing paid in the opening minutes", so the whole-first-visit block is stricter than required.
- DNA, aura rolls, crew and skins sit behind their own windows or unlocks (supplements, trainers from Growth Spurts 1-2; genes and auras from 3).
- Skins: Rose Gold sold 8 in 7 days even from a hidden tab (before 7 Dec).
- Old data: Starter pop-up shown 915 times a day, tapped 0.2% ([4 Dec](<../../Progress/2026-12-04 GYM ARC - System audit + monetization (revenue sim).md>)).

## Needs with no offer
| Need | State |
|---|---|
| Trainer rolls (the most wanted thing, per config note) | coins only; no direct product |
| More trainer slots | retired 15 Dec, earned at spurts 8 and 14 |
| Permanent stamina | Iron Lungs, Fast Recovery, Shake Fridge, Gene Lock coded with no id |
| Looks with no power | none: no bar or plate skins, poses, emotes, lift effects |
| Anything after 7 Jan | North Star ends 27 Dec, Christmas pass 7 Jan; no evergreen limited or season item found |
| Own monthly subscription | none (only the Roblox Plus button) |
| Offline progress, PvP power, spending boards | none, on purpose; keep it so |

## Honesty checks
- "Most bought" on Auto Rep is typed into the config (`BestSeller = "AutoLift"`). It was true in the 30 days to 6 Nov; not re-checked. Verify or remove.
- "Best boosts in the game" on Premium cannot be shown true (North Star's permanent perks are larger). Reword.
- No crossed-out prices, fake stock or fake timers found in the new config; countdowns have real end dates.
- The publish sheet's descriptions must go in with the new version; old texts are untrue.

## Last known sales (30 days to 6 Nov, after fee)
R$45,414, 434 sales: Auto Rep 9,582 (57), VIP 6,506 (32), DNA x3 4,676 (27), 2x EXP 4,544 (27). Supplements not in the top 4 ([stats](<../2026-11-06 GYM ARC Revenue - 30 day stats read.md>)). Per-item sales since then are not in the vault.

## What the owner decided, and why ([Decisions](../../Decisions.md), 7-15 Dec)
| Decision | Why |
|---|---|
| Keep paid aura rolls 75/199/799 and DNA products | odds shown; DNA is earnable; owner prices above sim anchors |
| Auras, limited accessories and skins give perks | "players wont buy if its look only"; auras are supposed to give perks |
| Create Crew stays 99 R$; North Star keeps perks | overrode the ChatGPT review |
| Retired: Lucky Auras, slot passes, bundles, deals, skips, serums, small stamina items | accepted review: less pay-to-win and pressure, one offer per benefit |
| VIP is prestige, no gym strength | same review |
| No pop-ups; no offers in the first visit | "remove annoying systems"; low tap rates |
| No offline coins | owner rule, 16 Dec |

The 15 Dec sim for cutting overlaps: +23% Robux **only** if payers see about 8 offers a day; with every offer seen it showed a loss. Both are model results, not measurements.
