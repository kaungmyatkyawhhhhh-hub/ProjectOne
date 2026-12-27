# High FPS, same look (26 Dec 2026)

Owner: "the game is so laggy rn. we need to make it so that the players can get the same quality and same experience while getting HIGH fps because most of the people play on low end devices."

Rule kept: no car was touched, nothing you can see near you was removed.

## What makes it feel laggy
It's not the average, it's the **hitches while driving**. Measured in Studio on this PC, start street, 22:00, camera at 100 mph for 18 seconds:

| | average | half under | 1 in 20 over | 1 in 100 over | worst | frames over 45 ms |
|---|---|---|---|---|---|---|
| Phone mode, before | 19.2 ms | 17.7 | 30.5 | 41.1 | 75 | 8 |
| Normal, before | 23.7 ms | 22.7 | 37.1 | 45.7 | 70 | 9 |
| Phone mode, after | 17.8 ms | 16.7 | 27.4 | 39.9 | 191 (first second) | 8 |
| Phone mode, after, with the new palms | 17.7 ms | 16.5 | 28.5 | 41.2 | 61 | 8 |
| Normal, after (second drive in one Play, so a little too good) | 20.7 ms | 20.4 | 31.0 | 39.3 | 63 | 3 |

**Read it honestly:** the average is better, the short freezes are not. They are pieces of the map arriving while you drive (`Yangon1to1`, 80 to 170 at once), not the parked cars. Found after that run: the fan palms by the lake at the start had a trunk of 48 pieces each. Now 18 (every third one, half as tall again, 8% wider): 57 palms, 1,710 pieces fewer, same look close up and from the road (kit piece `StreetPropKit.FanPalm` too, attribute `Trunk17`). In the next drive the worst frame was 61 ms (75 before all changes); the number of slow frames is the same.

**The inside of the rewards hall froze the screen.** 3,500 studs up the start street 2,312 pieces came in one frame, 83 ms. It was our own script: `WorldFx` hides a hall's inside (tag `LOD`, `lodGroup`) when you are far and put it back in one go at 700 studs. A group of more than 200 pieces now comes back 120 a frame. Tested: away and back twice, also away again while it was still filling: always 2,311 pieces, worst frame 35 and 48 ms. This holds for every hall, lobby and shop with that tag.

Still open: pieces of the map itself (`Yangon1to1`, 50 to 220 in one frame) while driving fast. That is the engine's streaming; fewer pieces along the start road is the only cure. Part of the slow frames in Studio is Studio itself (`NullTool::onMouseHover`, 10 ms): a phone does not have that.

In many of the slow frames 126 to 273 of our own things appeared at once: parked cars and people, put out in one go every time you drove into a new piece of street.

## What changed
| Change | Where |
|---|---|
| Parked cars come out one or two a frame, not six at a time | `client/YangonStreetLife.lua` (`carTick`) |
| People come one a frame, not all at once | same file (`pedFill`) |
| People behind you, or far away on a phone, move their legs less often | same file |
| Traffic cars that did not move are not moved again; cars behind you 30 times a second | `client/Traffic.lua` |
| The way a VIP ride is planned is worked out in small slices, not in one long frame | `shared/ChauffeurRoute.lua` |
| Flat pieces are no longer asked "are you a roof?" in phone mode (no shadows there); it was up to 90 rays in one frame. Normal mode: 8 a frame, was 30 | `client/ShadowTrim.lua` |
| Big insides come back 120 pieces a frame | `client/WorldFx.lua` (`show`, `bringIn`) |
| Window frames only on buildings within 450 studs (further away nobody can see them) | `client/YangonKitStream.client.lua`, `shared/YangonKitData.lua` |

