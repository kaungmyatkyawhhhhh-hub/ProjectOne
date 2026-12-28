# Cabin kit: a car's inside by numbers

One car = one file `designs/<car>.py`. Examples: `designs/chaser.py`, `designs/ct9a.py` (four doors). Everything is drawn in metres (X right, Y up, Z back, 0 = the car's root). In the game 3 studs = 1 metre; in CarModels 1 stud = 1 metre.

## The next car, step by step
1. **Photos first.** Driver's eye, middle console, door, seats, wheel, vents. Look only, note the links. Write the ten things you would recognise the car by.
2. **The body.** `sh tools/swarm/slot.sh python tools/cabins/blender.py tools/cabins/dump_car.py <doors.fbx> <source.glb> <build/cabins27/<id>/car.npz>`. (`slot.sh` = the queue for every heavy job on this PC, builds too. Start it from `Games/CityLegends`, in the background; one heavy job at a time per helper.) The car must be in `build/moves/parts_in_studio.txt`.
3. **Measure** with `Car('<id>')` from `car.py`: where the glass starts, how far the doors' black backs come in (often a few millimetres different left and right), where the wheel houses are, the middle of the old steering wheel. The new wheel goes to the same height and depth, or the camera moves.
4. **Copy `designs/chaser.py`**, change `ID`, `pictures()` (dials, radio, climate panel, cloth, our own drawing, no maker's marks) and `build()`. Pieces that exist already: see below.
5. `python build.py <car> --fast --check --peek eye,console,doorR,seats` (no Blender). `--fast` leaves out the soft shadows and the rubber seal (2 minutes). Repair until the checks are quiet, then compare with the photos at the same angle: `python pics.py out.jpg 2 900 real=.. ours=..`. Biggest difference first, three rounds at most.
6. `python build.py <car> --check --export` writes the glb, the pictures and the numbers (plain Python). **After the last build every car makes its own five pictures again** (front, back, side, three-quarter, sheet): `python sheetpics.py <id>`, through the queue. Then the vault's `model_gate.py <glb> --max-tris 45000`: LOOK there means a neighbour's pictures or pictures older than the model, so make them again. Add `--look eye,console,doorR` for a Blender picture.
   **Before any upload:** `python ../upload_check.py <pictures>` (`--export` runs it, and stops on a FAIL). LOOK = open the picture, then `--ok "<reason>"`. No code squares, barcodes, web addresses, phone numbers or real names in a picture.
7. Upload `imports/sync/cabins27/<id>_cabin.glb` and the pictures `_c`, `_r`, `_m`; write the ids into a new file `ids.json` here: `{"white": 0, "<id>": {"model": 0, "c": 0, "r": 0, "m": 0}}` (`white` = an all-white picture, it makes the dials glow); `python place.py`; run `CabinPlace27.luau` in Studio with `CAR` set (`MODE = "check"` first).
   **Order in Studio when the car also gets CarFix rows or its moving parts were taken out:** CutMoves undo, CarFix run, CutMoves run, and only then CabinPlace27. A new inside shifts the middle CutMoves measures from by some hundredths: with it in place the wipers aren't found any more (Supra, 28 Dec). A trim on another car's body (Zenith) needs neither rhd_hooks nor screens.
8. In one go with the new inside, never before it:
   - `python rhd_hooks.py --check`, then without `--check`: driver on the right, living needles, warning lamps. Test: `python tools/moves/dials_test.py` (last line PASS).
   - `python screens.py --check`, then without `--check`: living screens, clocks and mirrors. Test: `python tools/moves/screens_test.py` (bad 0).
   - Both take every car that has a model id in `ids.json`, or the ids you name.

## What the game draws itself (every car needs these four)
The old inside had living parts, measured from its steering wheel. A new inside must say where its own ones sit, or they float in the air or go missing.
- **Screens, clock, climate, radio line:** `c.screen(kind, look, *on_pic(frame, w, h, x0, y0, x1, y1), glass=False)`. `on_pic` = a rectangle in mm of a picture you placed. Kinds: `screen`, `seg` (digits), `climate`, `line`, `needle`, `dial`, `round`, `knob`. Paint that place as dark sleeping glass, no numbers and no map, or everything shows twice.
- **Colours:** a look from `tools/moves/screens_data.py`, or your own: `c.look('gdbClock', bg=, fg=, dim=, acc=, lcd=True)`. The name must be new, no other car's.
- **Inside mirror:** comes by itself with `mirror_in(...)` (or `c.mirror(...)`). `part='Detail'` saves one part. The door mirrors follow by themselves.
- **Warning lamps:** `c.lamps(D, W, H, left=(x, y, size), right=..., high=..., ...)` in mm from the dial picture's upper left corner. A car with its own needles has no lamps without it; `build.py` says so and `rhd_hooks.py` refuses. Names: `left right high low hand brake tc tcoff fuel engine battery oil abs airbag belt temp`. Only the lamps the real car has (its old row in `src/client/DashGauges/Live.lua`, `Live.LAMPS`, is a good start). Paint nothing there: a lamp that is off is not seen.

## Pictures: never
No QR, bar or dot codes, web addresses, handles, phone numbers, makers' names or badges, however small: also not on stickers, warning labels, number plates under the glass, radio screens or sun visors. A label is a few plain lines, six at most: ten lines or more side by side count as a barcode, in a cloth pattern too (let neighbouring bundles run different ways). Before every upload: look at `_c.png` at full size, then `python tools/upload_check.py <pictures>`.

## The pieces (kit.py)
| Piece | Call |
|---|---|
| surfaces from section curves | `grid`, `skin` (with holes), `loft`, `plate(outline, depth, bevel, holes)`, `soft` (rounds a line's corners) |
| vents, knobs, lighter | `vent`, `knob`, `lathe_x`, `lighter` |
| radio, climate panel | `din(c, frame, picture, keys=[(x, y, w, h) in mm])`: buttons are cut out of the picture and stand forward |
| wheel, column, key | `steering(R, grip, spokes=3/4, pad)`: grip .0155 = normal, .011 = thin; `lid=True` = seam round the airbag and two horn marks, `wear=.9` = rim rubbed at 10 and 2, `padpart='Pad'` = grained middle (one part more); `column`, `ignition` |
| big plain surfaces | `tone(points, colour, much, size)` instead of one colour: soft clouds, not dead even |
| windscreen edge | `c.glass_band(glass triangles, width=.012, out=.028)`: black band along the edge, reaches out behind the body so no sky shows beside the pillar trim |
| gears, hand brake, pedals | `gear_manual`, `gear_auto`, `handbrake`, `pedal` |
| seats, bench, belts | `seat(style='normal' / 'sporty' / 'bucket')`, `bench`, `belt`; own outline with a built-in head rest: `cushion(..., shape=v -> width)` (see `designs/ct9a.py`) |
| doors | `card` (section from ledge to sill), `on_card`, `door_handle`, `tweeter`, `bezel` |
| roof | `visor`, `roomlamp`, `mirror_in` |

`add(part, shape, colour, frame)`: the part's name decides the material: Hard, Suede, Leather, Carpet, Gloss, Metal, Piano. Detail = everything with the picture. `keep=True` for writing (never mirrored). `Door_R.Hard` = goes into the door. `c.m = -1` draws the next pieces on the other side.

## Rules the checks watch
- **pokes out**: a corner that no point inside the empty car can see lies behind the body. Move it in.
- **flicker**: two faces that look the same way must be at least 3.6 mm apart (`GAP`), or one of them goes: far out on the map corners snap to steps of 1.3 mm, and what is closer than 2.7 mm flickers. `--check` lists each pair with the line of your design file and says FAIL above 25 cm2 in all or 5 cm2 (a stamp) in one spot, where everything within 3 cm counts together: that much stays where two pieces cross. Two level tops crossing at a flat angle flicker over their whole width: let one end inside the other.
- **never seen**: the build leaves out what nobody can see, doors shut or open (behind the dash, under the carpet). You need not trim by hand.
- **rubber seal** (by itself): paint that the seats see, or that one sees through the glass, gets a black skin 3.6 mm in front of it; trim that peeps out through a door gap turns black. A flat strip of a window frame is all rubber or all paint, so look at one picture from outside (`outR`) as well. `c.info['seal'] = False` switches it off.
- **looks inwards**: pieces whose faces are turned to the inside, so you see through them. Right for vents, cup holders and other hollows; anything solid gets `flip()`. (28 Dec, 02:29: the leather arms of `steering()` were wrong in every car; insides built before that need one more build.)
- **bare body seen**: paint or black backs in view from the four seats, with the seal in place. Pink in the test pictures = black backs (black in the game).
- **the old backs in the way**: the body's black backs are cut out of the space where you sit. Lower floor or wider car: `info['room'] = ((x, y, z), (x, y, z), side)` (see `designs/ct9a.py`). Take over from the old inside only what faces the seats: the underside of an old dash lies across the pedals.
- **sight lines to glass**: only head rests, mirror and visors may stand in them.
- At most 45,000 triangles **with** the part `Cover` (the car's own black backs, cut down), and 22 parts without it. Little pieces that stay together go into the same part (`info['merge']`).
- Wheel, `Needle_*`, `Pedal_*`, `GearLever` and the door parts stay parts of their own: the game moves them. So do `StalkTurn` (indicator, lights), `StalkWipe`, `Handbrake` (grip and button, not the boot), `PaddleL/R`. Marks and caps on them belong to the piece itself, never to `Detail`. `python moves.py --check` measures the hinges and says what would stay behind or go through something; it must list 7 pieces for a manual car.
- Never "badge", "logo", "emblem" or "lettering" in a part's name: CarSkin takes those parts out.
- Needle kinds: `speed`, `rpm`, `fuel`, `waterCH` (C to H), `oil` (Fahrenheit). Scales are degrees clockwise from the top.
- Left-hand drive: `--side left`. The same drawing, mirrored, writing still readable. Built and checked, never looked at in the game.
- `python build.py kit_test --fast --peek a,b` shows the pieces the Chaser does not use (sporty and bucket seat, four-spoke and thin wheel, automatic gate). It overwrites the Chaser's test pictures, so build the Chaser again after it.
- Small pieces stand 3.6 to 5 mm above what they lie on, less than the 0.05 studs (17 mm) of the house rule: buttons would float otherwise. Look for flicker in Studio.
