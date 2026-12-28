# Inside of bnw_m3_f80: what the real car looks like

28 Dec 2026. Real car: the four-door F80, 2014 to 2018, driver on the left, six gears by hand. Colours: black leather with light grey thread, dark carbon, dark grey roof lining.
Our design: `Games/CityLegends/tools/cabins/designs/bnw_m3_f80.py`. No pictures of others here, only links.

**From the two-door `bnw_m4_f82` (16 mm lower here):** dash, wheel, pedals, console, front of the front seats (`bnw_f8x*.py`).
**New, only this car:** `bnw_m3_f80_look.py` (colours, tiles), `_body.py` (roof lining, pillars, floor, sills), `_doors.py` (four doors), `_rear.py` (rear bench, belts, rear vents, backs of the front seats).

## Ten things you recognise it by
1. Thick black wheel with three arms, the lower one a silver V, one red key.
2. Two big round dials with a small one cut into each outer side.
3. Wide flat screen standing free on the dash.
4. Carbon wedge from the middle vents to the right door.
5. Short round gear knob, leather boot, round controller on a carbon tongue, hand brake.
6. High one-piece front seats; behind them a wide smooth spine and a long hollow on each side.
7. Every door has a big curved pull that starts at the trim strip and runs down over the armrest.
8. Map pocket whose lip sweeps to the back of the door.
9. Rear bench with two shaped seats, three small fields of fine holes in each, a raised middle, leather wings up to the doors.
10. Vents for the rear with a heat strip, behind the armrest.

## Where I looked
All on https://www.builtforbackroads.com/listing/ : `2017-bmw-m3` (rear door, bench, seat back), `2018-bmw-m3` (driver's eye), `2016-bmw-m3-2` (whole front from the rear seat, light rear bench), `2015-bmw-m3-3` (dash, front seats, wheel), `2016-bmw-m3-3` (console), `2017-bmw-m3-2`. Plus the four-door pictures already found for the two-door car (all four doors open).

## Repairs against the photos
Two rounds for the look, with a few extra builds in between to close gaps and flicker.
1. Gap between seat and back rest, cushion too narrow, rear heads too square, speakers and fine holes not visible, door lever lost in its cup, too many triangles.
2. Red paint showing at the rear corner beside the bench and beside the B-pillar, teeth along the windscreen pillar, door pocket too close to the card, dash underside too close to the car's black footrest.

## Result (offline)
- 44,072 triangles (limit 45,000), 22 parts, no Cover part.
- Faces too close: 19.1 cm2 (limit 25), biggest spot 4.9 cm2 (limit 5): both pass, but only just.
- Model gate PASS. Picture check 0 FAIL, one LOOK (it only read our own key words).
- Seven moving pieces: two stalks, three pedals, lever, hand brake.
- Not judged yet by somebody who did not build it.
- Compare picture (ours is drawn a little brighter than it will be): `Games/CityLegends/build/cabins27/bnw_m3_f80/compare.jpg`.

## What must change in the game (nothing done yet, main session)
- `CarMovesData.lua`, block `bnw_m3_f80` (empty now), or run `python tools/cabins/moves.py`:
```lua
		StalkTurn = { drv = "stalk", axis = { 0, -0.3584, -0.9336 }, axis2 = { 0, 0.9336, -0.3584 } },
		StalkWipe = { drv = "wipestalk", axis = { 0, -0.3584, -0.9336 }, axis2 = { 0, -0.9336, 0.3584 } },
		PedalGas = { drv = "gas", deg = 13 },
		PedalBrake = { drv = "brake", deg = 9 },
		PedalClutch = { drv = "clutch", deg = 15 },
		Lever = { drv = "shift" },
		Handbrake = { drv = "park", deg = 20 },
```
- `CarSkin.lua` `OWN_NEEDLES`: the same four rows as `bnw_m4_f82` (measured from the wheel, the numbers are equal; they are also in the export's json).
- `CarSkin.lua`: these go: `bnw_m3_f80 = "BMWF80"` (54), `bnw_m3_f80 = { from = "bnw_m3_e92_cabin", rear = 1.8 }` (499), `bnw_m3_f80 = "BMWM"` (555). Line numbers of 28 Dec. Look whether it needs `LOW_ARMS` (316), as the two-door has.
- `CarScreensData.lua`: new block. Screen `look = "f82"`, `at = v(0.37, 0.104, -0.2783)`, `face = v(0, 0.0995, 0.995)`, `w = 0.2276`, `h = 0.0838`, `push = 0.0036`. Inside mirror `at = v(0.366, 0.353, 0.015)`, `face = v(-0.1567, -0.1273, 0.9794)`, `w = 0.251`, `h = 0.051`, `push = 0.002`, `o = "059403960198009900990099009900990099019803960594"`. Door mirrors: measure with `tools/cabins/screens.py`.
- No digital speed here: `living.lamps.texts` is not used, the dials have needles.
- `CarPhysicsData.lua` 69 says 7 gears, `dct`. This inside has a clutch and a six-speed lever: make it the row of `bnw_m4_f82` (`gears = 6, box = "manual", shift = 0.35, z60 = 4.1`), or say otherwise. `Cars.lua` 104 shows the 0 to 60 time too.
- `CabinPlace27.luau` has no row yet: `place.py` was not run on purpose.
- The car's own black backs (`Body_JambCover_p1` and those on the doors) must stay: they close the bottom of the cup holders and the window frames.

## Still weaker than the photos
- Everything reads as one matte dark grey. In the photos leather shines, soft plastic is duller and metal is bright. Our roughness differs, but the offline picture hardly shows it: judge it in Studio first.
- Metal (door levers, vent frames, trim line) is dull on purpose, so it does not turn white in the game. If it looks like grey plastic there, make it lighter.
- Carbon weave is coarser and louder than the real glossy one, most of all on the thin strip of the doors.
- Front seats: the shaped middle and the shoulders are flatter than the real ones.
- Rear bench: right parts, but tight and flat. No soft folds, and the shaped middle of the back rest has straight corners.
- Rear vents have lying slats, the real ones have upright rods.
- Seen from outside with a door open, some thin black strips along the windscreen pillar have a toothed edge. In the pictures the paint was left out, so it is not known whether this shows on the real car body.
- A few millimetres of red paint can still show at the rear corner of the rear side window and at the lower door frame line.
- Not checked: in Studio, on a phone, hands on the wheel, needles and pedals moving, doors opening and closing.
