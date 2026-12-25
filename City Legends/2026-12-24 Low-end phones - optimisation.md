# 2026-12-24 Low-end phones: optimisation

Owner (24 Dec): "we also need to EXTRA OPTIMIZE the game since most of the target audiences are gonna be on low end phones like iphone 9 and samsung a51".

- Target: Samsung A51 (4 GB, Mali-G72 MP3) and an iPhone 8 / SE class phone (2-3 GB).
- Such a phone fails in two ways: it runs out of memory (the app closes), or it runs slowly. Memory came first.
- **No number here is from a real phone.** Studio can't show one. The steps for reading it on your phone are at the end.

## How it was measured
- Studio Play on this PC, on the test save. The camera and streaming spot are fixed at three places:

| Spot | Point p | Direction d |
|---|---|---|
| P1, Kabar Aye by Myanmar Plaza | (34623.1, 40.9, 27512.6) | (0.133, 0.011, -0.991) |
| Sule, Sule Pagoda Road | (36091.6, 33.3, 43529.4) | (0.03, 0, -1) |
| Flyover, May Ni Gone | (29168.8, 73.6, 35511.2) | (0.272, 0.039, 0.962) |

- Camera: `CFrame.lookAt(p - d*22 + (0,9,0), p + d*40 + (0,3,0))`, FOV 70, held through the camera's `CFrame` changed signal (the menu moves it otherwise).
- On the Server, move the part in `workspace.StreamFocus` to the spot and wait 45 s.
- Day and night: workspace attribute `PreviewHour` 12 or 22. Low-end on or off: player attribute `TestLowEnd`.
- Old areas unload slowly, so always go in the same order: P1, Sule, flyover.

**Numbers to trust:** the client's own part, light and instance counts, its script memory, draw calls and triangles.
**Only for comparing:** frame rates and frame times (a strong PC), and Studio's memory tags (server, client and editor in one process).

## Status (25 Dec): everything below is in the place and saved (version 2800)

| What | Before | Now (low-end mode) |
|---|---|---|
| Map loading distance | 4,096 studs | 2,048 studs (PCs on High keep the long view) |
| Parts at Kabar Aye / Sule / May Ni Gone flyover | 50,108 / 57,848 / 67,905 | 23,518 / 32,127 / 28,904 |
| Draw calls, same places | 2,388 / 2,319 / 1,083 | 1,200 / 1,291 / 976 |
| Triangles, same places | 3.02M / 1.42M / 1.03M | 2.01M / 1.00M / 0.57M |
| Shadow triangles for a player with a saved look | 0.7 to 0.8M | 0 |
| Street lamps within 400 studs at Sule | 2 | 29 |

Measured by day at 12:00, screens hidden (the lamps: at night). Not measured on a real phone.

## The map loads 2,048 studs, not 4,096 (25 Dec)
- The owner chose 4,096 on 27 Nov ("Use 4096"), with 2,048 as the measured fallback "if phones suffer". On 24 Dec phones came first ("EXTRA OPTIMIZE ... low end phones"), so the fallback is on.
- **The picture is the same:** the haze hides what stands further off. ![[Map loading 4096 and 2048.jpg]]
- **A PC on Render distance High, Ultra or Max keeps the long view:** six more loading points stand in a ring round the player (`server/StreamAhead.lua`). At the plaza 42,086 parts are loaded with it, 27,914 without. A phone, or any device in low-end mode, never gets the ring.
- **Trap 1:** changing `Workspace.StreamingTargetRadius` while Play runs does nothing. Set it in Edit, then start a new Play.
- **Trap 2:** a game script may not even READ `StreamingTargetRadius` ("lacking capability"). That error stopped the whole look-ahead loop in versions 2786 and 2788. The number is a constant in `StreamAhead.lua` now: change both together.

## Phones had no street lamps, poles or bus stops (found and fixed 25 Dec)
- **Cause:** a block of roadside things waited until all building tiles round it were built, up to about 550 studs away. In low-end mode tiles further than 500 studs (350 for the street layer) are never built, so the block waited for ever. Medium had it partly.
- **Fix (`YangonRoadside.lua`):** a tile that is out of reach is not waited for, except the block's own tile.
- **Checked:** 156 lamp posts in three places against every building part: none stands in anything. Cost at Sule: 1,681 draw calls before, 1,718 after.
- **Junctions with traffic lights** (255) have no lamps, so their middle was black. Each has one soft light picture now (`LampPools.lua`).
- **Lesson: a thing that waits for another thing must know if that other thing will ever come.** Test every "wait until ready" on the lowest setting.

![[Phones at night - before and now.jpg]]

## Low-end mode came back with shadows on (found and fixed 25 Dec)
- **Cause:** changing any one look setting, for example the time of day, saved the WHOLE picture with it, shadows and all. Low-end mode then loaded that.
- **Fix:** only the changed setting is saved, and low-end mode keeps its own shadows, glow, rays, reflections and fog (`LookFx.lua`). Old saves are safe too.

## What costs most on a phone
1. **The lane list in the scripts.** Fixed.
2. **The streaming radius, 4096 studs.** A phone got 51,000 to 71,000 parts at the three spots, and most of the terrain drawing came from it. Now 2,048.
3. **Terrain drawing.** 1,700 to 2,200 of the draw calls at P1 and Sule.
4. **Road triangles.** The road meshes hold about 32 million, mostly loose kerb and pavement boxes with deep side walls. They are being rebuilt separately.
5. **Models every player receives at the start** (`ReplicatedStorage`). House bodies are fixed. The building kit (29,439 pieces) and the car models (17,243) are left; cars are not touched.
6. **Textures.** 160 material variants use 558 different pictures, about 40 variants per spot. Their memory could not be measured separately.