## Evening of 26 Dec
- The palms at the start: trunk now one mesh (was 48, then 18 pieces). Lakeside 1,647 to 324 parts.
- After the new roads and bridges ([[2026-12-26 Roads and bridges rebuilt]], table there): draws about the same, fewer triangles.
- Drive again, phone mode, PC nearly out of memory: average 17.8 ms, half under 16.8, 1 in 20 over 28.3, 1 in 100 over 43.4, worst 113, 16 slow frames. Same average as before, freezes not better.
- **Insides come back in smaller bits** (`WorldFx.lua`): groups of 60 to 200 pieces wait in line too, and a folder with more than 120 pieces is taken apart. At most about 200 pieces in a frame (was 341 for the garage's inside). Tested near, away, back, and away again halfway: always all 2,311 and 341 pieces. Drive after it: average 17.9 ms, 1 in 100 over 44.3, worst 79, 13 slow frames.
- What still arrives in the slow frames: near houses of the kit (`YgnKitNear`), `Yangon1to1`, and the rewards hall, 380 to 430 pieces at once 17 s up the start street. That last one is not our script: Roblox sends the hall's inside (2,312 pieces) to every player within 2,000 studs, and our script hides it until 700. The Novotel suites (2,931 pieces, 2,246 of them one piano) do the same.
- **Next lag job (done 27 Dec, below):** keep those insides out of the map on the server and put them in when a player comes within about 900 studs, 120 pieces a frame. Saves the freeze and memory on every phone that only drives past.

## 27 Dec: rooms wait on the server, one bench for 330 pieces (version 3010, saved, not published)
| What | Before | Now |
|---|---|---|
| Insides of the rewards hall, 4 Novotel suites, the penthouses, 3 tower lobbies, the workshop | 9,006 things, sent to everybody within 2,000 studs | wait on the server (`server/RoomsNear.lua`); 6,713 things stay away until somebody is near |
| The street bench (103 in the city and the kit piece) | 330 pieces each, 326 of them bits of iron and bolts | 7 each (`tools/street/bench_mesh.py`, `tools/yangon/Bench26.luau`), 98.8% the same outline |
| The grand piano (`VenueKit.SuitePiano` and the one in the Sedona lobby) | 2,245 things, only 68 of them real parts, 2,136 empty Models | the empty ones are out, the 68 parts are the same. No new mesh was needed |
| The whole map in the workspace | 614,177 things | 569,963 |
| What a phone holds at the start street, after the menu | 35,376 things, 20,700 parts | 29,898 things, 18,649 parts |

**How the rooms work:** a room is complete when a player is within its show distance x 1.15 + 400 studs (the hall: about 1,200; a phone shows it at about 600), 40 pieces a frame, and goes out 20 s after the last player left. Lift, fast travel, home and getting out of the car fill the room first, at once (`RoomsNear.ready`). Not in it: the Gems Museum and the bank (robberies). With several players a room stays in while one of them is near; it is never worse than before. New inside: `kit.lodGroup`, then its name in `ROOMS`.

**Tested:** all 17 rooms visited twice on the server: every time the full number of pieces, every time empty again after 20 s. Hall, suite, bench and the street before the hall: pictures before and after at the same spot, the same. One-button check SHORT 13 of 13 (the run before it 12 of 13: two goals were paid between leaving and joining, not seen again).

**Measured in a restarted Studio (27 Dec, 04:37 to 04:47, version 3016, phone mode, fresh Plays, order before, after, after, before):**
| | Before (every room in) | With RoomsNear |
|---|---|---|
| Slow frames (over 40 ms), 0-18 s / 18-36 s | 16 / 18 and 14 / 18 | 14 / 17 and 15 / 15 |
| Worst frame | 71 and 60 ms | 98 and 81 ms |
| Average | 17.9 to 18.2 ms | 17.8 to 18.8 ms |
| Things at the start street | 30,882 and 31,866 | 30,749 and 31,000 |

**RoomsNear does not make the freezes shorter.** The goal (half the slow frames, worst under 60 ms) is not reached. By the rule "a number that does not move goes out again" it is switched off on disk since 27 Dec (`RoomsNear.start()` out of `Main.server.lua`); 3016 still has it, it does no harm there. The benches and the piano brought the start street from 35,376 to about 31,000 things and stay. A Studio of 30 GB on a PC of 32 GB measures nothing (78 ms a frame): standing still must be 17 to 20 ms, `tools/perf/arrivals.luau` says it first.

**On foot (3016):** all lifts of the three towers and the hotel, home from far away, the rewards hall and the workshop: every room complete, not later than with every room always in, nobody fell, no script errors (`tools/perf/rooms_on_foot.luau`).

**Seen on the way, old, not looked into:** grass covers the lobby floor by the lift in the Lotte and Kan Thar Yar towers; in the hotel penthouse and after the trip home the black screen goes 0.1 to 0.5 s before the last pieces are there.

**What arrives on 4,600 studs up the start street** (5,143 pieces of the map): 2,198 invisible road boxes (`Roads.Collide`, 192,941 in the whole map), about 2,100 house shells, the convention centre 160. The road boxes were looked at next: not the cause, see below.

**Lessons:**
- Count the things in a bought prop before it is placed 100 times: `#model:GetDescendants()` against its parts. Empty Models are sent to every player at join, however far away.
- A mesh uploaded as .glb comes in turned half a turn. Compare with a picture of the old one from the same spot.
- A copy keeps its pieces in another order after saving: recognise a prop by its box, not by its first piece.

## 27 Dec, later: the road boxes and house shells are not the freezes (version 3029, 05:46 to 06:07)
The idea was to join the invisible road boxes (`Roads.Collide`) into fewer, longer ones. First worked out on paper, then measured what it could give back at most: the group taken out of a running Play, then the same drive (nothing saved, Edit untouched).

| Same drive, fresh Plays, phone mode | Gaps over 40 ms | Worst | Average |
|---|---|---|---|
| Normal, first and second drive | 51 and 39 | 82 and 182 ms | 19.2 and 19.4 ms |
| One big box for every 256 studs of road (607 instead of thousands) | 39 | 197 ms | 19.1 ms |
| No house shells at all | 42 | 83 ms | 19.3 ms |
| New living map and look off | 57 | one freeze of 10 seconds | 27.9 ms (with that freeze) |

- **Taking them out gives nothing back**, so joining them is not built. Every changed drive was done once, the normal one twice; all lie as far apart as the two normal ones.
- On paper: of the 266 boxes on the first 1,500 studs, 27 to 62 can go without a step over 0.05 studs (10 to 23%). A phone holds 2,442 of about 30,000 things there as road boxes, so that is 1 to 2%.
- The road boxes and shells stand in nearly every slow frame because they stand in nearly every frame. **"It arrived in the slow frame" is no proof that it made the frame slow.** Take the group out first (one line, top of `tools/perf/arrivals.luau`), then decide.
- Taking the road boxes out whole is a wrong test: `YangonMedians` asks them where the road is and then plants hedges everywhere (124,000 extra things). Put big boxes in their place.
- The late picture is real: measured at the drawing itself 29 gaps over 40 ms, at the Heartbeat 39.
- **What it is instead is not proven.** One recording shows, in the slow part, 55 ms of taking in what the server sends (`Replicator ProcessPackets`), 50 ms of unpacking meshes (`Async_Mesh`) and 40 to 51 ms of drawing. But that is one recording of one freeze, the recorder itself made that drive slower, and all the others missed the slow frame.
- **Studio measures unevenly:** 39 to 57 slow frames for the same drive now, 32 to 34 at 04:40 on version 3016. Smaller differences than that say nothing here. A freeze of about 190 ms came once in three drives, each time at another place. Looked at afterwards (06:08): nothing else heavy was running on the PC. Better place to measure: the real Roblox app or a real phone, where the server and the editor do not share one program with the game.

## Tried and dropped (measured, not worth it)
- Joining the invisible boxes of Myanmar Plaza: 3,357 to 3,060 at best.
- Hiding small far parts: 2 to 3% fewer draws. Too little for a new script.
- Sun standing still, 4 times a second or every frame: no difference on this PC.
- The ground under the roads: the biggest single item (783 of about 1,600 draws in phone mode), but cutting it or changing what lies under the roads gave nothing in November. Only the streaming distance changes it, and a shorter one shows the end of the city.

## Where the time goes (phone mode, per second of play)
Scripts 98.5 ms: traffic 33.5, moving parts 27, street people and parked cars 21.5, lights 8.8, window tilt 6.0 (only while a window is open), traffic sounds 3.6, roadside 3.5, lamp pools 2.4.
Draws: ground 783, solid things 644, screens 142, see-through 26, decals 6, clouds 5. No shadows in phone mode.

## Measure again
Lag test in the check kit: in a Play, Server: `require(LoadAsset(75536435379607).…WhatIf).server()`, Client: `require(ReplicatedStorage._WhatIf).go / .drive / .hiccup / .stay`. How: `Games/CityLegends/tools/perf/what_if.luau`, top of the file. Compare only fresh Plays: people are built once and then reused.

## Measure on real phones (built 27 Dec, tested in Studio, counts from the next publish on)
Owner: "Yes, prepare it" (measure the freezes in the real Roblox app). Nobody has to do anything special: **every player's own phone counts** (`client/FreezeCount`, a small script of its own) and the server puts it into Roblox's statistics (`server/Track`, event **Freezes**).
- A freeze = a tenth of a second or more without a new picture, only while driving over 60 studs a second. First report after 1 minute of fast driving, then every 3 minutes, 6 a visit at most.
- **Where to read it:** create.roblox.com > Myanmar City > Analytics > Explore > custom event `Freezes`, show the average of the value = freezes a minute. Split it by operating system (iPhone, Android, Windows), by field 1 (version), field 2 (pictures a second) or field 3.
- **Field 3 says where to look:** "When the map arrives" = freezes come more than twice as often with new map pieces as without: send less of the map, or slower. "Not with the map" = look at scripts and drawing. "No freezes" = leave it.
- **When to act (a guess until there are numbers):** under 1 a minute on phones: stop working on freezes, take the next problem. Over 3 a minute: that is the next job.
- **Read one phone at once:** drive fast for a minute, type `/console` in the chat (F9 on a PC), look for the line that begins with `[Freezes]`, take a screenshot.
- Tested in a Play (27 Dec, 09:46): one minute of fast driving, 5 freezes reported, 5 counted by a second counter beside it, 3 of them made on purpose. Wrong reports are thrown away, a seventh in one visit too. Not tested: a real phone, and that the line arrives in the dashboard (Studio sends nothing).
- Off switch: `FREEZE_COUNT = false` at the top of the script.

**How many FPS an iPhone 9 gets is still not known.** This PC only tells which version is faster.
