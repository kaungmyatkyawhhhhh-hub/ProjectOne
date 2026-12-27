# Next time in Studio - steps (written 27 Dec 2026)

**Why this list:** a number plate picture of ours held a tiny made-up QR code and Roblox took it down (it reads any such code as an off-site link). Everything after it is prepared offline and waits here.

## First, before anything else
1. Nobody uploads until `python tools/upload_check.py` says PASS and somebody has looked at the picture at full size.
2. The old plate picture 139559405349115 (`plate_color3.png`) has the same square and was still being reviewed: archive it first, together with 114364006119420 if it still exists. It was never in a saved version.
3. Unsaved work: a complete copy of Studio's recovery file is `Games/CityLegends/build/rescue/rescue_27dec_1954.rbxl` (19:54, 108 MB, all chunks read, today's cars and wheels are in it). The owner opens Studio and the place as usual. Then compare: is `ServerStorage.RimKit3` there with 133 meshes, `CarModels.bugotti_chiron` with v3 wheels, `toyoka_chaser` with the new inside? If not, the recovery file is the source.
4. `PlayerData.storeName` in that file is a TEST name, and `FirstCellOff`, `_T27`, `_PlayKit` are test leftovers: `_G.testOff()` and `tools/leave_studio.luau` (must say CLEAN) before any save.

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
