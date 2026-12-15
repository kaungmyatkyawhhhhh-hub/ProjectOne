---
tags: [gymarc, map, machines]
created: 2026-12-15
---
# GYM ARC: main hall re-laid by zone, 2 bugs fixed (v4042)

Owner (after v4030/v4034): "there is a bug. and also the machines are still so random". Checked in Edit only, not Play-tested, not published. Plan: `Screenshots/relayout_2026-12-15/plan_top.png`.

## Bug 1: black shadow blobs on the floor
- **Cause:** the lighting session's baked contact-shadow decals (`Gym.BakedLighting.StationPools`: Contact_/Foot_/Pool_ parts) were placed once at the machines' old positions.
  - When machines were cut (v4030) or moved, the decals stayed behind as dark rectangles on the empty floor.
  - 71 pieces were orphans: the squat rack x71, pro squat rack x139, pro treadmills x102/112, and an old ProDumbbellRack (x79-93 at the mirror wall).
- **Fix:**
  - The orphans moved to `ServerStorage.Backup_Relayout15Dec.OrphanPools`.
  - Every remaining pool is bound to its machine and moves with it.
  - The 16 copies from v4030 got their own pools (62 pieces).

## Bug 2: bars render as flat glowing white tubes
- **Cause:** the bars are Metal parts (GA_Knurl / GA_BrushedMetal). In this hall's lighting, Metal reflects the bright environment and renders near-white whatever its colour; even a #6A7078 Metal bar came out white.
- **Fix:** the 50 hall bars are now SmoothPlastic #484C53, satin steel-grey. Old values are in the `PreBarMat` / `PreBarMV` / `PreBarColor` attributes.
- **Handed to the lighting session:** the environment-specular blow-out, since other Metal parts are affected too.

## New layout (2 per exercise kept; starter + Pro of the same exercise sit side by side)

| Zone | Where | Rows |
|---|---|---|
| Body-weight | west front, x -94..-58 | pull-ups x4 (z 12, facing the glass); dips x2 + hanging leg raise x2 (z -1); crunch x4 (z -14, all facing the same way; the Pro crunch was turned to match) |
| Chest | west, x -77..-50 | incline x4 (z -24); flat x4 (z -46); equal 9-stud spacing |
| Back / shoulders | FreeWeights mat, x -13/-25/-37 | one column per exercise: deadlift x4, barbell row x4, overhead press x4 (z -39..-75) |
| Arms / cables | Power mat, x 15/28/41/54 | z -30 bicep x2 + tricep x2; z -44 lateral raise x2 + reverse fly x2; z -58 woodchop x2 + shrugs x2 |
| Legs | Power back + Machines mat | squat racks x4 on the old oak-platform spots (z -71; the oak slabs are hidden because the rack mesh has its own oak platform); plate trees behind; leg press x4 (z -31); hack squat x4 (z -51); leg curl x2, calf raise x2, hip thrust x2 (z -70) |
| Cardio | cardio mat | treadmills x4 together (x 72-103.5); bikes and rowers unchanged |
| Dumbbells | west wing | unchanged |

- **Big overhead press:** the odd 11x9 one was replaced by a clone of the standard one, so both overhead presses are the same size. The original is in the backup.
- **Plate tree:** the west one moved 4 studs to clear the overhead-press column.
- **Undo:**
  - `ServerStorage.Backup_Relayout15Dec` has copies of all machine folders, Cardio, StationPools and Zones from before the move.
  - Each moved machine keeps its old pivot in `RL15From`.
  - The oak slabs keep their old transparency in `PreRelayT`.
- **Not done:**
  - Plates leaning on rack pegs are part of the machine models (used for load visuals). I left them alone.
  - The NPC Marcus still stands at the hack squat (x92); he was already there before this change.
