# 31 Dec: performance audit (v5502, saved, not published)

Links: [[Architecture]] · [[2026-12-26 Phone speed]] · way back v5498. Never publish v5499-v5501 (automatic versions).

## What was really slow (measured first)
1. **Phones crash, computers don't.** Live, last 7 days: 12.98% crash rate; phones and tablets 13-16% on 30-31 Dec, computers about 0%. It rose on 26 Dec. 5 of the 10 newest crashes came in the first 2 minutes. Few are counted as "out of memory".
2. **The old muscle system still loaded for everyone.** 11.1 MB of the 19.7 MB of code was MuscleData that nothing can reach; 62 old body meshes were downloaded and 14 live (editable) meshes built at every join, for bodies nobody wears.
3. **Animating other lifters** cost 1.6 of 4.4 ms of script time a frame.
4. **24,000 menu pieces built at join**, 2,700 of them the Christmas Pass tiles.

NOT the problem: server, network traffic, physics, leaks (48 s idle: no growth).

## What changed (looks the same)
- 277 MuscleData modules moved to `ServerStorage.Removed_31Dec_Perf` (only `Index` stays). MuscleRig `isLive` is always false.
- `Shared.BodyStages`: downloads only when a body asks (`begin()`), no live meshes on slow devices.
- `CoachPortrait`: Dex's far-away picture is a plain copy in his tee, without old muscle meshes. Near you it is the real Dex.
- MachineClient: a weight stack moves only its lifted blocks. On slow devices the gym's own people more than 28 studs from the camera are posed every second frame. Never players, never you.
- MachineSignsClient: every second frame on slow devices while no sign shows.
- XmasPassClient: the 80 tiles are made at the first open; the red dot counts without them.

## Before and after (Studio on the PC, cheap-phone mode, same spots)
| | Before | After |
|---|---|---|
| Code sent to a player | 19.7 MB | 8.8 MB |
| Live meshes built at join | 14 | 0 |
| Old body meshes downloaded at join | 62 | 0 |
| Script time a frame | 4.43 ms | 3.37 ms |
| of it: machines and lifters (4.5 / 4.0 in view) | 1.59 ms | 0.89 ms |
| Menu pieces at join | 24,221 | 21,684 |
| Draw calls back / side / hall | 470 / 351 / 283 | 471 / 361 / 299 |
| Join time on this PC | 7.7 s | 7.8 s |

Drawing did not get cheaper and the join is not faster on this PC. No real phone was tested. The link to the crashes is likely, not proven: compare the live crash rate 1-2 days after the publish.

## Checks
PC mode PASS: start, hud, people, bosses, lighting, prompts, oldsave, machines, newstart, errors. Phone mode PASS: windows, shop, bag, offer, icons, speech, machines, reps, armwrestle, skins, wear, apart, calm, heights, phonefloor, errors. ArchCheck and TESTFLAGS PASS. Pass window opened by hand: tiles, locks, prices, dot.
- `growth`: failed in both runs for other reasons (phone: elbow rows, already failing on 30-31 Dec before this; PC: the Zombie skin left on by `oldsave`, run before it). Run it alone before a publish.
- Phone mode also fails `bosses` (tags 90, wants 120), `lighting` (fill 0.65, wants 0.85) and `hud` (POSES tip open): PC limits.
- Clicks in the middle of the screen can be caught by Roblox's own favourite pop-up, which pictures don't show.
- Not run: roam, the tutorial by hand, a real phone.

## Next, if crashes stay high
Runtime `ApplyMesh` in StageBodyClient (since 26 Dec), the picture lists loaded at join, the other big shut windows (MusclesScreen 3,008 pieces, Store 2,012).
