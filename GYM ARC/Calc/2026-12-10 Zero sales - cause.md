# Zero sales: what's really going on (10 Dec 2026)

Owner: "after we reworked the game, we get 0 sales everyday. before rework, we still got like 1-2k robux a day".
Read-only check (Creator Hub + Studio script reads, no edits, no Play, nothing bought). By payer-conversion.

## Short answer
1. **Buying itself is not broken in the code.** All 70 product/pass ids exist, are on sale, and match the config prices. ProcessReceipt is set in exactly one place. Purchases kept going through 8 Dec: 197 developer-product sales (R$14,554) in the last 28 days, incl. Large Coin Pack 13, Premium Pack 11, Starter Pack 22, Endless Stamina 33.
2. **It wasn't zero until 8 Dec. It fell with the players.** Revenue went from R$3.6k/day (1-14 Nov) to about R$250/day (4-8 Dec). Daily players dropped about 4.5x and Robux per player dropped about 3.5x.
3. **Since the 8/9 Dec night publishes there really has been 0.** The last purchase was 9 Dec ~01:30 Hub time. The game was published at 01:45, 02:03 and 02:11, and the hourly chart shows nothing after that (~28 h by 10 Dec ~05:30). The Store funnel also shows 0 Buy taps on 9 Dec. At the early-Dec rate (~2 sales a day), a 0 day happens about 1 time in 8, so this is **suspicious but not proof**.
4. **Very few players ever see the Store.** In the last 7 days, 201 players opened the Store (roughly 3% of the week's players). 22 tapped an item and 5 tapped Buy.

## Daily numbers (Creator Hub, Explore table)
| period | days | R$/day | DAU | R$ per DAU |
|---|---|---|---|---|
| 1-14 Nov (Elements/Gem update peak) | 14 | 3,642 | 5,534 | 0.66 |
| 15-29 Nov | 15 | 813 | 1,673 | 0.49 |
| 30 Nov-8 Dec (UI overhaul, Store rebuild, Christmas) | 9 | 502 | 1,238 | 0.41 |
| 4-8 Dec | 5 | 241 | 1,314 | 0.18 |
| 9 Dec | 1 | 0 (hourly) | n/a (2-day lag) | 0 |

Per day 1 Nov-8 Dec (R$ / DAU): 11/1 5027/16161 · 11/2 3001/2180 · 11/3 2852/1432 · 11/4 5996/1805 · 11/5 1843/2680 · 11/6 2413/4944 · 11/7 5341/11536 · 11/8 3930/7549 · 11/9 1266/3655 · 11/10 3515/5416 · 11/11 2931/7270 · 11/12 3180/3962 · 11/13 6554/4083 · 11/14 3139/4800 · 11/15 953/4222 · 11/16 402/2280 · 11/17 410/1593 · 11/18 174/1191 · 11/19 1810/1271 · 11/20 625/1228 · 11/21 938/1724 · 11/22 8/1463 · 11/23 879/812 · 11/24 129/773 · 11/25 454/1662 · 11/26 219/1483 · 11/27 1998/1520 · 11/28 2052/2379 · 11/29 1138/1497 · 11/30 453/1082 · 12/1 418/1130 · 12/2 910/1192 · 12/3 1532/1170 · 12/4 0/1016 · 12/5 420/1332 · 12/6 14/1285 · 12/7 489/949 · 12/8 280/1990.
Last 72 h (hourly): R$1,019 in 4 purchases (8 Dec ~00:00, ~05:00 x2, 9 Dec ~01:30), then nothing.
Publishes (Hub time): 1 Dec 01:49; 5-7 Dec ~40 publishes; 8 Dec 19:16, 21:41; **9 Dec 01:45, 02:03, 02:11** (last sale just before); 9 Dec 16:48, 19:00, 21:30 and 10 Dec 00:15, 02:27, 04:54, 05:09 (alt account). Live = V3560.

## Code check (live Studio script reads)
| check | result |
|---|---|
| ProcessReceipt set once? | Yes, only `MonetizationService:446`. The ServerStorage backups don't run. |
| Every id real and on sale? | Yes, 0 bad (GetProductInfo on all of them). Prices = config. |
| Ids missing | **XPass_Premium, XPass_Skip1, XPass_Skip5 have no id**: Christmas Pass PREMIUM can't be bought at all. Also IronLungs, FastRecovery, ShakeFridge, GeneLock (not sold, fine). |
| Prompt callers | Store, OfferClient, StarterPackClient, PumpShop, Genetics, Daily reroll, Advent, Trainers, Skins, Alters, XmasPass, Limited (server), Crew, Gifts. All still in live scripts. |
| Store reachable? | SHOP tile is in the fixed side column for everyone from the start. No guide lock on Store (locks: Emotes, Trainers, Inventory, Genetics, Crew). |
| Pass Buy guard | Does nothing until `PassesChecked`. It is always set once all ownership checks return. Fine. |
| Restricted() / PolicyService | Failed call = restricted, but it now retries 3 times (9 Dec r7). Restricted hides only coin packs, DNA, Starter and Premium packs. Passes and boosts stay. Large Coin Pack and Premium Pack still sold in Dec, so it isn't true for everyone. |
| New live client errors | Last day: `Theme:1052 fit` AbsoluteSizeChanged re-entrancy (539, since V3433), `PlateRack` refit re-entrancy (539, since V3465), `task.defer` re-entrancy (~600, since V3244/V3291). All started 9 Dec, after the sales stop. They are noise to fix, not the stop. |

## Top cause (ranked)
1. **Few players, and few of them reach a buy screen.** DAU fell from ~5.5k to ~1.2k, and only ~3% open the Store in a week. That alone explains "1-2k a day before" turning into ~R$250/day by early Dec.
2. **Possible break in the 9 Dec 01:45-02:11 publishes**: 0 sales for ~28 h right after them. Not proven from code. The one fast proof is a single Studio Play test-purchase (free in Studio) on the live build: a Store pass, a Store coin pack and the Starter Pack offer, each through to "granted". (Workers don't play-test, so this is for the owner or founder.)
3. **Christmas Pass Premium/Skip are not sellable** (no product ids). The pass's paid row is the main Christmas offer, and it earns nothing.

## Smallest fixes
- Run the 3-purchase Studio test on V3560. If any step fails, that's the bug: fix it in this publish.
- Create the 3 Christmas Pass developer products in Creator Hub (Premium, Skip 1, Skip 5) and put the ids in Config/XmasPass products. That is owner/founder work (creating products), not a code change.
- Give the Store more reach: a first-session Starter Pack card is shown, but the funnel says it's rarely opened. Next step is a revenue-sim plus a kid sim on where the Store gets shown, not a new HUD piece.
- Fix the three re-entrancy loops (Theme fit, PlateRack refit, task.defer). They don't block buying, but they spam the client.
