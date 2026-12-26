# Police station, jail and job bases (26 Dec 2026)

Owner, 26 Dec: *"also jail should be like jailbreak's jail, rn our jail is like underground somewhere and people dont even know and cops dont even have a base, all the jobs should have a base, for example if the player is a cop, they will start at a jail police station"*. And about the way out: *"i dont think all robberies should be in 2d"*.

**The rule:** the danger, the choice and the goal work with one player alone. Cameras, a lamp, gates on a clock and a truck do the watching. No computer guards, ever.

![[2026-12-26 Police station - plot plan.jpg]]

## Where it is
- On **No.1 Industrial Road**, on an empty plot between Myanmar Plaza and the tea shop. No building was moved. Not on University Avenue, not near a pagoda, a school or a hospital.
- Made up in Yangon style: cream walls with a blue band, corrugated roofs, a low name stone by the drive. The words are "CITY POLICE" and "မြို့တော်ရဲ". No real station, prison, badge, uniform or flag.
- Its own frame (`JailData.Frame`): X along the road, Y up from the forecourt (world 35.9), Z into the plot.

## The building
| Police side | Jail side |
|---|---|
| Front desk, lockers, back hall | 4 cells with barred windows to the city |
| Garage with 3 patrol cars, 3 more on the forecourt | Yard with wall, wire, tower and a moving lamp |
| Two drives to the road | Truck gate |

## In jail
- 60 s, bail (a tenth of your cash, at most $5,000), or get out yourself. Your cell door opens after a few seconds, so there is always something to do.
- **1 Front door:** two gates on a clock (every 8 s, one after the other), two cameras.
- **2 Roof:** the crates in the yard, two cameras on the cell roof, a jump to the garage roof, a camera there, jump down.
- **3 Truck:** cross the yard past the tower's lamp, hide in the box while its doors are open. It leaves every 30 s and opens again at the road. While the gate is open you can also run out behind it.
- Seen for 0.35 s = back in your cell, the time runs on. **Nobody is ever stuck:** after 60 s you are out in any case.
- Out = 2 stars and your own car in the lay-by in front.

## Police and the other jobs
- Taking a job on JOBS, or the first drive of a visit with it, puts you at its base in its car (`shared/JobBases.lua`). Not in the middle of a job or robbery, not while wanted, not in a new player's first drive.

## What it costs a phone
| Model | Triangles | Parts | Seen from |
|---|---|---|---|
| Station (outside) | 20,456 | 15 | 950 studs |
| Inside, yard things | 12,863 | 15 | 250, yard 300 studs |
| Moving pieces | 2,386 | 11 | 460 studs, made on the phone, nothing over the network |

Plus 125 plain boxes for walls to stand on and bump into. `model_gate.py` PASS on all three, flicker 0.

## Files
- Models: `tools/jail_kit/` (rebuild `sh tools/jail_kit/b.sh`, Roblox ids in `ids.json`), placing `StationPlace.luau`, plan `plan_picture.py`.
- Code: `shared/JailData` (all numbers), `server/Jail` (the judge), `client/JailClient` (moving pieces, card, signs), `shared/JobBases`.
- Off switch: `JailData.On`.
