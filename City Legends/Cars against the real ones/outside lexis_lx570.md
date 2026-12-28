# lexis_lx570: the outside against the real car

28 December 2026. The 2016 to 2021 LX 570 (J200), black, left-hand drive. Outside only. The wheels are in `build/wheels4/`, the inside is another helper's job. Nothing is in Studio or in `src/` yet.

## The ten biggest differences I found, and what happened to them
| # | Seen next to the photos | Now |
|---|---|---|
| 1 | Maker's oval in the grille | Chrome ring with a plain dark dome |
| 2 | Maker's sign and letters on the tailgate | Gone, the skin behind was already closed |
| 3 | Tail lamps dark inside | Red light guides behind the glass, running over from the tailgate to the side |
| 4 | Reversing lamps were empty chrome holes | Ribbed clear lenses |
| 5 | Lower L lamps dark, no frame | Chrome frame and a round lamp |
| 6 | Grille bars without their chrome lower edge | Chrome edge on every bar |
| 7 | Step on the rear bumper in body colour | Black, as on the real car |
| 8 | Headlamp washer covers broken, no parking sensors | New covers, eight sensors laid on the skin |
| 9 | Painted walls to be seen behind glass and grille | Dark |
| 10 | Car stood 18 mm too high, on tyres 36 mm too tall | Lowered to fit the 808 mm wheels (275/50 R21) |

Also done: the shut sunroof is one shiny black panel (it lay there twice, in glass and dull black); millimetre holes in the skin closed (they showed as black dots in the chrome), corners that were lit from the wrong side put right, faces hidden under others cut away against flicker.

Already good in the bought model and left alone: body shape, spindle grille, three-lens headlamps with the L-shaped day light, side steps, roof rails, two-part tailgate (stays shut, panel gaps visible).

## Sizes
| | Ours | Real |
|---|---|---|
| Length | 5.118 m | 5.065 to 5.080 m |
| Height | 1.877 m | about 1.91 m |
| Wheelbase | 2.850 m | 2.850 m |

The size was set by the wheelbase. So the car is about 1% too long and about 3 cm too low.

## Doors
Four doors, each its own group; windows go with them, mirrors go with the front doors. The bought model had real door frames, so nothing had to be cut. Hinges: front (0.988, -0.874, 0.8), rear (0.93, 0.262, 0.8), 65 degrees. Offline swing check: no door touches the body or the next door at 30 or 65 degrees. Shut, the inner edges of the doors press into the door frame (as seals do), out of sight. At 10 degrees the rear doors still brush the frame on the inside.

## Checks
- 211,469 triangles in 66 parts, the biggest 17,034 (limits 230,000 and 18,000). Door cards and console: 6,191 more, in their own file. The black backs (`Body_JambCover`): about 17,000 more, in the doors file.
- No name with badge, logo or emblem in it.
- Faces under another face closer than 3.5 mm: an estimated 2,160 square cm left, 8,839 before. **So the flicker rule is not fully met.** What is left is mostly edges of pieces that lie on each other. Look at it once in the game.
- Gaps with the doors open: the only rays that get through go out through the rear wheel opening, not through the door frame.
- Left against right: the exhaust is one-sided, as on the real car. The lower inside of the right front door is in `Body_Trim` where the left one is in the cabin file; the model came like that.
- Corners lit from the wrong side: found and corrected in the build. `tools/cars/shading.py`, `turned.py` and `sides.py` themselves were not run: they read `build/repair/cars/`, where this car is not. I used the same measures in my own scripts.
- 3D gate: Sheet PASS, Views PASS, Shade FAIL. Shade wants shadows painted into the model; this is glossy car paint that the game lights itself, so I left it.
- Nobody but me has looked at it yet. `build/new4/lexis_lx570/compare.jpg` has the photos next to ours.

## For whoever puts it in the game
- Plate line for `src/shared/PlateSpots.lua` (measured offline, not yet tried in the game):
  `lexis_lx570 = { rear = { 0.1682, 0.0260, 0.7, 0.0645, 0.0294 }, front = { 0.1211, 0.0025, 0.0, 0.0645, 0.0294 } },`
- The lamp parts carry the names that `CarLamps.lua` really reads (`LampFx_HeadCoreL`, `LampFx_HeadGlassL`, `LampFx_TurnFL`, `LampFx_TurnRL`, `LampFx_RevL`, `LampFx_TailL`, `LampFx_MirrorTurnL`, the same with R, `LampFx_Stop`, `LampFx_Fog`), not the names in the brief (`LampFx_Drl`, `LampFx_Turn_L`): the code does not read those.
- Still to enter by hand: `CarLamps.CARS`, LED tint, `LampLife.TURN_LED` and `TAIL_LED`.
- Door cards and console are not in the outside. They are in `build/new4/lexis_lx570/cabin.blend` for the inside helper.
- The doors file holds the four doors and the black backs (`Body_JambCover`); the body comes from `lexis_lx570.fbx`.

## Still different from the real car
- The lower rear bumper reflects a little wavy, seen close.
- The tail lamps have smooth light guides; the real ones show rows of small LED dots.
- The slim strip above the tail lamp is dark until the indicator is on; the real one has a row of small LEDs.
- No maker's sign or "LX 570" letters on the tailgate, on purpose.
- The pictures use the bought model's own wheels as a stand-in. They are not in the delivered files.

## Credits
Model: "LX 570" by VladGolik on Sketchfab, licence CC Attribution, changed by us. Photos used to compare: Wikimedia Commons, by Ethan Llamas, Kevauto and Tokumeigakarinoaoshima (CC BY-SA 4.0 on the pages I checked; the tail lamp photo's page was not checked). The photos show the maker's badge and stay in `build/`.
