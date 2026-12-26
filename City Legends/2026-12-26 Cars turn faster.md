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
