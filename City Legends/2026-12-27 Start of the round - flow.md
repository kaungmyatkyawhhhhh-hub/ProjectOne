# Start of the round: what a player sees, second by second (27 Dec 2026)

Owner: "i want the game to be like jailbreak, not just a car driving game". So the first thing you do is cops and robbers, and it is fun with one player. Off switch: `Config.SideStart = false` = the old start. Prison: [[2026-12-27 The big prison and the start of the round]].

**Changed the same day (owner: "no, they can be civilian or police. criminal is later when civilians or police do something bad"). This is what is built and played:**

## Roles
Two to choose from: **CIVILIAN** or **POLICE**. Nobody picks criminal. A crime makes a criminal (stars), being caught makes a prisoner, getting out makes a civilian again. A police player who robs loses the badge.

## The very first visit
| Time | Sees and does |
|---|---|
| 0:00 | Loading, language page (one tap) |
| 0:05 | Stands in a prison cell, door opens, 4 ways out (drain, cable, truck, blackout). `Config.FirstCell`, server `RoundCall("first")` |
| ~0:30 | Out: pick one of 3 first cars, it waits outside |
| then | first drive, first delivery, then the first robbery as the next goal |

**Why start there and not with the choice (three blind judges, all the same order):** as a civilian the first minutes are driving a customer, the part friends called boring; alone almost nobody would ever see the prison (one judge guessed 3 in 100). Guesses from AI judges, not real players. Real test still to do: 5 children on phones, 10 minutes each.

## Every later visit
The main menu as before. **DRIVE** opens two photo cards, CIVILIAN and POLICE (X = back). Police start with cuffs, stun gun and pistol.

## The loop: always a next goal
- Paid: NEXT on the card, or the next pin by itself when the card is gone.
- Drove past a robbery without robbing: a new pin after 40 s. Own pin set: we stay quiet until the next pay or break-out.
- Arrested by a police player: cell, out, 2 stars, next goal.
- Change side: Menu > More > Change side, or take or quit the police job. Not with stars, a bag or in the middle of a job. No new button on the driving screen.

## Kept
- The first drive never runs over a break-out or the police job. It stays saved and starts with JUST DRIVE. Goals count from the first minute; shop cards wait until the first pay.
- Test: `python tools/round/test_round.py` (15 s, no Studio).
- Alone as police: patrol points (drive, stop for the radar, pay and XP), a paycheck every minute, 5 ranks. Missing: somebody to catch. Proposal, not built: a stolen parked car with nobody in it to find and bring back.
