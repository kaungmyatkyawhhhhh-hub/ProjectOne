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
- Once after each pay, within 20 s, in your car, never with a police player within 1,500 studs. Stars stay on you. Somebody who likes to drive doesn't tap NEXT.
- Worked out: **28% of the time at the wheel** instead of about 70%.
- **Only in Studio** (`Config.Robberies.Jump`, true in Studio, false in the live game).
- Code: `Rob.jump` (the judge), `FastTravel` in `Main.server` (`near:` loads the streets while the card is up, `rob:` goes), `RobClient.paid`.
- Tests: `python tools/market/money_holes/run.py t11_robberies`, 15 new lines.
- **A second reader** found six faults before the first try, all repaired: put down next to a waiting police player behind the black screen; no way out of a chase by the card (a police player within 1,500 studs of you or of the place = you drive); got out or arrested while the streets load; a refused trip showed the way to a far bank with a cash machine next door; two friends on the same spot (now 24 studs apart); asking for streets without end.

## Before it may go live
- **The pay:** a good player makes about $5,000 a minute with it, against $3,350 now and $1,370 for a delivery. Lower the bag or close the bank longer.
- A drop-off close to the Gems Museum.
- What it looks like on a real phone while the streets load.

## If the owner says yes: next
More places to rob on foot close together round the plaza and the prison, so that the round is robbing, not travelling. If no: the jump goes out, one switch.
