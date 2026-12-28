# Outside: bnw_m3_f80 (four-door saloon, 2017/18 face with the late LED lamps)

28 December 2026. Offline work only: nothing uploaded, Studio not touched, `src/` not touched. The owner's bar: a picture of it on social media must not look like a game.

## How it was made
- **Kept from our own M4 coupe (`bnw_m4_f82`), because the real cars share it:** front bumper, front wings, bonnet, grille, headlamps, mirrors, lower rear bumper. Rounded finer, and cut where the M3 begins.
- **Built new from photos:** both sides with four doors, door windows and rear pillar with its kink, roof, front and rear window, boot lid with its small lip, rear lamps, sills' upper line, panel between the pipes, four pipes, wheel houses, fuel flap, handles. The coupe was not stretched.
- Cameras of the photos were worked out first, so photo and model stand in the same place and lines could be measured.
- Nothing of the M4's old inside was taken over: the cabin is empty for the inside job.
- Scripts: `Games/CityLegends/tools/newcar/m3f80/`. Order: `keep.py`, `build.py`, `closing.py`, `all.sh` (packs, swings the doors, writes files and pictures); `compare.py` and `check.py` look at the result.

## The ten biggest differences found in three rounds, all repaired
1. White wheel barrels: now dark, with tyres in the real sizes.
2. Rear lamps were one flat bright red: now dark red glass with the two light tubes and dark fields behind.
3. Ripples at the lower corners of the rear window: the roof sheet is smooth there now.
4. Reflections on the bonnet broke into shards (the M4 has few, long triangles there): finer triangles laid on one smooth sheet. The M4 itself still has this.
5. Panel gaps read too pale: the walls of the gaps are shaded dark, one dark line under the boot lid.
6. The painted lip of the rear bumper stopped at the pipes: it now runs over them to the corner.
7. Pipes were black discs: now dark chrome rims.
8. Headlamps looked milky: dark housing, clearer glass.
9. Paint flap and dark wedge at the foot of the front pillar and window corners: closed.
10. Missing small lines: covers of the lamp washers, round tow cover at the rear, step in the sill evened out.

## Sizes against the real car (metres)
| | ours | real |
|---|---|---|
| wheelbase | 2.812 | 2.812 |
| length | 4.659 | 4.671 |
| width with mirrors | 2.021 | about 2.04 |
| height, roof (with fin) | 1.42 (1.444) | 1.424 |
| tyres front / rear, diameter | 0.661 / 0.675 | 0.661 / 0.675 |

## What the checks say
- 228,278 triangles without wheels and inside (limit 230,000), 46 parts, the biggest 16,154.
- 3D gate: PASS on shade and views (lamp parts counted as glowing, `--glow lampfx`). Its "sheet" is a page of the real photos, not a drawn design sheet.
- Doors swung against the body, 0 to 65 degrees: free from 2 degrees on, all four. Shut, the front door frames touch the black trim at the mirror foot in 19 small triangles, black on black.
- Flicker (faces under 3.5 mm apart that look the same way): about 50 pairs left, most under the car, behind trims or inside lamps. On the outer skin: a spot by each wing vent (paint on paint, 0.5 mm), and the red reflectors (3.35 mm).
- Backs of faces (Roblox does not draw them): every place an outside eye meets one got a second face (`closing.py`, 3,612 triangles). Left: rims of a few millimetres at the mirrors and the bonnet's rear corners.
- No turned faces. Not tested in Studio or on a phone; the packed picture files were not scanned with `upload_check.py`.

## What is still different from the real car
- The lower corners of the boot lid: the real joint curves down in a round bow from the lamps, ours runs straighter.
- The dark gap under the outer rear lamps is a little wide.
- The fine lines in the headlamps are the M4's, a bit simpler than the real ones.
- The front pair of pipes has no visible silencer behind it.
- Plain places instead of the signs, no plate, wheel cap plain.
- **No photo of an F80 with open doors was found.** Door edges, inner faces and rubbers follow the usual shape, not a photo of this car.
- The last pictures `side15`, `c02`, `w1`, `a02` were taken just before the backs of faces were closed; the outer shape is the same.
- Judged only by the builder. Somebody else should look at `compare.jpg`.

## For whoever puts it in the game
- Wheel: `BnwM3F80` (19 inch double spoke), in `build/wheels4/bnw_m3_f80/`, script `tools/wheels/designs/bnwm3f80.py`. Its face has 6,358 triangles (kit limit 6,000), the whole wheel 9,308 (limit 10,000).
- Lamp names are the ones `CarLamps.lua` reads: `LampFx_HeadCoreL/R, TurnFL/R, TurnRL/R, TailL/R, StopL/R, RevL/R, MirrorTurnL/R`.
- Doors: `imports/new_cars/bnw_m3_f80_doors.fbx` and its json. Front doors open 55 degrees, rear doors 65.
- Line for `src/shared/PlateSpots.lua` (worked out from the shape, not scanned in Studio):
  `bnw_m3_f80 = { rear = { 0.1685, 0.0240, 4.0, 0.0644, 0.0322 }, front = { 0.0896, 0.0004, 0.0, 0.0744, 0.0340 } },`
- Row for `src/shared/ExhaustTips.lua` (same):
  `bnw_m3_f80 = { { -0.0777, 0.0705, 0.0073 }, { -0.0562, 0.0705, 0.0073 }, { 0.0562, 0.0705, 0.0073 }, { 0.0777, 0.0705, 0.0073 } },`
- Shop name: made-up maker as for the M4.

## Licence: read before it goes live
The front, bonnet, headlamps, mirrors and lower bumper come from our M4, and that model is "Bavarica Werkz F82" by Ddiaz Design, **CC BY-NC-SA 4.0 (non-commercial)**. The M3 takes over that risk in a game that sells Robux. Credit line needed as for the M4 (`src/shared/Credits.lua`). Selling it for Robux or in crates would be the worst case. The rest is our own work; the way out is to build those front pieces new too.

## Pictures
`Games/CityLegends/build/new4/bnw_m3_f80/compare.jpg` (stays on this PC: badges and plates in the photos). Photos looked at: Wikimedia Commons, "2017 BMW M3 (F80) sedan (2018-08-31) 01" and "02", "2016 BMW M3 (F80) sedan (2017-11-18) 01" and "02", "BMW M3 F80 white sedan", "Side View - 2015 BMW M3" (side shape only), "BMW M3 F80 57" (wheel) and others; full list in `ref/titles.json` there.
