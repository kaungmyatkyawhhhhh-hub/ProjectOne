# Inside of lexis_lx570 (the big luxury off-roader, 2016 to 2021)

Built offline 28 Dec 2026, driver on the LEFT. Not in Studio yet. Design: `Games/CityLegends/tools/cabins/designs/lexis_lx570.py` with its helpers `lexis_lx570_*.py`. Build it with its own starter: `python build/cabins27/lexis_lx570/run.py lexis_lx570 --side left --check --export` (see "Why its own starter"). Photos of the real car stay in `build/`, not here.

**Colour set:** one real car: brick red leather with light thread, black dash, dark striped wood, light grey roof and pillars.

## Ten things a fan knows it by
1. A very wide screen standing free on the dash, on a flat shelf of wood.
2. A small clock with a silver frame under it, between two vents. Ours has no name on it.
3. One long silver moulding from the middle to the passenger's vent, wood above it.
4. Wheel with wood at the top and the lower sides, leather at 9 and 3, a wide silver frame round the keys.
5. Two round dials in white-lit silver rings, a colour display between, four small round gauges outside.
6. Wide console between two long leather "legs" that run up into the dash.
7. Short silver-topped lever, beside it the palm rest with the small mouse.
8. Two round knobs (crawl and drive mode) and two rollers in front of the arm rest.
9. Red seats with small holes in the middle and double thread; big screens behind the front head rests.
10. Third row folded up left and right in the boot, red on the outer side.

## What was wrong and got repaired
- **Round 1:** backing panel covered the right dial, holes beside the dial hood and between legs and vents, blotchy roof, striped roof behind the sun roof.
- **Round 2:** wheel key words looked like garbage (now signs), red too dark, gaps round the windows, seat thread too flat.
- **Round 3:** dark smudges along every thread, screen 7 cm too close to the driver (it had no wooden shelf in front), black cloth where the seat's upper back is red. Real and ours side by side, ten views: `build/cabins27/lexis_lx570/compare.jpg`.
- **Repair round after the coordinator's look (28 Dec):** all seats built new: raised sides, a set-in holed middle, a falling seam below the shoulders, a joint at the lower back, a front edge that rolls down. The bench is now two shaped outer places and a lower, narrower middle one. Front seat backs have a soft black shell with a pocket. Warmer brick red with shade that follows the shape, leather with a softer shine, wood with longer grain (on the wheel too), blacks warm instead of blue, dials darker with thin metal rims.
- **Lesson:** let the rows and columns of a seat's net run ALONG its real seams (`pad()` in `lexis_lx570_pads.py`). Then a seam is a real groove and costs hardly any more triangles than a flat cushion with drawn lines.
- **Lesson:** solve TWO photos together with the same unknown (where the screen stands). One photo alone hides an error in depth.
- **Lesson:** a thread that floats 3.6 mm over a corner of the mesh makes that corner black in the baked shade. Threads now carry the tag `sew` and throw no shade.

## Numbers
43,941 triangles in 22 parts (limit 45,000). Flicker 9.4 cm2 (limit 25), biggest spot 3.1 cm2 (limit 5). Pictures: 1 PASS, 2 LOOK (readable words; "8008" misread in the shine picture), 0 FAIL. 3D gate: PASS (sheet, shade, views, size; it counts 43,965 in the exported file).

## Still not real
- Behind the front seats the black shell is still too low and too small: in the photo it reaches almost to the shoulders and wraps far round the side; ours meets the red in a fairly straight line.
- Seat seams look a bit too dark and too even. Plain leather uses the game's soft leather (roughness .34); only the holed leather has the wanted .45.
- The leather has no folds or wrinkles, every seat is perfectly even; the photo's light, soft gloss on the crowns is weaker in ours.
- Dash and seats share one leather material: the dash top is lighter, but not rougher than the seats (a rougher one would be a 23rd part).
- The clock's hands stand still, and temperature, oil and battery needles are painted: moving needles would be parts 23 and 24, the limit is 22.
- Dial faces are still a bit flat, and lie a little higher than in the photo. The silver lever and knobs look matt.
- The lower part of the rear doors is one plain black. The rear vents behind the arm rest are simple. No belts lie over the bench.
- The boot is simple: no net, no tie-down rings, flat carpet.

## Fault of the outside model
`Body_Trim_p2` has a black pane behind the RIGHT rear side window that looks inwards: from inside that window is black, the left one is clear.

## Why its own starter
(It sits in `build/`, so only on this PC, not on GitHub.) It leaves the shared `CabinPlace27.luau` alone, and it keeps threads out of the baked shade. With the plain `build.py` the dark smudges come back.

## When it goes into the game
Give the car a block in `src/client/CarMovesData.lua` first: without it `python tools/cabins/moves.py` may stop for ALL cars, as with `bentz_g63`.

## Not checked
Nothing was seen in Studio: the light, open doors, moving needles, the map on the screen, the hands on the wheel. Nobody but the builder has judged it.

## Photos
- caranddriver.com/lexus/lx-2017 (main source: driver's view, seats, bench, dials, clock, console, boot)
- motortrend.com/reviews/2016-lexus-lx-570-first-test-review
- autotrader.ca/editorial/expert-reviews/lexus/lx/first-drive-2016-lexus-lx-570 (screens behind the seats)
- whichcar.com.au/reviews/2016-lexus-lx570-review
- thedrive.com/new-cars/12648 (2017 LX 570 review)
