# High FPS, same look (26 Dec 2026)

Owner: "the game is so laggy rn. we need to make it so that the players can get the same quality and same experience while getting HIGH fps because most of the people play on low end devices."

Rule kept: no car was touched, nothing you can see near you was removed.

## What makes it feel laggy
It's not the average, it's the **hitches while driving**. Measured in Studio on this PC, start street, 22:00, camera at 100 mph for 18 seconds:

| | average | half under | 1 in 20 over | 1 in 100 over | worst | frames over 45 ms |
|---|---|---|---|---|---|---|
| Phone mode, before | 19.2 ms | 17.7 | 30.5 | 41.1 | 75 | 8 |
| Normal, before | 23.7 ms | 22.7 | 37.1 | 45.7 | 70 | 9 |
| Phone mode, after | AFTER_PHONE |
| Normal, after | AFTER_NORMAL |

In many of the slow frames 126 to 273 of our own things appeared at once: parked cars and people, put out in one go every time you drove into a new piece of street.

## What changed
| Change | Where |
|---|---|
| Parked cars come out one or two a frame, not six at a time | `client/YangonStreetLife.lua` (`carTick`) |
| People come one a frame, not all at once | same file (`pedFill`) |
| People behind you, or far away on a phone, move their legs less often | same file |
| Traffic cars that did not move are not moved again; cars behind you 30 times a second | `client/Traffic.lua` |
| The way a VIP ride is planned is worked out in small slices, not in one long frame | `shared/ChauffeurRoute.lua` |
| Window frames only on buildings within 450 studs (further away nobody can see them) | `client/YangonKitStream.client.lua`, `shared/YangonKitData.lua` |

## Tried and dropped (measured, not worth it)
- Hiding small far parts: 2 to 3% fewer draws. Too little for a new script.
- Sun standing still, 4 times a second or every frame: no difference on this PC.
- The ground under the roads: the biggest single item (783 of about 1,600 draws in phone mode), but cutting it or changing what lies under the roads gave nothing in November. Only the streaming distance changes it, and a shorter one shows the end of the city.

## Where the time goes (phone mode, per second of play)
Scripts 98.5 ms: traffic 33.5, moving parts 27, street people and parked cars 21.5, lights 8.8, window tilt 6.0 (only while a window is open), traffic sounds 3.6, roadside 3.5, lamp pools 2.4.
Draws: ground 783, solid things 644, screens 142, see-through 26, decals 6, clouds 5. No shadows in phone mode.

## Measure again
Lag test in the check kit: in a Play, Server: `require(LoadAsset(75536435379607).…WhatIf).server()`, Client: `require(ReplicatedStorage._WhatIf).go / .drive / .hiccup / .stay`. How: `Games/CityLegends/tools/perf/what_if.luau`, top of the file. Compare only fresh Plays: people are built once and then reused.

**A real phone was not tested.** This PC tells which version is faster, not how many FPS an iPhone 9 gets.
