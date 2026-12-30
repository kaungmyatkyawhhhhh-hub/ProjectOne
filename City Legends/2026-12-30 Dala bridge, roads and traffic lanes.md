# 30 December: Dala bridge, roads, traffic lanes (saved clean as 3295, then 3300)

**In the game now**
- **Dala bridge** rebuilt from photos: three ramps, towers, cables, lamps, toll gate, traffic both ways. Drove up from the city side: smooth, 0 to 105. 60 fps by day and at night. Tool `tools/yangon/DalaBridge29.luau`.
- **Roads A and B:** the join under flyovers and one roundabout (43 new pieces), road lines of the whole map redrawn (752 pieces). Tool `tools/road_surface/RoadSwap29.luau`.
- **Cars drove inside each other:** on 164 stretches (15,600 pieces) two lanes of one road lay on ONE line. The outer lane now ends there, its cars change into the inner one and back out. Left: 175 pieces, most on Baho Road. Tool `tools/yangon/city/lanes_merge30.py` (without `--write` it only counts).
- **The Central:** green wall gone, lane, hedge and posts from photos; 179 buried old building records cut out. **Sedona:** materials.
- **Sky at dusk** is no longer purple. Roblox dyes the sky from sun clock 18:15, so the sun clock jumps 18.1 to 21.7 at game hour 19.4.
- **Lamp without a pole** (Rider): a keep-out box removed the pole, not its lamp head. Now both go.

- **3300:** softer tyre wear on the bridge, calmer bridge lights, cables no longer end in the air where a venue took their pole (Optima), grass lumps off the roundabout's pavement, Novotel: white wall and trees like the photos, old toy van gone (`PlacesSmall30.luau`); Sedona's round bay is green glass.

**Lessons**
- A see-through picture is drawn in hard steps unless the part has Transparency 0.02. Road wear: only darker than the road, never paler.
- Test switches (`_G`) are gone after the one-button check: load the kit again, or the Play uses the live save store.
- After new road pieces run `PaveSink28`, but plan only squares deeper than 2.4. All of them = 284,323 boxes (built by mistake, removed). 4,765 now.
- Old pieces waiting in ServerStorage cost gigabytes: `done()` as soon as it is judged.
- A new lane height needs every lane on that road checked, not only the ones the brief names.
- Real lattice pictures look like codes to the upload check: leave them out.

**Not done:** 25 more roundabouts (C), 76 flyover feet (D), Baho Road's third lane, own sounds for the bridge. The Burmese name on the toll gate needs a reader.
**Way back:** place version 3286.


## Blind judge on version 3300 (30 Dec, fourth round)
Ten pictures, five ours and five real: all ten named correctly, so **0 of 5 of ours passed**.
What it named most: light, trees, road surface, few people and motorbikes, clean white cars, blank or white windows, clean walls, the cut-out sun.

Measured on the same pictures, because a judge can be wrong about the reason:

| | ours | real |
|---|---|---|
| road by day | 53,53,55 to 79,76,76 | 54,63,65 to 82,81,87 |
| tree crowns, middle | 29,42,20 and 44,55,26 | 18,20,16 / 27,51,24 / 32,42,30 |
| tree crowns, sunlit | 76,91,52 to 104,116,67 | 69,94,58 to 78,70,54 |

So road and tree colours already sit inside the real range: do not change them again. Left to repair, in this order:
**Done the same day (looked at in a Play):** 1 and 2 below, open shops lit from inside, Dala side concrete toned down and its grass made level (dark slits gone).
1. The sun was a white plate (Roblox's own size 21 by day, 9 in the evening): now 4 and 5 (`DayCycle.setSky`).
2. Rooms close by at night burn out to pure white (the mesh `NWH`, one per cell, now `ROOM_NEAR` in `WorldFx`; it is not part of the kit, so hiding kit pieces never found it); real ones are 130 to 170.
3. Empty streets: stalls, bicycles and more mixed cars near the camera, on High only. No motorbikes, whatever the judge says: they are not allowed in most of Yangon and our photos show none.
4. Same tree and palm shapes in rows; dead fronds, lean, different heights.

**A strong PC started on Low:** AUTO measured the first seconds, while the city loads (21 to 56 fps), and went to Low; back on High after about 40 s. A PC's first 4 windows (20 s) now say nothing, up to 8 when the graphics chip is idle (`AutoQuality.Start`, `StartIdle`). Found by the FULL check, row "pc".

## 31 Dec: eight roundabouts redrawn (batch c1, in the game)
- Sule, Hanthawaddy, Inya side and five more (numbers 1 to 7, 25, 26 in `build/roads29/HANDOVER.md`): 121 road pieces, 3,862 new driving boxes, 474 old pavement boxes that stood over the new road out.
- Islands: grass dome, paved ring, and hedges in the pattern seen on the satellite. One mesh per island (`tools/road_surface/r29/hedges.py` bends our own hedge along the runs; model 71263276804907), so about 5 draws for 1,848 planted points. Palms and trees are clones. All in `Landmarks.Rings29`.
- Checked in a Play by day: Hanthawaddy, 3 and Sule look like roads now; a car-sized box slid round Sule's ring on three circles meets nothing.
- Edit draws the ground late after a cut and may show it over the road or not at all: judge in a Play.
- Road pieces are now 3,646 (`cloud_check.py`). Undo = the version before the save of 31 Dec.
- Open: Sule's shop ring and City Hall behind it are now the worst things there; statue of roundabout 5 has no photo, left out; the gold bowl on 3 is flat yellow.
