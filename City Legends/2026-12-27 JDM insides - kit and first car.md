# JDM insides: the kit and the first car (27 Dec 2026)

The owner: "there is jdm cars without interior", "interior must be identical too btw from a human eye's view". So: one finished inside (Toyoka Chaser), and a kit so the next cars go faster. **Status (28 Dec): the first version of the Chaser is in the game. Its version 3 and the second car, the Ronin CT9A, are built and checked on the PC. Both still have to be uploaded, placed and looked at in the game.**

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

## Version 2 (same evening, after the first look in the game)
- **Living parts sit where they belong.** The moving map, the climate display, the clock and the three mirror pictures still stood where the old left-hand dash was. The kit now writes their places itself (`tools/cabins/screens.py`). Under them is dark sleeping glass, so nothing shows twice. Climate display peach with dark letters, clock orange on black, like the real car.
- **Warning lamps.** A car with its own needles had lost them. Ten lamps are back on the dial face (arrows, high beam, engine, oil, battery, hand brake, ABS, traction, fuel). Which lamps: from the old drawing, made from a photo of the real one. Where they sit between the dials is our guess.
- **White frames and planks gone.** They were the car's own painted body, seen from inside. Every painted face the seats can see now gets a thin black rubber skin. The slit between windscreen and pillar is closed with a black edge, the gap beside the dash with a filler.
- Seam round the airbag, two horn marks, rim worn at 10 and 2, dash darker and not one even grey, dial face less shiny at night.
- 43,493 triangles in 22 parts, with the black linings 50,496 in 23.

## Version 3 of the Chaser (night to 28 Dec): no flicker, small enough
- **Why it could flicker.** Far out on the map the corners of a model snap to steps of about 1.3 mm. Two surfaces closer than 2.7 mm then fight, and you see it as flickering. The kit now moves such surfaces 3.6 mm apart by itself and measures what is left. More than 25 cm2 in the whole car, or 5 cm2 (a stamp) in one spot, is a FAIL. Chaser: 18.4 cm2 in all, biggest spot 2.8.
- **Smaller.** The kit leaves out every face nobody can ever see, with the doors shut or open: behind the dash, under the carpet, inside the seats. Nothing you can see got coarser. 40,658 triangles in 22 parts, with the black linings 44,136 (limit 45,000).
- **Window frames.** From outside the roof rail showed black and red teeth: the rubber was decided triangle by triangle. Now a whole strip is rubber or paint.
- **Cloth and visor label drawn again.** Many lines side by side count as a barcode in our own picture check, and maybe in Roblox's too. Neighbouring bundles in the cloth now run different ways, the label has six lines.

## Second car: Ronin CT9A (right-hand drive, 6-speed)
- 40,577 triangles in 22 parts, with the black linings 43,322. Flicker 8.5 cm2, biggest spot 2.4.
- Driver's eye 0.9 studs above the wheel's middle.
- Dials drawn after the owner's own photo of the Japanese dials: revs left, speed to 180 in the middle, dark slot for the warning lamps, temperature above fuel, red needles. Everything can be read from the driver's eye. The white glowing radio frame is gone.
- The Japanese car has the carbon look on the dash strip (its equipment list says so); cars sold abroad have plain dark graphite there.
- Silver middle panel with a two-deck radio, three round climate knobs, open pocket; two vents with clock and red hazard button between them. Metal pedals, leather boot, seats with built-in head rest and belt slots, doors with a suede-like panel.
- **No photo of a right-hand-drive dash of this car was found.** The dash is the left-hand one from the photos, mirrored, with the Japanese dials and equipment list. What still tells it is a game: surfaces too even, seats without folds, the middle of the wheel is a plain disc (no badge).

## Compared with the photos, three rounds
Repaired: cloth pattern too faint and too fine, seats too square, door cloth too low, visors like a grey pipe, red paint beside the brow, dash too blue, door lamp dark, carpet strip in the wrong cloth.

What still tells it is a game, largest first:
1. Surfaces are too even. The real one has soft shine, wear and dust.
2. The door pocket and speaker are flatter than the real ones.
3. Seats have no folds, only seams. The cloth pattern is ours, near the real one but not the same.
4. Small painted spots can still be seen at the back doors' edges.
5. The floor is plain; the real car in the photos had thick mats.

## Lessons
- A new inside must say where its living parts sit. Screens, mirrors, needles and lamps were measured from the old steering wheel and float in the air otherwise.
- What shines white inside is often not a missing piece but the car's own paint. Test what each seat can really see, face by face.
- Pale trim that peeps out through a door gap looks like a splinter from outside. It has to be black there.
- No codes, links, numbers or names in any picture, not even as a tiny decoration. Swatches lie as a plain strip from dark to light, never as a chequered block.
- Draw the real thing's shape from its section lines, then put small pieces on top. Boxes never look right.
- Our car model stands 5 mm off centre. The left and right doors need their own distance.
- "Does it poke out" must be tested from inside the empty car. Testing from the part itself is fooled by cracks in the old body.

## Sources (looked at only, no photos kept in the vault)
- Main car, 2001, 5-speed, right-hand drive: toprankglobal.jp/picture/vehicle/104310_17 to 104310_34
- Driver's eye while driving: youtube.com/watch?v=E8P91pQYzoo (about 3:20, 6:40, 10:20), youtube.com/watch?v=KKBpd6HFo-8
- Others for comparison: drivermotorsports.com/vehicles/1019, toprankglobal.jp stock 97671, 98412 and 27537, ae-t.jp, jspecauto.com
