# Inside of toyoka_supra_mk4: what the real car looks like

28 Dec 2026. Real car: the Japanese coupe of 1993, 6 gears, the driver sits on the right.
Our design: `Games/CityLegends/tools/cabins/designs/toyoka_supra_mk4.py`. No pictures of others here, only links.

## Ten things you recognise it by
1. The dash wraps round the driver: a grained black arch over the dials that runs down beside the middle panel into the console, with a rolled leather edge.
2. Three round dials: speed 0 to 180 left, revs 0 to 8 (red from 7) in the middle and a little higher, fuel and water together right. White numbers, orange needles, thin dark rings.
3. Round air vents with three flat spokes and a cap in the middle, one on each side of the driver.
4. A small round clock beside the left vent, two round knobs (TEMP, fan) and two rows of buttons, all turned to the driver.
5. On the passenger's side a flat lid with a sunk latch between two upright vents, below it a deep fold and the rolled glovebox.
6. Black leather wheel with three broad arms and a big round middle with a pressed edge. Seams across the rim, black thread.
7. Leather gear knob with a stitched top and the gear picture, a bright collar, a soft boot in a big round dish. A long hand brake on the driver's side.
8. High seats: grey-blue plain sides, a dark middle with a maze of fine lines, three low cross seams, a separate wide head cap.
9. Doors: a big round speaker, a sloping switch panel (four windows for the driver, one for the passenger), the arm rest that swoops back.
10. Black leather bench in the back: two storeys, a middle panel, grey belts, red buckles. Black roof lining and pillars.

## Where I looked
- https://www.importavehicle.com/vehicles/714/1993-toyota-supra-rz (nearly every angle, close-ups of dials and buttons)
- the links in `02 JDM b.md`, part toyoka_supra_mk4 (two dash photos of a 1995 car)
- That car's radio had been taken out (a carbon-look plate). Our radio is made up: plain, no maker's name.

## Repair round, 28 Dec (after the lead's look)
- Seat sides darker and hardly purple any more. In the close photo they are smooth woven cloth, grey-blue, not leather, so they stay cloth.
- The lighter patch on the cushion was the preview's sun through the window (gone with the sun switched off); the cloth is one picture everywhere.
- Cloth: wider lines (4.4 mm), bigger bundles, more slanted, softer. Seams pulled in twice as deep, sides slimmer.
- Dash, doors and bench: own leather with a softer shine (roughness .34, was .60), colour a little darker.

## Still to do, by whoever wires it into the game
- **New material needed in Studio before this car goes in: `CL_CabinLeatherSoft`** = a copy of `CL_CabinLeather` with `build/cabins27/toyoka_supra_mk4/soft_r.png` as its roughness map (upload it first). Without it the dash is plain plastic; CabinPlace27 then says "variants missing".
- The driver sits on the right now: `rhd_hooks.py` and `CarBuilder.RIGHT_HAND` were not touched.
- Old bits in the parts that stay (racing belts, seat rails, inside mirror in `Body_Trim_p1` and `Body_Trim_p2`; vent ring, knob and handle in both doors' `Body_JambCover`): seven rows for CarFix stand ready in `build/cabins27/toyoka_supra_mk4/carfix/toyoka_supra_mk4.json`. Add them to the "cuts" of `tools/cars/carfix/toyoka_supra_mk4.json`; tested together with the rows there, no complaint. Use them only together with the new inside.

## What we learned
- The old inside of this car was a very exact copy, only left-handed and full of racing parts. Mirrored, cut free of the racing parts, sorted by stuff and thinned to less than half it became the big skins; everything one looks at closely is new.
- build.py paints cloth black where it is seen through a door gap. Seats that reach past 50 cm from the middle get the tag `band`, or they come out in patches.
- The black backs behind the windscreen pillars must stay: the paint in front has thin cracks.

## In the game (28 Dec, version 3184)
Seen in a Play. Two faults found and repaired: loose trim pieces poked through both door mirrors, and a black copy of the mirror shell peeked out round them (four more CarFix cuts). Leather made duller (soft_leather_r2). The carfix rows and right-hand drive named above are in.
Not checked: doors open, night, a phone, a judge who did not build it.
