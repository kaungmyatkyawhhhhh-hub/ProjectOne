# Outside: bentz_g63 (the old square body, 2012 to 2015 face)

28 December 2026. Offline work only: nothing uploaded, Studio not touched, `src/` not touched.

## How it was made
- The first model (29,000 triangles) had the right sizes but was simple and angular. Patching it would have left its flat corners everywhere, so the **whole outside was built new in code** on the sizes measured from it, checked against photos. None of its outer triangles are left.
- The second file (7 million triangles) was **not opened and not used**.
- Scripts: `Games/CityLegends/tools/newcar/g63/` (`build.py` makes the shape, `all.sh` packs, swings the doors, writes the files and the pictures, `check.py` looks for flicker, wrong light and holes).

## The ten biggest differences, all repaired
1. Angular headlamps: now round, chrome bowl in facets, dark projector lens in a ring, clear glass in front.
2. Old grille with a net and three bars: now two thick chrome bars, fine net behind, chrome frame. The middle is a plain chrome ring with a black dome, no sign.
3. No day lights: now a strip with five LEDs under each headlamp.
4. Coarse bumper: now the wide one with three net intakes, two chrome guards, parking sensors and a dark guard plate below.
5. Eight-cornered wheel arches: now smooth and round, with a turned-in lip and a rubber line to the body.
6. Doors were painted lines: now four cut doors with rolled edges, real gaps, a rubber and a closed face behind.
7. No hinges or handles: now outside hinges in three knuckles and grab handles with the round push button.
8. Flat step and pipes: now a ribbed board with two bright rails, and two slanted pipes each side in front of the rear wheels.
9. Faceted spare wheel cover with a star: now a round steel band, body-colour face, plain black panel.
10. Blocky rear: now small flat lamps with cells inside, a tailgate with its own two hinges and handle, bumper with step pads, wiper, high brake lamp.
Also new: rain gutter, six roof ribs, turn signals on the wings, vent grilles in the wings, bonnet with its raised middle, mirrors with a light strip, aerial.

## Sizes against the real car (metres)
| | ours | real |
|---|---|---|
| wheelbase | 2.850 | 2.850 |
| length with spare wheel | 4.66 | 4.66 to 4.79 (sources differ) |
| width with mirrors | 2.06 | 2.055 |
| height without aerial | 1.95 | 1.935 to 1.951 |

## Second repair, same day
- Turn signals on the wings: clear glass (`SeeThrough_LensClear`, was `SeeThrough_LensAmber`) over a bright dish with a small orange bulb (`LampFx_Turn_L/R`). Day light strip: five round LEDs in thin rings on a dark floor with dark walls, readable from 4 m.
- Wheel houses and the plate behind the bumper: open edges closed. Body, doors and glass openings did not move, so an inside made for the first version fits.

## What the checks say
- 169,587 triangles without wheels and inside (limit 230,000), 31 parts, the biggest 17,232.
- 3D gate: PASS with the lamp parts counted as glowing (`--glow lampfx`). Without that switch it says FAIL on "Shade", because lamps, glass and chrome have no soft corner shading on purpose.
- Doors swung against the body, 0 to 65 degrees: rear doors free. The front doors touch the leaf of their own upper hinge from 60 on, so they open to 55 (clean there). Shut, the rear doors cross the hidden inner fold of the rear side panel in 4 triangles, not visible.
- Flicker (faces under 3.5 mm apart that look the same way): the large ones are gone. About 25 small spots are left, most of them behind other parts or 2.2 to 3.4 mm apart; the visible ones are thin edges (gutter on the front roof lip, step end caps).
- No light comes through the shut door gaps from the side. From low down small slits show under the tailgate, and hairlines deep inside the wheel houses.
- Paint lit from the wrong side: one small spot at the rear inner corner of each wing, by the windscreen (60 cm2 each). Not seen in the pictures. No turned faces.
- `shading.py`, `turned.py` and `sides.py` read only cars that are in the game, so the same tests were done by our own `check.py`.
- Side by side with five real photos after two repair rounds: `Games/CityLegends/build/new4/bentz_g63/compare.jpg` (stays on this PC: badges and plates in the photos).

## What is still different from the real car
- The plate holder is short and tall for our plate size; the photo car has the long European plate.
- No tow hook, no camera eye in the middle intake, no washer jets, no key locks, no small vents above the rear side windows.
- The light strip in the mirror is two lines, not a clear lens.
- Rear lamp cells are regular; the real ones have more depth and sparkle.
- Judged only by the builder so far. Somebody else should look at `compare.jpg`.

## For whoever puts it in the game
- Lamp parts carry the brief's names (`LampFx_Head, _Drl, _Turn_L, _Turn_R, _Tail, _Stop, _Reverse, _Fog`). `CarLamps.lua` looks for `LampFx_HeadCoreL/R, HeadGlass, TurnF, TurnR, Rev, Tail`: they must be renamed or mapped at import. `LampFx_TurnSide_L/R` is the light strip in the mirrors (silver when off).
- One reverse lamp (right) and one red fog lamp (left) in the rear bumper, as on the car for right-hand traffic.
- Line for `src/shared/PlateSpots.lua` (worked out from the shape, not yet scanned in Studio):
  `bentz_g63 = { rear = { 0.1106, 0.0578, 0.0, 0.0730, 0.0333 }, front = { 0.1335, 0.0000, 0.0, 0.0730, 0.0333 } },`
- The first model's inside pieces are apart in `imports/new_cars/bentz_g63_cabin.blend`, not checked for badges.

## Credits
Sizes and the inside pieces: "Sxi.Sai" (CC-BY) and "Lexyc16" (CC-BY), changed by us.
