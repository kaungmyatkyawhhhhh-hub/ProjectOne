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

## After that, in this order
1. The same timing presses and alarm in the ATMs, the bank and the gems, instead of holding a button.
2. Loot at risk: a hit makes money fly out of the bag.
3. One thing for the whole server every 10 minutes: a cash truck that everybody sees on the map.

Related: [[2026-12-24 Yangon cops and robbers - release plan]] · [[2026-12-24 Reference study - PICKPOCKET Maybach clip]] · [[2026-12-25 First minute - playable tutorial]]
