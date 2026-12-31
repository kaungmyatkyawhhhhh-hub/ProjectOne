# Tyre sound: grip, wear and road (31 Dec 2026)

Owner: "Make the tire screeching sound not repetitive, make it based on ur tire grippiness, tire rubbiness, road conditions".

**Why it repeated:** one 0.85 second piece of one recording went round and round. Only its volume moved. A second fault: every road box in the map said "Plastic", so the car could not know asphalt from concrete.

## Now
`src/client/TyreSound.lua`, four layers of real recordings (Pro Sound Effects, plus the owner's own screech 5574755868, as loud as before). Pieces overlap, start at a random place, and the same recording never comes twice running.

| What | What you hear |
|---|---|
| Hard, cheap tyre | cries early, high note |
| Sticky tyre, slicks | cries late, low, more rubbing than singing |
| Worn | starts sooner, higher; bald = more rubbing, less note |
| Low pressure, heavy car | sooner / lower |
| Wheel locked or spinning | more rubbing |
| Smooth concrete | about a third higher |
| Wet road | hardly a cry, water instead |
| Grass, gravel | no cry, stones |
| Launch control held | silent (his rule of 29 Dec) |

- The rules are in `TyreSound.mix` (numbers only), the loudness and main note of every piece were measured in the browser.
- `tools/yangon/RoadKind31.luau` wrote on the invisible road boxes what the drawn road is: 95,262 concrete, 284 gravel, the rest asphalt. Nothing visible changed. **Run it again after new road pieces.** Undo: `undo()` in the same file.
- Other players' cars: the same, with fewer recordings, no wear or road. Low-end phones load fewer recordings.

## What is known and what is my own choice
In the sources: squeal is tread sticking and snapping free ([patent 6959593](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/6959593)); hard, worn or soft-pumped tyres squeal sooner ([J.D. Power](https://www.jdpower.com/cars/shopping-guides/why-do-your-tires-squeal), [Les Schwab](https://lesschwab.com/article/why-do-my-tires-squeal.html)). In the recordings: skids in a garage sing at 1,200 to 1,260 Hz, on open road 520 to 1,000 Hz. My own choice: how much wear raises the note, and how quiet wet is.

## Tests
- `python tools/sound/tyres_test.py` (new): all good.
- In a Play: one long skid = 22 pieces from 9 recordings, never the same twice running; wet about a third as loud, with water; grass only stones; worn on concrete takes the high ones. No errors.
- `test_soundplay.py`, `test_steering.py` (158) pass. `test_layers.py`: one old row fails, the Padauk gun on a weak phone (guns are off).
- **Nobody has listened yet.** It is measured, not heard: the owner listens for a minute.
