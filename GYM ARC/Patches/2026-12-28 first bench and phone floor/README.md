# First bench view and dark phone floor (28 Dec 2026, gym-arc-three-fixes) = v5187, not published
Owner: "Yes, build both". Exact changes and the undo: `patches.luau`.

## What it does
- **First bench.** A brand-new player's first camera now looks down at the first bench from behind and above, about 0.1 s after the menu lets go. A warm light lies under that bench (`WarmLight.Floor_goal`), and the Members Club behind it is quieter (lamps x0.45, darker glass, grey sign).
- **Dark phone floor.** On phones and low graphics the floor is charcoal like on PC. Four painted light layers lay on each other: the 132 `Pool_` pictures stay off now, washes and warm floors are weaker. PC floor: the same.

## Why nobody ever saw the designed camera
The menu's camera flight holds the camera about 1.4 s after PLAY. The tutorial waited 0.3 s, found it busy and gave up without a word.

## Tested
- `start` (first camera looks down, y under -0.60) and `phonefloor`: both FAILED on v5168 (-0.20; 132 pools, wash 0.40), both pass now (-0.74; 0 pools, wash 0.76, warm 0.79).
- Graphics level 1, same camera before and after: legs, pit, VIP, Members Club, deadlifts and dumbbells are close to PC and none is too dark.
- Draw calls on level 1, before to after: legs 473 to 405, pit 654 to 583, VIP 257 to 241, members 238 to 217, deadlifts 573 to 488, dumbbells 384 to 327. Part of the drop is the player's own body, which stood in the picture only before.
- Three fresh judges on the test version: right bench 3 of 3, sure 7, 6, 7 (before 6, 6, 5).
- Separate checker on v5187: SHORT 15 of 15, no script errors; `phonefloor` pass; switching the phone look on and off twice leaves no painted layer on PC. The new first minute (off for players) passed once and failed 3 of 4 runs on a rep gap of 2.3 to 3.0 s in the race (want 2.2); not compared with the older version, so the cause is open.

**Fault found later the same day:** measured on graphics level 1 only; from level 5 up the floor was still white. Repaired in v5197: [[2026-12-28 npc height cap and first arrow/README]].

**Not proven:** a real phone. Upstairs has no usable picture. The PC picture of the legs area is missing.
