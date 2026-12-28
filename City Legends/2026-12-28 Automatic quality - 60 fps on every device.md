---
tags: [city-legends, performance, settings]
created: 2026-12-28
---
# Automatic quality: 60 fps on every device

**Status: first part written and tested offline (28 Dec). Not in Studio, not live. Then: make LOW lighter, and the hard test.**

## The owner's words
"Most players will be playing on low end devices with like 2gb of ram free and most will be on mobile too so their devices cant handle much and they want to play on 60 fps. We need to maintain the highest quality that doesnt disturb or bother the players while having 60+ fps. For my pc, its good and i have 100 fps on the highest quality and i wanna keep playing on the HIGHEST quality, but as default, people should have 60+ fps even on low end devices because most people will be on that and fps matters more than quality to them. and people with average device should have average quality as a default (only if they get 60 fps). and people with high end pc should have the HIGHEST quality if they still maintain 60+ fps"

## What that means
| Device | Default | Rule |
|---|---|---|
| Weak phone, about 2 GB free | low | 60 fps comes before quality |
| Average | average | only while it holds 60 fps, else down |
| Strong PC | HIGHEST | only while it holds 60 fps, else down |

- What a player picks by hand always wins (the owner keeps HIGHEST).
- Cars are never simplified (standing rule). Memory counts as much as fps: a phone with too little memory closes the game.
- Real proof needs a real cheap phone. Studio's phone view does not show a phone's speed.

## The order after the cars (owner, 28 Dec, same evening)
1. **Guns:** "Guns should be realistic and super high quality and identical to where if i post on social media, they wont know if its a game, the sounds too. Also for sounds, do not replace handpicked sounds. Also if a sound is from real life, then find the real life audio, then get it into the game because ai-produced-audio is inaccurate and bad quality. MEGA SWARM"
2. **60 fps** (above).
3. **Hard test:** "after everything, guns, fps optimization, do the ultimate fps test checker on a 2gb free ram simulation in roblox studio"
4. **Trailer, with the best rendering:** "after having good optimization fixed, do the trailer with the Upgrade the entire rendering pipeline to AAA standards" (image lighting, real materials, contact shadows, depth in the air, reflections, tone mapping, subtle bloom, anti-aliasing, motion blur; same on everything; keep gameplay and speed).

## Part 1, written 28 Dec: AUTO
- **One row in Settings:** Quality: AUTO / LOW / MEDIUM / HIGH / ULTRA. The old row "Performance" is gone (LOW is the low-end mode).
- **AUTO** measures every 5 s: fps, memory, how long the graphics chip works per frame. Under 57 fps for 10 s = one step down, under 45 after 5 s, under 30 two steps. 20 s of 60 with room to spare = one step up, only while standing or slow. A step up that did not hold is left alone for 5 minutes, the second time for the whole visit.
- A phone starts on LOW (loading is when memory runs out) and may climb to HIGH. A PC starts on HIGH and may climb to ULTRA.
- **A level picked by hand stays.** An old phone save with a Graphics choice does not count (low-end mode never obeyed it), or weak phones would suddenly start on High.
- Before: a step down only under 28 fps, and a strong PC never went to ULTRA by itself.
- Files: `shared/AutoQuality.lua` (decides), `client/LowEnd.lua` (measures), `MainMenu`, `WorldFx`, `Main.client` (traffic follows a step down). Test: `python tools/perf/auto_quality_test.py`: 10 made-up devices, half an hour each, PASS.

## Honest: what is still open
- The devices in the test are made up. A **very weak phone that needs 24 ms on LOW stays at 40 fps**: AUTO can't fix that, LOW itself must cost less. That is part 2.
- "2 GB free": corrected the same day. The owner pointed at Studio's Performance Simulator (RAM and Background), and it works: Part 3.

**First Play (28 Dec):** it judged the PC during a loading freeze (0 fps) and went to Low. Now frames over half a second don't count, and a window that was mostly frozen is measured again. Still to test: a PC that isn't busy must climb back to the highest level.

## Part 2, 28 Dec, saved in 3215: LOW costs less, one step below LOW, the hard test
**What LOW does less of (looks the same; the cars themselves are untouched):**
- Traffic further than 130 studs thinks every 3rd frame and slides in between. Traffic sounds 20 times a second.
- Map pieces and roadside things are built in smaller bites while driving (1.8 and 3 ms a frame instead of 2x and 9).
- The VIP ride's road map was worked out in one go for every player (160 ms of every second for ten seconds). Now a trickle in LOW; fast only when somebody waits for a ride.
- Penthouse, goals, challenges, street lamps: looked things up every frame, now twice a second, 20 times a second or once.

**One step below LOW, only AUTO goes there:** 8 traffic cars instead of 14 and fewer people, nothing else. It needs two bad looks (10 s), so one busy moment sends nobody away. When the device has room again, AUTO climbs and the cars come back one a second.

**Proof that AUTO works, in a real Play** (22 ms of every frame burnt on purpose = a slow device): 34 fps, Ultra > High > Medium > Low > fewer cars, in under 30 s. Load away: 60 fps, back to High in about 75 s with 36 cars. The test with made-up devices (now 11): PASS.

