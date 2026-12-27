# Car roofs: which can be painted (27 Dec 2026)

Owner: "some of the cars top color cant be changed and its always some color, for example the svj 63 top color cant be changed and its always white".

**Why:** the paint shop finds parts by name ("paint", "stripe"). 17 of 58 cars have a roof whose name says carbon, trim or a maker's code, so no colour reached it. On the SVJ 63 the carbon picture was lost too, so it was white.

**Now:** a table in `CustomsClient.lua` (`ROOFS`) names those roofs by mesh id. A separate roof follows **2ND COLOUR**. It keeps its own carbon or black until the player picks one, and STOCK brings it back. No new page, no new price.

| Roof | Cars | Follows |
|---|---|---|
| Body paint | 33 cars | PAINT (worked before) |
| Glass panel | Bentayga, 330i, GLS, DBX | glass stays; the painted frame follows PAINT (the DBX has none) |
| Open | California, LP640 | no roof |
| Own part, worked before | S680, CZ4A | 2ND COLOUR |
| Own part, new | M3 E92, 599, LP560 (fabric) | 2ND COLOUR |
| Shares a mesh, new | SVJ, STO, Performante (fabric) | 2ND COLOUR now, with sills, lip or engine cover until the cut |
| Shares a mesh with seats, wing or diffuser, new | SVJ 63, Urus, GT3, M4, M5 F90 | 2ND COLOUR **after the cut**, nothing before |
| Bugottis, new (PAINT did nothing at all) | Veyron, Chiron, Super Sport | PAINT |
| | Pur Sport, Veyron Sport, Veyron Top | body PAINT, roof 2ND COLOUR (Pur Sport: roof after the cut) |

Every part with its id, colour and the real car's roof: `Games/CityLegends/build/repair/roofs.json` (on the PC).

## Factory look that was wrong
- **SVJ 63:** roof, windscreen frame, engine cover, wing, sills, diffuser white. Real: matt black (32,36,39).
- **M3 E92, M4:** flat grey. Real: glossy carbon weave.
- **Veyron Sport:** roof ducts, lower body, splitter and grille ring red. Real: orange (235,90,25). One part, one row. The wing's underside was cut out of it before and stays red: it needs the same orange in Studio.

Rows: `Games/CityLegends/tools/cars/carfix/roofs/`. They go into the game with CarFix27.

## The cut (9 cars)
SVJ 63, SVJ, Urus, GT3, STO, M4, M5 F90, Performante, Pur Sport: the boxes are the `cuts` in the same folder. A cut whose `why` starts with "ROOF" gets the attribute `RoofSkin` from CarFix27; the paint shop then colours only that piece. Offline pictures from above: seats, wing and diffuser stay as they are. On the Pur Sport the carbon is one piece from roof to tail, so the tail panel goes along.

**Order:** run CarFix27 before the new `CustomsClient.lua` goes live. Without the cut 2ND COLOUR does nothing to the roof of SVJ 63, Urus, GT3, M4, M5 F90 and Pur Sport.

## Check
`python tools/cars/test_roofs.py`: 58 cars painted with the real code, the nine also as they are after the cut. The old code fails 77 times. If a car gets a new mesh, write its parts file again and run this: a new mesh id takes the roof off the table.

**Not seen in the game yet** (Studio closed). Look at: the SVJ 63 stock and with a second colour (its red lines must stay red), a Bugotti in PAINT, the LP560's top.
