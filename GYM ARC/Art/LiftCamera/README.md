# Lift camera: never from the feet end (23 Dec 2026)

**In the place since v4742 (23 Dec).** Played on temp data, camera started at the worst spot each time: Flat, Incline, Crunch, Leg Press, Squat Rack, Hack Squat, Deadlift, Barbell Row and One-Arm Row pass; Overhead Press and Pull-Up Bar are left alone; zoom and offset come back after getting off. Leg Curl, Hip Thrust, push-ups and the yard lifts are not among the machines in that gym: offline check only.

**Why:** the bench view stood 25° off the feet end with the hips in the middle of the screen (onboarding's pictures, 23 Dec).

**Rule, measured by `LiftView.Judge`:** the camera is at least 75° away from the feet end (lying) or from straight behind (bent over), at least 10° up, and on a lying lift the hips are outside the middle third of the screen. The rep and its timing are not touched. The camera turns once as you get on, then it is the player's own.

| Machine (all copies: starter, Pro, PL, Gem, Members, VIP) | Today | New |
|---|---|---|
| Flat Bench, Log Bench | turned to the feet end, hips in the middle | **changes**: head end, 170°, 72° up |
| Incline Bench | free camera; low from the feet end if you walk up that way | **changes**: from the head end, 74° up (from the side a rack post hid the face) |
| Crunch Bench, Sandbag Sit-Up | same | **changes**: from the head end, 50° up |
| Leg Press | same | **changes**: side, 20° up |
| Leg Curl | same (from behind) | **changes**: side, 30° up, nearer (the weight stack is just past the head) |
| Hip Thrust | same | **changes**: side, 30° up |
| Push-Ups, Planche Push-Up (beach) | same (from behind) | **changes**: side, 30° up |
| Squat, Monolift, Deadlift, Block Pull, Barbell / Stone Row, Atlas Stone, Tire Flip, Hack Squat, truck pull, Keg Toss, sled push, dumbbell row, goblet squat, lunges, rear delt fly | free camera | **only if the camera is right behind you**: shortest turn to the side, same height and zoom |
| Hack Squat (back on the pad), cables, curls, presses, pull-ups, dips, raises, treadmill, carries | free camera round the chest | left alone (owner, 10 Dec: no camera system) |

- **Trainers and spotters:** no camera of their own while you lift. Trainers stand at the `Hype_` spots past the feet; no code uses `Spot_Middle` behind the head, so the head end is free. At all five flat benches in the 23 Dec map copy no wall or prop is in the way.
- **Standing lifts:** seen from the front or side, the hips still fall in the lower part of the middle third, as in Roblox's own camera. That rule is only for lying lifts.
- **Not covered:** a player can still turn their own camera anywhere after the first moment.

**Checks:** `lune run check.luau`: today's cameras fail in every case, the new ones pass at heights 0.8 to 1.4, on 16:9, phone 19.5:9 and 4:3, through the hip thrust's whole rep (`check_result.txt`). `today_vs_new.png`: block figure. `scan_bench.py`: covered hands, plates off screen. One miss: at 6'6" an upright covers one hand at the bottom of the rep (the server slides tall bodies toward the feet, so check it in Play).

`lune run enter_check.luau`: getting on and off with stand-ins (view holds after StageBodyClient's reset, offset and zoom come back, waits until the body is placed, turns away from a wall).

**Second pair of eyes, 23 Dec:** an independent check of the first version found that StageBodyClient puts the camera offset back twice a second, which would have undone seven of the eight views; also a stale body direction, a zoom limit race, wrong planche hips and the Leg Curl stack. All fixed; the fixes themselves are tested offline only, not re-checked by someone else.

**Install:** `LiftView.luau` as ModuleScript `ReplicatedStorage.Shared.LiftView`, then `patches.luau` (MachineClient, StageBodyClient one line, HeightCameraClient two lines) with WRITE = false, then true. Undo: `ReplicatedStorage` attribute `LiftView = false`.

**Test in Play:** first bench of the tutorial (tap hand spot goes to menus), all eight lying machines at 5'0" and 6'6", PC and phone, squat walked up to from behind; the machine's own frame must not hide the face (Leg Press, Leg Curl); zoom and camera centre back to normal after getting off; `LiftView.Judge` on the live camera.

## Onboarding's check of v4742 (23 Dec): fixed and played 23 Dec 01:50-01:59 UTC, in Edit
The save got no answer: Studio lost its Team Create connection at 01:56:23 UTC. After reopening, check that LiftView is 14,074 bytes and PlateClient has `looseRod`; if not, install again from this folder.

| Found | Fix | Check |
|---|---|---|
| bare rod at the hips with 0 lb (Crunch, Leg Raise; Dips and Pull-Up have the same part) | `plate_rod.luau`: PlateClient hides the loose rod while no plate is on it | Play at 0 lb: Crunch, Pull-Up, Leg Raise, Dips rod hidden; Crunch at +10: rod and plate back |
| camera keeps looking straight down after getting off | `LiftView.Leave` puts the tilt back unless you turned the camera yourself | `enter_check.luau`: v4742 fails (50° after), new passes (14°); Play: 19° before, 72° on the bench, 19° after |
| Incline: rack post over the face | head-end view like the bench | `scan_incline.py`: face 44% seen before, 100% now; seen in Play |
| Woodchop: tower hides the player | one turn past the tower, only when it hides you; all cable / stack machines | `enter_check.luau` (stand-in tower); Play: seen from the front |
