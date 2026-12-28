# Inside of bnw_m4_f82: what the real car looks like

28 Dec 2026. Real car: the two-door F82, 2014 to 2016, driver on the left, six gears by hand. Colours: black with orange-red leather, black carbon.
Our design: `Games/CityLegends/tools/cabins/designs/bnw_m4_f82.py`. No pictures of others here, only links.

**Shared with the four-door `bnw_m3_f80`:** `bnw_f8x.py` (colours, pictures, tools), `bnw_f8x_dash.py` `dash(c)`, `bnw_f8x_wheel.py` `wheel(c)` and `pedals(c)`, `bnw_f8x_console.py` `console(c)`, `bnw_f8x_seat.py` `seat(c, s, x, z, y, rake, pitch)`. Only this car: `bnw_m4_f82_body.py` (roof, pillars, floor, side panels, rear seats, belts) and `bnw_m4_f82_doors.py`.

## Ten things you recognise it by
1. Thick black wheel with three arms, the lower one a thin silver V, a plain round middle, seven keys on each side, one of them red.
2. Two big round dials (speed to 200 left, revs right, red needles) with a small one cut into the outer side of each: fuel left, oil heat right. A dark strip with trip numbers below.
3. A wide flat screen that stands free on the dash.
4. A carbon wedge that runs from the middle vents to the right door and gets thinner.
5. Under it a red leather band that turns down in one piece and becomes the right arm of the console.
6. Radio strip and heater strip with silver lines and round knobs, red start button beside the wheel.
7. Short round gear knob with the pattern on top, loose leather boot; round controller with keys on a carbon tongue; hand brake at the driver's side.
8. High one-piece seats: small head part, wide shoulders, narrow waist, a keyhole-shaped middle with fine holes, a small plain silver plate, black shell behind.
9. Doors: silver line in an arrow shape, red band and red armrest, a big black curved pull handle, round speaker, small speaker behind the mirror.
10. Two rear seats with their own heads, a black tray between them, red side panels with two round speakers.

## Where I looked
- https://www.builtforbackroads.com/listing/2015-bmw-m4-5 (main car: 2015, by hand, orange-red and carbon; dash, both seats through the open doors, console, rear)
- Same site: `2015-bmw-m4-4` (whole door trim), `2015-bmw-m4-3` (dials), `2016-bmw-m4-2` (roof, visors, lamp), `2016-bmw-m4-3`, `2015-bmw-m4`
- Wikimedia Commons, pictures of the F82 and F80 inside

## What was wrong with the old inside
- Right shapes but too few triangles: edges on the wheel, seats and doors.
- Vents, radio, console and switches were smeared flat pictures.
- Everything the same dead black, no stitches, no belts in the rear.
- Real maker's marks on wheel, seats and dials.
- The screen a grey box; an automatic lever; no real pedals and no hand brake.

## Three rounds against the photos
1. Seats inside out, gaps at vents, cups and boot, no gear signs, door tops 2 cm too low, thinning tore the armrest.
2. Shoulders too narrow and head too wide, rear heads too small, tray and door pocket too faint, faces too close at console and door.
3. Door pull too thin, rear pillar edge, door corner at the back.

## What must change in the game (nothing done yet, main session)
Sizes in studs from the car's root.
- `CarSkin.lua` 67 and 184: `LiveF82` and its place go. The dials are now in the cabin, with four needles: add the car to `OWN_NEEDLES` (about line 367): speed `mph`, rpm `rpm`, fuel `share`, oil kind `oil` unit `f`. Pivots and angles are in the export's json.
- `CarSkin.lua` 327 `LOW_ARMS`: look at the hands again, the wheel is new.
- The wheel has two parts: `SteeringWheel_t21_Leather` and `SteeringWheel_t21_Pic` (the keys, with the picture).
- `CarScreensData.lua` 233: screen place and size new, hiding `ScreenLit` is no longer needed, mirror place from the json. Same `ScreenLit` line in `tools/moves/screens_data.py`.
- `CarMovesData.lua` 491: `PaddleL`, `PaddleR` and `Lever = select` go; new are `PedalGas`, `PedalBrake`, `PedalClutch`, `Lever = shift`, `Handbrake = park`, and the two stalks with new axes.
- `CarPhysicsData.lua` 71 says 7 gears, `dct`. The new inside has six gears by hand and three pedals, like the photographed car. Either the car becomes a six-speed or the lever and clutch must be changed: **to decide**.
- `Body_Carbon` in the car's shell still holds two strips of the old inside. They must go (`tools/cars/carfix/bnw_m4_f82.json`), or they show through: `[-0.7, 0.5, -2.36, 1.92, 0.78, -1.93, 19]` and `[-0.06, -0.46, -1.71, 0.53, -0.31, -0.22, 18]`.
- Old parts that go: `old` in the json. The export did not run `place.py`: `CabinPlace27.luau` has no row for this car yet.
- `CarSkin.lua` 453 and 510: when `bnw_m3_f80` gets its own inside from the shared files, these two rows go.

## Result (28 Dec, offline)
- 44,026 triangles with the black backs (limit 45,000), 22 parts and the Cover, 3.8 cm2 of faces too close (limit 25), model gate PASS.
- Compare picture: `Games/CityLegends/build/cabins27/bnw_m4_f82/compare.jpg` (left real, right ours, first row before and after). Purple there = the car's black backs, black in the game.
- Still weaker than the photos: leather and carbon look flat without the game's light, the rear seat's middle is plainer, the door pocket is shallow, the floor mats have no ribs, the head part of the front seats is a little wide.
- Not checked: in Studio, on a phone, hands on the wheel, needles and pedals moving, opening doors.

## In the game (28 Dec, version 3189)
Placed and looked at from the seat at 15:00. The M4 is now a six-speed manual (0 to 60 in 4.1 s), because the new inside has a clutch and a real lever. A darker red leather was tried: the perforated patches in the seat then stand out, so the first red stays. Weak: the red is a little bright in full sun, carbon and leather a bit flat.
