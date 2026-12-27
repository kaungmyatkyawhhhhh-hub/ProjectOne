# Next time in Studio - steps (written 27 Dec 2026)

**Why this list:** a number plate picture of ours held a tiny made-up QR code and Roblox took it down (it reads any such code as an off-site link). Everything after it is prepared offline and waits here.

## First, before anything else
1. Nobody uploads until `python tools/upload_check.py` says PASS and somebody has looked at the picture at full size.
2. The old plate picture 139559405349115 (`plate_color3.png`) has the same square and was still being reviewed: archive it first, together with 114364006119420 if it still exists. It was never in a saved version.
3. Focus RS, engine picture 130444527194786 (in the game today): a car sticker with a real dot code and a real maker's name. Upload `imports/sync/carfix/dearb_focus_rs_engine.png`, put it on with `CF.run({"dearb_focus_rs"})` before any other car, look that no part wears the old one, archive the old one. Other cars: list `Games/CityLegends/build/upload_check_proof/car_pictures.md`.
4. Unsaved work: a complete copy of Studio's recovery file is `Games/CityLegends/build/rescue/rescue_27dec_1954.rbxl` (19:54, 108 MB, all chunks read, today's cars and wheels are in it). The owner opens Studio and the place as usual. Then compare: is `ServerStorage.RimKit3` there with 133 meshes, `CarModels.bugotti_chiron` with v3 wheels, `toyoka_chaser` with the new inside? If not, the recovery file is the source.
5. `PlayerData.storeName` in that file is a TEST name, and `FirstCellOff`, `_T27`, `_PlayKit` are test leftovers: `_G.testOff()` and `tools/leave_studio.luau` (must say CLEAN) before any save.

## Then, in this order
1. Pack t99 (scripts of today), swap, one Play.
2. Plate version 5 with the clean pictures: upload, ids into `PlatePlace.luau`, place, look at 25 cm, day and night.
3. Wheels set 4: `imports/sync/wheels3_m4*.glb` (split: at most 2 MB a file) and `wheels3_p4.glb`, then `add_ids.py`, `RimSwap3`.
4. Roof repair and roof colours, Urus glow: the one-look tests in their notes.
5. Insides that are finished: pictures, model, `ids.json`, `CabinPlace27`.
6. `CM.near()` list for the moving parts, then cut the cars again (audy_r8 first undone).
7. CarFix27 rows, car tour, look at the sheets.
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
