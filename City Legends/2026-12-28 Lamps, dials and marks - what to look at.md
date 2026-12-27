# Lamps, dials and marks - what to look at in Studio (28 Dec 2026)

Everything here is written and tested offline only. Nobody has seen it in the game yet. The full sorted list: `Games/CityLegends/build/repair/left_28dec.md`.

## Order
1. Upload five pictures (all in `imports/sync/`; checked with `tools/upload_check.py`, no FAIL, looked at in full size and approved):
   - `carfix/porsha_gt3_dial_right.png` replaces 95363004368251
   - `carfix/ferrara_458_dial_right.png` replaces 117582020638684 (both 458s)
   - Both ids stand in `src/client/LamboClusterArt.lua` and `tools/lambo/cluster_ids.json`: change both files.
   - `moves/own_lp560.png`, `carfix/lambrini_lp560_dial_rpm.png`, `carfix/lambrini_lp560_dial_kmh.png`: add all three lines at once in `DashGauges/Live.lua` (the comment there has the names). Until then the LP560 keeps its light dials.
2. CarFix27 rows and pictures into the models, before the scripts. Else the Veyron shows its bare marks (the covers are gone) and the two Chirons show live displays over painted ones.
3. Scripts in one go: CarLamps, CarFinish, CarScreens, CarSkin, BrandMarks, OwnDials, OwnDialsArt, DashGauges/Live, LamboClusterArt, CustomsClient.

## Look 1: a row of cars by day, lights off, from the front
- S680, GT3, 458 Spider, R8, M4: headlamps dark, no white plates.
- Huracan, LP700, SVJ, Revuelto, GLS: the thin day strip still glows. These 10 cars are the list `CarLamps.DAY_STRIP`.
- Continental: chrome rings behind clear glass, no dark holes. If the glass is too clear or shines wrong: `CarFinish.LENS.Clear`.

## Look 2: the same row from behind
- 12C: strips clear silver, red only when lit.
- Veyron Sport: all lamps clear by day. Veyron Top: round lamps clear, only the two low reflectors red, and no old tyre inside the new one.
- Continental: the strip over the rear window black, not red.
- S680: are the small corner reflectors red? zc6: is the low middle lamp red?

## Look 3: the same row at night, lights on, then brake
Every car lights up in front, red behind, brighter on the brake. Unlock a Huracan: its lamps still greet.

## Look 4: driver's seat, by day
- Bentayga: the round leather cap covers the wings in the hub, no edge or flicker. The view starts behind the wheel. A tour picture had it ahead of the car; the measurement three hours later was normal.
- Focus RS: no plate on the hub. GT3: no words in the right dial. 458: right dial nearly black, not purple.
- LP560: black dials, big and small. LP570: light grey dials that do not glare.
- Countach: the two big needles orange. Chirons: the speed box has the colour of the dial, the knob displays run.
- DBX: the centre screen shows a picture. Continental: our own clock face covers the model's clock completely.

## Look 5: shapes, car by car (not lamps)
- 458 Speciale, 458 Spider, 599: black chips on edges. Try `RenderFidelity` Precise.
- cz4a rear door, AE86 left front arch, gc8 bonnet and sill, Supra door corner: splinters that are not in the source model.
- LP670, STO, LFA: door gaps, for the door tool. LP700: `CF.check` before its rows run.
- GT3: is there a second wheel and gear lever in `Body_CabinTrim`?
- R8: the white gear knob with the red ring, and the seam at the back. 330i: a small white mark on top of the wheel.
- Veyron Sport: the wing's underside gets the same orange. 12C: white rays on the windscreen. Sterrato: smudge under the mirror, shadow or not. LP560: take the front picture again.

## Still open
- Continental, round clock: a real watchmaker's name and a year stand in the model's own picture (139354659829850, box 392,526 to 468,556 of 1024). Paint them out. The driver sees our clock over it, a parked car shows the name. Ordered 28 Dec with the other clean pictures.
- Continental, dark square on the hub: painted into the wheel's picture 73211557919934, no script draws it. The clean hub picture takes it away.
- Matt or satin factory paint: written (28 Dec, `CarFinish.FACTORY`: SVJ and SVJ63 matt, M5 F90 satin). Look by day: no mirror in the bonnet, still a soft light on the edges, roof the same shine as the body. Then paint one red and press STOCK in Customs: the matt must come back. Does `CL_PaintMatte` look like chalk, use "satin" for all three.
- S680: its two factory colours in `shared/Cars.lua`.
- LP560: its own small white dials under ours show when nobody drives.

## Tests
`python tools/cars/test_lamps.py` (new: which car glows, which is red by day), `test_roofs.py`, `tools/moves/dials_test.py`, `tools/moves/test_moves.py`, `tools/cars/carfix_test.py`, `tools/plates/test_plates.py`: all pass on 28 Dec.
