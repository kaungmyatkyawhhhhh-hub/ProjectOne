# Inside of ronin_cp9a_champ: what the real car looks like

28 Dec 2026. Real car: the special edition of the sixth, 2000 (five gears, driver on the right).
Our design: `Games/CityLegends/tools/cabins/designs/ronin_cp9a_champ.py`: the inside of `ronin_cp9a` with the real differences switched on. Everything the two share is in that note. No pictures of others here, only links.

**The driver moves to the right.** The old inside of this model had the wheel on the LEFT. The real car was sold in Japan with the wheel on the right, so the new one sits right.
**Another body.** This model is a hair wider and its screens sit about 2 cm further back, so the finished inside is moved into it (x 1.018 times, 6 mm up, 12 mm back).

## What is different from the sister
1. Black dials with orange-red numbers and needles; the two small dials are brown-black with white letters, the heat needle is white.
2. Seats the other way round: red woven cloth in the middle and on the head, dark suede sides.
3. Red double seams on the boot and the knob, red stitches on the wheel.
4. Rear bench with red cloth places.

## Where I looked
- https://jdm-expo.com/vehicle-inventory/792-lancer-evolution-tommi-makinen-sale.html (this edition, right-hand drive, all inside photos)
- The dial picture in `imports/refs/ronin_cp9a_champ_model_cluster.png`

## Left out on purpose
- Every name and sign: wheel middle, seats, floor mats, lever.
- The turbo timer in front of the dials and the owner's key ring.

## Two things about this body
- **A strip of painted door frame hangs across each front door opening**, above the door card. It is in the body model, not in the real car. The new inside is built as if it is gone. Repair row, ready to copy to `Games/CityLegends/tools/cars/carfix/sides/`: `build/cabins27/ronin_cp9a_champ/carfix_row.json`. **Put both into Studio together**, or the strip shows in the paint colour.
- Each door keeps a black sheet inside. The sister's door card would lie behind it, so the front half of the card comes up to 4 cm further in.
- The painted door posts are covered by a black skin. Thin red seams and one red wedge low at the rear post stay visible with a door open.
- The left hinge post had a crumpled flap of paint sticking into the open door; the right post is smooth. It is the second cut in the same repair row. Look through BOTH open doors: it was only found from the left.

## In the game (28 Dec, version 3189)
Placed and looked at from the seat at 15:00: clean. Two old pieces (Body_CabinCloth, Body_CabinDetail) were missing from the `old` list and are out now. Its root was not found at first: three more known body parts in `ref`.
