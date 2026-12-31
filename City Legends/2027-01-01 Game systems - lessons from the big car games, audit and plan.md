---
tags: [city-legends, design, economy, study]
created: 2027-01-01
status: numbers changed in src, not in Studio, not played, not live
---
# Game systems: lessons from the big car games, audit and plan (1 Jan 2027)

Owner: *"use the studies from jailbreak and driving empire and southwest florida and tiktok videos for our game mechanics, game system, game playability, robberies, jobs, economy, money system, car prices, car customizations, everything in details & more that i dont know the terms of"*.

**In short.** The biggest fault: the first car you could buy came after about **75 minutes**. In Jailbreak it takes a few robberies, and Driving Empire hands you the money at the start. It is now about **25 to 30 minutes** (worked out, not played). No car price moved. The next big fault is not money: about 70% of a bank or gems trip is plain driving, and a lone police player has nobody to catch.

## 1. The words, and where we stand
| Word | What it means | In our game | How good |
|---|---|---|---|
| **Core loop** | the thing you do again and again | rob, get away, cash in, next one; or take a parcel, drop it, next | robbing good, the road between too long |
| **Faucet** | where money comes in | jobs, robberies, races, goals, daily gifts | good |
| **Sink** | where money goes out | cars, crates, parts, houses, guns, bail, fuel | good for the rich, little for a beginner |
| **Progression** | getting further | level, job rank 1-5, car level 1-50, classes D to X | plenty; robbers have no rank |
| **Pacing** | how long between two nice moments | goals on the screen | was bad after minute 20, better now |
| **Retention** | coming back tomorrow | 7-day streak, daily tasks, free spin | streak paid 1% of a car, now 3 to 18% |
| **Risk and reward** | more danger, more money | quiet or loud, shutter, melting bag, streak up to x1.5 | good |
| **Bounty** | a price on a robber's head that grows | stars only; police get 25% of the bag | weak: nobody sees it |
| **Cooldown** | how long a place stays shut | ATM 4 min, bank 5, gems 7, truck every 8 | right |
| **Cap** | the limit on one way of earning | on robberies, drifts, close passes, tickets; since today also deliveries, fares, races | good |
| **Prestige** | start again for a badge and a bonus | none | not needed yet |
| **Collection** | own them all | 64 cars, goals for 3, 5, 10, 25, all | good |
| **Status** | others see what you have | car, plate, house, gems | good |
| **Social** | friends make it better | duels, race pots, friend gift | extra only, as it should be |
| **Season pass** | a list of prizes for some weeks | none | leave it: Jailbreak paused its own in Oct 2026 |

## 2. Next to the others
Numbers of other games come from fan guides and older notes. They change, and guides disagree. Read them as "about".

| | Jailbreak | Driving Empire | Southwest Florida | Ours before | Ours now |
|---|---|---|---|---|---|
| Money at the start | $3,000 and a free Camaro [1, 2] | $100,000 [3] | free cars [4] | $5,000 and a free car | same |
| Cheapest car to buy | $9,000 (older list) [2] | not found | $7,400 [4] | $85,000 | same |
| One good earning turn | $2,500-5,000 jewelry, $3,500-8,000 big heist [5] | about $8,000 for a won race [3] | $220-250 a paycheck at the start, $1,750 top [6, 7] | two ATMs $4,200, bank $15,000 (level 20) | same; gems $6,600 to $9,300 |
| Turns to the first car | 2 to 4 (sum) | 0 | about 30 to 35 paychecks (sum) | about 75 minutes | about 25-30 minutes |
| Middle cars | $100,000-300,000 [2] | $160,000-880,000 [8] | about $65,000 [4] | $200,000-900,000 | same |
| Dearest | $1,000,000 (older list) [2] | $8.5M [8], $13M in another guide | $3.5M [4] | $1.9M dealer, $15M crate | same |
| Daily gift | not found | $10,000-30,000 [9] | not found | $750-5,250 | $3,000-15,000 |
| Bigger bag | paid pass, up to x2 [5] | - | - | none, never for Robux | same |
| Bounty | grows with crimes, board, cap 25,000 (our October study) | from speeding | - | none | none, spec B |

What they have in common: **the first buy comes in the first sitting, there is always a place open, and the next thing is in sight.**

From the clips ([[2026-12-26 Why it feels boring - and the first fix]], Playbook `2026-12-31 Watch study - Car and heist game clips`): one skill moment, danger from the place, about a minute and a half a job, one total that always climbs.

