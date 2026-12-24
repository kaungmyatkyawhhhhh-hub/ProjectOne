# Small buys: do microtransactions work? (25 Dec 2026)

## Short answer
Yes, as a second layer. Not as the money maker. Repeatable products are how a payer can keep spending, and players are used to them. But no source found shows that 5-50 R$ items earn a large share of Roblox revenue, and one simple sum shows they cannot carry 1M a month alone.

We already sell many small products (supplements 19, EXP 15, shakes 49, x5 79, a 5 R$ refill). The gap is not "no microtransactions". It is that few players see them and they solve weak needs.

## The sum (my arithmetic)
Creator gets 70% of a pass or product sale ([Roblox docs](https://create.roblox.com/docs/production/monetization)). For 1M a month after the fee:

| Price | Sales needed per month | Per day |
|---|---|---|
| 5 | ~286,000 | ~9,500 |
| 19 | ~75,000 | ~2,500 |
| 99 | ~14,400 | ~480 |
| 399 | ~3,600 | ~120 |

Rounding on very small sales can make it slightly worse (not verified for products). Our best 30 days had 434 sales in total.

## When a smaller price earns LESS in total
1. **Price cut:** going from P1 to P2 only pays if sales grow more than P1/P2 times. 99 to 49 needs more than 2.02x the sales.
2. **Cheaper twin of a bigger item:** if a 19 R$ item takes buyers from a 99 R$ one, each switcher loses 80. You need more than 4.2 brand-new 19 R$ sales per switcher to break even.
3. **Same few buyers:** our own sim said more 2-9 R$ consumables add +0%, because the same micro-buyers share them (our model, not proof).

Google's price-test help says to test interchangeable items (such as currency packs) together because of cannibalisation ([Play Console](https://support.google.com/googleplay/android-developer/answer/13343030?hl=en)).

## Evidence

### Proof (measured or official)
| Finding | Source | Limit |
|---|---|---|
| Products are for things bought more than once (currency, ammo, potions); passes for once. Minimum product price 1 R$ | [Developer Products](https://create.roblox.com/docs/production/monetization/developer-products) | rule, not result |
| Roblox advises a mix of one-time and repeatable items and a range of price points; welcome offers for first buyers | [Monetization analytics](https://create.roblox.com/docs/en-us/production/analytics/monetization) | advice, no numbers |
| 28.81% of first-time mobile in-app buyers buy again; 26.47% do so within 30 days, only ~1.8% later | [Unity 2024 report](https://unity.com/resources/mobile-growth-monetization-report-2024) | mobile, not Roblox; not by price |
| Same report: currency and limited-time sales convert best mid to late game; starter bundles early | same | product types, not prices |
| 160,000+ player random test: discounted currency bundles every two weeks gave +37% conversion and ~+24% revenue over 6 months; authors report no harm to later buying | [Stanford GSB summary](https://www.gsb.stanford.edu/insights/why-free-play-apps-can-ignore-old-rules-about-cutting-prices) | one mobile game; discounts, not new tiny items; cannibalisation not broken out |
| Teens' in-game spending is very concentrated: top 10% of spenders = 61.4% of money (2,308 Austrians aged 10-19, 818 spenders) | [Frontiers 2026](https://www.frontiersin.org/journals/public-health/articles/10.3389/fpubh.2026.1867460/xml) | self-reported survey |
| Across 2,905 chart games: top 50 earners list a median 98 products (others 23) but about the same number of passes (6.5). Typical product price 999 R$ for the top 50, 169 for games not on Top Earning. 94% sell currency packs | [BloxFa snapshot, 9 Nov 2026](https://bloxfa.st/guides/developer-products-vs-game-passes) | third party, method thin; counts listings, not sales; big games may list more because they are big |
| Roblox: "most creators" price too high; price tests often lower prices | [Price optimization post](https://devforum.roblox.com/t/introducing-price-optimization-find-the-best-prices-for-in-experience-items-and-passes/3186081) | no revenue figures given |

The top-earner pattern is many products across a wide ladder with a **high** top end, not many cheap ones.

### Opinion only
- DevForum users say price optimization or regional pricing lowered their income; one quoted ~30% ([thread](https://devforum.roblox.com/t/opening-up-price-optimization-to-more-experiences/3471832) and search results). No data shown.

## Robux leftovers
No study or data found on leftover Robux driving small buys. Do not price around it on purpose: aiming at what a child has left over is a trick (**do not use**). A cheap honest item simply gives a player with a small balance something to buy. Web and gift card buyers now get up to 25% more Robux than app buyers ([Roblox Help](https://en.help.roblox.com/hc/en-us/articles/203313200-Ways-to-Get-Robux)), so balances vary. Exact pack sizes: not verified.

## Platform things that matter
- **Managed pricing is on by default for newly created items**; regional prices run from 30% to 100% of your price ([Managed pricing](https://create.roblox.com/docs/en-us/production/monetization/managed-pricing)). Any typed price in our UI could then be wrong. Read prices from GetProductInfo (honest-price rule).
- **Roblox Plus** gives subscribers 10-20% off and Roblox pays the discount, so we earn the same ([Roblox Plus](https://create.roblox.com/docs/en-us/production/monetization/roblox-plus)). We can also earn up to 750 R$ per new subscriber signed up in our game (60-day hold). Not a small buy, but real extra income to study (check minors rules first).
- One unanswered bug report (29 Jun 2026) says 5/10/25 R$ products failed while 50+ worked ([post](https://devforum.roblox.com/t/small-dev-products-5-10-25-robux-cannot-be-purchased-while-50-robux-products-work-correctly/4709423)). Test each cheap one.
- Paid random small buys (aura rolls) need odds shown and blocking by PolicyService ([policy](https://create.roblox.com/docs/en-us/production/monetization/paid-random-items)).

## Our own data (vault)
- 30 days to 6 Nov: 434 sales, average 105 R$. Top four were Auto Rep, VIP, DNA x3, 2x EXP. Supplements not in them; 0 supplement sales noted on 5 Nov.
- 28 days to 10 Dec: 197 product sales, R$14,554 (average ~74), incl. Starter 22, Endless Stamina 33, Large Coin 13, Premium 11.
- Store opened by ~3% of the week's players; 5 tapped Buy in 7 days. Reach is the bottleneck, not price.
- Offer cards at a felt moment got taps (record supplement 14.8%, HUD slot 6.3%); interrupting pop-ups 0.2%. Taps, not sales.

## What I would do (opinion)
1. Add **no new** 2-25 R$ items. Keep a few that fix a felt need; merge or hide the rest.
2. Keep one always-visible cheap first buy (25-99), permanent or one-time, to create the first purchase.
3. Grow repeat spend upward: currency, DNA and boost ladders (x1 / x3 / x10) with honest better value, shown when the player runs short.
4. Never offer after a loss or fail, never in the opening minutes, no nag pop-ups.
5. Judge each change by Robux per 1,000 daily players (not units) over at least 7 days, including what happened to the bigger items.

## Not found
Roblox revenue share of 5-50 R$ products; repeat rate by price; a controlled cannibalisation test on Roblox; leftover-balance research; a recommended minimum price (only the 1 R$ floor); child-specific repeat-purchase data.
