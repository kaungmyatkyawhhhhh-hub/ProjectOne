---
tags: [city-legends, design, test]
created: 2026-12-27
---
# Short drives: you only drive with a full bag (27 Dec 2026)

Owner, 27 Dec: *"it should be like jailbreak but the problem is that people get bored of driving"*. The idea before it (more money for close passes, [[2026-12-26 Car jobs - the test]]) was turned down: *"that dont make sense"*. Right: more pay for driving is still driving.

## What is wrong, measured
Shortest way on the game's own lanes, no traffic, at 55 mph (how people drive in town, a guess) and 82 mph (a good driver). `road` = seconds at the wheel for one robbery, there and back.

| Robbery, from Myanmar Plaza | There | Back | Road, 55 mph (82 mph) | Hands on the robbery | Share at the wheel |
|---|---|---|---|---|---|
| CB Bank | 11,400 studs | 1,800 | 188 s (126 s) | about 75 s | **71%** (63%) |
| Gems Museum | 6,000 | 6,000 | 172 s (114 s) | about 60 s | **74%** (66%) |
| ATM by the plaza | 1,100 | 1,100 | 31 s (21 s) | about 25 s | 55% (45%) |
| Bank's drop-off back to the plaza | 12,700 | | 181 s (121 s) | nothing | 100% |

Only three cash machines and the cash truck are within half a minute of the start. After them every next robbery is one to three minutes of plain road with an **empty** car: nothing to lose, nobody behind you. The city is real Yangon at full size, so the places can't move closer.

## The test
**NEXT on the pay card brings you and your car to the next robbery**, on the road in front of it. You rob, and the only drive is the way back with the full bag, under half a minute, where a crash costs money.
- The order: the bank when it is open, else the nearest cash machine that is far away. Nearer than 1,500 studs (15 to 20 s) you drive there yourself.
- Only the bank and the three cash machines by the plaza (`RobData.Jump`): their drop-offs are near. The Gems Museum's is 6,000 studs away, so it is not in it yet.
- Once after each pay, within 20 s, in your car, never with a police player within 1,500 studs. Your stars are not touched (read in the code, not played: my test stars were not real ones). Somebody who likes to drive doesn't tap NEXT.
- Worked out: **28% of the time at the wheel** instead of about 70%.
- **Only in Studio** (`Config.Robberies.Jump`, true in Studio, false in the live game).
- Code: `Rob.jump` (the judge), `FastTravel` in `Main.server` (`near:` loads the streets while the card is up, `rob:` goes), `RobClient.paid`.
- Tests: `python tools/market/money_holes/run.py t11_robberies`, 15 new lines.
- **A second reader** found six faults before the first try, all repaired: put down next to a waiting police player behind the black screen; no way out of a chase by the card (a police player within 1,500 studs of you or of the place = you drive); got out or arrested while the streets load; a refused trip showed the way to a far bank with a cash machine next door; two friends on the same spot (now 24 studs apart); asking for streets without end.

## Played in Studio, 27 Dec, one player, phone size, test save
Five bags handed in, NEXT tapped with a real click. The bag was put in my hand and the car was set at the drop-off, so the robbery itself and the drive back were **not** played.

| Case | What happened |
|---|---|
| Plaza drop-off, bank open | CB Bank's street, arrow on the door 200 ft ahead |
| River drop-off, bank open (twice) | the same street again |
| River drop-off, bank shut (as after a real robbery) | card says "ATM, Myanmar Plaza", car stands on the road before Myanmar Plaza, the machine 170 ft ahead |
| A parcel job is running | "Finish your race or job first", stays where it is, the pin shows the way |
| Police close by when you arrive | the bag isn't paid at all, so no card (that was so before) |
| Police come close after the pay | "Drive there this time", the arrow shows the way |

- **From the tap to driving: 7 seconds**, nearly all of it the logo while the streets load (the game's own shortest wait for a jump on a phone is 6.5 s, on a PC 4 s). Against three minutes of road.
- No script errors, player's side or server's side.
- **The reader looked again** after the first try: four of the six repairs whole, one half (two cars on one spot), and two new small faults. Repaired and played again: a parked car on the spot = you come out behind it (tried with two, 48 studs back; the road is clear 144 studs back at all four places), a cheater's made-up call is refused, the car is held behind the black screen (read in the code; the black was too short to see it).
- Afterwards the money and robbery test ran again on today's newest code: ALL PASS.

## How to start it
It is in the open Studio file, **not saved as a version yet**: the prison and the new start are half done in the same file, their next save carries it. Then:
1. Studio, Play, pick CIVILIAN.
2. Rob the cash machine by Myanmar Plaza (or the bank) and bring the bag to the green drop-off.
3. On the pay card tap the green NEXT, and rob again.

The one question: **fun or not fun?**

## Before it may go live
- **The pay:** a good player makes about $5,000 a minute with it, against $3,350 now and $1,370 for a delivery. Lower the bag or close the bank longer.
- A drop-off close to the Gems Museum.
- What it looks like on a real phone while the streets load (7 s in Studio; a slow phone can take longer).

## If the owner says yes: next
More places to rob on foot close together round the plaza and the prison, so that the round is robbing, not travelling. If no: the jump goes out, one switch.
