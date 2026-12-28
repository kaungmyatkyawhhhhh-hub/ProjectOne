# Outside: bentz_cls63s (the 2011 to 2014 car, first face)

28 Dec 2026. The base was a good normal CLS 250 model. Everything that makes the 63 a 63 is new. Not in Studio yet. The inside comes later.

## What changed
- **Gone:** the star in the grille, on the bonnet and on the boot; three slats; the chrome lines on the wings, doors and rear bumper (the 63 does not have them); the old pipes and fog lamps; the wheel bolts left in the arches. No lettering anywhere.
- **Inside pieces** (belts, mirror, dash) are out of this file, in `build/new4/bentz_cls63s/inside_leftover.blend`, for the inside helper.
- **Front:** new bumper with the wide lower opening, the big side intakes, a strip of LED cells above each intake, black front lip, wire nets, the double blade and a plain round piece without a sign.
- **Headlamps:** the arrow of LED dots (33 a side), round lenses, projector; the light parts carry the names the game reads.
- **Rear:** bumper with its ledge, black diffuser with four fins and the middle lamp, four square pipes, small boot lip.
- **Sides:** the 63's skirts. Wipers park for a left-hand-drive car.
- **Doors:** four doors, windows and mirrors go with them. Front opens 65 degrees, rear 62.

## Sizes against the real car
| | real | ours |
|---|---|---|
| length | 4.996 m | 4.970 m |
| width without mirrors | 1.881 m | 1.888 m |
| height | 1.411 m | 1.417 m |
| wheelbase | 2.874 m | 2.874 m |

## Plates (for `src/shared/PlateSpots.lua`, not put in yet)
`bentz_cls63s = { rear = { 0.1610, 0.0259, 8.3, 0.0664, 0.0302 }, front = { 0.0781, 0.0035, 0.0, 0.0664, 0.0302 } },`

Measured on the model with rays, not yet tried with `PlateScan.luau` in Studio.

## Checks (28 Dec, on the final files)
- 100,604 triangles, largest part 13,423, no part name with a maker's word.
- Doors against the body: nothing touches from 20 to 65 degrees. At 10 degrees the bottom of the rear doors still brushes the sill (about 20 small faces a side).
- Doors shut: 1 of 52,980 rays a side comes through, at the foot of the front door. Before the last repair 50 did.
- Faces turned the wrong way: none left on the paint, 195 were repaired.
- **The 3.5 mm rule is not fully met.** Left over: the black door backs made by `doors.py` lie 1 mm behind the paint (its normal setting), the boot lip runs out flat on the boot, skirt and sill touch at the bottom, and the strip in the mirrors is about 20 cm2 too close to the paint and its glass. Mostly the same colour on itself or hidden with the doors shut. Look at the mirrors and the open doors in Studio.
- `model_gate.py`: FAIL on Shade, Sheet and Views. It asks for baked shadows, a design sheet and four named pictures, which this car made from photos does not have. No shape test failed.
- `tools/cars/shading.py`, `turned.py` and `sides.py` read another folder, so their rules were run through `tools/newcar/cls63/check.py`. Left over: 6 faces with wrong light (0.003 m2).

## Still different from the real one
- The real car has a small crease with lettering behind the front wheel. We have neither.
- The cheek between grille and headlamp is a little softer than the real one, and catches a rounder highlight.
- The wheel arch edges are made of straight pieces (from the base). In a close-up you can see it, and there is a 3 to 4 mm step where the new bumper starts.
- The paint in our pictures is plainer than real metallic paint. That is our picture's light and paint, not the shape.
- Only the builder has looked at it. Nobody has done the blind "real or game" test.

## Files
`imports/new_cars/bentz_cls63s.blend`, `.fbx`, `bentz_cls63s_doors.fbx`; script `tools/newcar/extra_bentz_cls63s.py` with `tools/newcar/cls63/`; door job `tools/doors/bentz_cls63s.json`; pictures next to the photos: `build/new4/bentz_cls63s/compare.jpg` (stays offline: signs and plates in the photos).

## Credits
Base model: CLS 250 CDI by tonielpro520, CC Attribution, https://sketchfab.com/3d-models/none-f678c30cbe14447ab8ce92d37a301f4c . Changed by us.
