# Big spenders: where the Robux come from (25 Dec 2026)

Strength labels: **official** (Roblox, a regulator, law), **measured** (data with a method), **dev-claim**, **opinion** (including law firms and blogs), **our-data**.

## Short answer
- A few payers usually bring a large share. No public Roblox figure says how large for one game.
- Big items raise what a payer can spend. They do not create payers. At our size a 999 pack alone moves little.
- 1M a month needs far more payers first. Add one honest top shelf, then grow traffic, retention and first purchases.

## What the data says

| Finding | Strength | Source |
|---|---|---|
| Roblox payers, spend per paying day, 2025: median $0.72, 75th $3.00, 90th $9.91, 95th $20.65. The top 5% is about 30x the median (about 20x in 2023). This is spend per day, **not** revenue share. | measured (games using GameAnalytics with over 1M MAU) | [GameAnalytics 2025](https://www.gameanalytics.com/reports/2025-roblox-report) |
| Loot-box buyers in general games: the top 5% (over $100 a month) gave half of loot-box revenue. Spend tracked problem gambling (0.34), not income (0.02). | measured (self-report surveys, 7,767 buyers, not Roblox, loot boxes only) | [Close et al., preprint](https://doi.org/10.31234/osf.io/fvdrx) |
| Report advice: high-value cosmetics and status items for the top 10%, easy first buys, weekly offers. For short-session games (under 13 min), fix retention and onboarding first. | opinion, based on their data | [InvestGame summary](https://investgame.net/news/pdf/the-2025-roblox-benchmark-report/) |
| Offer a range of prices. High ARPPU with low revenue per daily player means too few people pay. | official | [Roblox monetization analytics](https://create.roblox.com/docs/production/analytics/monetization.md) |
| Price tests need at least 60,000 transactions in 30 days. We are far below that. | official | [Price optimization](https://create.roblox.com/docs/production/monetization/price-optimization.md) |
| Gym League packs listed at 1,749 to 2,500 R$, some with stated stock. Sales numbers unknown. Theirs sell power. | opinion (third-party guides, our 7 Dec study) | [GameLeap](https://www.gameleap.com/articles/gym-league-halloween-event-rewards) |
| Our sim: 999 and 1,999 packs gave -1% to +1%. A 799 numbered limited gave about +40% (optimistic; our note expects +10 to +25%). | our-data (simulation, not sales) | vault, `Monetization/2026-12-07 ... Limited items` |

## Our arithmetic (rough)
1M after fee is about 1.43M gross. If a payer spends about 550 gross a month (our 500-600), that is about **2,600 payers a month**. The best month (45,000 after fee) is about 64,000 gross, roughly **120 payers**. This is about a 22x gap. Bigger price tags cannot close it alone: doubling spend per payer still needs about 1,300 payers. Check what period "500-600 per payer" covers before using this.

## Honest high-value items (ideas, untested)

| Item | Price to try | What makes it honest |
|---|---|---|
| Everything Pass Pack: 2x EXP, 2x Coins, VIP, Auto Rep, Pumped | 799 (singles total 985) | True "separately" price. Sell only to players who own none of them, or price the missing ones. Never charge twice. |
| Christmas collector set: all seasonal cosmetics and auras, one exclusive title or pose | 999 to 1,499 | Fixed contents, shown in 3D, nothing random. No PvP-deciding power. Kept forever. |
| Numbered limited aura (we already have 499) | 799 next time | Real global cap and counter. "At most N will ever exist". No restock. |
| Large fixed training bundle | 999 | Exact contents and true single-item total. One clear card, low in the shop. |
| Gifting the big items | same price | Already built for passes (our note says not published on 7 Dec; check). |

Rules for all: Robux price on the card, contents listed, a confirm step, one tap never buys, not shown in the first visit's opening minutes, no pop-up pushing the dearest item.

**Random items:** if Robux, or coins bought with Robux, can pay for an aura roll, it is a paid random item. A bundle containing one is too. Show every outcome's % (with luck boosts), give every outcome a benefit, and block restricted users with PolicyService. Our coin packs plus rolls should be checked for this. ([Roblox Community Standards](https://about.roblox.com/community-standards), [May 2026 clarification](https://devforum.roblox.com/t/clarifying-requirements-for-paid-random-items/4654622), official)

## Who pays
- Parents can set monthly spending limits for under-13s. From 13 those limits no longer apply. ([Roblox help](https://en.help.roblox.com/hc/en-us/articles/30428310121620), official) So a 1,999 item in front of an 8 to 13 audience is often a parent's money, or a refund complaint.

## Do not use (with children)

| Practice | Why |
|---|---|
| "Buy now!", "Get it now", "Ask your parents" | EU law lists direct urging of children to buy as always unfair; UK ad rules ban it too ([ASA advice index](https://www.asa.org.uk/advice-online/children-general.html); the EU reading is from [a law firm's summary](https://bdkadvokati.com/eu-consumer-protection-authorities-address-harmful-commercial-practices-affecting-children-in-gaming)) |
| Countdown or limited-time pressure | In the Star Stable case the EU consumer network called time-limited offers and discounts aggressive toward children (same summary, opinion-level source). Even a **true** timer carries risk. |
| Fake stock, fake discount, restarting timer | Dishonest; against our limits |
| Confusing buttons, one-press buys | FTC alleged this against Epic; $245M order ([FTC](https://www.ftc.gov/node/80648), official) |
| Hiding the real cost behind currency, or bundle sizes that leave useless leftovers | EU CPC principles, non-binding ([Reed Smith](https://www.reedsmith.com/fr/perspectives/2025/03/qas-on-the-eu-consumer-protection-authorities-joint-guidance-paper), opinion) |
| Spending leaderboards, VIP-for-spenders ranks, rising "spend more" ladders, offers aimed at kids who already spent a lot | Pushes children to compete with money; targets the most vulnerable |
| Big paid random bulk packs as the whale item | The measured big-spender group skews to problem gambling |

**Flag:** a "Christmas" or "limited" item on sale today needs an honest end date in calm words, or none. Never a ticking clock.

## What to do, in order
1. Read our own split: what share of the last 90 days' Robux came from the top 5% and 10% of payers, and from 999+ items (from purchase records, no names needed).
2. Add the Everything Pass Pack. Cheapest big item to build.
3. Put one numbered limited in the world as a 3D display, not a pop-up.
4. Measure 30 days: payers, revenue per payer, refunds. Keep what sells.
5. Spend most effort on payer count.

## Not found
- Revenue share from the top 1%, 5% or 10% in any Roblox game.
- Sales share or conversion of 1,000+ R$ items in young-audience games.
- Any Roblox rule setting a maximum price, or a high-price rule for minors.
- A current verified page for the UK ASA direct-exhortation advice (link returned 404).
