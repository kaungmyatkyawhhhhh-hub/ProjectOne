---
tags: [city-legends, design, study]
created: 2026-12-26
---
# Why it feels boring, and the first fix (26 Dec 2026)

Owner, 26 Dec: "I want our game to be like Jailbreak but more realistic and better in everything but rn i think its kinda boring". And: "A good example is the tiktok Pickpockets game, it has good realism and quality and its like jailbreak".

## What a player really does in our game (read from the code)
| | Our game today |
|---|---|
| ATM | hold a button 5 s, drive to the drop-off |
| Bank | hold 8 s, hold 2.5 s per cart, then about 170 s of driving back at 100 mph. The way there is another 180 s |
| Gems Museum | hold per case, about 80 s each way |
| Delivery, taxi, tea | drive from A to B |
| Danger when no police player is there | **none.** The stars run out by themselves, and a crash costs a robber nothing |
| Things the city does by itself | a bank robbery message. Nothing else |

So there are three faults:
1. **No skill moment.** Every robbery is "hold and wait". Nobody can be good or bad at it.
2. **No danger alone.** All the tension was left to police players. We have none yet, and a server of 60 people on a city this big would still leave a new player alone.
3. **Too long, too empty.** One bank run is about 6 minutes of plain road.

## What PICKPOCKET does (looked at on 26 Dec: page, passes, one clip; NOT played)
The game came out around 25 December: 105,668 visits, 337 playing when we looked, 16 people per server. Its clip of 19 December has 1.3 million views and 66,585 saves: [link](https://www.tiktok.com/@checkmate_hq/video/7720077125847420191). In 26 seconds it shows its whole loop:
own flat with a wall of watches, own car, **a folder with one target** (photo, place, pay $41,400, 1:25 on the clock), a short travel map, the place, walk up behind the target, **three timing presses**, the stolen thing in your hand.
- It works alone. A pass is called "Suspicion builds up 15% slower": the danger comes from the place, not from police cars.
- A job is about a minute and a half, and there is always a choice of two.
- The prize is a thing you keep and look at, not only a number.

Others in the same corner of Roblox at that moment: Sneaky Thief 25,782 playing (you hear the residents, noise is the danger), Rob To Rise 2,421 (the clerk watches you), Riot City 2,589. By their own page texts, Sneaky Thief, Rob To Rise and PICKPOCKET all work alone; Riot City needs both sides.

**We don't copy** their names, watches, folder, places or pictures. We take the rules: short, alone, one skill moment, danger from the place, something to keep.

## The first fix: car jobs
Ours is a driving game with the best cars and a real city, so the thing we steal is **a car**.
1. **A message on your phone**: one car, one street, the pay, two minutes. Always two to choose from, both within about 40 s of driving.
2. **Find it.** It stands among other parked cars. The message gives the colour, the shape and half the plate.
3. **Open it: three timing presses.** Good = quiet. A miss sets the alarm off: lights flash, people look and run, one star, and the clock gets shorter.
4. **Drive it to the garage.** A car you don't know. Every hit costs pay, every close pass adds some. This is where our driving is better than theirs.
5. **The garage door closes, the pay is counted**, and the car goes into your book. A full row gives a car to keep.
Police players hear about it only when the alarm went off. That makes quiet or loud a real choice.

Why this one first: no new building, no new map, parked cars and cars exist, it works with one player and with sixty, and it's fun on a phone (one thumb).

**Cheapest test first:** one street, two cars, no book, no new screens. The owner plays it for five minutes. Fun: finish it. Not fun: thrown away after one evening, not after a week.

## The rule: fun with one player (owner, 26 Dec, later)
"we have to make the game playable even with 1 player because if its like more than 1 player needed for the fun to start, its like a roleplay game". Every part of the game, checked against it by reading the code:

| Part | Alone today | What it needs |
|---|---|---|
| First drive, passes, drifts, jumps, speed traps | works | nothing |
| Delivery, taxi, tea | works, but no danger and no choice | after car jobs: a reason to hurry or to be careful |
| Races | the clock is the only opponent | a rival car on the road |
| ATM, bank, gems | no skill, no danger | timing presses, alarm, loot at risk: **done 26 Dec** ([[2026-12-26 Guns and robberies - the design]]) |
| **City Police** | **nobody to catch: drive to a point, stand still for 3 seconds** | a getaway car to chase (not a police car driven by the game: a robber's) |
| **Goals** | **after level 5 the goal line said "Race against another player" for good; "Get away from the police" and two daily tasks also need others** | **fixed 26 Dec** (`server/Goals.lua`): they still pay when they happen, but are never the next goal or a daily task |
| Duels, race pots | need a second player | fine, they are extras |

## After that, in this order
1. **Done 26 Dec:** the same timing presses and alarm in the ATMs, the bank and the gems, instead of holding a button.
2. **Done 26 Dec:** loot at risk: a crash costs money from the bag, a shutter can take all of it.
3. **Still open:** City Police alone: a stolen car runs through the traffic, stay close to catch it (same catch meter as with a real robber).
4. **Done 26 Dec:** a cash truck about every 8 minutes that everybody sees on the map, playable alone.

## New from the owner (26 Dec, evening): guns and more robberies
**Built the same evening, in Studio, not live:** [[2026-12-26 Guns and robberies - the design]].
The owner played with friends. In the owner's words: "we need to add guns into this game because rn is super boring and we need more robberies like jailbreak and it need to be as addictive as jailbreak or even more addictive than jailbreak because i played with my friends and they said the game is pretty boring".
- **This replaces every older "no guns" line** ([[2026-12-24 Yangon cops and robbers - release plan]], [[Research - Driving games]]). Still standing: no blood, no computer police, no real Myanmar police or army, fun with ONE player.
- What the friends played was the live version 2837. **Car jobs are not in it.** The owner on them, 26 Dec evening: "Not fun". They are switched off.
- The rating form must be answered again before guns go live: [[2026-12-26 Get the first players in]] says "No weapons".
- Also said the same evening: the car level-up pop-up goes (done in `client/CarUpgrades.lua`), and "cars should turn faster".

Related: [[2026-12-24 Yangon cops and robbers - release plan]] · [[2026-12-24 Reference study - PICKPOCKET Maybach clip]] · [[2026-12-25 First minute - playable tutorial]]
