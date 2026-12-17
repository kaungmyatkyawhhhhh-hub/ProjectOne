# Mutation check, M2 (executed 2026-12-17, Lune 0.10.4)

Command: `python -u tools/mutate.py <lune.exe>` from the CFX folder (about 17 minutes). One deliberate bug per copy; a good suite must fail. Results of M1.1 (`logs/mutation-results-m1.1.md`, in the M1.1 delivery) are kept there unchanged.

**Run history (honest record):** the first full run, with 36 mutants, caught 35 and **M25 survived** (first-8 count over 7 drops instead of 8): in the AT38 script the 8th swing drop happened not to be shifted. I added the boundary case `AT38 Recorder: first-8 / last-8 boundaries...` and mutants M37 and M38, then re-ran everything on the final tests: this table. The first run's console output is kept as `mutation-console-run1.txt`.

| Mutant | Failing cases | Caught |
|---|---|---|
| M1 container roll sign flipped (AT37) | ['AT37'] (1) | yes |
| M2 pendulum acceleration term sign flipped | ['AT28', 'AT38', 'unit'] (3) | yes |
| M3 targeting offset 3.25 -> 3.0 (AT9/18) | ['AT9/18'] (6) | yes |
| M4 roll sign flipped (AT17) | ['AT17', 'M1.1', 'unit'] (4) | yes |
| M5 pendulum damping removed (AT28) | ['AT28'] (1) | yes |
| M6 swing switch does nothing (AT29) | ['AT29', 'AT9/18', 'M2/D1', 'unit'] (5) | yes |
| M7 pivot lowered 40 -> 39 (AT31 clearance) | ['AT31', 'unit'] (2) | yes |
| M8 drop does not snap to live slot (AT9/18) | ['AT9/18', 'unit'] (3) | yes |
| M10 ease end state wrong: thetaDot not zeroed at the end (M1.1) | ['M1.1', 'unit'] (2) | yes |
| M11 topple goes to the wrong sign (M1.1) | ['AT17', 'AT5', 'M1.1'] (6) | yes |
| M12 ease is not linear: theta not scaled by (1 - t/0.2) (M1.1) | ['M1.1'] (2) | yes |
| M13 rock amplitude 4 -> 5 deg (M1.1) | ['M1.1'] (4) | yes |
| M14 topple does not hold: spring runs after the ramp (M1.1) | ['AT17', 'AT5', 'M1.1'] (5) | yes |
| M15 D1 fix removed: swing off during the ease lets theta come back (M2) | ['M2/D1'] (1) | yes |
| M16 NEW_SHIP guard off by one: clock <= limit (M2, AT39) | ['AT39'] (1) | yes |
| M17 setOutcome is not write-once (M2) | ['unit'] (1) | yes |
| M18 1%-low uses the slowest frame only (M2, AT35a) | ['AT35a', 'AT38'] (2) | yes |
| M19 input rules not enforced (M2, AT33) | ['AT10', 'AT33'] (2) | yes |
| M20 shifted flag inverted (M2, AT29/38) | ['AT29', 'AT38'] (2) | yes |
| M21 Retry does not reset the ship (M2, AT10) | ['AT10', 'AT38'] (2) | yes |
| M22 no hoist ease before the pickup (M2) | ['unit'] (1) | yes |
| M23 SAIL does not write completed on entry (M2, AT6) | ['AT10', 'AT33', 'AT34', 'AT38', 'AT6'] (5) | yes |
| M24 cutoff does not abandon the open ship (M2, AT34/39) | ['AT33', 'AT34', 'AT39'] (4) | yes |
| M25 first-8 count uses 7 drops (M2, AT38) | ['AT38'] (1) | yes |
| M26 no 10 s warm-up (M2, AT35) | ['AT35', 'AT35a', 'AT35b', 'AT38'] (4) | yes |
| M27 tutorial limit 121 s instead of 120 (M2, AT39) | ['AT39', 'unit'] (3) | yes |
| M28 frame after a focus regain is measured (M2, AT35) | ['AT35', 'AT38'] (2) | yes |
| M29 unsafe threshold > 3 instead of >= 3 (M2, AT6) | ['AT33', 'AT34', 'AT38', 'AT6'] (6) | yes |
| M30 the tutorial drops enter the Swing sequence (M2, AT38) | ['AT38'] (2) | yes |
| M31 Retry does not count the attempt (M2, AT10) | ['AT10', 'AT38'] (2) | yes |
| M32 refused drops are not recorded (M2, AT4/38) | ['AT38', 'AT4'] (2) | yes |
| M33 topple threshold > 5 instead of >= 5 (M2, AT5) | ['AT5'] (1) | yes |
| M34 container not detached at DROP (M2) | ['unit'] (1) | yes |
| M35 tutorial ends with AWAIT_NEXT instead of the segment end (M2) | ['AT38', 'AT6'] (2) | yes |
| M36 moderator end does not mark the open ship (M2, AT34) | ['AT33', 'AT34'] (2) | yes |
| M37 last-8 count starts one drop late (M2, AT38) | ['AT38'] (1) | yes |
| M38 first-8 / last-8 shown only above 16 drops (M2, AT38) | ['AT38'] (1) | yes |
| M9 clamp leaves outward thetaDot | ['unit'] (1) | yes |

38 of 38 caught.