**The hard test (phone graphics, LOW, this PC):**
| What | Measured | Limit for a weak phone |
|---|---|---|
| Draw calls, night | Start 776, Myanmar Plaza 583, Sule 463, Flyover 482 | about 600: **Start is over** |
| Triangles | 0.70M, 0.98M, 0.58M, 0.32M | about 0.8M: **Myanmar Plaza is over** |
| Our scripts while driving | 163 before (plus 160 for the VIP map), 129 now, ms of every second | 2.2 ms a frame here; x5 for a cheap phone (a guess) = about 11 of the 16.7 ms: **tight** |
| 100 mph down the main street, 6 times 34 s | 59 to 60 fps average, 17 to 24 frames over 33 ms per run, worst 56 to 72 ms | new map pieces arrive in nearly all of the slow frames |
| Memory after each of the 6 runs | 142,000 things every time, nothing grows | no leak seen |

**Honest:** this is NOT a real 2 GB phone. Studio can't slow the graphics chip. It can limit how much of the city stays loaded (Part 3), but not the memory of pictures, scripts and sounds, and its own memory (14 GB) is in the total, so the real number is **not known**. Two things will tell: 5 minutes on a real cheap phone, and the new statistic below.

**New statistic "Memory"** (Creator Dashboard, custom events, after the next publish): every real device reports the memory the game uses, its quality level and its fps, after 1 minute of fast driving and then every 3. Same place as "Freezes". On one phone: `/console`, lines with [Freezes].

**Looked at and left:** sofas in halls have 113 pictures each, but insides made no difference to freezes when measured on 27 Dec.
**Next if real phones are too slow:** draw calls at the Start, triangles at Myanmar Plaza.

## Part 3, 28 Dec: the drive on a 2 GB phone (Studio's Performance Simulator)
Owner: "U can change the ram & background in the new roblox studio simulator". Device Samsung Galaxy A06, graphics 3, LOW by itself.

**How much city stays round a player driving 100 mph** (studs; 3 studs = 1 m; 40 s each, some still growing):
| Phone memory | Background High | Mid | Low |
|---|---|---|---|
| 2 GB | 64 to 128 | 512 | 1,216 |
| 3 GB | 64 | 1,216 to 1,408 | 1,984 |
| 4 GB | 640 | 1,728 | not measured |
| 6 GB | not measured | not measured | 2,048 (all we ask for) |

**A real car at 122 mph (170 studs a second), 25 s, is there ground ahead of it?**
| Setting | 60 to 120 studs | 200 | 300 | 450 | Frame time | Frames over 33 ms | Worst |
|---|---|---|---|---|---|---|---|
| 2 GB, High, first run | always | missing 1 of 95 | 3 of 95 | 91 of 95 | 20.6 ms | 233 | 102 ms |
| 2 GB, High, second run | always | always | 2 of 96 | 13 of 96 | 18.5 ms | 216 | 93 ms |
| 2 GB, Low | always | always | always | always | 17.6 ms | 48 | 97 ms |

- **Even the worst phone never drives into emptiness:** the two loading points ahead of the car (`StreamAhead`) bring the road in time. Side by side the pictures look nearly the same. Nothing in the map loading was changed.
- **But it is not 60 fps there:** about 49 to 54 on this strong PC, because pieces come and go all the time. "2 GB free" is more like a 4 GB phone: that row is fine.
- What the simulator counts: only the pieces of the map. Taking away the stored car models, or filling 700 MB with script memory, changed nothing. A real phone counts everything.
- Our distant buildings could use Roblox's new SLIM (it draws a stand-in for what is not loaded). Not done: it wants few, big groups, and we have thousands of small ones.

**How to do it again (Edit, works while a Play runs):**
`svc = game:GetService("StudioDeviceSimulatorService")`, `svc:SetDeviceAsync("samsung_galaxy_a06")`, then `svc:SetSimulatorControlAsync("Performance", key, value)` with `memory-mode` Manual, `memory-tier` "2 GB", `memory-load` Low / Mid / High, `graphics-play-quality` "3". Kept radius on the client: `Stats` > `Received Stream Data` > `GCDistance` x 64.
**Put it back after:** load Low, mode "Not simulated", both graphics keys "21", `svc:StopSimulationAsync()`. The settings survive a restart.
**Trap:** `_G.testOn` switches on our own fake phone frame (`PreviewPhone`); with a simulated phone set it to nil, or the bottom buttons look cut off.

## Skies, 28 Dec
- Day, evening and night have new pictures: soft cloud edges instead of speckles.
- Found on the way: one side of the sky that fails to download (Roblox answered 502 once) left the player with Roblox's own blue sky for the whole visit. `DayCycle` asks again now, up to six times.
- Old pictures for going back: Day Bk 88624004901576, Ft 101598383586082, Lf 134439603999894, Rt 107339416542706, Up 76194401959352. Sunset Bk 121267689853318, Ft 104538661903277, Lf 115237786089796, Rt 115654801287259, Up 83153985371024. Night Bk 82263925119903, Ft 112537624790364, Lf 86458368535499, Rt 75156087238689, Up 112622323925460.
- The night sky still looks black in the game, whatever is painted. Real Yangon nights are black too, so it stays.
