# Inside of lexis_lfa_circuit (the track package of 2012)

Built offline 28 Dec 2026, driver on the LEFT. Not in Studio yet. Design: `Games/CityLegends/tools/cabins/designs/lexis_lfa_circuit.py`: the inside of [[inside lexis_lfa]] with options.

**Side:** the game's car has the wheel on the left. Of the 64 real cars 32 were left and 32 right-hand drive, so left is fine.

## What is different from the normal car
1. Its own seats: one-piece carbon buckets with black suede cushions, two belt slots, low sides at the thighs, high sides at the ribs, the head part fixed. Black suede on dash and console too.
2. Black grips and black carpet instead of red.
3. Orange-red stitches.
4. Dark bronze-grey metal instead of silver.
5. Carbon rails beside the console.

The dial, ring, wheel and doors have the same shapes. The middle screen sits 2.6 mm higher and 6.4 mm further back than in the normal car, same size, row `main`.

## How it was made
This car's own old inside is squeezed by 1 % in two of its four parts. So the normal car's pieces are used, moved by 2.6 mm up and 6.4 mm back.

The buckets are new (`bucket()` in the design file): one curve for the middle of the seat, measured on the old one, and the width and side height along it. The carbon back is a second skin about 4.5 cm behind the suede.

## When it goes into the game
Everything in [[inside lexis_lfa]] counts here too (texts line, ring slide). Carbon boxes to drop: `[-2.33, 0.11, -1.02, -2.05, 0.7, 0.79, 458]`, `[2.05, 0.11, -1.02, 2.33, 0.7, 0.79, 458]`, `[-2.27, 0.06, -1.61, -0.45, 0.64, -0.71, 469]`, `[0.45, 0.07, -1.64, 2.27, 0.64, -0.71, 476]`.

The ten small carbon rings round the old console buttons go too (118 faces each, five left, five right): `[-0.41, 0.05, -0.84, -0.31, 0.08, -0.75]`, `[-0.39, 0.04, -0.72, -0.32, 0.06, -0.65]`, `[-0.38, 0.02, -0.65, -0.31, 0.05, -0.59]`, `[-0.36, -0.05, -0.37, -0.26, -0.01, -0.27]`, `[-0.35, -0.07, -0.27, -0.25, -0.04, -0.18]` and the same five with X turned round.

The passenger's old belt and tongue go too: they sit twice in the body and would stick out of the new bucket. Box in `Body_Trim2` and in `Body_Trim_p2`, 304 faces each: `[1.51, -0.88, 0.83, 1.92, 0.99, 2.80, 304]`.

## Not the same as the photos
No photo shows the back of the bucket: its carbon back is plain, with the two slots. In one photo the whole lower door is carbon too; ours is suede.

## Still open
- Gas pedal: clear of the carpet at rest (4 mm higher and 10 mm further back than in the normal car). Fully pressed (13 degrees) 3 of its 20 corners touch the carpet.
- A small patch of body paint shows in the switch panel left of the wheel, seen from the feet.
- The test pictures show little of the clear lacquer's shine: judge that in Studio.

## Photos
- lexusenthusiast.com: "Full Lexus LFA Nürburgring Package Details"
- carbuzz.com: "Japanese Cars Faster Than A Corvette C8"
- rmsothebys.com: Monterey 2021
- supercarnostalgia.com/blog/lexus-lfa (numbers built)

## In the game (28 Dec)
Placed, shares the pictures of the LFA (darker metal, bigger digits). Not looked at on its own yet: the belt piece in Body_Trim2.
