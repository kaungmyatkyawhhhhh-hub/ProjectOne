# Inside of bentz_cla45 (the small four-door coupe, 2014 to 2016)

Built offline 28 Dec 2026, driver on the LEFT. **Not in Studio yet, not seen in the game's own light.** Design: `Games/CityLegends/tools/cabins/designs/bentz_cla45.py`, with `bentz_cla45_body.py` (seats, doors, roof) and `bentz_cla45_pics.py` (drawings). Export set: `Games/CityLegends/imports/sync/cabins27/bentz_cla45*`. Pictures of the real car stay in `build/`, not here.

**Colour set:** black leather with ribbed black suede, red thread, red belts (one real 2014 car), with the carbon dash panel of the press car.

## What a fan knows it by
1. Five round vents with metal rings and a cross inside: three in the middle, one at each end.
2. A free-standing screen on top of the dash.
3. One carbon panel across the whole dash, behind the vents.
4. Two dials in chrome rings, a colour display between them, a small P R N D strip above.
5. Wheel with a flat bottom, three silver spokes, silver shift paddles. The centre is plain.
6. Short gear lever in a silver-edged plate, turning knob and cup holder behind it.
7. Sport seats with the head rest grown on and a slot through the back.
8. Seat switches on the door, beside the handle.

## What was wrong and got repaired
- **Round 1:** colours too light, gaps at the dash ends and the dial hood, red lines instead of real seams, 1,456 cm2 of flickering faces.
- **Round 2:** the rear cushion was inside out, a filler hid the lower third of the dials, an open gap beside the rear bench.
- **Round 3:** cup holder round instead of long, rear arm rest too straight, dial rings too narrow, plastics still too grey, light gaps behind the rear bench.
- Real and ours side by side, ten views: `Games/CityLegends/build/cabins27/bentz_cla45/compare.jpg`.
- **Lesson:** `upload_check.py` read "200 220 240" on the speed dial as a phone number and said FAIL. Smaller figures (3.2 mm instead of 3.9) pass. The G63 had the same fault.

## Numbers
40,690 triangles with cover (the gate counts 40,714), 22 parts: the limit, none to spare. Flicker 7.0 cm2 (limit 25), biggest spot 2.2 cm2 (limit 5). 3D gate: PASS. Pictures: 2 PASS, 1 LOOK, no FAIL. The LOOK is plain key and dial text; I looked at it at full size and found no code or maker's name. It is not signed off with `--ok` yet.

## Still not real
- The dash is flatter and greyer than in the photos. The real panel sweeps in a curve, ours is nearly a straight band.
- A plain, flat surface shows under the dials. The dials are smaller in their hood than in the photo.
- The wheel's spokes are one flat grey. Its red cross stitch and holed leather are hardly visible.
- Leather and plastic look too alike from the driver's seat. The rear bench has weak side bolsters and small head rests.
- Rear doors: the lower pocket and holed speaker panel are much simpler than the real ones.
- The temperature needle is painted on (part limit).

## For whoever places it
- Moving parts found by the hinge measuring: turn stalk, gear lever, two pedals, two paddles. Three needles and the wheel are their own parts. No second stalk, clutch or hand brake lever.
- `hinges.json`, `ids.json` and `CabinPlace27.luau` were not touched, so the car is not in them yet.
- The body check lists 151 points that stick out, at most 13 mm: nearly all are the outer strip of the window bands. None was visible in the three outside views of the build before the last one. It also lists 4 of 928 sight lines to the glass covered by the front door tops, and 1,803 bare-body hits seen from the seats, most of them round the rear side windows. Look there first in Studio.
- Build: `python build/cabins27/bentz_cla45/run.py bentz_cla45 --side left --check --export`, through `tools/swarm/slot.sh`. That starter lives only in `build/` on this PC.

## Sources
- https://bringatrailer.com/listing/2014-mercedes-benz-cla45-amg (main car)
- https://bringatrailer.com/listing/2014-mercedes-benz-cla45-amg-2
- https://www.evo.co.uk/mercedes/cls/5185/mercedes-benz-cla45-amg-full-details-pictures
- https://www.autoexpress.co.uk/mercedes/cla/64483/mercedes-cla-45-amg-2013-pictures
- https://www.digitaltrends.com/cars/2014-mercedes-benz-cla45-amg-review/
