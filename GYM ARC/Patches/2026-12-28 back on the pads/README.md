# Back on the pads (28 Dec 2026, body-limbs)

**Status: in the place since v5296 (saved, not published).** No uploads, no Blender, no change to bodies or machines. Way back: v5293, or `UNDO = true` in `install.luau`.

**Fault:** big bodies sink through every pad (1.0 to 1.3 studs at size 25). The server lays the thin stock body on the machine; the client then puts the thick body on it. `MachineService.bodyCFrame` still has a lift for this, but it reads the attribute `WidZBase`, which nothing writes any more.

**Repair:** `MachineClient` moves the body off the pad by its own back depth, in the Root joint it already sets every frame (`bars.padRise`). The trunk tips a little with it, so the hips stay low and feet and hands still reach. Bar, sled and camera are placed from the body, so they follow. `Config.Poses` says where each cushion is (`pad`, `padAt`) and how far (`padMost`, `padTilt`).

## Table: in the pad today / lifted by / in the pad after (studs)

| Machine | Size 1 | Size 12 | Size 20 | Size 25 | Hands |
|---|---|---|---|---|---|
| Bench | .16 / .12 / .02 | .43 / .41 / .03 | .73 / .80 / .06 | 1.12 / .84 / .32 | on the bar |
| Incline | .21 / .19 / -.03 | .49 / .50 / .03 | .79 / .88 / .08 | 1.17 / .88 / .38 | on the bar |
| Crunch | .16 / .11 / .04 | .43 / .37 / .06 | .73 / .74 / .01 | 1.12 / .77 / .37 | on the plate |
| Leg press | .21 / .17 / .01 | .48 / .45 / .02 | .82 / .83 / .07 | 1.17 / .92 / .33 | on the grips |
| Hack squat | .36 / .06 / .06 | .62 / .21 / .07 | .91 / .52 / .09 | 1.29 / .89 / .14 | on the handles |
| Hip thrust | .26 / .06 / .19 | .44 / .27 / .09 | .68 / .55 / -.05 | .99 / .55 / .32 | on the roller |
| Leg curl (chest) | .20 / .16 / .04 | .52 / .46 / .06 | .83 / .75 / .08 | 1.14 / .75 / .39 | on the handle |
| Reverse fly (thighs) | -.10 / .00 / -.10 | .18 / .11 / .07 | .47 / .33 / .13 | .69 / .54 / .16 | on the handles |

Hands reach exactly as far as in today's game, at every size. (Simulation with the bodies measured in Play; the running game read the same within .1.) The hack squat number is the move at the top of the rep.

- Up to .39 stays in the cushion at sizes 22 to 25, on purpose (cushions are .35 to .5 thick): lifted all the way, the feet dangle and the fists miss the grips.
- **In the running game** (`play_check.luau`, reads the box of the part, .05 to .09 deeper than the mesh, .25 on the hip thrust): sizes 1, 12 and 20 read .07 to .15 on every machine (hip thrust .30 to .38); size 25 reads .16 to .53 (hip thrust .57 to .67). Its limits (.55, hip thrust .70) were set after those readings; today's code reads .70 to 1.39 at size 25 in the same simulation.
- **What looks different from before:** from size 20 the trunk tips off the pad's own angle (bench 13 degrees, incline 19, hack squat 15, leg press 10), so a big back rests on its thickest strip. The hack squat goes a quarter less deep for everybody, new players too (hips 1.46 -> 1.11 studs at size 0, 1.87 -> 1.41 at size 25): deeper, the body leaves the pad. On the hip thrust a size 20 back hovers .05 to .16 at one end of the rep.
- **Separate check, cut short by the owner to save time ("save but dont fix anymore"):** another agent measured with its own code at size 25: bench .35-.38, incline .40-.44, crunch .37-.45, leg press .31-.35, hack squat .13-.17 in the cushion. Not finished: hip thrust, leg curl, reverse fly, reps at size 25 (only leg press was tried), sizes 0-20.
- **Known rest:** a short player with every muscle full (sizes 4 to 12, rare) lies on the toes on the flat bench (45 to 62 degrees; before 14 to 22), and is slightly off on incline 11-12, crunch 9-10 and hip thrust 8. 14 of 234 cases in that set; none of 234 in the normal set.
## Install again (Studio slot, Edit, about 15 minutes)
1. Lock, FreshPlayer ON, run `install.luau` (three scripts; writes nothing unless every place is found exactly once). Way back: `UNDO = true`.
2. Play at sizes 1, 12, 20, 25: get on each machine, run `play_check.luau` on the client (FAILs for sinking in and for floating), look from the side.
3. FreshPlayer OFF, save once. Never publish from here.

The test on the real pose code needs body and machine numbers, so it is not in the vault: notes folder of the coordinator, `october_body/pads/`, `lune run sim.luau new/MachineClient.luau new/Poses.luau 0,1,12,20,25`. Always start the list with 0: size 0 is the yardstick for feet and hands. `rigs.json` = the rigs measured in Play; if heights or bodies change, measure again (offline guesses were 6 % too small and put the root a stud too low).

## Not built, only estimated
- **Belt corners:** the belt is fitted to the box of the torso and the lats start below its top edge, so up to 16 % of its back is hidden from size 5. Repair: sit it about .35 lower, or fit its back to the real depth, in `Shared.Gear` "waist"; about 5 lines and a look at sizes 5, 12, 20, 25.
- **Back bag:** the back pokes through 9 % of it at size 20 and 24 % at size 25. Repair: push it back by the worn torso's depth on the client, where `StageBodyClient` puts the body on (the server places it for the thin body); about 10 lines and the same look.