Sources: 1 [search excerpt of pcgamer and guides](https://www.pcgamer.com/roblox-jailbreak-guide/) · 2 [mejoress, Jailbreak vehicles, 2022](http://www.mejoress.com/jailbreak-vehicles-guide/); a [2026 guide](https://bloxredeemcom.pages.dev/guides/jailbreak-beginner-guide) says $25,000 to $1M · 3 [gamer.org](https://www.gamer.org/driving-empire-beginner-guide-how-to-start-fast-and-redeem-codes/) · 4 [mejoress, SWFL vehicles](http://www.mejoress.com/southwest-florida-roblox-vehicles-updated-full-list/) · 5 [driffle](https://driffle.com/blog/how-to-make-money-fast-in-jailbreak/) (search excerpt only) · 6 [[2026-11-18 Jobs - ranks and paychecks]] · 7 [itechguides](https://www.itechguides.com/which-jobs-pay-the-most-in-southwest-florida-roblox-2026-payout-guide/) · 8 [robloxden](https://robloxden.com/game-codes/driving-empire/guides/the-best-cars-in-driving-empire-free-and-paid) · 9 [progameguides](https://progameguides.com/roblox/how-to-make-money-fast-in-driving-empire-roblox/)

**Not found:** Jailbreak's exact pay and closing time per place, its season levels, safes and paint prices; what a Southwest Florida robbery, fuel or rental pays or costs; real pay per hour anywhere. The Jailbreak and Southwest Florida wikis refuse automatic reading, YouTube asked for a sign-in, so **no new video was watched** today.

## 3. Our numbers
Test: `python tools/market/money_holes/run.py t16_pace`. Money and prices are read from the game. How people play is a guess: earning 75% of the time, 90 minutes a day.

| New player who... | first car bought | 5 cars | $570,000 supercar | earned in the first hour |
|---|---|---|---|---|
| delivers | 79 → **31 min** | 6.7 → 5.1 h | 7.2 → 5.8 h | $63,000 → $136,000 |
| robs | 61 → **26 min** | 5.6 → 4.1 h | 6.1 → 4.8 h | $90,000 → $175,000 |
| mixes | 74 → **25 min** | 6.5 → 4.4 h | 7.0 → 5.1 h | $78,000 → $161,000 |
| only races | 132 → **54 min** | 11.1 → 6.5 h | 12.1 → 7.4 h | $37,000 → $104,000 |

"5 cars" buys each cheapest car in turn; "supercar" buys nothing else first.

**Pay a minute, good player:** bank $3,350, truck $3,100, Sedona $3,550, two ATMs $2,000, gems $1,690 → $2,365, delivery about $1,370, a gold race about $740 → $1,310.

**Dealer prices by class:** D $85,000-460,000, C $160,000-460,000, B $270,000-880,000, A $570,000-1.2M, S1 $1.4-1.9M; above that only crates. Each step is at most about 1.4 times the last one. **The only hole is from $0 to $85,000**, and the new goal money fills it.

**Customising:** paint $2,500 / 6,250 / 15,000 by kind of car, window tint from $1,000, first parts from $250, engine swaps $25,000-130,000. The first change is possible in the first minutes. Nothing to repair in the prices.

**Boring share:** 71% of a bank round and 74% of a gems round is at the wheel, 55% of an ATM round ([[2026-12-27 Short drives - the test]]).

| | Robber | Police | Civilian |
|---|---|---|---|
| Minute 1 | breaks out of the first cell | cuffs, patrol point | first drive, close passes |
| Minute 5 | first ATM | second patrol point | second parcel |
| Minute 15 | third bag, looks at the bank | **still patrol points if no robber is there** | parcels, a race, a drift |
| Minute 60 | bank, truck, second car | rank 2 or 3, **the same thing** | second car, rank 3 |

**The next goal on the screen.** Before, for police too: "Rob an ATM", which they can't do. After "buy your second car" came nothing small for hours.

## 4. The ten changes, best first
| | What | Why | From | Work | Risk |
|---|---|---|---|---|---|
| 1 | **First car in half an hour** by goal money. Done | they leave before the first buy | all three | done | cash packs look smaller next to it |
| 2 | **NEXT to the next robbery** for everybody (spec A) | 70% of the time at the wheel → 28% | Jailbreak: places close together | 1 day | pays too much without a lower bag |
| 3 | **Something to catch for one police player** (spec C) | police alone have no game | our one-player rule | 2-3 days | must not look like computer police |
| 4 | **Goals that fit what you do.** Done | a goal you can't do is no goal | Midnight Racing | done | none seen |
| 5 | **Bounty** that everybody sees (spec B) | makes a chase a story | Jailbreak | 1-2 days | needs players |
| 6 | **Daily gifts worth coming for.** Done | $750 is nothing | Driving Empire | done | about $15,000 more a day each |
| 7 | **Next car on the screen**, "$40,000 to go" (spec D) | always a wish in sight | Southwest Florida | half a day | one more line on the screen |
| 8 | **Robber rank** (spec E) | delivery and police have ranks, robbers none | Southwest Florida | 1-2 days | more pay = must be capped |
| 9 | **Races and gems pay their worth.** Done | nobody does what pays half | Driving Empire | done | low |
| 10 | **Limits on deliveries, fares, races.** Done | a cheater made $300,000-600,000 an hour | our own rule | done | low |

## 5. What changed today (`src`, not in Studio yet)
| | Before | Now |
|---|---|---|
| Goals before the first car: ATM / delivery / race / drift | $2,400 / 1,600 / 1,600 / 1,200 | $10,000 / 5,000 / 4,000 / 3,000 |
| Level 3 / 5 / 10 / 20 | $1,200 / 2,400 / 2,250 / 7,500 | $4,000 / 8,000 / 15,000 / 25,000 |
| Second car / 5 cars / 10 cars | $2,000 / 2,250 / 7,500 | $10,000 / 25,000 / 50,000 |
| Bank goal | $3,750, after level 10 | $12,000, right after the first car |
| New goals | - | 3 bags $8,000, 10 bags $15,000, 10 parcels $10,000, 30 paychecks $10,000, 3 cars $15,000 |
| Streak, day 1 to 6 | $750 to 5,250 | $3,000, 4,500, 6,000, 8,250, 11,250, 15,000 |
| Day 7, if you own all its cars | $9,000 | $30,000 |
| Gifts at 5 / 15 / 30 / 60 minutes | $500 / 1,000 / 1,500 / 3,000 | $1,000 / 2,000 / 3,500 / 6,000 |
| Daily task, level 1 | about $600 | about $1,500 |
| Race gold / silver / bronze / finish | $1,350 / 750 / 375 / 150 | $2,400 / 1,500 / 900 / 450 |
| Gems Museum, one case; full bag | $450-900; $9,000 | $630-1,260; $12,600 |
| Limit an hour | none | deliveries $90,000, fares and patrols $150,000, race medals $100,000, pots $200,000, then a tenth |
| Next goal | the first open one | no robbing or parcels for police; no "10 parcels" for somebody who mostly robs |

**Left alone on purpose**
- **Car prices.** A cut takes resale money from people who already own the car, and makes the $90,000 crate a bad buy.
- Paint and part prices, robbery waiting times, bank, ATM and truck pay: they fit.
- Everything for Robux.

Players who are already past a goal get no second payment for it. The five new goals pay at once to those who have done them.

## 6. The bigger ones: specs only
**A. NEXT for everybody.** It works in Studio already. After the pay, one tap brings you and your car to the next open robbery, so you only drive with a full bag. Before it goes live: (1) with NEXT a good player makes about $5,000 a minute, so NEXT should end the streak instead of cutting the bag: that brings it to about $4,100; (2) a drop-off within 1,900 studs of the Gems Museum; (3) one try on a real cheap phone, because streets need about 7 s to load. Test: the owner robs five times in a row and says "again" or "enough".

**B. Bounty.** Every bag you bring in while wanted puts 10% of its worth on your head, paid by the game, not by you. It stays until you are caught or leave, at most $25,000. Your name and the sum stand on one board at the police station and the top one on the big map. An arrest pays the officer the bounty on top of the star pay; the same pair counts once in 3 minutes, as arrests do now. Alone it still works: at $5,000, 10,000 and 25,000 you get a title over your head and a one-time goal. Danger: two friends feeding each other. So the bounty goes through the arrest's own limits, and there is a money test before it is built.

**C. A getaway car for a lone police player.** A stolen parked car, seen on the map, drives off by itself along the traffic lanes when a police player is within 300 studs and no real robber is about. Stay close and the same catch bar fills. It is a robber's car, never a police car, so the owner's "no computer police" holds, but he should say yes first. 90 seconds, pays like a two-star arrest ($1,200 x rank), one every 4 minutes, hourly limit. Cheapest test: one car, one road, no sound or looks, half a day: does the owner chase it a second time?

**D. Next car.** Press a heart on a car at the dealer. When no small goal is near, the goal line shows "Apex AE86: $40,000 to go". It uses the same line, so nothing new is on the screen. No heart: the cheapest car better than your best one. A tap opens the dealer at that car. It never offers anything for Robux.

**E. Robber rank.** Five ranks from bags brought in: 0, 5, 20, 60, 150. Each gives a title and one thing that is not more money: a second longer at the ATM, the shutter 5 s later, the truck shown a minute earlier, your own bag colour. So no new way to earn, and nothing to cap. The rank stands on the pay card.

## 7. Open for the owner
1. The Starter Pack ($50,000 and a car, 49 Robux) and the $40,000 pack (49) now equal about 20 minutes of a beginner's play. Leave both, look at the sales after two weeks. Proposal only.
2. The getaway car (C): does a robber's car driven by the game fit your rule?
3. A cheaper first car (about $40,000) would need one more small model, not a price cut. Wanted?
