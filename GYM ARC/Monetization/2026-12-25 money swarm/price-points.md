---
date: 2026-12-25
tags: [gymarc, monetization, prices, research]
---
# Price points (25 Dec 2026)

Strength: **official** = Roblox page opened today; **measured** = a study; **dev-claim** = third party; **opinion** = my judgement; **our-data** = our notes.

## 1. What players hold
Roblox's [Buy Robux page](https://www.roblox.com/upgrades/robux) (official). Web and gift cards give "up to 25% more" than the app.

| USD (third-party) | Web / gift card | App |
|---|---|---|
| 0.49 / 0.99 | not on web page | 40 / 80 (dev-claim only) |
| 2.99 | 270 | 240 |
| 4.99 | 500 | 400 |
| 9.99 | 1,000 | 800 |
| 14.99 | 1,500 | 1,200 |
| 19.99 | 2,000 | 1,700 |
| 34.99 to 199.99 | 3,625 / 5,250 / 11,000 / 24,000 | 3,150 / 4,500 / 10,000 / 22,500 |

Robux amounts are from Roblox's page data. USD per pack and the 40/80 packs are from [Roconomy](https://roconomy.com/robux-prices) (dated 24 Dec, dev-claim). Roblox Plus is $4.99/month; with monthly Robux $8.99 (500), $12.99 (1,000), $21.99 (2,000) (official, same page).

## 2. Leftover balances: how our prices fit (opinion, from the table)
| Balance | Fits | Left |
|---|---|---|
| 40 | Pumped 39 | 1 |
| 80 | Starter Pack 79, or supplements x5 79 | 1 |
| 400 (app $4.99) | 2x EXP 249 + 2x Coins 149 | 2 |
| 400 | VIP 299 + Starter 79 + supplement 19 | 3 |
| 500 (web) | limited aura 499 | 1 |
| 800 (app $9.99) | aura rolls 799 | 1 |
| 1,000 (web) | DNA 699 + VIP 299 | 2 |

- The limited aura at 499 does **not** fit the phone's 400 pack; a phone buyer needs the $9.99 pack. A 399 version of some headline item would fit (opinion, untested).
- Keep cheap sinks (15, 19, 39, 49) so remainders can be spent. No study of leftover balances was found. Never build prices to strand Robux on purpose, or word it as pressure.

## 3. Roblox's pricing tools
All five docs below show **last_updated 2026-12-18**: [Managed pricing](https://create.roblox.com/docs/production/monetization/managed-pricing), [Price optimization](https://create.roblox.com/docs/production/monetization/price-optimization), [Regional pricing](https://create.roblox.com/docs/production/monetization/regional-pricing), [Passes](https://create.roblox.com/docs/production/monetization/passes), [Developer products](https://create.roblox.com/docs/production/monetization/developer-products).

- **Managed Pricing** = regional pricing + price tests, one opt-in. New items are enrolled by default.
- **Price tests need about 60,000 sales in 30 days.** We have roughly 500 (45,000 after fee at ~105 a sale; our-data + arithmetic). Even 1M after fee at 105 a sale is only ~13,600 sales. So do not plan on it.
- **Regional price** is 30% to 100% of your default. VPN or unknown location pays full.
- **Prices in our UI must be fetched on the client** (`GetProductInfoAsync` / `GetDeveloperProductsAsync`). Hard-coded text shows the wrong price. Use the **Dynamic Price Check** tool.
- **Gifting:** Roblox says to use `GetUsersPriceLevelsAsync` so a cheap-region account cannot buy for a full-price one. Our 7 Dec note shows five gift products with managed pricing ON. **Check the code does this** (not checked).
- Numbered limited: keep managed pricing off (already our choice).
- **Promoted passes** (free with a Robux pack on the Buy Robux page): on-sale price must be above 49 and below 801, needs a thumbnail, no paid random items. Roblox suggests a pass made just for it. Our 149 to 299 passes qualify.

## 4. Published results
| Claim | Source | Strength |
|---|---|---|
| Regional: +4-10% Robux spent, +1-6% players, +43-52% pass purchases in discounted regions (top 2,500 games, 2025) | [DevForum, Mar 2026](https://devforum.roblox.com/t/enabling-regional-prices-for-all-passes-to-grow-your-global-audience/4471199) | official, self-reported |
| Passes regional: payers +22.4% Brazil, +44.8% Philippines, +13.8% Mexico | [DevForum, Oct 2025](https://devforum.roblox.com/t/introducing-regional-pricing-for-developer-products/3971235) | official |
| Price Optimization: eligible games earn +4% on **average** (our K04 note says "median"); Slap Battles +15% with "more competitive prices" | [DevForum, Jun 2026](https://devforum.roblox.com/t/managed-pricing-one-system-for-better-pricing-and-earnings-growth/4684738) | official |
| "Most creators inadvertently price their in-experience items too high" (said of games then eligible: 100,000+ sales) | [DevForum, Oct 2024](https://devforum.roblox.com/t/introducing-price-optimization-find-the-best-prices-for-in-experience-items-and-passes/3186081) | official |

## 5. Elasticity, 99 endings, ladders of three
- **Our own elasticity: unknown.** Testing by hand: telling a 20% change in sales count from noise needs roughly 470 sales of that item per price; a 50% change needs about 100 (my arithmetic, simple Poisson, 80% power). Our best seller had 57 in 30 days. A week-on-week price change proves nothing, and holidays swamp it.
- **9 endings:** three catalogue field tests found $9 endings raised demand, more for new items ([Anderson and Simester 2003](https://www.kellogg.northwestern.edu/academics-research/research/detail/2003/effects-of-9-price-endings-on-retail-sales-evidence/), measured). An online test (266 people, lottery tickets) found no left-digit effect ([Fenneman 2022](https://pmc.ncbi.nlm.nih.gov/articles/PMC9387778/), measured). Neither is Robux or children. Keep 49/99/249 as habit, expect nothing big.
- **Ladders of three:** a "decoy" option did not work when products were shown as pictures or experienced ([Frederick, Lee, Baskin 2014](https://doi.org/10.1509/jmr.12.0061), measured; abstract read). Huber, Payne and Puto disputed how far that goes. No Roblox data found. Use three sizes for real choice (small / fits $4.99 / big), not a dud middle. **A deliberately bad option to steer kids: do not use.**

## 6. What to do (opinion)
1. Run Dynamic Price Check; fix every hard-coded price, including "Separately N" lines, which must be summed from live prices to stay honest.
2. Keep managed pricing on for passes and normal products; verify the gift price-level guard.
3. Do not raise or cut prices across the board for money: there is no evidence either way for our game. 1M a month is mainly a players and payers problem (at 105 a sale it needs ~13,600 sales vs ~500 now).
4. Add value higher up (bundles at 399 / 799) rather than marking up current items; log buy-prompt shown vs bought per price.
5. Enrol one or two cheap, clear passes as promoted passes.
6. Plus subscribers already get 10-20% off, paid by Roblox ([announcement](https://devforum.roblox.com/t/introducing-roblox-plus/4567894)); dynamic prices show it. The same post says games earn 250 Robux a month, up to 750, per new Plus subscriber signed up in-game: worth a separate look, with care for minors.

## Not found
Leftover-balance studies; Roblox-specific tests of 99 endings or three-tier ladders; independent price-elasticity data for Roblox; an official USD list for the small app packs.
