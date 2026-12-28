# Inside of toyoka_ae86 (the light rear-drive coupe of 1985)

Built 28 Dec 2026, driver on the RIGHT, 5-speed manual. Design: `Games/CityLegends/tools/cabins/designs/toyoka_ae86.py`. Pictures of the real car stay in `build/`, not here.

**Trim:** the early GT version of 1983 to 1985 with the maroon and red inside and round dials. (The black inside with orange numbers belongs to the later model, the green digital dials were an extra.)

## Ten things a fan knows it by
1. Dark maroon dash, wide and smooth. Beside the dials two satin grey boxes, each with a round vent on top and a big round knob below: wipers left, lamps right.
2. A long flat dial opening: 0 to 180 km/h left, 0 to 8 right. White marks, amber from 100, cream needles, three small bars (fuel left, oil and temperature right).
3. Three-spoke leather wheel without an airbag: big black shield in the middle, flat silver spokes. Ours has no letters.
4. Clock in its own frame above two square vents.
5. Bright red glove box and red lower dash.
6. Black middle box with slides instead of round climate knobs, round speaker grille, tray, lighter; radio with equalizer below it, between two sloping maroon legs.
7. Tall rubber gear boot in steps, black knob.
8. Hand brake on a low console between the seats.
9. Front seats: dark brown cushion with long ribs, bright red back with four ribs and side wings, dark vinyl shoulders and a separate wide head rest with a gap under it. Same colours on the back bench.
10. Doors: dark top and bottom, long red panel with the arm rest growing out of it, black square handle, window crank, pocket low in front.

## How it was made
- The source model already had the real shapes. `Old` lays its pieces onto the game's size (measured on the left door glass, factor 1.590) and each piece gets the real colour. New: dial face and needles, climate and radio drawings, switch signs, knob scales, wheel seam, lever pattern, pedal ribs, mats.
- `paint()` lays a drawing straight on the piece that is already there: nothing lies on top, so nothing can flicker.
- `slim()` makes 122,000 triangles into about 42,000. How much a piece may change depends on how near the eye comes to it.
- **The door rubbers of this car are in the parts called "Chrome".** The seal in `build.py` did not know that and put black splinters on the red door posts. The design now tells it (`Body_TrimChrome`).
- The inside mirror's glass is in the car's chrome part too, so it stays; only the living picture is laid on it.
- The door cards stand 3 mm further in than in the source: the doors' own black backs lie right behind them.

## Moving pieces
Wheel, five needles, three pedals, gear lever, hand brake, the one stalk on the right (indicator and beam). **There is no wiper stalk:** the real car has the big knob left of the dials for that, so `moves.py` lists 6 pieces, not 7.

## Photos
- https://fupo.jp/wp-content/uploads/2020/04/DSC05563_2.jpg (maroon inside, round dials; radio, mats and wheel pad are not original)
- https://www.pinterest.com/pin/561401909771745518 (brochure page of the dash; digital dials)
- https://paultan.org/2023/08/04/ (article on the black special edition of 1986: shapes, not colours)
- https://www.toprankglobal.jp (vehicle 36515: through the open doors; other seats)
- https://justjdmimports.com (front seat of the early trim)
- https://qrgarage.ca/2009/08/seat02.jpg (brochure page of the seats)
- https://banpei.net/2013/06/05/ae86-trivia-ae86-and-ae85-gauge-clusters-2 (early dial face)
- https://www.ebay.com/itm/376971865601 (maroon dash)
- Picture search for Japanese auctions of early red door cards and back seats

## Result and weak points
- 44,844 triangles with the cover (limit 45,000), 22 parts. Flicker 19.3 cm2, biggest spot 3.1 cm2: both pass. Four compare rounds done offline.
- Changed after round 1: dials larger and darker, brighter red, readable climate signs with the blue and green keys. After round 2: finer vents, white line on the two big knobs.
- **Repair round (28 Dec):** rubber strips pulled inside the body (`tuck`: 95 points outside before, 0 now), door ledges closed with thin black skins (`ledge`), six real blades in each middle vent, even carpet in the carpet material.
- `build.py` still counts 42 sight lines on bare body. It also counts black backs that the game does not draw; drawn as in the game, the door ledge shows no paint or daylight. Left over: a sliver low beside the left back seat, and paint in the shut door's rear gap. The roof looks dark, and the maroon edge of the dash is a little jagged by the clock.
- Not seen in the game yet: light at night, moving needles, dial lamps, the clock, edges that exist only in Studio.
- For the main session: add `toyoka_ae86` to the right-hand lists (`rhd_hooks.py`, `CarBuilder.RIGHT_HAND`) if it is not there.

## In the game (28 Dec, version 3184)
Seen in a Play from the driver's seat: right-hand wheel, red panels, orange numbers past 100, clock and needles live.
Not checked: doors open, night, a phone, a judge who did not build it.
