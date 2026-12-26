---
tags: [city-legends, night, lighting]
created: 2026-12-26
---
# Night at the start point: lit windows, shops, road light (26 Dec 2026)

Part 3 of [[2026-12-26 Next five jobs]]. A new server starts at 17:00 and a game hour is 35 seconds, so night is what a new player sees most. Six places near the start, at 22:00, from the driver's height, normal and phone mode. Real street: clips 0797 to 0801 and the dusk photo of Myanmar Plaza (`refs/sedona/mp_aungphone.jpg`).

![[2026-12-26 Night at the start point - before and after.jpg]]

## What changed
| Was | Is | How |
|---|---|---|
| shops and flats: dark holes | lit rooms (about one in four), shops with shelves, white and Burmese signs | new pictures on the same building kit pieces (`tools/yangon/city/kit_night.py`, `KitNightApply.luau`); no new parts |
| Sedona, The Central: every window dead or a chequerboard | single lit rooms | night picture over the day picture (`night_windows.py`, `NightWindows.luau`) |
| Myanmar Plaza: black and white stripes | warm shops on the ground floor, some bays lit above, dark blue glass between | one picture on each of its two glass meshes |
| white squares floating in the sky | gone | the lit panes of map cell 19x14 stood 903 studs beside their walls; moved back |
| sky pure black, on phones too | dark, a little lighter at the horizon, clouds | `tools/sky/sky_faces.py` and one line in `DayCycle` |
| near road pale, road ahead black | grey asphalt, light all the way | `LampPools`, lamps weaker (`Config.NightLamps`) |
| side street like yellow sand | dim, warm | side lamp 2.2 -> 0.4 |

**For the frame rate (owner: "high FPS", same look), built after the judges' pictures:**
| Was | Is | Why |
|---|---|---|
| 221 SurfaceGuis with lit windows on The Central (158), the Novotel (55) and the Meliá (8) | the same pictures as Textures, clear by day (`N.towers()`) | a SurfaceGui in reach costs time every frame, in view or not: 1.6 ms on the PC (measured by the lag session) |
| 8 street lamps cast shadows at once | 3, the nearest ahead (`SHADOW_N` in `YangonRoadside`) | each one is 4 shadow passes a frame |
| the sun moves every frame | 4 small steps a second, 0.1 degree each (`DayCycle`) | every move draws every shadow again: 492 shadow draws a frame, 31 when it stands still |

## Judges (did not build it, sets without names, same pictures)
| | Before | Round 1 | Round 2 (now) |
|---|---|---|---|
| Normal mode | 4.5 / 4 | 6.5 | **6.5** |
| Phone mode | 4 / 4 | 6 | **6** |

Two different judges, one per round; both scored the old pictures too (first / second number). **The goal of 7 is not reached.** Both call the new set better at all six places. The mall, the dead windows, the floating squares and the chequerboard towers are gone from the second list. The older mark of 5.5 came from another judge with other pictures.

## Cost
Saved as **place version 2913** (not published). Triangles in thousands / draw calls, 22:00. The Studio window was wider the second time, so "now" has two columns: the same width as before (a little less sky and road), and the whole wide window.

| Place | Before | Now, same width | Now, wide | Phone mode before | same width | wide |
|---|---|---|---|---|---|---|
| 1 Sedona | 2531 / 1806 | 2397 / 1682 | 2829 / 1896 | 1928 / 1508 | 1908 / 1396 | 2239 / 1592 |
| 2 Plaza junction | 2382 / 1501 | 2057 / 1337 | 2491 / 1655 | 2003 / 1299 | 1892 / 1268 | 2208 / 1527 |
| 3 main road | 1748 / 1857 | 1615 / 1629 | 2006 / 1975 | 1354 / 1449 | 1240 / 1184 | 1539 / 1471 |
| 4 lake road | 1098 / 1499 | 1046 / 1237 | 1412 / 1663 | 955 / 1368 | 843 / 1083 | 1095 / 1406 |
| 5 corner | 911 / 1123 | 834 / 961 | 1251 / 1384 | 742 / 998 | 714 / 866 | 927 / 1156 |
| 6 side street | 825 / 952 | 647 / 817 | 797 / 973 | 498 / 640 | 420 / 524 | 512 / 642 |

