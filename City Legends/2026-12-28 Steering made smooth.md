---
tags: [city-legends, driving]
created: 2026-12-28
---
# Steering made smooth (28 Dec 2026)

Owner's tester: "the turning feels weird, can u make it smooth".

**Cause, measured:** a key press threw the front wheels over almost at once (68% of the turn within 0.05 s at 100 mph), and at speed they went further than the tyres can hold, so the nose darted and came back.

**Now** (`ConfigFeel.SteerKey`, `client/Driving/Step.lua`, `shared/CarPhysics.lua`):
- The wheels follow the key like a hand on a wheel: a soft spring without swinging past. Letting go straightens softer still.
- A short tap = a small correction, a held key = full lock after 0.28 to 0.30 s, on a curve.
- At speed, full lock ends where the tyres stop gripping. Off in a drift and with the handbrake.

| 100 mph, sedan | Before | Now |
|---|---|---|
| Kick on pressing (g per second) | 36 | 12 |
| Kick on changing sides | 59 | 20 |
| Fastest 0.05 s of turning in | 68% | about 21% |
| Nose darts past its turn | 1.5x | 1.18x |
| How hard the car turns | same | same |

Test: `python tools/perf/test_steering.py` (158 checks, four new ones called "smooth"). Seen in Studio at about 60 mph: no jumps in the turn.
Trade: the turn is visible 0.12 to 0.17 s after the press; the sedan's deepest drift is 37 degrees instead of 41.
**Still to do:** the tester drives it again. Feels late: lower `Full`/`FullFast`. Feels nervous: lower `Soft`.
