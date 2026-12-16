# Mutation check, M1.1 (executed 2026-12-17, Lune 0.10.4). The M1 file `mutation-results.md` is kept unchanged.

Command: `python tools/mutate.py <lune.exe>` from the CFX folder (about 5 minutes). One deliberate bug per copy; a good suite must fail.

| Mutant | Failing cases | Caught |
|---|---|---|
| M1 container roll sign flipped | AT37 (1) | yes |
| M2 pendulum acceleration term sign flipped | AT28, unit (2) | yes |
| M3 targeting offset 3.25 -> 3.0 | AT9/18 (5) | yes |
| M4 ship roll sign flipped | AT17, M1.1, unit (4) | yes |
| M5 pendulum damping removed | AT28 (1) | yes |
| M6 swing switch does nothing | AT29, unit (2) | yes |
| M7 pivot height 40 -> 39 | AT31, unit (2) | yes |
| M8 drop does not snap to the live slot | AT9/18, unit (2) | yes |
| M9 clamp leaves outward thetaDot | unit (1) | yes |
| **M10 ease end state wrong (thetaDot 0.01 at the end)** (required) | M1.1 (1) | yes |
| **M11 topple to the wrong sign** (required) | AT17, M1.1 (4) | yes |
| M12 ease not linear (quadratic) (extra) | M1.1 (2) | yes |
| M13 rock amplitude 5 deg instead of 4 (extra) | M1.1 (4) | yes |
| M14 topple does not hold, spring resumes after the ramp (extra) | AT17, M1.1 (4) | yes |

14 of 14 caught.
