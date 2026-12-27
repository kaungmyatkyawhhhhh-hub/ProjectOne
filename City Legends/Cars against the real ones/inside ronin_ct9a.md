# Inside of ronin_ct9a: what the real car looks like

28 Dec 2026, second round. Real car: the last of the three years of this shape (2005 to 2007), the version with the 6-speed box, sold in Japan, so the driver sits on the right.
Our design: `Games/CityLegends/tools/cabins/designs/ct9a.py`. No pictures of others here, only links.

**Why this version:** our outside has the last nose (open middle mouth, two round ducts), tail lamps with two round red lamps, forged wheels with seven pairs of thin spokes and red calipers. That is the last year with the 6-speed box. The main photo car below is the same version in the same grey.

**The dials are new, on purpose.** Round 1 followed a photo of the owner that is filed under two cars. It shows the older car (chassis CP9A): rev counter left, speed to 180 in the middle, a carbon plate. Five photos of the real CT9A all show the same other plate: speed to 260 left, revs in the middle (red from 7), heat above fuel, one round lamp window on the right. The owner's photo stays right for the older car (`ronin_cp9a`, `ronin_cp9a_champ`), not for this one.

## Ten things you recognise it by (sizes in our car)
1. Grey speckled dial plate (33 x 11 cm) with five round windows in thin rings: 10 cm for the revs, 9.5 cm for the speed, three small ones. Red numbers. Under the revs a beige trip window and three little lamps for the road (tarmac, gravel, snow).
2. Steering wheel 37 cm with three flat black arms and a round, grained lid in the middle (11 cm), held by a ring with eight small bolts. The top third of the rim is holed leather.
3. A shiny black strip, thin at the passenger's door, growing to the two vents in the middle with clock and red hazard key between them. A second piece of it sits right of the dials with the switch for the middle coupling.
4. Middle stack: a shiny black frame, wide at the top (32 cm) and narrow below (17 cm), with the disc radio and three small round gauges (volt, oil, boost). Under it a dull black block with three knobs.
5. Silver plate between the seats: lighter left, ash tray lid with a thumb hollow right, below them a leather boot in a rolled round edge (13 cm). Leather ball on a silver collar, 6 speeds.
6. Hand brake on the driver's side of the middle, a leather sleeve with a silver button, two cups in one hollow next to it, heater switch in front of the cups.
7. Bucket seats with a built-in head part: green-black suede in the middle, grey woven wings, black leather sides with a double red seam, a black frame with two belt openings.
8. Rear bench: two suede places that grow into round leather head parts, wide leather sides, a leather arm rest in the middle, red seams.
9. Doors: a long navy felt panel with a pointed front end, a silver switch plate and a black cup to pull on the arm rest, a hollow pocket, a slanted grille in the lower front corner, a chrome lever in an oval hollow.
10. Pale grey pillars and roof. Drilled light metal pedals with rubber studs and a foot rest of the same kind.

## Where I looked
- https://toprankglobal.jp/picture/vehicle/95061_8.jpg (our exact version and colour, right-hand drive; also _9 lever, _10 and _13 bench, _11 and _12 seats, _14 from the left, _15 from the driver's side, _16 dials, _17 wheel, _19 right rear door, _20 right front door, _22 left front door). All sizes come from these.
- https://jdm-expo.com/47760/mitsubishi-lancer-gsr-evolution-ix-sale.jpg (right-hand drive, whole dash)
- https://www.carfarm.com.hk/wp-content/uploads/2022/05/DSC04697.jpg (right-hand drive; also 04699, 04733, 04745, 04779)
- https://tcs.toprankglobal.jp/picture/thumbnail/104470_14.jpg (another right-hand car, strip with a carbon look)
- Two dial plates sold on Japanese auction pages, one lit and one not, found by picture search
- A picture out of another racing game came up in the search. Only looked at to understand how the arms of the wheel are built, nothing taken from it.

## Left out on purpose
- The sign on the steering wheel, the word in the lamp window, the maker's name on the seats and the name on the silver plate: plain in our car (a dark empty inlay on the plate).
- The alarm sticker, the toll box and the plastic foil on the floor of the photo car.
- The brand and layout of the radio: our own drawing of a disc unit of that time.

## Belts and the five loose triangles (last round, 28 Dec)
- Five small body-coloured triangles stood loose beside the front seats, left over in the body model. `tools/cars/carfix/sides/ronin_ct9a.json` takes them out (5 faces of `Body_Paint`).
- The front belts now hang as in the photos: from the ring on the pillar, behind the shoulder of the seat, close to the pillar, with the tongue at the height of the window's edge.
- **Put both into Studio together.** Without that repair row the triangles stand next to the belts in the paint colour.
- The black strip and the radio frame sit in the picture part (`Detail`) with their own lacquer picture: no metal, roughness 0.09. The kit's gloss black would have been part number 23 (limit 22).
