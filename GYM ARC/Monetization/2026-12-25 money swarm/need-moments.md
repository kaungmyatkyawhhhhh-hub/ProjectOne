# Need moments: when players buy again (25 Dec 2026)

## Short answer
- Offer on a **want the player already has** (stamina ran out while training, a goal is close, a record was just set, short of coins at a shop they opened). Do not offer on a **pain** (failed lift, lost duel, broken streak).
- Our own card data is the best evidence we have: record moment 14.8% tap, HUD slot 6.3%, after alter 5.3%, interrupting pop-up 0.2% (our data, [[2026-12-04 GYM ARC - Monetization deep dive (100+ ideas, ranked)]]).
- No public study found that compares conversion by moment (loss against win, children or adults). Anyone quoting one should show it.
- Moment cards alone will not take about 45K a month to 1M. That needs far more players and payers. No public figure gives the share of revenue from moment offers.

## The moments

| Moment | Real example and price | Evidence | Verdict for children |
|---|---|---|---|
| Out of stamina | Ours: Endless Stamina 15 min 49; instant refill | Card exists. No public number | **Fair if** rest is free and short, the card is small, once per 10 min. **Pressure if** stamina is tuned down to sell refills |
| Almost at a goal (75%+) | Ours: "Finish faster" shake card; idea "+25% spurt" 49 | No public number | **Fair** as a quiet button. Pressure if the card says "so close!" or gets cheaper only now |
| After a win / record | Ours: supplement at record | 14.8% tap (our data) | **Fairest and best.** Excited, not upset. Sell a boost or a cosmetic celebration |
| Short of coins at a sink | Coin pack that covers the gap (trainer roll, plate, DNA) | Idea ranked high, not measured | **Fair** if the player tapped the item, and free earning is shown. A roll bought with coins that were bought with Robux is a paid random item: show odds, block where restricted |
| Before a boss | Titan / boost 15 min, shown in the boss menu | No public number | **Fair** if the boss is beatable free and the card never says you need it. Never in PvP or LIFT-OFF |
| Skip / instant finish | Obby skip stage: forum advice 9 to 79, many say about 20 | Opinion only. One poster: harder stages sell skips | **Fair** only if a wait or obstacle exists for play reasons, not built to sell. We have no spurt wait (removed): do not add one |
| Skip a restock wait | Grow a Garden restock 79 (also an ad option) | Fan wiki | **Do not use** in this form: paying to re-draw chance stock is close to a paid random item |
| Extra time on a boost | Ours: 2X EXP 15 min 15; idea Endless 30 min 89 | No public number | **Fair** if time stacks, pauses or is stated plainly. A boost-ending chip is fine if quiet; **no** "about to lose it" wording |
| Revive / second chance | DOORS: 40 instant, 5 for 145, 10 for 239, once per run, 2 to 5 min to decide. 99 Nights: 45 one, 200 everyone | Prices checked; sales not public | Common on Roblox, but it is the loss moment plus a time limit. We have no death. **Do not use** as a paid "retry this lift" |
| Failed attempt | Ours: Titan card after failed MAX OUT; "TOO HEAVY" need card | Simulated only (+3 to +4% and +1 to +23%) | **Pressure. Do not use** a buy card here. Check whether either is still live |
| Streak / calendar restore | Ours: Advent RESTORE (coded, hidden while no product id) | Not measured | **Loss-aversion offer. Do not use** for money; a free restore is fine |

## Fair offers to use instead of loss offers
1. **After a fail: free help first.** "Try a lighter plate", or a free rest timer. No price. Sell later at a calm moment (Store).
2. **After a record:** one card, one item, player can switch cards off.
3. **At the boss door (player chose to enter):** a small "Boost" slot, same look whether you lost before or not.
4. **Goal bar:** a permanent small "Speed up" button. It waits for the tap; it never pops.
5. **Owned boost running out:** show the timer only; the + button adds time.
6. **Repeat value for payers:** 5-packs with an honest saving (DOORS does 5 for the price of about 4). Stored, never expiring.

## Manipulative tricks found (do not use)
| Trick | Why |
|---|---|
| Countdown on a revive or continue card | UK ad guidance (CAP 2021, summary) lists short countdowns as misleading in purchase mechanisms |
| "Buy now", "You need this", "Don't lose your streak" to children | EU law bans directly urging children to buy |
| Fake urgency in notifications | Roblox bans it by name |
| Prompt opening by itself after a loss | Loss chasing; University of Sydney reports this pattern in Roblox games (press summary) |
| Tuning difficulty, stamina or waits so people pay | EU key principles: gameplay must not exploit children's weak spots |
| Screen that opens with items pre-picked | Roblox bans it for notifications |

## Rules checked
- EU consumer authorities (CPC Key Principles, March 2025): do not use practices that directly exhort children to buy; do not exploit players' vulnerabilities. Children = under 18. [Key principles](https://commission.europa.eu/document/download/8af13e88-6540-436c-b137-9853e7fe866a_en?filename=Key%20principles%20on%20in-game%20virtual%20currencies.pdf) (official). On 30 September 2026 they opened actions against large game companies over virtual currency: [joint statement](https://commission.europa.eu/document/download/75ff33d4-77a6-4f14-916a-766a8c6c281c_en?filename=CPC+Network+Joint+Statement+of+the+Consumer+Protection+Cooperation+Network+on+online+games.pdf) (official). This is about virtual currencies; how it applies to one Roblox game is not decided there.
- Roblox [Community Standards](https://about.roblox.com/community-standards): odds shown as numbers before purchase, restricted users blocked, every outcome gives something; a bundle with a random item is a random item. No sentence on urgency was found there.
- Roblox [notification rules](https://create.roblox.com/docs/production/promotion/experience-notifications): no false urgency, no bait, no pre-filled purchase screens (written for notifications; treat as the bar for cards too).
- [Developer products page](https://create.roblox.com/docs/production/monetization/developer-products): no guidance on revive or offer timing.

## Test plan (small)
For each card log shown, tapped, bought, Robux, and **session end within 60 s**. Judge by Robux per 1,000 players over 7 days, plus like ratio. Cap: one card at a time, a session limit across all cards, none in the first visit's opening minutes, an off switch.

## Sources
- [DOORS wiki, Revives](https://doors-game.fandom.com/wiki/Revives) (fan wiki)
- [PC Gamer, 99 Nights revive](https://www.pcgamer.com/games/survival-crafting/roblox-99-nights-in-the-forest-revive/) (press, Sep 2025)
- [Grow a Garden wiki, Seed Shop](https://growagarden.fandom.com/wiki/Seed_Shop) (fan wiki)
- [DevForum, skip stage price](https://devforum.roblox.com/t/whats-the-best-price-for-a-skip-stage-devproduct/3364893) (opinions)
- [CAP 2021 guidance, law firm summary](https://www.lewissilkin.com/insights/2021/09/23/asa-issues-new-guidance-on-advertising-in-game-purchases-102h772) (seen only in search results)
- [University of Sydney on Roblox spending](https://www.sydney.edu.au/news-opinion/news/2026/05/17/inside-the-pay-to-play-world-of-roblox-targeting-children-.html) (seen only in search results)
- EU and Roblox links above (opened).

## Not found
Public conversion by moment; revive or skip revenue share in any named game; studies on children buying after a loss against after a win; prices for stamina refills in rival gym games; a Roblox rule about offers after a failure or revive timers.
