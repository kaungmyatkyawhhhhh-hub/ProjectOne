# 1 Jan 2027: wheels, pops, five jobs, three robberies, the big Tri-Star's cabin

The owner's own words: [[2027-01-01 Owner requests - wheels, jobs, mall banks, interiors]].

## Wheels in the pavement: fixed
- Why: pavements are drawn, the ground that carries the car lay up to 2.1 studs lower.
- Now: 194,806 invisible floor pieces follow every pavement (`Roads.Walk`, made by `tools/road_surface/walk33.py`, asset 124911037244365). `client/WalkFloor.lua` lays only those within 90 studs (at most 300), so phones carry little.
- Seen in a Play on the owner's own spot at Myanmar Plaza and two others: wheels on top of the paving.

## Pops only with an ECU map
- Measured on the Dala bridge, three hard runs each: engine parts + Stage 3 ECU = 0 pops. Crackle map = 6 crackles.
- Only the four maps (burble, pop, crackle, anti-lag) and the flame map make pops.

## Five hands-on jobs (Jobs page)
Cafe worker, electrician (EPC), firefighter, cleaner, car dealer. Each played once to its pay. About $870 to $1,620 a minute, together at most $100,000 an hour.
- Weak points: cafe counter stands outside under a JUICE CO sign (no photo of the real cafe inside), a red van instead of an engine, street lamps don't change after the electrician's repair.
- The dealer's customer now gives a wish that leaves one car (test: 22 showrooms x 60).
- Off switches: `Config.Jobs.Live`, `WorkData.On`, `PlaceUses.On`.

## Three robberies (Studio only until the owner says yes)
- **The last shutter**: CB Bank in The Central. Quiet through the goods door, loud through the front.
- **Red pack**: every street ATM, quiet (E) or loud (Q).
- **The hum**: the Gems Museum, listen and lift.
- Each played to the cash. The bank's room is our own invention: no photo of it exists.
- Switches: `Config.Robberies.Trolley`, `.RedPack`, `.Hum`.

## The big Tri-Star (bentz_s680)
- Cabin with seven own materials (soft leather, leather with holes, roof cloth, carpet, satin metal, carbon, wood), two screens in the back, a passenger's own view.
- Bounce: key 0 or the button on the dash, 9 seconds. Not J: that is the leaderboard (J closes it again now; before, it held the car).
- Table for the other cars: `tools/cabins/surfaces/table.txt`.

## Traffic lanes through barriers
- `tools/road_surface/LaneWalls33.luau` feels every lane: 37 places. `lane_shift33.py` moved 17 lanes, M Tower stood on Pyay Road and went back 50 studs. 12 places left, there the road itself has to change:
  (27356,29125) (27364,29155) (27383,29225) (43914,34660) (34989,33631) (34538,28106) (34959,33595) (34265,42542) (28083,41094) (28067,41130) (34289,42573) (18003,17252).

## Later the same day: full check, version 3522, both Maybach cabins
- FULL check 37 of 37, cloud check GOOD: **3522 may be published**, then again with the GLS's inside: **3529** (37 of 37, cloud GOOD), that is the one. The check now turns every "Studio only" switch off: before, it tested the new ATM robbery and not the one players have.
- Found by the check: `setTyres` was missing in the stand-in engine (Audio, SETTERS): an error every frame while a car's own recordings load. `tools/sound/test_layers.py` has the rule now.
- S680 repaired (slits in pillars, half light switch, smeared loudspeakers, dark squares): 14 parts, new ids in `tools/cabins/ids.json`.
- GLS has a real inside, front and back: red and cream leather, diamonds with holes, black open-pore wood, drilled loudspeakers. Paddles and stalks measured again (`cut_moves.json`; `build/_gls2.py` finds the loose pieces of a new cabin in the file, no guessing in Studio).
- After CabinPlace27 on a car that CarFix27 had worked on: the pieces named `..._Fix4, 7, 8, 9, 10` of the old inside stay and flicker. CabinPlace says "OLD INSIDE STILL THERE": delete those that the new cabin has too.
- The GLS's rear windows and glass roof were solid black from inside: dark glass under another name (`Body_Trim6`). List: `FILM` in `client/CarFinish`.
- Still wrong on the GLS: sideways seams in the seats, no cream stitching on the dash.

## Lessons
- A new key: search every other use of it first. J was taken.
- A test that hears nothing proves nothing until the same run with the part fitted does hear it.
- Dark red turns pink in our light: a real red is about 78, 0, 1 in the config.
- Five parked cars stood on The Central's terrace behind a railing. A parked car belongs on road.
