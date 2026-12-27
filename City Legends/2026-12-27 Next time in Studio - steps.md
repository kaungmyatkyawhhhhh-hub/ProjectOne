# Next time in Studio - steps (written 27 Dec 2026)

**Why this list:** a number plate picture of ours held a tiny made-up QR code and Roblox took it down (it reads any such code as an off-site link). Everything after it is prepared offline and waits here.

## First, before anything else
1. Nobody uploads until `python tools/upload_check.py` says PASS and somebody has looked at the picture at full size.
2. The old plate picture 139559405349115 (`plate_color3.png`) has the same square and was still being reviewed: archive it first, together with 114364006119420 if it still exists. It was never in a saved version.
3. Focus RS, engine picture 130444527194786 (in the game today): a car sticker with a real dot code and a real maker's name. Upload `imports/sync/carfix/dearb_focus_rs_engine.png`, put it on with `CF.run({"dearb_focus_rs"})` before any other car, look that no part wears the old one, archive the old one. Other cars: list `Games/CityLegends/build/upload_check_proof/car_pictures.md`. The Bentayga's engine picture has three tiny dot codes too: same treatment, right after the Focus (clean picture and rows: `build/repair/clean_pictures.json`, file named there).
4. Unsaved work: a complete copy of Studio's recovery file is `Games/CityLegends/build/rescue/rescue_27dec_1954.rbxl` (19:54, 108 MB, all chunks read, today's cars and wheels are in it). The owner opens Studio and the place as usual. Then compare: is `ServerStorage.RimKit3` there with 133 meshes, `CarModels.bugotti_chiron` with v3 wheels, `toyoka_chaser` with the new inside? If not, the recovery file is the source.
5. `PlayerData.storeName` in that file is a TEST name, and `FirstCellOff`, `_T27`, `_PlayKit` are test leftovers: `_G.testOff()` and `tools/leave_studio.luau` (must say CLEAN) before any save.

## Then, in this order
1. Pack t99 (scripts of today), swap, one Play.
2. Plate version 5 with the clean pictures: upload, ids into `PlatePlace.luau`, place, look at 25 cm, day and night.
3. Wheels set 4: first `python tools/wheels/next_wheels.py 4 list` (it also finds repaired designs: 13 of the first sets), then without `list`; upload `wheels3_m4a…` and `wheels3_p4.glb`, `add_ids.py`. In `ServerStorage.WheelsV3Holding` the old shapes of a repaired design go out before the new ones come in; then `RimSwap3`. The Sterrato wears the new tyre kind `terrain`. Slim caliper without its wire: `imports/sync/wheels3/brakes3_cal1.glb` takes the place of `R2_Cal1A` and `R2_Cal1B`, then `buildKit` and apply again on cars with caliper "1".
4. Roof repair and roof colours, Urus glow: the one-look tests in their notes.
5. Insides that are finished: pictures, model, `ids.json`, `CabinPlace27`.
6. `CM.near()` list for the moving parts, then cut the cars again (audy_r8 first undone).
7. CarFix27 rows (58 cars; upload `imports/sync/carfix/*.png` first, ids into `ids.json`), car tour, look at the sheets. Paints: `tools/cars/paints.json` wins over the field `paint`; `shared/Cars.lua` has all of them, so rows and script go in together. The numbers are calculated against the game's light (note "2026-12-28 Car paints and the game's light"): put a red (599), a yellow (Urus) and a blue car (R34) in first and look, then the rest. Shop and crate photos no longer fit where the colour changed a lot: M3 E92 (white, now orange), SL65 (white, now dark grey), SVJ63, CP9A, 350Z, Sterrato: new photos. After it the lamp and dial scripts and five looks: note "2026-12-28 Lamps, dials and marks - what to look at".
8. Sounds for the moving parts: search list from `tools/sound`.
9. Full check, cloud check, save, then the owner publishes.

## Seen in Studio's Edit, 27 Dec 21:15 (only looked, nothing changed)
- Place version number 3146. It still holds `PlateKit` with the old picture, `_T27`, `WheelsV3Holding`, `OldCabin27` and `FirstCellOff` = true. So **no version from 3060 up to the next clean save may be published.**
- `RimKit3` is not directly under ReplicatedStorage: look where the wheels stand, and compare with the rescue file before the first change.
- `CustomsClient`, `CarFinish`, `CarSkin`, `GlassFilm`, `CarMoves` on the PC are newer than in Studio (roofs, Urus lamps, film, sound calls).

## Roofs: the order matters
1. Run CarFix27 with the roof rows (`tools/cars/carfix/roofs/`) on SVJ63, Urus, GT3, M4, M5 F90 and Pur Sport **before** the new `CustomsClient` goes in: without the cut, 2ND COLOUR does nothing to those roofs.
2. SVJ, STO and Performante work at once, but sills, lip or engine cover change too until they are cut.
3. Look: SVJ63 roof matt black, its red lines stay red whatever the roof colour. Veyron Sport ducts orange (tight match, Studio may refuse the row).

## Moving parts (rows rewritten on 27 Dec, evening)
1. On 11 cars the wiper row also took vents or pieces of the dashboard: every car already cut (12C, lp750, r8, lp700, veyron_sport, countach) is **undone first**, then `CM.check` on the 41 changed cars, then `CM.run`.
2. The eight cars still open: the call stands in `tools/moves/needs_studio.md` (`CM.near`).
3. Look at night: Countach and AE86 pop-ups come up with their lamps in them, dark while shut. 12C: no rods over the closed wing.
4. AE86, middle of the grille, seen close: the source file has the real model's name there. If it stands on our car (`Body_Grille`), it goes out. In today's pictures the plate hides that spot.

