# Start of the round: what a player sees, second by second (27 Dec 2026)

Owner: "i want the game to be like jailbreak, not just a car driving game". So the first thing you do is cops and robbers, and it is fun with one player. Off switch: `Config.SideStart = false` = the old start. Prison: [[2026-12-27 The big prison and the start of the round]].

## A brand-new player, on a phone
| Time | Sees and does | Hears |
|---|---|---|
| 0:00 | Loading, then the language page (one tap) | confirm |
| 0:05 | **CHOOSE YOUR SIDE**: two big photo cards, BREAK OUT and POLICE, and a low bar JUST DRIVE. One tap, no way round it | `SideOut`, `SidePolice` or `SideDrive` |
| 0:06 | BREAK OUT: black, then standing in a cell with the walking thumb working, within 5 s of the tap. No BUSTED, no bail; the door opens after 2 s | the cell door |
| 0:10 | Finds one of the 4 ways out | the prison's own |
| ~1:00 | Out: YOU GOT OUT, then the 3 first cars. One tap, he sits in it outside, 2 stars | `RobAway`, car keys |
| ~1:10 | A band for 2 s: **ROB THE ATM**, Myanmar Plaza. Pin and arrow (about 20 s away) | `RoundGoal` |
| ~1:35 | Hand game at the ATM, LOOT tile, arrow to the drop-off | as today |
| ~2:10 | Pay card with NEXT. Not tapped: the next robbery is set by itself | cash |

**Car pick:** it moved to the moment he is out. Before the cell it cost two screens; outside he needs a car, so it is a reward.

**POLICE:** black, then in the patrol car at the station, on the City Police job. First patrol point on the map at once, with the big arrow and one band: **CITY POLICE**, stop at the patrol point for the radar. The first-car pick waits until he wants his own car.

**JUST DRIVE:** exactly the old start: pick a car, the first drive.

## A returning player
Loading, the main menu as he knows it. **DRIVE opens the same choice** (X = back to the menu). BREAK OUT ends in his own car and the nearest open robbery. POLICE goes on with his saved rank. JUST DRIVE is the old DRIVE, saved job included.

Why not the choice inside the menu itself: three more big things on a full page. Behind DRIVE the menu stays calm and everybody learns one screen.

## The loop: always a next goal
- Paid: NEXT on the card, or the next pin by itself when the card is gone.
- Drove past a robbery without robbing: a new pin after 40 s. Own pin set: we stay quiet until the next pay or break-out.
- Arrested by a police player: cell, out, 2 stars, next goal.
- Change side: Menu > More > Change side, or take or quit the police job. Not with stars, a bag or in the middle of a job. No new button on the driving screen.
- BREAK OUT ends the job you had (one job at a time). Ranks stay.

## Kept
- The first drive never runs over a break-out or the police job. It stays saved and starts with JUST DRIVE. Goals count from the first minute; shop cards wait until the first pay.
- Test: `python tools/round/test_round.py` (15 s, no Studio).
- Alone as police: patrol points (drive, stop for the radar, pay and XP), a paycheck every minute, 5 ranks. Missing: somebody to catch. Proposal, not built: a stolen parked car with nobody in it to find and bring back.
