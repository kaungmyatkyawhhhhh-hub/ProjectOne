# Myanmar Plaza: the round hall, ready to place (2 Jan 2027)

Built after the films of January and 18 June 2026, from the same camera spots. A separate judge recognises all 8 views in the preview (the round before: 6 of 8). **Not in the game yet**: 3658 waits for the owner's publish, and Publish sends whatever is open in Studio.

## Place it (Edit, after the publish)
1. `MallSpot36`: `M.ids({spot=108095963323360, atlas=136412925839336, atlas_r=116413363220739, atlas_m=94715777256131, glow=95803527918857, floor=96151920864193, floor_r=107294820856320, ceil=122210741558644})`, `M.look()`, `M.go()`, `M.check()`. It replaces the first version, so `cut` is not needed.
2. `MallHall36`: `M.ids({hall=104435846799533, cut=121327509422404, atlas=115164251073698, atlas_r=136890745253471, glow=86123520434571, led=107135534561553, floor=96151920864193, floor_r=107294820856320})`, then look, go, check.
3. `src/shared/YangonStreetLifeMall.lua` lines 11 to 13: the three lines of `walkers_new.txt`.
4. In a Play: pictures from the film cameras (`M.cam(1..4)`), then the judge again, because all light values are only starting values.

Scripts: `tools/yangon/MallHall36.luau`, `tools/yangon/MallSpot36.luau`.

## What was wrong in our old hall
The escalators ground to 1 and 1 to 2 went up to the east; the real ones go up to the west. The one from 2 to 3 stands on the south-east side.

## Decided
Painted shop fronts stay shut (the old rooms behind them look bad); lift, west door and north door stay open. `M.doors(true)` opens them.

## Still weak (judge)
The toy dog (worst single object: repair or take out), chunky escalator ends, big plain blue rail panel, plants a bit like plastic, stalls too tidy, light too even, floor without clear reflections.

## Guessed
Shop fronts on floor 2, the hall's roof, which stair of each pair goes up, the exact place of the stairs 2 to 3 (within about 5 studs). Rooms on floor 3 are still the old ones.

## Lesson
Solve the camera from the film frame first. The judge called the escalators too small, but only our guessed camera was wrong.
