# Top-earning catalogues (read 25 Dec 2026)

## How this was read
- Chart: Roblox's own [Top Earning sort](https://apis.roblox.com/explore-api/v1/get-sort-content?sessionId=abc123&sortId=top-earning&device=computer&country=all), device = computer. Roblox's text: "sorted by total robux spent in the last 7 days". The phone chart has a different order.
- Passes: `https://apis.roblox.com/game-passes/v1/universes/{id}/game-passes?passView=Full&pageSize=100` ([example](https://apis.roblox.com/game-passes/v1/universes/994732206/game-passes?passView=Full&pageSize=100)).
- Products: `https://apis.roblox.com/developer-products/v2/universes/{id}/developerproducts?limit=400` ([example](https://apis.roblox.com/developer-products/v2/universes/994732206/developerproducts?limit=400)).
- 15 games: chart ranks 1-3, 5-12, 14, 15, 17, 21.
- Counted: "for sale" items with a price. Removed names with test/unused/disabled and prices of 50,000+.
- **Limit:** "for sale" in the API does not mean a shop shows it now. Old, seasonal and hidden offers are in the counts. There are **no sales numbers**, so this shows what top games list, not what earns. Gift and server offers are found by name only.

## Table (Robux)

| Rank, game | Passes | Pass range (median) | Products | Cheapest / median / top | % products at 400+ | Gift products |
|---|---|---|---|---|---|---|
| 1 RIVALS | 8 | 59-1,425 (757) | 187 | 15 / 599 / 6,999 | 75 | 84 |
| 2 Murder Mystery 2 | 3 | 475-3,399 (499) | 148 | 25 / 1,699 / 22,500 | 88 | 0 |
| 3 Blox Fruits | 6 | 350-2,700 (450) | 152 | 25 / 365 / 9,999 | 48 | 6 |
| 5 Anime Pixel Legends | 7 | 99-399 (149) | 90 | 19 / 399 / 4,999 | 41 | 34 |
| 6 Anime Adventures | 5 | 99-1,299 (299) | 66 | 80 / 800 / 19,999 | 71 | 23 |
| 7 Dandy's World | 8 | 100-700 (200) | 48 | 10 / 360 / 1,500 | 43 | 24 |
| 8 Pet Simulator 99 | 13 | 175-3,250 (625) | 386 | 4 / 400 / 32,000 | 53 | not found |
| 9 Blade Ball | 4 | 112-240 (180) | 3,159 | 1 / 1,299 / 35,000 | 73 | 1,375 |
| 10 Adopt Me | 6 | 50-597 (325) | 171 | 2 / 99 / 4,140 | 18 | 72 |
| 11 Snipe For Animals | 2 | 149 (149) | 54 | 14 / 164 / 3,499 | 27 | 2 |
| 12 Fisch | 9 | 99-399 (299) | 687 | 1 / 699 / 4,499 | 64 | 25 |
| 14 Steal An Egg | 2 | 299-467 (383) | 148 | 1 / 249 / 4,999 | 39 | 6 |
| 15 Chop a Tree and Grow an Egg | 9 | 199-999 (399) | 247 | 5 / 349 / 4,999 | 45 | 58 |
| 17 Tower Defense Simulator | 23 | 55-7,999 (449) | 1,097 | 20 / 270 / 7,999 | 40 | 60 |
| 21 Bee Swarm Simulator | 0 returned | - | 74 | 10 / 800 / 4,500 | 78 | not found |

## Patterns nearly all share
1. **Few passes, very many products.** Median 6 passes against 152 products. All 15 have at least 48 products. Much of the count is variants (gift copies, sizes, seasons).
2. **A high top price.** 14 of 15 list something at 3,499 or more (Dandy's World stops at 1,500). The median of the 15 product medians is 399.
3. **A cheap door too.** 14 of 15 have a product at 25 or less (Anime Adventures starts at 80). Typical cheap repeatables: a timed boost (Blox Fruits 15 min EXP 25), a refresh (Anime Pixel Legends 19, RIVALS 15), a single try (Snipe 14), a skip (Chop 9).
4. **Gift copies.** 12 of 15 have them (not found: Murder Mystery 2, Pet Sim 99, Bee Swarm). Pass gifts are usually a second product at the same price as the pass.
5. **Quantity ladders with a cheaper unit at the top.**
   - Steal An Egg eggs: x1 99, x3 249, x10 799, x50 3,499 (99 to 70 each).
   - Blox Fruits fragments: 75 / 250 / 499 / 999 / 1,499 for 500 / 2,100 / 4,500 / 10,000 / 16,000.
   - Fisch 2x luck: 1 h 59, 3 h 119, 10 h 299.
   - Chop cash by time: 1 h 45, 4 h 139, 12 h 349, 1 day 599, 3 days 1,499, 1 week 2,999.
   - RIVALS key bundles: 59 to 3,749.
   - Snipe tries: 1 for 14, 3 for 39, 10 for 119, 25 for 269.
6. **A "2x" pass and often a VIP.** 2x passes run 149-467 (Blox Fruits money and mastery 450, Snipe x2 149, Steal An Egg x2 money 299). VIP where seen: Anime Pixel Legends 199, Blade Ball 240, Anime Adventures 299, TDS 375, Adopt Me 398, Pet Sim 99 400. The other common pass types: storage or space, speed, auto, skip animation.
7. **A starter bundle** (at least 9 of 15 by name): Dandy's 40, RIVALS 59 pass, Pet Sim 99 79 (up to 799), Adopt Me 89, Anime Pixel Legends 99, Fisch 99, Steal An Egg 149, Bee Swarm 400, Anime Adventures 999.
8. **Season or event pass sold as products**, often with paid level skips: RIVALS skips 99 to 6,999; Snipe Christmas Pass 499 / Plus 1,299 / upgrade 799; Blade Ball season pass 480.

## Server-wide products
**Not common by name.** No product name in the 15 contains a clear server-wide offer. Nearest: Fisch timed 2x luck (59/119/299) and Pet Sim 99 "Lucky Admin Egg" (90 to 3,950); the names do not prove the whole server gets anything. Server boosts may exist under other names. Do not read this as "server products do not sell".

## For GYM ARC (our reading, not proof)
- Our 2x, VIP and Auto passes already sit in the normal bands. More passes is not the gap.
- The gap against these lists: gift copies, longer quantity ladders, and a few high items (999-2,999) for the small number of big spenders. Gym-fit ladders: supplements and boosts by 1 h / 3 h / 10 h, DNA and coins by size.
- Gifts need care with minors: clear recipient, clear price, no asking pressure.
- A top price of 10,000+ (MM2, Blade Ball, Anime Adventures, Pet Sim 99) comes from trading, collecting and very large player bases. Do not copy it yet.

## Seen in these lists: do not use
- "Discount" printed in the product name (Adopt Me "50 Bucks (90% Discount)" at 2). The data cannot show the old price was real. Use only true discounts.
- Countdown-style "Cut 1 Spot!" products (Pet Sim 99): pushes repeat buying against others; not checked in game.
- Paying to hurt or rob another player (Steal An Egg "Steal DNA Divine" 4,999).
- "Missed day" (Dandy's, 10): pay to repair a streak; leans on fear of loss.
- Paid random spins and rolls are common (Blade Ball, Fisch eggs). Only with shown odds and Roblox policy blocks. Whether these games do that was not checked.

## Not found
- Sales, revenue share per item, or which offers drive the chart position.
- What each shop screen shows first, and its visuals (needs playing the games).
- Subscriptions and private-server prices (not in these two methods).
