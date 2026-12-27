# JDM insides: the kit and the first car (27 Dec 2026)

The owner: "there is jdm cars without interior", "interior must be identical too btw from a human eye's view". So: one finished inside (Toyoka Chaser), and a kit so the next cars go faster. **Status: built and checked on the PC, not yet in the game.** Nothing is uploaded and nobody has judged it in Studio. The comparisons were made with our own quick test pictures; the final Blender picture is still to do.

How to do the next car: `Games/CityLegends/tools/cabins/README.md`.

## Which side the driver sits on
- The real car has its wheel on the right. Ours is built on the right too.
- The camera follows by itself: it takes the driver's eye from the steering wheel in the model. The passenger seats follow the driver's eye.
- Three places in the code still say "left": where the driver sits (`CarBuilder.lua`), and which door opens and where you stand when you get in or out (`OnFoot.lua`). `tools/cabins/rhd_hooks.py` changes them, only for the cars on its list. It also switches on the moving needles.
- The new inside and these changes must go in together. With only one of them the driver sits on the wrong side.

## The real car, from photos
Colours are read from photos, lengths are estimated from photos and from our car's body.

| What | How it is |
|---|---|
| Wheel | 374 mm across, normal thickness, three spokes, large soft middle, leans back 18 degrees |
| Dials | speed to 180 km/h, engine speed to 8,000 with red from 7,000, small fuel and water dials outside, orange on black |
| Dash | dark, almost neutral grey; flat before the passenger, rises to a brow over the dials and turns towards the driver |
| Middle | two vents with clock and hazard button, screen, climate panel with orange display, small lid; surround with a fine olive-gold weave |
| Gears | 5-speed manual, leather boot, low hand brake beside it, soft armrest lid |
| Seats | dark violet-grey velour; the middle in cloth with bundles of short dark lines in three directions |
| Doors | same cloth in a long panel, chrome handle in a dark cup, long armrest, large pocket with speaker, lamp low at the back |
| Roof | warm light grey, fine felt; visors the same |

## What was made
- 41,096 triangles in 22 parts (the limit is 45,000 and 22). One more part of 7,003 replaces two old black linings of the car (21,576). With it the file has 48,099 in 23 parts, over the limit.
- Needles, dials, wheel, pedals, gear lever and door parts are separate, so they can move.
- One picture of 1024 for all writing, screens and cloth. No maker's marks.

## Compared with the photos, three rounds
Repaired: cloth pattern too faint and too fine, seats too square, door cloth too low, visors like a grey pipe, red paint beside the brow, dash too blue, door lamp dark, carpet strip in the wrong cloth.

What still tells it is a game, largest first:
1. Surfaces are too even. The real one has soft shine, wear and dust.
2. The door pocket and speaker are flatter than the real ones.
3. Seats have no folds, only seams. The cloth pattern is ours, near the real one but not the same.
4. The car's own red window frames can be seen from inside at the roof edge. The old inside showed them too.
5. The floor is plain; the real car in the photos had thick mats.

## Lessons
- Draw the real thing's shape from its section lines, then put small pieces on top. Boxes never look right.
- Our car model stands 5 mm off centre. The left and right doors need their own distance.
- "Does it poke out" must be tested from inside the empty car. Testing from the part itself is fooled by cracks in the old body.

## Sources (looked at only, no photos kept in the vault)
- Main car, 2001, 5-speed, right-hand drive: toprankglobal.jp/picture/vehicle/104310_17 to 104310_34
- Driver's eye while driving: youtube.com/watch?v=E8P91pQYzoo (about 3:20, 6:40, 10:20), youtube.com/watch?v=KKBpd6HFo-8
- Others for comparison: drivermotorsports.com/vehicles/1019, toprankglobal.jp stock 97671, 98412 and 27537, ae-t.jp, jspecauto.com
