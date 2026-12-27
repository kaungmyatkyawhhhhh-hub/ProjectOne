# Cabin kit: a car's inside by numbers

One car = one file `designs/<car>.py`. Example: `designs/chaser.py`. Everything is drawn in metres (X right, Y up, Z back, 0 = the car's root). In the game 3 studs = 1 metre; in CarModels 1 stud = 1 metre.

## The next car, step by step
1. **Photos first.** Driver's eye, middle console, door, seats, wheel, vents. Look only, note the links. Write the ten things you would recognise the car by.
2. **The body.** `blender.py dump_car.py <doors.fbx> <source.glb> <build/cabins27/<id>/car.npz>`. The car must be in `build/moves/parts_in_studio.txt`.
3. **Measure** with `Car('<id>')` from `car.py`: where the glass starts, how far the doors' black backs come in (often a few millimetres different left and right), where the wheel houses are, the middle of the old steering wheel. The new wheel goes to the same height and depth, or the camera moves.
4. **Copy `designs/chaser.py`**, change `ID`, `pictures()` (dials, radio, climate panel, cloth, our own drawing, no maker's marks) and `build()`. Pieces that exist already: see below.
5. `python build.py <car> --fast --check --peek eye,console,doorR,seats` (no Blender, no lock). Repair until the checks are quiet, then compare with the photos at the same angle: `python pics.py out.jpg 2 900 real=.. ours=..`. Biggest difference first, three rounds at most.
6. `python build.py <car> --check --export` writes the glb, the pictures and the numbers (plain Python, no lock). `python sheetpics.py <id>` draws the pictures the gate wants, then the vault's `model_gate.py <glb> --max-tris 45000`. Add `--look eye,console,doorR` for a Blender picture (it waits for `build/swarm/heavy.lock` itself).
7. Upload `imports/sync/cabins27/<id>_cabin.glb` and the pictures `_c`, `_r`, `_m`; write the ids into a new file `ids.json` here: `{"white": 0, "<id>": {"model": 0, "c": 0, "r": 0, "m": 0}}` (`white` = an all-white picture, it makes the dials glow); `python place.py`; run `CabinPlace27.luau` in Studio with `CAR` set (`MODE = "check"` first).
8. `python rhd_hooks.py --check`, then without `--check`: driver on the right, living needles.

## The pieces (kit.py)
| Piece | Call |
|---|---|
| surfaces from section curves | `grid`, `skin` (with holes), `loft`, `plate(outline, depth, bevel, holes)`, `soft` (rounds a line's corners) |
| vents, knobs, lighter | `vent`, `knob`, `lathe_x`, `lighter` |
| radio, climate panel | `din(c, frame, picture, keys=[(x, y, w, h) in mm])`: buttons are cut out of the picture and stand forward |
| wheel, column, key | `steering(R, grip, spokes=3/4, pad)`: grip .0155 = normal, .011 = thin; `column`, `ignition` |
| gears, hand brake, pedals | `gear_manual`, `gear_auto`, `handbrake`, `pedal` |
| seats, bench, belts | `seat(style='normal' / 'sporty' / 'bucket')`, `bench`, `belt` |
| doors | `card` (section from ledge to sill), `on_card`, `door_handle`, `tweeter`, `bezel` |
| roof | `visor`, `roomlamp`, `mirror_in` |

`add(part, shape, colour, frame)`: the part's name decides the material: Hard, Suede, Leather, Carpet, Gloss, Metal, Piano. Detail = everything with the picture. `keep=True` for writing (never mirrored). `Door_R.Hard` = goes into the door. `c.m = -1` draws the next pieces on the other side.

## Rules the checks watch
- **pokes out**: a corner that no point inside the empty car can see lies behind the body. Move it in.
- **faces in one place**: closer than 0.8 mm, same direction = flicker. Move one by 1.5 mm or more.
- **bare body seen**: paint or black backs in view from the four seats. Pink in the test pictures = black backs (black in the game).
- **sight lines to glass**: only head rests, mirror and visors may stand in them.
- At most 45,000 triangles and 22 parts. The part `Cover` (the car's own black backs, cut down) is counted apart and comes on top: the Chaser is 41,096 in 22 parts, with `Cover` 48,099 in 23, so the gate says FAIL on size for the whole file. Little pieces that stay together go into the same part (`info['merge']`).
- Wheel, `Needle_*`, `Pedal_*`, `GearLever` and the door parts stay parts of their own: the game moves them.
- Never "badge", "logo", "emblem" or "lettering" in a part's name: CarSkin takes those parts out.
- Needle kinds: `speed`, `rpm`, `fuel`, `waterCH` (C to H), `oil` (Fahrenheit). Scales are degrees clockwise from the top.
- Left-hand drive: `--side left`. The same drawing, mirrored, writing still readable. Built and checked, never looked at in the game.
- `python build.py kit_test --fast --peek a,b` shows the pieces the Chaser does not use (sporty and bucket seat, four-spoke and thin wheel, automatic gate). It overwrites the Chaser's test pictures, so build the Chaser again after it.
- Small pieces stand 1.5 to 5 mm above what they lie on, less than the 0.05 studs (17 mm) of the house rule: buttons would float otherwise. Look for flicker in Studio.
