# Inside of ronin_cp9a: what the real car looks like

28 Dec 2026. Real car: the sixth of the line, 1999, the comfortable version (five gears, driver on the right).
Our design: `Games/CityLegends/tools/cabins/designs/ronin_cp9a.py`, shared with its sister `ronin_cp9a_champ`. No pictures of others here, only links.

**How it is built.** The old inside of this car was already a true 1:1 copy of the real shell (dash, doors, seats), only grey, soft and empty. So its shapes and its own smooth shading stay, sorted piece by piece into the new materials, and what made it look poor is new: dials, wheel, lever and boot, hand brake, pedals, radio, heater panel, stalks, switches, cloth, rear bench, mirror, mats.

## Ten things you recognise it by (sizes in our car)
1. Blue dials with white slanting numbers and red needles: revs left (red from 7), speed to 180 in the middle and bigger, a grey lamp window, then heat above fuel in one figure-of-eight.
2. Steering wheel 37 cm: three arms, a shield-shaped pad, a silver ring with six bolts round a plain black middle, small grey-blue stitches on the inner side of the rim.
3. One curved panel in the dash that leans to the driver: two vents, below them clock and red hazard key, then the heater panel with its dark blue window and one round knob.
4. Radio under it (our own drawing), an open pocket, lighter and ash tray.
5. Tall leather pear as gear knob, a square leather boot with four double blue seams.
6. Bucket seats with the head part built in and two belt openings. Dark grey suede in the middle and on the head, blue-violet woven cloth on the sides and in the small panel under the openings, a woven welt behind the front roll.
7. Rear bench: two cloth places, suede heads, a dark middle with a lid, red belt buckles.
8. Doors: grained black card, a dark green-blue felt panel shaped like a drop, black oval handle, a strip with four window keys and a lock key at the driver, one key at the passenger.
9. Drilled light metal pedals and a tall foot rest.
10. Pale grey pillars and roof, light grey speckled mats.

## Where I looked
- https://petrolpositive.at/vehicles-sold/jdm-lancer-evolution-vi-gsr-icelle-blue/ (this version, right-hand drive, all inside photos)
- https://toprankglobal.jp/stockdetail/121239/1999%20Mitsubishi%20LANCER%20EVOLUTION (a second one)
- The owner's picture of the dials, `imports/refs/evo_vi_gsr_evo_ix_cluster_owner.png`

## Left out on purpose
- Every name and sign: wheel middle, seats, radio, sill.
- What owners added: turbo timer, extra gauges, phone holder.
- The painted door posts are black in our car (the real ones have the car's colour): the kit blackened them in shreds, one even skin is clean.

## What was hard (three rounds, 28 Dec)
- Round 1: too many triangles (57,000), holes beside the back seats, the radio pocket flickered. Thinned to 44,000 by dropping only corners that change the shape by less than 1.1 mm.
- Round 2: the leather boot stood like a stick; it now falls wide like a tent. The welt on the cushion and brighter cloth came from the seat photo.
- Round 3: stitches on the wheel could not be seen from the seat; they moved from the inner edge to the front. The painted door posts got one even black skin.

## In the game (28 Dec, version 3189)
Placed and looked at from the seat at 15:00. The old steering wheel (four pieces) and the old cloth stayed on top of the new inside, because their names were missing from the `old` list: added, and CabinPlace27 now names such leftovers itself. Black copy of the mirror shell stuck out through both mirror glasses: cut (CarFix), the cut itself is not yet looked at in a Play. The gas pedal moves only a little.
