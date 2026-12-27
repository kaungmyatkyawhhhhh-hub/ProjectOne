# The big prison and the start of the round (27 Dec 2026)

Owner, 27 Dec: *"the jail looks so small, it should be like jailbreak. i want the game to be like jailbreak, not just a car driving game because if its just a car driving game, they would rather play driving empire"*.

## What was wrong
1. **Too small.** Four cells and one yard behind a police station: about 110 x 90 studs. That is a lockup, not a prison somebody wants to break out of.
2. **Almost nobody ever saw it.** You only got in when a police PLAYER caught you. With few players that never happens. So the game a new player met was a driving game.

So a bigger building alone is not enough: **the round starts there.**

## The round
| Side | Start | Then |
|---|---|---|
| **BREAK OUT** (robber) | on foot in your cell, the door slides open | 4 ways out, your own car waits outside that way, rob, get away |
| **POLICE** | in the station in front of the prison, patrol car in the garage | catch robbers; breakouts are reported with the place |
| Just drive | your car on the road | taxi, parcels, tea: as before, one tap away |

All of it works with one player alone: cameras, search lamps, gates on a clock and a truck are the danger. **No computer guards.** Off switches: `Config.BigPrison`, `Config.SideStart`.

## The place
330 x 222 studs right behind the City Police station (the empty building plot by No.1 Industrial Road), about 7 times the old jail. All numbers: `tools/prison_kit/plan.py` (one plan for the models, the code and the paper test).

| Part | What it is |
|---|---|
| Gatehouse | big gate you see from the main road, drive through it, two gates |
| Cell house | two floors, 31 cells, open hall with galleries, stairs, roof |
| Canteen and kitchen | tables, serving hatch, tea corner, back door to the loading yard |
| Yard | chinlone court, football pitch, washing lines with longyis, one big rain tree |
| Laundry | machines, hanging longyis, the drain's lid in the corner |
| Power room | the fuse box |
| Loading yard | the supply truck |
| Three towers | search lamps walking over the yard and the roof |

## Four ways out
| Way | What you do | Danger | You come out |
|---|---|---|---|
| **Drain** | yard, laundry, lift the iron lid, run through the storm drain | two lamps, a camera, two water gates on a clock | behind the station, on the dirt track |
| **Cable** | up two stairs, over the roof, slide down the power cable over the wall | roof lamp | west side, by the lane |
| **Truck** | canteen, kitchen, hide in the supply truck | cameras, the truck's clock | on the main road |
| **Blackout** | pull the fuses: 13 s dark, every gate opens, run out through the main gate | the clock; everybody else in the prison can use it too | in front of the gate |

Made up by us, in Yangon style. Not a real prison, no real names, badges, uniforms or flags.
