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

- **Tested on paper** (`python tools/jail_kit/ways_out.py`, a walking player against the real clocks and lights, 24 starting moments each):

| Way | Shortest walk | Somebody who just runs | Somebody careful |
|---|---|---|---|
| Front door | 7.8 s | out after 13 s, seen 0.5 times | 16 s, 0.5 times |
| Roof | 12.3 s | 26 s, 1.4 times | 25 s, 0.9 times |
| Truck | 8.9 s | 18 s, 0.6 times | 16 s, 0.4 times |

First numbers were lopsided (roof 2.7 times, truck 0.2 times): the tower's lamp is now bigger and faster, the two roof cameras narrower and slower. (27 Dec: the lamp's path stays off the shade roof and out of the walls; the numbers here are the new ones.)
- Sounds: the cell's lock, the gates' locks (you hear when one opens), the truck's engine and doors, a beep while a light is on you, caught, out.

## Police and the other jobs
- Taking a job on JOBS, or the first drive of a visit with it, puts you at its base in its car (`shared/JobBases.lua`): police in the garage, taxi under the taxi roof, delivery at the depot, tea shop at the kerb by the tea shop. Not in the middle of a job or robbery, not while wanted, not in a new player's first drive.

- **Taxi rank and parcel depot** stand beside the station, on the little lane that was already there: a roof for four taxis with a small office, bench and water pots; a loading platform with three open bays full of parcels. The depot is also a third place to pick up parcels. All three on one road: a player who changes job finds the next base next door.
- On the big map: City Police (shield), Taxi Rank (car), Parcel Depot. On the small map the shield.

## What it costs a phone
| Model | Triangles | Parts | Seen from |
|---|---|---|---|
| Station (outside) | 20,456 | 15 | 950 studs |
| Inside, yard things | 12,863 | 15 | 250, yard 300 studs |
| Taxi rank and depot | 6,772 | 8 | 800, small things 260 studs |
| Moving pieces | 2,386 | 11 | 460 studs, made on the phone, nothing over the network |

Plus 125 plain boxes for walls to stand on and bump into. `model_gate.py` PASS on all four, flicker 0.

## Files
- Models: `tools/jail_kit/` (rebuild `sh tools/jail_kit/b.sh`, Roblox ids in `ids.json`), placing `StationPlace.luau` and `JobYardPlace.luau`, plan `plan_picture.py`, walking test in a Play `play_test.luau`.
- Code: `shared/JailData` (all numbers), `server/Jail` (the judge), `client/JailClient` (moving pieces, card, signs), `shared/JobBases`.
- Off switch: `JailData.On`.

## Placing it (27 Dec)
- The plot was an OSM building site with a blue fence around it (`YangonRoadsideData`, `Sites`): that one ring is out, in the data and in its generator, or the fence ran through the taxi rank.
- 17 wild trees stood on the plot: 5 moved to the lawns, 12 are gone (`TreesPlace.luau`; they live in the kit's data, not in the map).
- **Lesson: grass that comes up through a floor from far away.** Roblox draws distant ground more coarsely. The ground under both plots is now 12 studs lower. Right after such a change Studio shows wrong hills for some seconds: wait, then judge.
- **Lesson: the screen stayed black for 10 s after the first arrest.** The room only comes in when the camera is near, and the camera still stood at the street, waiting for the room. First the camera goes to the cell, then it waits.

## Played (27 Dec, alone, phone size, saved as version 3014)
![[2026-12-27 Police station - in the game, day and night.jpg]]

| What | Result |
|---|---|
| Arrest | in the cell 2 s after it (7 s the very first time, while the place loads) |
| Front door | out after 24 s, seen once on the way |
| Roof | out after 31 s, seen once |
| Truck | out after 32 s |
| Bail | $2,000 of $20,000 taken, out at once |
| Waiting | out after 60 s in your own car |
| Police, also when you join the game with that job | patrol car in the garage |
| Taxi, delivery, tea shop | at their base in the right car |

**Faults only the playing showed, all repaired:**
- The camera went out through the cell's wall: the game's camera only stops at walls it can see, ours are unseen boxes behind drawn walls. `JailClient.keepIn` holds it inside. **The same can happen in every inside we build this way.**
- The lamp caught people who already sat in the truck's box. Now the box is safe, as the note above always said.
- **A strip in front of the taxi rank and the depot was drawn but not solid: a car dropped 3 studs.** Pictures don't show it. Measure with rays that ask for solid things (`RespectCanCollide`) from the parking bay to the road.
- Officers no longer see the cameras' red light: it is for the one who has to stay out of it.
- The lawn was a brighter green than the ground next to it.
- Trap in testing: Studio's picture tool leaves the camera standing still. Set `CameraType` back to Custom after each picture, or it looks like a fault of the game.

One-button check SHORT: 13 of 13 PASS. Cloud check of 3014: GOOD.

## Judged by somebody who did not build it, and repaired (27 Dec, saved as version 3025)
![[2026-12-27 Police station - after the judge.jpg]]
(In the taxi picture the window still glows by day; that was corrected afterwards.)

| What the judge saw | Repaired |
|---|---|
| From the road it says police station, nothing says jail | A board "CITY JAIL / အချုပ်ခန်း" on the yard wall beside the gate, with a lamp; the tree in front of the gate is gone |
| The search lamp looks fake: hard sides, does not reach its circle, shines on through the shelter's roof | Own soft light picture (`ray_art.py`), as wide as the circle; the path stays in the open yard |
| The windows are empty cream squares | The glass sat behind the wall's solid box. The frame now stands on the wall; some windows glow at night only (tag `LampGlow`) |
| The taxi rank is empty | Two waiting taxis and three drivers from the city's own street life (`rank_life.py`), nothing new to load |

Played after it, no errors: taxi job starts at the rank; from the bay over the lane to the main road without a step; arrest, cell in 4 s; weak-phone setting at the station by night (boards readable, windows lit). SHORT 13 of 13. The robbery row passed in the FULL check of 3016.

- **Lesson: a thing can be right in the Blender picture and missing in the game**, because the game adds the solid boxes. Look at every part once in the game, close by.
- **Lesson: a Beam lays the picture's height along its length.** A light ray needs its soft sides left and right in the picture, not top and bottom.
- Neon is far brighter than the colour you give it: judge it by day and by night.
- The depot's pick-up ring starts a delivery when any car stands still in it for a second, also a taxi. Same rule as the other pick-up points.
- Not tested: two real players at once (two arrests, two officers), a real phone.
- **Second judge (27 Dec):** jail sign, windows and taxi rank repaired; search lamp only partly: the circle had a knife-sharp edge and the beam faded before it. On disk since then: one soft round picture (the street lamps' own) instead of two layers, and a beam that is still there where it meets the ground. In the game since version 3042, looked at by night from two sides:

![[2026-12-27 Police station - search lamp.jpg]]
- **Third judge (3042):** circle repaired; the beam's end showed as a faint dark triangle on the ground, because it was not quite see-through at its very end. Repaired in version 3049 (right picture above): it fades out fully. Lesson: a Beam must end at transparency 1, or its cut edge shows. The bench has no lamp shadow on purpose (cheap phones).
