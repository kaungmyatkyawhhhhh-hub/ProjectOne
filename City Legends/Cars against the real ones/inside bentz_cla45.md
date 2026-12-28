# Inside of bentz_cla45 (the small four-door coupe, 2014 to 2016)

Built offline 28 Dec 2026, driver on the LEFT. Repaired once more the same day. **Not in Studio yet, not seen in the game's own light.** Design: `Games/CityLegends/tools/cabins/designs/bentz_cla45.py`, with `bentz_cla45_body.py` (seats, doors, roof) and `bentz_cla45_pics.py` (drawings). Export set: `Games/CityLegends/imports/sync/cabins27/bentz_cla45*`. Pictures of the real car stay in `build/`, not here.

**Colour set:** black leather with ribbed black suede, red thread, red belts (one real 2014 car), with the brushed aluminium dash panel of the Auto Express car. (That 2014 car itself has piano black there, so some photos in the comparison show a black panel.)

## What a fan knows it by
1. Five round vents with metal rings and a cross inside: three in the middle, one at each end.
2. A free-standing screen on top of the dash.
3. One brushed aluminium panel behind the vents: deep in the middle, sweeping up and getting narrow towards the passenger's vent.
4. Two dials in chrome rings, a colour display between them, a small P R N D strip above.
5. Wheel with a flat bottom, three silver spokes, silver shift paddles. The centre is plain.
6. Short gear lever in a silver-edged plate, turning knob and cup holder behind it.
7. Sport seats with the head rest grown on and a slot through the back.
8. Seat switches on the door, beside the handle.

## What was wrong and got repaired
- **Round 1:** colours too light, gaps at the dash ends and the dial hood, red lines instead of real seams, 1,456 cm2 of flickering faces.
- **Round 2:** the rear cushion was inside out, a filler hid the lower third of the dials, an open gap beside the rear bench.
- **Round 3:** cup holder round instead of long, rear arm rest too straight, dial rings too narrow, plastics still too grey, light gaps behind the rear bench.
- **Repair round (same day, after the coordinator's list):**
  - Dash: the panel now has the real curve, measured in the photo, and is brushed aluminium instead of flat dark carbon. The soft roll and the glove box line follow it. The three middle vents are a little smaller than the outer two, as in the photo.
  - Dials: scales 7% bigger, rings wider and egg-shaped, a curved lower edge instead of a flat shelf, a dark plate behind so nothing shows through.
  - Wheel: the silver is now a part of its own with a metal surface, black key blocks, wider legs with an open window, brighter red cross stitch.
  - Materials: leather is the darkest and has a soft shine (`CL_CabinLeatherSoft`, already in the game), the dash top is dull, hard plastic is a cooler grey.
  - Rear: bigger head rests with red thread, deeper side bolsters, belts lie on the seat. All four doors have a holed speaker, a smooth ramp and a dark pocket with a lip.
  - Red paint showed at the foot of the windscreen and behind the dial hood: closed.
- Real and ours side by side, eleven views: `Games/CityLegends/build/cabins27/bentz_cla45/compare.jpg`.
- **Lesson:** `upload_check.py` read "200 220 240" on the speed dial as a phone number and said FAIL. Smaller figures (3.2 mm instead of 3.9) pass. The G63 had the same fault.

## Numbers
43,943 triangles with cover (the gate counts 43,967; limit 45,000), 22 parts: the limit. Flicker 6.9 cm2 (limit 25), biggest spot 2.2 cm2 (limit 5). 3D gate: PASS. Pictures: 2 PASS, 1 LOOK, no FAIL. The LOOK is plain key and dial text; I looked at it at full size and found no code or maker's name. It is not signed off with `--ok` yet.

## Still not real
- In the test pictures everything black still sits close together. Leather, soft and hard plastic differ in colour and shine, but only the game's light can show if it is enough.
- The surface under the dials is still plain; the real one has an arch over the steering column. The dial rings do not reach as far out as the real ones.
- The wheel's leather has no holes at 9 and 3. The silver is a bit too even.
- Door pockets are raised shapes and a dark plate, not real hollows. From the seats one hardly sees them.
- Rear head rests are still separate blocks; the real ones flow into the back rest.
- The temperature needle is painted on (part limit).

## For whoever places it
- Moving parts found by the hinge measuring: turn stalk, gear lever, two pedals, two paddles. Three needles are their own parts. The wheel is TWO parts now: `SteeringWheel_t23_Leather` and `SteeringWheel_t23_Rim` (the silver, metal surface); both must turn. No second stalk, clutch or hand brake lever.
- I did not touch `hinges.json`, `ids.json` or `CabinPlace27.luau`. Somebody else's run has put this car into `hinges.json`, from the build before this one: the right paddle is 0.1 mm off, the rest is the same. The other two do not have it.
- **`old` is empty on purpose:** all 71 parts of the new car file were searched for cabin, steering wheel, seat, dash, leather, carpet, dial and belt names, and there are none. If the car in Studio is still an older model with its own inside or wheel, list those parts first.
- **Bare body seen from the seats: 1,803 before, 566 now (NOT zero).** Our own trim now lies 4.5 mm in front of the black backs along the roof edge and window frames. I also sorted the hits by body part, in a separate count that runs before the last clean-up of the build (473 hits): 429 are the body's own black backs, now mostly at the upper edge of the windscreen and rear window; they are black in the game. 44 are paint: 4 on its front, 40 on its back side, which the game does not draw, so a thin see-through line is possible at the rear side windows. Look there first in Studio.
- 149 points stick out, at most 13 mm: nearly all are the outer strip of the window bands. Nothing of it shows in the two outside views of this build. 4 of 928 sight lines to the glass are covered by the front door tops.
- Build: `python build/cabins27/bentz_cla45/run.py bentz_cla45 --side left --check --export`, through `tools/swarm/slot.sh`. That starter lives only in `build/` on this PC.

## Sources
- https://bringatrailer.com/listing/2014-mercedes-benz-cla45-amg (main car)
- https://bringatrailer.com/listing/2014-mercedes-benz-cla45-amg-2
- https://www.evo.co.uk/mercedes/cls/5185/mercedes-benz-cla45-amg-full-details-pictures
- https://www.autoexpress.co.uk/mercedes/cla/64483/mercedes-cla-45-amg-2013-pictures
- https://www.digitaltrends.com/cars/2014-mercedes-benz-cla45-amg-review/
