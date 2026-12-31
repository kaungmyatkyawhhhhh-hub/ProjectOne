# Invisible tutorial test (31 Dec 2026)
Part of [[00 BRAIN]] · before: [[2026-12-27 Test without a tutorial]] · saved in **v5510** (not published), way back v5502.

**Goal:** a new player finds the first flat bench with every popup, arrow, light box, name tag and prompt hidden. Hidden in the test only (nothing removed from the game). Three fresh Sonnet judges a round, same questions, none told what changed.

| Round | What | Same bench | Sure (0-10) |
|---|---|---|---|
| 1 | map as it was | 3 of 3 | 5, 5, 4 |
| 2 | changes tried live | 3 of 3 | 8, 8, 7 |
| 3 | the real build | 3 of 3 | 8, 8, 8 |

**Why round 1 was unsure:** a big boss beside the bench made it look taken; the coach stood beside the player; no bench looked like the first one; litter; the bench faded on a phone.

| Piece | Place (x, z) | What |
|---|---|---|
| First bench | -25.5, -13.5 | attribute `KeepFree`: gym people and bosses never use it |
| Coach | -31.2, -13.5 | waits at the head of that bench until the first set (TrainerFollowClient) |
| StartLamp + StartPool | -24.6, -13.5 | one hanging lamp (copy of ours) and a warm patch on the floor; brighter patch on phones (LowGraphicsLights) |
| Riley | -9, 3 | moved out of the first view (old place in `Before31DecSpawnTest`) |
| Litter | 20 studs round the start | none appears (ChoreService) |

**Tutorial played by hand to its end** (bench, squat, crunch, pull-up, growth, shop, Ned). Growth itself was given by the admin tool, not earned. Fixed on the way:
- SKIP sat on the Growth Spurt card.
- The golden plate message came up mid-tutorial; now only after it.
- After the pull-ups the camera stood inside the shrugs machine (dark block); its frame is solid now.
- The yellow side arrow sat on the menu's "<" tab.

**Checks:** all blocks of the FULL list passed on PC before the last four small edits; hud, prompts, machines, phonefloor run again after. `hud` still says FAIL mid-tutorial at 844x390 and 568x320: it draws a small layout in a big window while the arrow uses the real window. On the simulated Galaxy A06 (705x338) nothing overlaps.

**Not proven:** AI judges are not children, and no real phone was used. Judges still name the coach ("is the bench his?") and the ROLL FOR A COACH desk as second pulls.
**Open:** a new player's coins jump from about 4,000 to 16,000 when the daily quest "4 muscle groups" pays 5,000 x2 (new player boost); the first bar costs 600. Not changed.
