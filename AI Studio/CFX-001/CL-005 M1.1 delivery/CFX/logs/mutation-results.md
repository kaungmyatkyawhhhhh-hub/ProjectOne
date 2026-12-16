# Mutation check (executed 2026-12-17, Lune 0.10.4)

Each row: one deliberate bug put into a copy of the source; the suite was run; a good suite must FAIL. Command: `python tools/mutate.py <lune.exe>` from the CFX folder (about 3 minutes).

| Mutant | Failing cases | Caught |
|---|---|---|
| Container roll sign flipped | AT37 (1) | yes |
| Pendulum acceleration term sign flipped | AT28, unit (2) | yes |
| Targeting offset 3.25 -> 3.0 | AT9/18 (5) | yes |
| Ship roll sign flipped | AT17, unit (3) | yes |
| Pendulum damping removed | AT28 (1) | yes |
| Swing switch does nothing | AT29, unit (2) | yes |
| Pivot height 40 -> 39 | AT31, unit (2) | yes |
| Drop does not snap to the live slot | AT9/18, unit (2) | yes |
| Pendulum clamp leaves outward velocity | unit (1) | yes |

9 of 9 caught. AT1 (determinism) was not the target of any mutant: a deterministic bug passes AT1 by definition; AT1 is checked by its own blindness guard (a different input log must produce different columns).