Traffic and the window size move these numbers, so the fair test is on and off in the same view (places 1 to 6, draw calls):
| Change | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| all new night pictures, in against out | -10 | +18 | +11 | +5 | +8 | 0 |
| tower lights as Textures instead of SurfaceGuis | -73 | +4 | -78 | -78 | -78 | 0 |
| 3 lamps with shadows instead of 8 (shadow draws) | -10 | -8 | -206 | -185 | -109 | not tested |

So fewer draw calls at 1, 3, 4 and 5, the same at 6, and **up to about 10 more of 1,660 at place 2** (the lit mall; phone mode: up to 13 of 1,527). Triangles: at most 5,000 more in 2 million. Lights: as many as before, 3 lamp shadows instead of 8. The 1.6 ms of the SurfaceGuis could not be seen in my own timing: the PC's frame time jumps by 3 ms by itself. Lamp glows: reach 700, 900 or 1,400 studs costs the same, so 1,400 stays.

## Lessons
- **The engine dims the sky picture at night, and `EnvironmentDiffuseScale` dims it again.** Phones run at 0.45, so their sky was pure black. At night it now goes to 1.
- **A picture can lie on a whole mesh.** A `Texture` on a MeshPart lies flat over the box round the mesh, so one picture lights all the glass of a building, with no new part. Read the glass's lower and upper edge from the mesh first, then the floors fit.
- **SurfaceAppearance ignores the colours painted into a mesh** (sign boards came out white). Put the colour in the picture.
- **Scripts can't write a texture's glow.** Set the glow in the place, let the script switch only the transparency (tag `NightTexture`).
- **A light strip on the road is a pale veil close by and all the light there is far off.** One strength for the whole strip fails: weak = black bar 100 studs ahead, strong = pale road. Now it has five strengths along its length: weak at the car, full at the far end, less where the real lamp shines.
- **A dark bar can be a missing lamp.** The right-hand row has a gap of 226 studs by the Sedona sign; the search for the next lamp stopped at 200.
- No words on shop pictures: pillars cut them.
- **Upload pictures into the group (33151111), not with `upload_image`:** that tool gives them to the account logged in to Studio, and nobody could promise that the published game may show them. All 13 went up again with `open_cloud_invoke` (`/assets/v1/assets`, type Image, `groupId`), approved, numbers swapped.
- `PreloadAsync` with a number as text says "Failure" for good pictures too; ask with a Decal that carries the picture.
- **Lit windows never on a SurfaceGui.** A Texture on the same grid as the day picture does the same and sits exactly on the windows (the SurfaceGuis were 2% off, because their tiles are whole pixels).
- **A Play started right after an edit can run the old place.** Read one new number inside the Play before measuring.
- Compare costs only at the same window size and by switching the own parts on and off in the same view: traffic alone moves the draw calls by 300.

## Still missing
Worst first, from the second judge. Two rounds were the limit, so none of this was started:
1. **Side street (place 6):** still too bright and too beige, lit evenly with no lamp in the picture. Wanted: half the light, more orange, dark gaps between the lamps, a glowing lamp on the near pole. The road there is pale concrete, so the lamp alone can't do it.
2. **House walls are equally bright from the ground to the roof.** Wanted: darker towards the top, shop fronts the brightest thing in the street, a soft patch of light on the pavement before an open shop.
3. **Main road:** bright at the car, darker 60 to 110 studs ahead, bright again after that (better than before: 30 -> 43 of 255 at the darkest line, on phones even all the way). The junction by the mall is dark close to the car.
4. **283 more lit SurfaceGuis (`Night_Front`)** stand on Times City, Junction City, Junction Square, Hledan Centre and six more, away from the start. The same way works there; not done, not asked.
5. **White squares float beside the Novotel** (old lit panes, the same fault as at the start: a map cell's panes stand beside their walls). Every `Buildings.Night` cell should be measured against its walls.
6. Small: the white Sedona wall is nearly burnt out; lamp glows look like round stickers close up; in phone mode the pavement is darker than the road, and the block at the end of the side street has no lit windows.

## Undo
`NightWindows.luau`: `N.undo()`. The kit's window glass: from place version 2894. Scripts: `DayCycle`, `LampPools`, `WorldFx`, `Config.NightLamps` from git before this day.
