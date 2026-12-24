---
date: 2026-12-25
tags: [gymarc, monetization, research]
---
# The 1,000,000 Robux a month math

## Short answer
- Today's best month is about 45k (after Roblox's fee). The goal is **22 times** that.
- Better shop work can maybe give 2-4x. The rest has to come from **more players who stay longer and come back**.
- Plan for about **20,000-25,000 daily players** (about 250 online at once on average) with double our payer rate. With today's rates it is about **48,000 daily players**.
- This is not likely in one or two months. It is a game-growth goal, not a shop goal.

All Robux below is **after** the 30% fee. 1M a month = 33,333 a day = about 1.43M spent by players. At the standard DevEx rate ($0.0038) it is about $3,800.

## The formula
Monthly Robux = daily players (DAU) x payer rate (per day) x Robux per payer (per day) x 0.7 x 30.
"Robux per daily player" (ARPDAU) is payer rate x Robux per payer ([Roblox definition](https://create.roblox.com/docs/production/analytics/monetization)).

## Where we are
- From 45k in 30 days at 1,500-3,000 players: about **0.5-1.0 per daily player per day**.
- From 0.22% payers x 550 x 0.7: about **0.85**. The two agree. Caveat: I assume the 500-600 per payer is a per-day figure before the fee. Check this in the dashboard.
- The best month had ad bursts in it ([30-day read](../2026-11-06%20GYM%20ARC%20Revenue%20-%2030%20day%20stats%20read.md)), so a normal month is lower.

## Outside numbers
| Fact | Value | Strength | Source |
|---|---|---|---|
| Platform creator payouts, Q3 2026 | $403M, about 34B hours, 138M DAU | official | [Roblox Q3 2026 filing](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm) |
| Worked out from that | about **2,300 Robux a month per average player online** (about 3 per play-hour) | my math; rough: DevEx includes UGC and more, and big games pull the average | same; [bloxfa.st](https://bloxfa.st/guides/how-much-do-roblox-games-make) gets 2,296 |
| One big game, one day (Mar 2025) | 27k DAU, 19k Robux, 0.7 per DAU, 1.2% payers | developer claim | [DevForum](https://devforum.roblox.com/t/very-low-arppu-in-floor-race/3566999) |
| Weak game (Mar 2024) | 0.66% payers, 31 per payer, 0.21 per DAU | developer claim | [DevForum](https://devforum.roblox.com/t/best-way-to-increase-arppu-in-my-game-with-a-066-conversion-rate/2875348) |
| Top games (2024) | 2 to 8 per DAU | opinion | [DevForum](https://devforum.roblox.com/t/is-it-possible-to-get-very-high-arpdaus/2950843) |
| One genre's 50th / 90th percentile (2025, genre not ours) | payers 0.68% / 1.94%; per payer 187 / 600 | developer claim | [DevForum](https://devforum.roblox.com/t/my-game-with-a-60-78-ccu-yearly-average-generates-25k-robux-a-year/3560194) |
| Our dashboard, top 10% payer rate | 1.71% (we: 0.24%) | our data | [7 Dec note](../../2026-12-07%20GYM%20ARC%20-%20Benchmarks%20vs%20top%20games%20(owner%20numbers).md) |

**Trackers:** Rolimon's, RoMonitor and similar do not see real revenue. Their money figures are estimates from player counts ([RoWatcher method](https://rowatcher.com/methodology), error bars of 25-100%). No audited "this game earns 1M a month with X players" source was found.

**Gym games online right now** (public Roblox search, one snapshot, 25 Dec 2026, holiday): Gym Star Simulator 4,145; Muscle Legends 2,790; Gym Monster 2,320; Arm Wrestle Simulator 2,312; Strongman 1,460; Gym League 561. So a few hundred online is a normal size for a successful gym game. Their revenue: not found.

## Three cases for 1M a month
| | A: rates as today | B: good shop work (plan on this) | C: top-10% level (stretch) |
|---|---|---|---|
| Daily payer rate | 0.22% | 0.5% | 1.2% |
| Robux spent per payer per day | 450-550 | 400 | 400 |
| Robux per daily player (after fee) | about 0.7 | 1.4 | 3.4 |
| **Daily players needed** | **48,000** | **24,000** | **10,000** |
| Times today's ~2,250 | 21x | 11x | 4.4x |
| Minutes per player per day (assumed) | 10 | 15 | 20 |
| Average players online | about 330 | about 250 | about 140 |

Online = DAU x minutes / 1,440. A check: B means about 4,000 Robux per player online, 1.7 times the platform average. C means about 7,000, three times the average. So C is a stretch and should not be the plan.

## Extra money: Creator Rewards
Roblox pays **5 Robux per day** for each "Active Spender" (spent $9.99+ in 60 days) who plays 10+ minutes, if our game is one of the first 3 they open that day ([official](https://create.roblox.com/docs/creator-rewards), 60-day hold).

Monthly = DAU x share who qualify x 5 x 30. The share is **unknown** (read it in the dashboard). At 24,000 DAU: 3% qualifying = 108k; 10% = 360k. It can be a large slice of the million. It needs sessions over 10 minutes.

Also: new or returning players who come by share link, direct link or name search pay us 35% of their first $100 spent anywhere on Roblox (needs 100+ DAU for 60 days).

## Which lever matters most
The formula multiplies, so +10% on any part gives +10% money. What differs is **how far each part can move**.

| Rank | Lever | Room to grow | Why |
|---|---|---|---|
| 1 | Players coming in | 10-20x | Nothing else can close a 22x gap |
| 2 | Return rate and playtime | 2-3x on DAU | Each new player counts for more days. Roblox's recommendations use play days, playtime (capped at 60 min), spend days and Robux spent ([official](https://create.roblox.com/docs/discovery)) |
| 3 | Payer rate | 2-5x | 0.24% against 1.71% top 10% |
| 4 | Spend per payer | little | 500-600 is already high next to the one percentile set found (600 = 90th, other genre) |

**Return rate example (assumption, not measured):** at D1 about 7% one new player gives about 1.3 days of play. 24,000 DAU then needs about 18,000 new players **every day**. At D1 about 20% and D7 about 5% (about 2.5 days each) it needs under 10,000.

**Rates fall as games grow and on ad traffic.** One developer reported payer rate and ARPDAU dropping as players rose from about 150 to 1,000 ([DevForum](https://devforum.roblox.com/t/payer-conversion-rate-and-arpdau-decreasing-as-game-gains-more-popularity/3898921), developer claim). So do not assume today's rates hold at 20x traffic.

## Honest milestones
| Step | Monthly | Daily players at B rates | Gate to pass first |
|---|---|---|---|
| 1 | 100k | 2,400 | payer rate 0.5% |
| 2 | 250k | 6,000 | D1 10%+, session 12+ min |
| 3 | 500k | 12,000 | Roblox recommendations sending players without ads |
| 4 | 1M | 24,000 (fewer with Creator Rewards) | same, held for 30 days |

What to do: (1) read in the dashboard: daily payer rate, daily revenue per payer, ARPDAU, Creator Rewards earned, new players per day. (2) Fix first session, D1 and like ratio. (3) Cheap, honest, good-value first purchase to lift payer rate. (4) Buy ads only when a test shows players come back.

## Not found
- Audited revenue and DAU for any gym game or any 1M-a-month game.
- Gym-genre payer rate or ARPDAU benchmarks.
- Official public benchmark values (they are only inside each game's dashboard).
- The share of players who qualify for Daily Engagement rewards.
