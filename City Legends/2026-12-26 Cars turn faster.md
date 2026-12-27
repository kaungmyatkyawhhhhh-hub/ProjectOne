# Cars turn faster (26 Dec 2026)

Owner: "also cars should turn faster".

| 90 degree turn, starter car | before | now |
|---|---|---|
| 40 mph | 2.15 s | 1.58 s |
| 60 mph | 3.32 s | 2.42 s |
| 80 mph | 4.38 s | 3.22 s |

The circle is about a quarter tighter. Sliding stays about the same, and a quick left-right at 40, 80 and 130 mph still ends straight (four kinds of car, worked out in a copy of the physics in Python).

Numbers, all in `shared/ConfigFeel.lua`: `SteerRate = 9` (the wheel turns in faster, was 6), `Axle.CornerK = 1.35` (more grip in a corner, not while drifting), `Axle.YawQuick = 0.8` (the body swings round more easily). Used in `CarPhysics.lua` and `Driving/Step.lua`.

Driven once by script (26 Dec, starter car, about 50 studs a second): left and right swing at about 50 degrees a second, straight again in 0.3 s, no wobble. **Nobody has felt it by hand yet.**

Too twitchy? Lower `CornerK` to 1.2 first. Drifting is untouched.

Same day: the "CAR LEVEL n" pop-up after a race and its "+n CP" line are gone (owner: "remove the car level up pop up"). The player's own LEVEL band stays.

## Part 2: small taps, launch control, slopes (27 Dec 2026)

Owner: "make it easier to microsteer ... when i steer and i press A or D, it turns alot but when i start picking up speed ... it turns so slow". "the launch control doesnt even launch". "when going to like slopes ... the car doesnt slope down and it just levitates with a straight angle".

**Worked out in a copy of the real scripts outside Studio (`python tools/perf/test_steering.py`, 142 points, about 20 s). Not driven in Studio and not felt by anyone yet.**

| Steering, sports coupe | live, before 26 Dec | 26 Dec | now |
|---|---|---|---|
| tap of 0.08 s at 20 / 40 / 60 mph | 6.0 / 9.3 / 9.9 degrees | 5.9 / 9.0 / 9.9 | 1.0 / 1.5 / 1.5 |
| key held at 80 mph | 23 degrees a second | 30 | 39 |
| held at 130 mph | 14 | 18 | 27 |
| held at 180 mph (this car: 149) | 12 | 16 | 24 |

- **Taps:** a key was all or nothing. Now the time it is held says how much: a tap opens the steering 8%, full after 0.3 s (0.18 s when fast). Controller sticks and Studio's `TestSteer` don't go through this.
- **At speed** the tyres' grip was the limit, not the steering. They hold up to twice as much from 31 to 110 mph, not while drifting.
- **Launch control** did launch, but gave only 0.05 to 0.15 s: the brake faded out slowly and traction control cut the extra pull. Now 0.42 to 0.55 s quicker to 60 mph (front-drive 0.36). Phones could not hold GAS and BRAKE with one thumb: a LAUNCH button shows when the car stands still. Hold it, let go.
- **Slopes:** the body was eased towards the road a third of a second late, and went level when a wheel's ray missed. Now it lies on the road under its four wheels at once; only kerbs and studs are smoothed.

| Slope, starter car, worst of 10 / 40 / 100 mph at 30 and 60 fps | old | now |
|---|---|---|
| over the top, 12% | 13 degrees off, 3.2 studs of air | 1.3 degrees, none |
| ramp down, 30% | 16.7 degrees, 4.7 studs | 2.4 degrees, none |
| a real flyover, 10% | 4.9 degrees | 0.5 degrees |

Numbers to turn, all in `shared/ConfigFeel.lua`: tap too strong or weak = `SteerKey.Tap`, `TapFast`; too twitchy at speed = `Axle.CornerFast` (2), then `SteerKey.FullFast` (0.18); launch = `LaunchPush` (2.5); slopes = `Road` (`Hold` lower = the car flies sooner over a crest), kerbs = `LiftEase`, `OneEase`.

**Lesson:** a value that is eased is always late. Take a slope over at once and ease only what is really a step.
