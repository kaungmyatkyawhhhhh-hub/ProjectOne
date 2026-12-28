# Inside of bentz_g63 (the square off-roader, 2013 to 2015)

Built offline 28 Dec 2026, driver on the LEFT. Not in Studio yet. Design: `Games/CityLegends/tools/cabins/designs/bentz_g63.py`. Build it with its own starter: `python build/cabins27/bentz_g63/run.py bentz_g63 --side left --check --export` (see "Why its own starter"). Pictures of the real car stay in `build/`, not here.

**Colour set:** one real car, the 2015 "Edition 463": black above, saddle brown below, orange thread, dark carbon in the middle.

## Ten things a fan knows it by
1. High, upright, flat dash; the hood over the dials is a big black arch.
2. A free-standing screen on top of the middle, like a tablet in a silver edge.
3. Two deep dials in wide silver rings, a small colour display between them, a small strip with P R N D above it.
4. Three silver keys in a row for the three locks, numbered 3, 1, 2, high in the middle.
5. One big carbon frame round vents, lock keys, radio and nine silver keys.
6. **The air vents are RECTANGULAR**, with slats and a silver tab. (The order said round ones; every photo shows square ones, so the photos won.)
7. Wheel with a flat bottom, holed leather at the sides, silver key panels at 9 and 3, two silver legs down, silver shift tabs.
8. Short fat gear lever on a silver plate with a P key, a ribbed silver turning knob behind it, hand brake beside it on the driver's side.
9. Long grab handle with a carbon strip across the passenger's side.
10. Seats with sewn diamonds; the seat switches sit as a small drawn seat on the door, above the chrome lever; a bent pull handle joins the ledge and the arm rest.

## What was wrong and got repaired
- **Round 1:** steering wheel 2 cm too low and too round below, screen 1.2 cm too high (measured by solving the photo's camera from 20 known points). Carbon was white instead of nearly black. Gaps under the bench, behind the arm rest and beside the wheel boxes.
- **Round 2:** the bench cushion looked away from you (invisible). The diamonds on the left doors broke into stripes. Holes between the dial hood and the dash, and beside the middle console.
- **Round 3:** gear lever too small and thin, dial rings too dull, head rests 1.6 cm too high, a hole on top of the seat backs, a brown slit in the split of the bench. Real and ours side by side, nine views: `build/cabins27/bentz_g63/compare.jpg`.
- **Lesson:** on a mirrored door the corners of each face turn round, so the net of a tiled picture must turn with them (`sewn()` in the design). Otherwise the pattern breaks on one side of the car only.
- **Lesson:** solve the photo's camera (`scipy`, 20 points) before moving anything: it says in millimetres which piece is wrong.
- **Lesson:** look at every new inside from the boot and from the back seat too. All the holes were there.
- **Lesson:** `upload_check.py` read "160 180 200" on the speed dial as a phone number and said FAIL. Smaller figures, with 180 a little higher, pass.

## Numbers
41,770 triangles in 22 parts. Flicker 14.1 cm2 (limit 25), biggest spot 2.9 cm2 (limit 5). 3D gate: PASS. Pictures: no FAIL, two LOOK (a round A sign on a key, seen enlarged, harmless; and a row of figures in the shine picture). Moving pieces measured: wheel, turn stalk, gear lever, hand brake, two pedals, two shift tabs, three needles.

## Still not real
- The temperature needle is painted on (22 parts was the limit). The dial faces are a bit smaller in their rings than in the photo.
- The real gear lever has an open loop under its leather cap, ours is closed. The carbon has no deep gloss. The holes in the wheel's leather are missing.
- Head rests are too bulky from behind; the real seat backs have more seams. No sun roof, no screens for the back seats.
- The stalk for the wipers is missing (the real car has them on the one left stalk).
- Small slivers of the car's paint show beside the bench when you look in from the boot.
- The door frames round the windows are the body's own black backs (pink in our test pictures), flat black.

## Why its own starter
(It sits in `build/`, so only on this PC, not on GitHub.) `run.py` does two things `build.py` does not: it leaves the shared `CabinPlace27.luau` alone, and it lays the black rubber skin 6 mm in front of the paint instead of 3.6, because this body already has door rubbers at 3 mm. The plain `build.py` gives 230 cm2 of flicker on this car.

## When it goes into the game
- **Give the car a block in `src/client/CarMovesData.lua` first.** The export is already in `imports/sync/cabins27/`; without that block `python tools/cabins/moves.py` stops for ALL cars. The next export of any other car will also write this car into `CabinPlace27.luau`.
- `tools/cabins/car.py` got two lines: a car that is not in Studio yet takes its part list from `build/cabins27/<id>/studio.txt` (made by `tools/newcar/npz_for_cabin.py`).

## Not checked
Nothing was seen in Studio: the light, open doors, moving needles, the map on the screen, the hands on the wheel. Nobody but the builder has judged it yet.

## Photos
- autoexpress.co.uk: "Mercedes-AMG G63 Edition 463 review" pictures, https://www.autoexpress.co.uk/mercedes/g-class/92883/mercedes-amg-g63-edition-463-review-pictures (driver's view, dials, lock keys, lever, seat switches, boot): the main source
- evo.co.uk: https://www.evo.co.uk/reviews/18068/mercedes-amg-g63-2012-2018-review (from the back seat, front door)
- evo.co.uk, pages under /mercedes/g-class/ 12445, 12430, 13051 (official pictures: seats, whole dash)
- The first idea of the rear bench, rear doors, tailgate and roof lamp came partly from pictures on an auction site that does not want automatic readers. They were set aside and not used for comparing, so those pieces are the least sure.
