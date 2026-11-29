---
tags: [city-legends, yangon, roads, bugs, performance]
created: 2026-11-29
---
# Invisible roads hunt and lag check (29 Nov 2026, night): not finished

Owner: "ok now fix the broken invisible roads and also other bugs and optimize the game".

**State: nothing in the place was changed. Last save is still v2500. Not published. No road is fixed yet.**

## What was found
- **The road meshes are drawn.** A first test (`ContentProvider:PreloadAsync`) said 2,603 of 4,329 road meshes "failed". That was a false lead: one of the "failed" asphalt meshes (Cell_23x24) was coloured magenta and showed up fine. The failures are only slow downloads on this PC.
- **The 21 Nov whole-map scan never finished.** It was meant to find road collision boxes with nothing drawn over them. Its fills (`Roads.VisibleFix_Auto`, 160 tops) sit in only 9 cells; no box carries its `Filled` mark. The map now has 415 road cells.
- **New tool: `tools/yangon/RoadGhostScan.luau`.** It finds every road / pavement / deck box with no visible surface, in every cell, and can give each one an asphalt or pavement top. A 3-cell test ran. It is in the repo, not in the place (Studio was restarted before a save).
- **The full run could not finish on this PC.** The place needs about 20 GB in Studio; this PC has 16 GB and a Roblox game was open (4.3 GB). Studio swapped to disk until it stopped answering. It was restarted and reopened on City Legends.

## Lag (counted in Edit, nothing changed)
- New venues since the 28 Nov lag pass: Novotel 2,460 parts, The Central 1,603, Sedona look 696, lobbies 362, entrances 344.
- 30 of their lights cast shadows (Novotel 17, Sedona lobbies 11, The Central 2). WorldFx already turns these on only near the player (`LodRange` / `ShadowRange`), so they were left.
- No unanchored parts anywhere in the map folders.
- A triangle count of the venue meshes was started and lost with the restart.
- No Play test was possible (memory).

## To finish (needs memory: close the Roblox game first, or use the bigger PC)
1. Load the tool: `python tools/yangon/pack_tools.py imports/sync/ghost.rbxmx tools/yangon/RoadGhostScan.luau`, upload to asset 133014134133489, insert, put it in `ServerStorage.ClaudeTools`.
2. `_G.Ghost = require(tools.RoadGhostScan:Clone()); _G.Ghost.run(nil, 2)`. Poll `_G.Ghost.state.cell` every few minutes, nothing else running.
3. `_G.Ghost.collect()`, `_G.Ghost.report(30)`: look at the biggest groups on screen before filling.
4. `_G.Ghost.fill()`, look again, save.
5. Then the terrain-over-roads scan (`RoadTerrainPoke`) and the triangle count of the venue kits.
6. Clean-up if present: workspace attribute `KindScan`.

**From the owner:** one street name or screenshot of an invisible road. The scan covers the whole map, but a known spot proves the scan catches the right thing.
