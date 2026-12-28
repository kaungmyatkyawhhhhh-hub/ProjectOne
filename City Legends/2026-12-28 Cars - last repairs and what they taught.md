---
tags: [city-legends, cars, lessons]
created: 2026-12-28
---
# Cars: last repairs and what they taught (28 Dec 2026)

Follows [[2026-12-27 Next time in Studio - steps]]. Seen in a Play on 28 Dec unless a line says otherwise.

## Found and repaired
- **All small dials and warning lamps were switched off on every car.** `CarSkin.hide()` turned off every SurfaceGui that is added to a car later, our own `OwnDial` parts too. It now skips them. The offline tests were green the whole time: they checked positions, not whether a player sees the thing. Looking in a Play found it.
- Focus RS: dials sat 4 to 5 cm too high, because the steering wheel's point had moved since they were measured. Measure again after moving a wheel.
- Mirrors: the picture lay behind the car's own glass on 27 cars. `tools/moves/mirror_check.py --write` measures how far it must come forward (`mirror_push.json`).
- STO: turquoise edges came from a colour baked into the mesh. A part's Color multiplies with it, so the part gets the opposite tint.
- Rear plate of the Continental: `up` in `PlateSpots` counts from the ground line, not from the lowest edge of the body.
- R34: a black triangle under the third brake light was wrong shading, not a hole. CarFix has the mode `smooth` for that.
- LP560: black dials like the real car; clean dial pictures for three cars.
- CarFix data comes in two halves: the second `CF.load` replaces the first. Load the half your car is in, then run.

## Taken out of the place
34 backup folders, 188 old car copies, the old wheels (103) and the old cabin. Studio needs less memory. All of it is still in the rescue file on the PC.

## Still open
- GDB: third brake light does not light up by itself.
- Seven Japanese cars still have their old inside: AE86, Supra, GT-R Nismo, CP9A (two), LFA (two).
- 14 sounds for moving parts are wired but silent, until the owner has listened to them.
- About 39 small CarFix rows; Performante has small holes in lip and wing that need a new mesh.
- The five new insides and the 8 repaired cars were not looked at again by a fresh judge.
- Cost of the exact car meshes and new wheels on a cheap phone is not measured.
