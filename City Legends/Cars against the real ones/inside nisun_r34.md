# Inside of nisun_r34: what the real car looks like

28 Dec 2026. Real car: the 1999 model year, sold in Japan, so the driver sits on the right.
Our design: `Games/CityLegends/tools/cabins/designs/nisun_r34.py`. No pictures of others here, only links.

## Ten things you recognise it by
1. A plate of brushed silver round four dark dials, its top edge cut in steps, a dark notch between the two big ones. Slanted white numbers, red needles. Revs from 0 to 10, crowded below 3, red from 8, with the oil pressure (0 to 8) in its lower part. Speed 0 to 180 with a small grey kilometre display. Water left, fuel right.
2. The box with the small screen on top of the dash, about 25 x 9.5 cm, screen 12.8 x 7.2 cm: seven rows of measured values, a silver ring to turn and press on the right, four keys below.
3. Two air vents, then the climate panel with a long grey display and a silver knob between a blue and a red arc, then a radio of double height in brushed silver, a ringed lighter and a grey-brown ashtray lid.
4. A wide silver frame round the sewn leather boot. Knob: silver in the middle with the gear picture, black leather on both sides. Hand brake on the driver's side with a red zig-zag seam.
5. Three-spoke leather wheel with red thread, a big three-cornered middle, a silver ring. No buttons on it.
6. Dash in soft charcoal: the hood over the dials runs down into two legs beside the middle panels. Upright vents at both ends with a little wheel below, three-cornered slots above them.
7. High one-piece seats: grey cloth with light dots, plain grey middle with five cross seams, two openings in a bright frame, a red seam on the thick sides, a round black knob at the hinge.
8. Black doors with a long field of the dotted cloth, a handle in a rounded hollow, a red lamp low at the back.
9. Two moulded places in the rear with a dark head part and a raised middle.
10. Light grey roof lining, black pillars, black rubber pedals, red buckles.

## Where I looked
- https://toprankglobal.jp/stockdetail/32911 (1999 car, nearly every angle)
- https://toprankglobal.jp/stockdetail/121987 (a second car: roof, pedals)
- https://www.youtube.com/watch?v=5igjrTAMzbY (about 7:00, driver's eye)
- the links in `03 JDM c.md`, part nisun_r34

## Still to do, by whoever wires it into the game
- (28 Dec: the next two points are done by `tools/cabins/rhd_hooks.py nisun_r34` when the inside is placed.)
- The live small-screen page (`src/client/R34Mfd.lua`) keeps its place on top of the dash. `MFD_RECT.nisun_r34` in `src/client/CarSkin.lua` needs the new middle, direction and size (12.8 x 7.2 cm): they are in the design as `c.info['mfd']`, measured from the car's root. Our glass is dark there on purpose, or everything shows twice.
- The old drawn dials (`CLUSTER_RECT`, LiveR34) must go: the new inside has its own four needles.
- `tools/moves/screens_data.py` and `screens_test.py` still say this car has no inside mirror. It has one now.
- The driver sits on the right: `rhd_hooks.py` and `CarBuilder.RIGHT_HAND` were not touched.
- The doors' own black backs still carry crumbs of the old inside (an old seat knob, strips of the old vent). Shut, our dash ends and hinge covers hide them. With a door open they are small black bits on black. Only a change of the door parts takes them away.

## What we learned
- A body copy that was already thinned can lie in the same place as the piece in front of it. Thin both by the same small amount, or leave out what is hidden.
- A windscreen pillar taken from an old model shows its joints from the driver's seat. Eight rows of nine points, rounded, look right and cost 250 triangles.
- Look for faces that lie too close before the full build, not after it: the check alone takes a minute, a full round with the queue takes about three quarters of an hour. The step that moves faces apart by itself does not solve big flat overlaps (a carpet edge 2 mm under the old sill), so repair those in the design.
- Where a new shape covers an old body piece completely, leave the old triangles behind it out (`under()` in the design).
- Anything on a moving piece belongs to that piece: the gear picture on the knob was part of the fixed inside and would have stayed in the air. It is now thin dark lines on the lever itself (`gears()` in the design), and the lever carries its own collar over the boot. Check: `python tools/cabins/moves.py --check`.
