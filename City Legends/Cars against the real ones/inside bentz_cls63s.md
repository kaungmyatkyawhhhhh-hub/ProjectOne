# Inside of bentz_cls63s (the low four-door coupe, 2012 to 2014)

Built offline 28 Dec 2026, driver on the LEFT. Not in Studio yet. Design: `Games/CityLegends/tools/cabins/designs/bentz_cls63s.py` (with `_pics`, `_dash`, `_wheel`, `_console`, `_seats`, `_doors`, `_shell`, `_mats`). Build: `python build/cabins27/bentz_cls63s/run.py bentz_cls63s --side left --check --export` (build.py that leaves the shared `CabinPlace27.luau` alone; `build/` is only on this PC). Real and ours side by side, ten views: `build/cabins27/bentz_cls63s/compare.jpg`.

**Colour set:** one real 2013 car: red and black leather, black suede roof, dark carbon.

## What a fan knows it by
Wide low dash with one carbon band, screen sunk in it, four square metal vents, square clock in the middle, three tubes with five dials, number keys and a big knob, short lever with round keys beside it, flat-bottomed wheel, two single rear seats with a console between, frameless doors with a carbon spear.

## Three rounds against the photos
1. **Places** (photo camera solved from about 25 points): wheel and dials up to 2 cm too low, band too low at the ends, climate panel and console at the wrong height. Moved.
2. **Doors:** the left door's carbon and loudspeakers lay the wrong way round, the seat keys read backwards. The dial hood cut off the top of the speedometer. A hole in the floor beside the rear seats.
3. **Edges:** torn line between red and black on the seats, dial rings cut off below, front seat sides too flat (raised 35%, still too flat), end vents flickering against the band.

- **Lesson:** `keep=True` in the kit turns a shape round on the mirrored door. Fine for a rectangle; anything lopsided needs its x turned first (`meshed()` in `_doors`).

## Repair round (28 Dec)
- **Front seats:** shoulders nearly as wide as the seat, higher side cushions that roll over in a curve, red over the roll, rounded front corners, thread beside the middle panel and across the shoulder, pillow-shaped head rests.
- **Door handle:** one smooth skin in the real sweeping shape. The well around it is rounder.
- **Carbon:** the LFA's 2 x 2 twill, bundles of 3 mm, roughness .07, on dash band and doors.
- **Leather:** fine grain, thin creases, uneven shine, repeats every 48 mm (seats, arm rests, red door panels).
- **Wheel:** the silver V closes at the bottom, in front of the rim, with a dark insert.
- **Door rubber:** corners behind the body are drawn back in front of it: 191 points poked out, now 32, at most 1.1 cm (roof lining, not rubber; rubber on the left door at most 2 mm).
- **Lesson:** a sewn seam lies 3.7 mm above the leather and the baked shade put dark smudges under it. `_mats.hook()` measures the shade from 4.8 mm. It wraps `seal` and `shade` of build.py while this car builds; the shared file is not changed.

## Numbers
44,889 triangles, 22 parts. Flicker 12.0 cm2 (limit 25), biggest spot 2.6 (limit 5). 3D gate: PASS. Pictures: 0 FAIL, 1 LOOK (ordinary dial figures and key words; looked at full size, no maker's name, no code).
**`old` in the json is empty on purpose:** the new body (`imports/new_cars/bentz_cls63s.fbx`) has no inside parts and no steering wheel to take out. If the inside ever goes into the earlier car model, its old parts must be listed first.

## Still looks like a game
- Seats: seams are thin lines, not deep padded folds; the perforation fades from a distance; the inner side cushions almost touch the arm rest (a dark gap in the photo).
- Door panels are flat with hard corners; the real red panel has slanted sewn folds and the pocket is a soft shape.
- The seat keys in the door are drawn, not raised. The carbon does not mirror like the lacquered one in our test light.
- Black leather, dash and lacquer plate look alike: too even, too little gloss. Cup holders shallow.
- Dial rings show corners close up. Window and overhead keys share one simple drawing.

## Not checked
- Nothing seen in Studio: light, open doors, moving needles, screen, clock hands, hands on the wheel.
- Purple in our pictures is the body's own black backing (black in the game). The check still counts 1,154 sight lines from the seats to bare body, mostly thin strips along the windows; not all were looked at.
- The door rubber was only measured, not looked at from outside.
- Moving pieces: `moves.py --check` skips this car until it has a block in `src/client/CarMovesData.lua`. **Add that block first**, or `moves.py` cannot measure it.
- Nobody but the builder has judged it.

## Photos (not saved here)
- https://bringatrailer.com/listing/2013-mercedes-benz-cls63-amg-8/ (main source)
- https://bringatrailer.com/listing/2013-mercedes-benz-cls63-amg-6/
- https://bringatrailer.com/listing/2014-mercedes-benz-cls63-amg-2/