## What changed so far

| Change | Before | After |
|---|---|---|
| Script memory on the client at P1 | 451.8 MB | 192.4 MB |
| - of that, traffic | 297.3 MB | 79.4 MB |
| - of that, roadside objects | 34.9 MB | 19.8 MB |
| - of that, building detail | 25.9 MB | 10.7 MB |
| Models sent to every player at the start | 76,852 | 47,817 |

- **Traffic (`RivieraTraffic.lua`, `Traffic.lua`):** 190,512 lane pieces each carried their own copy of the same facts. They now share them.
  - Checked against the old list: same pieces, same links, 0 dead ends among the 184,432 traffic lanes.
  - In Play, 14 of 14 cars were driving.
- **House bodies (`Houses.lua`, `HouseBuilder.lua`, `HousingClient.lua`):** they stay on the server. A phone gets one body when the player looks at that house (0.06 to 0.22 s in Studio). The catalogue still needs a look on screen.
- **Low-end mode (`LowEnd.lua`, `WorldFx.lua`, `YangonKitStream.client.lua`):** decided before the heavy systems start, so a phone never loads the full look first. Tested in Play with the low-end switch on 25 Dec.
  - A phone leaves low-end mode only if the game uses less than 1,200 MB, and returns to it above 1,600 MB.

## Light on the road at night (built, seen in Play 25 Dec)
Owner: "at night its hard to see", "it becomes dark on some spots which we dont want", "irl, night lights are white, not dim".

- **Why it was dark:** low-end mode has no real lamp lights at all. In normal mode a lamp lights about 50 studs, the lamps stand 100 to 160 apart, and none is lit past about 220.
- **What was built (`LampPools.lua`):** a soft picture of light lies flat on the road under every lamp. It costs no real light, so low-end phones get it too.
  - White on main roads and flyovers, dim yellow on side streets.
  - It reaches 700 studs ahead and fades in, so lamps no longer switch on late at speed.
  - A fixed number of pictures moves from lamp to lamp (64, or 44 in low-end mode). Nothing is made while driving.
  - Each one is 1.35 times as long as the distance to the next lamp, because its edges are soft. On paper the darkest spot between two lamps is then about 63 % of the brightest.
- **Own headlights in low-end mode:** one more picture shows the beam further ahead, up to 150 studs.
- **Base light at night (`DayCycle.lua`):** a daytime setting that deepens shade (`REAL.shade`) also ran at night and took the fill light from 80 to 66. It now stops at night, and the fill is 124. The sky stays black.
- **Picture:** made by `tools/lamps/lamp_pool.py`, image 83679450963874.

## Before numbers at the three spots
PC view, radius 4096, new scripts, old road meshes. Each cell: draw calls / triangles / shadow triangles.

| Spot | Normal, day | Normal, night | Low-end, day | Low-end, night |
|---|---|---|---|---|
| P1 | 2,970 / 4.66M / 0.56M | 3,071 / 4.84M / 2.22M | 2,753 / 4.10M / 0 | 2,831 / 4.05M / 0 |
| Sule | 2,867 / 2.25M / 0.19M | 2,871 / 2.35M / 1.15M | 1,856 / 1.21M / 0 (still loading) | 2,197 / 1.68M / 0 |
| Flyover | 1,380 / 1.94M / 0.28M | 1,411 / 1.84M / 1.83M | 1,177 / 1.39M / 0 | 1,213 / 1.45M / 0 |

| Spot | Parts, normal | Parts, low-end |
|---|---|---|
| P1 | 55,746 | 51,109 |
| Sule | 63,843 | 70,032 |
| Flyover | 92,584 | 70,940 |

Part counts depend on where the camera was just before (Sule low-end came straight after P1).

## Long wait at "Loading the streets..."
- It took 21 to 30 s because it waited for the whole 4,096-stud area. The menu's wait only looks at the nearest 800 studs and takes 5 to 6 s.
- The street wait has the same rule now (`NEAR_R` 800 in `Main.client.lua`).

## Old backups inside the place (nothing removed)
They stay on the server, so phones never receive them. They only make the place file bigger.

| In ServerStorage | Pieces | Size |
|---|---|---|
| ToolboxHouses | 26,251 | not measured |
| OldModelCars | 9,329 | 25.7 MB (23 Nov) |
| OldCarModels | 7,795 | 19.8 MB (23 Nov) |
| DalaBridge_WIP_21Nov | 4,799 | not measured |
| TheCentral_old | 3,462 | not measured |
| DealerBody, DealerBodyCompact | 1,247 each | not measured |
| Dealers_old | 154 | not measured |
| Malls_old | 79 | not measured |

## How to read the memory on your phone
1. Join the game on the phone and drive for two minutes.
2. Open the Roblox menu, then **Settings**. Scroll down to **Developer Console** and tap **Open**. (Typing `/console` in the chat also works.)
3. The bar at the top shows the memory in use. Note that number.
4. Tap it to open **Memory**. Take a screenshot of the list.
5. Do it at the spawn, near Sule, and on the May Ni Gone flyover, by day and at night.
6. Send the screenshots with the phone's name. If the game closes by itself, note where you were.