## Myanmar Plaza inside: no adverts of real products or schools
- Shop signs stay (plain names, no logos, that is our rule). The LED ribbon on 1F and the magenta ribbon on 3F advertised a real phone and a real school, the two red banners two real schools. Redrawn with the mall's own words: upload `imports/interior_2026/ribbon1.png` and `ribbon3.png`, put the new ids into `PICTURES.RB1` / `RB3` in `tools/yangon/MCInteriors2026.luau`, swap them on the map, run `M.banners()`.
- SL65: the seat picture (`imports/sync/carfix/bentz_sl65bs_seat.png`) has a real maker's logo on a dial: repaint before upload, look at the car in the game too.

## New insides: what each needs beside `place.py`
**Moving parts (28 Dec, solved for all new insides):** `python tools/cabins/moves.py` measures the hinge of every stalk, pedal, lever, hand brake and paddle from the finished shape and writes `hinges.json` + the rows in `CarMovesData.lua`; `place.py` hands them to `CabinPlace27`, which gives the pieces their attributes. Run `moves.py`, then `place.py`, before the pack; sync `CarMovesData`. The lines below about old rows in `CarMovesData.lua` are done by this. Look in the first Play: indicator right = the stalk on the right goes down, P = the hand brake grip comes up, W = the gas pedal goes in. Test: `python tools/moves/test_moves.py`.
The scripts `rhd_hooks.py` and `screens.py <id>` run only when that car's new inside is placed in the same turn (else the driver sits right in an old left-hand inside).
- toyoka_chaser (right, 44,860 triangles, 25 parts, gate PASS, built again 28 Dec 04:59 with the steering wheel arms the right way out; stalks, hand brake and pedals are own pieces now, 7 in all; the knob shows 1-3-5 / 2-4-R): Studio has the OLD build (85145147742075). First `_G.run("CabinPlace27","toyoka_chaser","undo")`, then upload the new glb and pictures, `ids.json`, `place.py`, place. The hooks are in already.
- nisun_gtr (right, 44,967 triangles, gate PASS): the drawn `LiveGTR` dials go off through `OWN_NEEDLES` (`CarSkin.lua` 64 and 182); `CarMovesData.lua` 321; gear letter in the blue disc of the dials, middle (216, 45) mm; look at the nismo version too, it shares the car. Seats: cushions look flat, judge them in the game's light first.
- nisun_350z (right, 35,291 triangles, 40,452 with Cover, gate PASS): the drawn `LiveZ33` dials go off through `OWN_NEEDLES` (`CarSkin.lua` 128 and 175); new rows for the old ones at `CarScreensData.lua` 607; new pivots at `CarMovesData.lua` 166 (lever, pedals, hand brake, stalks, door handles). Look: old glowing numbers of `Body_Lamp` on the left, radio and wheel centre too plain, dash corner from outside through the glass.
- pleiad_zc6 (right, 44,675 triangles, gate PASS, best one so far): `LiveBRZ` goes off by `rhd_hooks.py`; add the speed digits to `CarSkin.DIAL_NEEDLES`: `pleiad_zc6 = {{ kind="digits", unit="kmh", at=Vector3.new(0.0300, 0.0137, -0.2552), face=Vector3.new(0, 0.2588, 0.9659), length=0.0296, scale="" }}`; door handles have no move kind yet.
- pleiad_gdb (right, 44,683 triangles, gate PASS, 28 Dec; very close to the photos): `rhd_hooks.py`, `screens.py pleiad_gdb`. Look: one round, the right rear side too (our copy on disk has a hole there, most likely not the game's model); stepped black edge on the open door's window frame.
- nisun_r34 (right, 42,801 triangles, gate PASS, 28 Dec; I looked at it next to the photos: very close): `rhd_hooks.py` also moves its small screen on the dash onto the new glass, `screens.py nisun_r34`. Look: the small screen fills its frame and turns with nothing in front, all four needles move, the old drawn dials are gone, gear lever and hand brake turn, a door open once (small black crumbs of the old inside on the door's back).
- ronin_ct9a (right, 44,193 triangles, gate PASS, 28 Dec; I looked at it next to the photos: dash, dials, seats and doors close; the belts get one last small round, then the number may change): its dials are the real Evo IX plate now, no longer the older car's. `screens.py ronin_ct9a`, `rhd_hooks.py --check ronin_ct9a` first. Look: is the black strip on the dash glossy, does the carpet look too flat, are there pale crumbs at the front door gaps with a door open.
- **Both sides (28 Dec, corrected):** no real hole is proven. The holes seen at pleiad_gdb (right rear side) and toyoka_chaser (front lip) are in our copies on disk, which are pieced together from the source; the game's own picture of the Chaser shows a whole bumper. One look at the Subaru's right side settles it. Real fault: nisun_r34, white smears round the fuel flap on the right side (row in `tools/cars/carfix/sides/`, new mode "smooth"). Also look at the shading of ferrara_458spider, lambrini_lp560, nisun_gtr and the doors of bnw_m5_e60 (`python tools/cars/shading.py`), and for small dark slits on the flanks of nisun_r34 and lambrini_lp570 (some paint faces there look inwards). Our pictures always show the left side: from now on one look at the right side of every car too.
