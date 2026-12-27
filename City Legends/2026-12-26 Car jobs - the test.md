---
tags: [city-legends, design, test]
created: 2026-12-26
---
# Car jobs: the five-minute test (26 Dec 2026)

> **Verdict, owner, 26 Dec evening: "Not fun".** Switched off in the project (`Config.CarJobs.On = false`), the code stays. No second street, no car book. Asked which part was the most boring, the owner said: **"The driving"** (the other button was "The three taps").
>
> **Why, read from the rules (my reading, not the owner's words):** the drive only takes money away. One hit costs as much as three close passes bring, and all eight passes together add $320 to $2,600. So the best way to play it is slow and careful. The robberies ([[2026-12-26 Guns and robberies - the design]]) have the same drive: a crash takes 5% of the bag, being slow takes more, and a close pass brings nothing.
>
> **My idea, pay for close passes in a row: turned down** (owner, 27 Dec: "that dont make sense, it should be like jailbreak but the problem is that people get bored of driving"). So less driving, not better paid driving: [[2026-12-27 Short drives - the test]].

The first fix from [[2026-12-26 Why it feels boring - and the first fix]], as cheap as possible: one street, two jobs, no car book, no new screens. The owner plays it for five minutes and says fun or not fun.

## How to start it
1. Open Myanmar City in Studio (version 2930 or newer), press Play, then CLAIM CAR or DRIVE. After about 12 seconds two cars come up at the top of the screen. (Not published: it is not in the live game.)
2. Tap one (keys 1 and 2 on a PC, d-pad left and down on a controller).
3. Follow the arrow, find the car, get out, press Open, tap on the green three times, drive it to the garage.

## What happens
| Step | Rules |
|---|---|
| Message | two cars: picture in its colour, half the plate, the pay ($2,600 or $3,200, yours to lose). Stays 45 s. X = none for 4 minutes |
| Find | Yan Shin Street, six cars of the job among 16 plain parked ones: the right one, one that looks the same with another plate, one in another colour, and three of the other job. Drive or walk by slowly and the plate shows big above the car. Wrong car: 10 s off the clock |
| Open | a marker runs along a bar, three taps on the green. A miss: alarm, lights, people run, one star, **20 s off the clock and $700 less pay**. Every more miss 5 s |
| Drive | the yard on Kabar Aye Pagoda Road ("Golden Valley Villa"), 2,100 to 3,000 studs. A hit costs $120 (at most one every 2 s), a close pass adds $40 (up to 8). Never under 40% of the pay |
| Pay | one card, counted once: the car, "No alarm +$700" or "Alarm -$700", hits, close passes. Your own car waits in the yard. The next message comes about 25 s later |

Two minutes for everything. The clock stands still while the car loads.

## Where it is in the code
- Numbers and places: `src/shared/CarJobData.lua`. Server: `src/server/CarJobs.lua`. Screen, parked cars, lock: `src/client/CarJobsClient.lua`. Plain parked cars: `src/shared/YangonStreetLifeCars.lua`. People who run: `YangonStreetLife.scare`.
- **Off switch: `Config.CarJobs = { On = false }`** in `src/shared/Config.lua`. Everything is gone with it, the parked cars too.
- Studio only: player attribute `TestCarJob = true` (server) sends a message now, wherever you are.
- Money: `python tools/market/money_holes/run.py t10_carjobs`. A good player makes about $1,930 a minute (a delivery $1,370, the bank $1,800 to $2,750). A cheater who jumps to the garage makes no more than an honest good player.

## Decided on the way
- **Fun with one player** (owner, 26 Dec): nothing in a job needs anybody else. Loud costs a quarter of the pay and 20 s by itself; the star also holds the next message back until it is gone. Police players only add to it.
- The server knows where the marker is and only takes the moment of the tap. Position, time, hits and pay are the server's too.
- The six cars are drawn by each player's own game: two players on the street see their own cars. Good enough for the test.
- No beam and no ring on the ground: the big arrow and a pin on the round map (owner, 26 Dec: "the delivery job beam are annoying").
- No words over the road while driving. The pay in the small tile turns red with a hit, that is all.
- The way of opening is a bar and a button, nothing about how real locks work.

## If it is fun, next
More streets and garages, a real garage door that closes, the car book, and the same three taps in the ATMs, the bank and the gems.

## Tested on 26 Dec, one player, no police
Three Plays in Studio (test save), phone layout in English and PC layout in Myanmar, day and night. Saved as version 2930, one-button check SHORT 12 of 12, all ten money tests pass. Never published.

| Tried | Result |
|---|---|
| Quiet job | $2,600 minus two hits = $2,360, own car back in the yard |
| Loud job (a real E press at the wrong moment) | alarm, lights, people run, one star, 20 s off, $3,200 becomes $2,500 |
| Wrong car | "Wrong plate: -10 s", then the right one still opens |
| Walk off while opening | the lock closes, it opens again when you come back |
| Get out of the car, die | the job goes on, the car waits, the clock runs |
| Clock runs out | "Too late: the garage is closed", no pay, the next message comes |
| Time | garage to street 37 s with a simple test driver; about 90 s for a job is the estimate, not measured on a person |

**Found in the Plays and fixed:** the big logo screen covered up to 8 s of every car change (now a short black); the GET IN button stuck out behind the lock card; the pay card lay over the police stars and said the same number twice; rubbing along one car counted as a new hit every second; a car picture came a second after its card; nine plain parked cars had white windows. A second reader found 12 more before the first Play, all fixed.

**Not tried:** a real phone, a real controller, two players at once, a police player. The test driver bumped into traffic a lot (14 hits in one run, by the old rule), so how hard the drive back is needs a person.

**Trap:** in the street-life lists the colour number of a parked car must be 11 (as made). Any other number takes the picture of its windows away.
