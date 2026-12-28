# Outside: bentz_cla45 (2015 CLA 45 AMG, C117, first face, 360 PS)

28 December 2026. Offline work only: nothing uploaded, Studio not touched, `src/` not touched.

## How it was made
- Base: a clean normal CLA without wheels or inside. Doors, bonnet, roof and glass shape are the base's; bumpers, grille, lamps, skirts, diffuser, pipes and boot lip are new.
- Five photos were matched with a camera each, so every new line was drawn on the photo and thrown on to the car.
- Scripts: `Games/CityLegends/tools/newcar/cla45/` (`geo.py` makes the shape, `check.py` looks for wrong light and flicker, `shots.py` makes the pictures) and `tools/newcar/extra_bentz_cla45.py`. Doors: `tools/doors/bentz_cla45.json`.

## The ten biggest differences, biggest first
1. Normal front bumper: now the AMG one, large side intakes with a net, the black winglet over each, the wide middle intake.
2. Diamond-dot grille: now the twin blade with a plain round middle, no sign.
3. Head and rear lamps were white shells: now glass with the parts behind it. Front: projector, bowl, light guide, the brow. Rear: red housing, LED bow, brake cells, reversing strip.
4. Normal rear bumper: now the diffuser with fins, the net band and the side slots.
5. Round pipes: now two square twin pipes.
6. No black splitter: now a gloss black one under the front.
7. Shut lines were shallow grooves in one skin: now open 4 mm gaps with turned-in edges and a black back.
8. Glass, lamps and trim had mixed-up materials: every piece now has its own right part, with the dark panoramic roof and the black window frames.
9. No side skirts: now there, with the black lower edge.
10. No boot lip, parking sensors or wash flaps in the right place: now there.
The star signs in grille and boot, the letters and the plate holder are gone.

## Sizes against the real car (metres)
| | ours | real |
|---|---|---|
| wheelbase | 2.70 | 2.699 |
| length | 4.646 | 4.691 |
| width with mirrors | 2.029 | 2.032 |
| height | 1.429 | 1.416 to 1.432 |

## Checks
- 174,986 triangles without wheels (limit 230,000), biggest part under 17,500. No face lit from the wrong side, none turned, both sides alike.
- Doors: front (with mirror) and rear swing free at 30 and 65 degrees. At 10 degrees about 40 tiny face pairs touch inside the front hinge line, out of sight. Shut: next to no light through the gaps (35 of 675,000 test rays, at the window sill below the mirror and at the edge of the tested area).
- 3D gate: triangles, views and sheet PASS. Shade says FAIL (14 of 47 parts have baked corner shadows): paint, black parts and nets have them; lamp lights, lamp insides, glass, chrome and mirrors were left plain on purpose, because the shadow made the red lamps look black.
- Closer than 3.5 mm, left as they are: the boot lip where it runs into the boot lid (both paint), light pieces on their own base inside the headlamps, black strip on black strip behind the rear door line.
- `shading.py`, `turned.py` and `sides.py` read another file format; the same three tests are in `cla45/check.py`.

## Still different from the real car
- 4.5 cm shorter than the real one (base model's length; the wheelbase is right).
- No windscreen wipers.
- The tow flap in the front bumper keeps the base model's six-cornered shape, the real one is a rounder square.
- Rear lamp: the cells look more like separate blocks than in the photo, where they melt into one red glass.
- The hollow beside the rear side slot has a harder shine at its lower end.
- Diffuser fins are smaller and more even than on the real car.
- With a door open you look into an empty car: the inside comes after this.

## For whoever puts it in the game
- Plates, line for `src/shared/PlateSpots.lua` (worked out from the shape, not yet looked at in Studio):
  `bentz_cla45 = { rear = { 0.1720, 0.0314, 21.8, 0.0669, 0.0305 }, front = { 0.0941, 0.0003, 0.0, 0.0669, 0.0305 } },`
- Wheels (`build/wheels4/bentz_cla45/`): middles at x 0.755 left and right, y -1.35 front and 1.352 rear, z 0.3226.
- `CarLamps.lua`: add `bentz_cla45` to `CARS`, `DAY_STRIP`, `TINT` (xenon) and the LED rear lamps list. The lamp parts already carry the names it looks for (`LampFx_HeadCoreL`, `TurnFL`, `TailL`, `StopL`, `RevL`, `TurnRL`, `MirrorTurnL`, each with R, and `LampFx_Stop` for the high brake lamp).

## Credits
- "CLA-Class" by snowcappedandescrash, Sketchfab, Free Standard licence: https://sketchfab.com/3d-models/none-cfad96d57543486f8d666510ee8c95f1
- Photos only looked at, on Wikimedia Commons: "2014 Mercedes-Benz CLA 45 AMG (C 117) 4MATIC sedan (2015-07-15) 01" and "02", "Mercedes-Benz CLA 45 AMG (54343978759)" and "(54354802959)", "2014 Mercedes CLA 45 AMG (12763406273)".
