# Trees, third time: round leaf clumps (31 Dec 2026)

Owner: "fix the trees". Before: [[2026-12-24 Trees - realistic]]. An outside judge named them first of all things that give the game away ([[2026-12-31 Light, lamps, street trees - looks real round 6]]).

## What was wrong
The leaf pictures were wide, flat sprays that all lay level, about 800 of them in a closed dome: a combed, solid helmet.

## What was built
- `tools/trees/clump_render.py`: round leaf clumps in 3D from the same free leaf scans: leaf masses on twigs, sky between them.
- `tools/trees/clump_atlas.py`: four clumps and the old bark on one 1024 picture (same memory as before).
- `tools/trees/clump_tree.py`: the same trunks, limbs and crown outline as before (so the far trees still fit), clumps round every leaf mass, small tufts at the branch ends, lonely cards pulled in.
- Three shapes: two rain trees, one dark round shade tree. Flame trees, palms and the far layer are untouched.

| Triangles | RainA | RainB | Shade |
|---|---|---|---|
| before | 2,050 | 2,034 | 1,988 |
| now | 1,740 | 1,534 | 1,596 |

In the place: `tools/yangon/Trees31.luau`, `go()`; undo `go(true)`. 417 trees and templates change; the streamed trees follow the templates.

## Lessons
- A picture that has only a flat side view always looks combed. Render a round clump, and roll each card differently.
- Cards that look up at the sky smear when seen from the road: tilt them down (we look from below).
- Leave a clear border round every clump: a cut-off clump shows a straight edge in the tree.
- **A better picture in Blender was a worse tree in the game.** The third try (sprigs twice as big, duller olive green, more holes) looked best in Blender; blind, in the game, it lost to the second. Judge trees only in a Play.

## Judged blind, in the game (0 to 10, real photos 10)
| Place | old | second try (used) | third try |
|---|---|---|---|
| Sedona | 3 | 6 | 5.5 |
| Novotel | not in this round | 6 | 5 |
| Bogyoke Road | 3.5 | not in this round | 6 (it lost at the two places where both were shown) |

Still wrong: sunlit leaves read as brushed streaks, the crowns are nearly closed (real: many small sky holes), no twigs inside. They do not pass for a photo yet.

## Asset ids
Used: model 91489683436845, leaf picture 131985179606788. Not used: models 106193829227440 (first), 78189741367937 (third); pictures 99051464099589, 87757994439705. `imports/trees/` holds the used files. The three scripts in `tools/trees/` now stand at the settings of the THIRD try: running them again does not give the used trees.

Not tested: a real phone, and the change from far tree to near tree while driving.
