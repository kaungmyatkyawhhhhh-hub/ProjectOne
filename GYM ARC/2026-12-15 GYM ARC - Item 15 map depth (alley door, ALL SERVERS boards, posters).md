# Item 15: cheap map depth (15 Dec 2026, saved v4096)
Replan asked for this (Silver's study, section 11 item 15; screenshots s74, s82). It was built in Edit only: no playtest, not published.
Files: `GYM ARC/Art/Item15/`. The kit script is `build_item15.py`, the placement script is `Item15Build.luau`, and the posters are made by `make_posters.py`.

## What was built
- **Fire exit with a view-only alley** in the wing's west wall, in the bay between the pilasters at z -54 and -65, under "NEVER SKIP LEG DAY".
  - Steel double doors stand open outward, with push bars and a small EXIT sign.
  - Beyond the doors is a 3D foreground: a step, cones, trash bags, puddles, a drainpipe and three chore-litter meshes (decor only, not cleanable).
  - Behind that is the Gemini night-alley painting (`src/alley.jpg`, no people): a self-lit SurfaceGui 23 x 23 studs, with its horizon at eye height.
  - The whole alley sits in a closed brick box outside the wall, which reads as a brick annex from the park.
  - An invisible blocker stands in the doorway, so the alley is view-only.
- **"// ALL SERVERS" boards** sit on the wall pilasters: Strongest and Biggest flank the door, and Tallest is on the pilaster at z -14.
  - Each board is a carbon frame with one clipped corner, an ember line and an LED light bar.
  - The panels are clones of the Starter Gym's LeaderboardPanel, so WorldBoardsClient fills them with the existing all-server data.
  - Rows 1-3 have gold, silver and bronze rank chips.
- **Posters:** 5 BOSSES, FARMER'S WALK and BOULDER DRAG hang on the back of the arm room's marble wall, which faces the dumbbell floor.
  - The art is Gemini product shots with no people, in the LOADLINE layout.
  - A fourth poster (arm hall, "TOP 10 DAILY", 78347313277817) is uploaded but not hung yet.
- **Litter (item 4):** already exists. ChoreService spawns cans, cups, wrappers and puddles, so nothing new was added.
- **Fix:** hall table 07 stood in front of the arm leaderboards. It moved to (-116.5, 12.5), and `ArmTable/ArmHallBuild.luau` was updated to match.

## Ids
| Asset | Id |
|---|---|
| Kit (r1) | 73438188295422 |
| Atlas: board | 98866495919226 |
| Atlas: poster | 110605572716507 |
| Atlas: door | 107670659522690 |
| Atlas: alley | 113720002066867 |
| Alley painting | 137603561635058 |
| Poster: boulder | 129502568390132 |
| Poster: farmers | 112857775503257 |
| Poster: bosses | 80793751517563 |
| Poster: arm hall | 78347313277817 |

## Changes and undo
- **Cut wall pieces:** LeftWall, Wainscot, WainscotCap, Skirting and WestPlinth were cut. The originals and the exterior pilaster at z -57 are kept in `ServerStorage.Item15_Before15Dec`.
- **Moved:** the park lamp moved 3.5 studs west.

## Not checked
- Play mode, the boards filled with live data, and phone.
- The existing "WE'RE ALL GONNA MAKE IT" poster in the wing shows a shirtless figure. That is a moderation risk under the 15 Dec rule. It was not touched; it needs a decision.
