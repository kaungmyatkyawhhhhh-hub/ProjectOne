---
tags: [city-legends, realism, build-notes]
created: 2026-12-26
---
# Real Yangon polish: what was built (26 Dec 2026)

For later sessions. The owner's list in plain words: [[2026-12-26 Everything that makes it real Yangon - the list]]. Places: [[2026-12-26 Karaweik - study and model]], [[2026-12-26 Botataung, City Hall, Kaba Aye - photo study]].

## What it was, what fixed it
| Fault | Cause | Fix | Tool |
|---|---|---|---|
| Road lines missing | `RenderFidelity` Automatic throws thin quads out of big merged meshes | all `RMeshL*`, `RMeshR`, `RMeshRA` Precise | Edit, by hand |
| Railings, window bars, arches gone from 60 studs | the same | `KGR_`, `KGG_`, `KWX_` templates Precise | Edit |
| Car paint dull | the paint variants had a white picture as ColorMap; it never loaded and became grey | ColorMap empty | MaterialService `CL_Paint*`, `CL_GlassGloss` |
| Paint mirrors nothing | paint mirrors only the sky picture | sky faces with a soft horizon | `tools/sky/sky_faces.py` |
| Pavement paper-white at night | two lamps of a pair facing each other, both with a light | one light per pair | `client/YangonRoadside.lua` |
| Offices one yellow sheet at night | one flat Neon tone over every window | dark offices, 0.13 lit, warm and cold mixed | `tools/yangon/DowntownNight.luau`, `city/kit_tone.py` |
| Lake milky white by day | see-through water (0.55) over a bright sand bed | `WaterTransparency` 0.12, dark green `WaterColor` per hour | `client/DayCycle.lua` |
| A 22 m block of flats on the Karaweik shore | the generator read the map's shore gate as a building | shell `Cell_21_21` T 152_149 and record `YgnKit.Data_P8.152_149` out (`M.clearGate()`) | `tools/yangon/Karaweik.luau` |
| Far landmarks drawn from anywhere | `ModelStreamingMode` Persistent | 12 landmarks Default; `FarVisible` keeps only the tall shells of Myanmar Centre and Sedona | `tools/yangon/LandmarkStreaming.luau` |
| Kaba Aye on dry grass | no plaza | one round slab, paving under it | `tools/yangon/KabaAyePlaza.luau` |

New: tyre tracks (344 meshes, tag `LowHide`: off in low-end mode), 82 shop signs on 284 meshes, taxi band, umbrellas, tyre spray, shards and sparks, fountain jets, wet asphalt, **lamp streaks on a wet road** (`LampPools.lua` `streaks()`).

## Lamp streaks
At night in rain each of the nearest 14 lamps ahead (6 in low-end) gets one flat Beam from its foot to a point close in front of the camera. Width = 5% of the distance, so it is equally wide on the screen everywhere. Strength comes from the distance alone (no memory), so nothing jumps when the order changes. Picture: `tools/fx_pictures.py`, asset 137272848426104. Dry road or day: 0 Beams.

## Numbers (Studio, PC)
| View | Triangles | Draw calls |
|---|---|---|
| Shwedagon hill, before | 3,495k | 3,036 |
| Shwedagon hill, after | 2,991k | 1,300 to 1,500 |
| Karaweik from the lake | 885k | 343 |
| Kaba Aye | 903k | 1,304 |
| City Hall, night | 536k | 828 |
| Bogalay Zay Street, night | 1,508k | 1,746 |
| Main road by Myanmar Plaza, night, rain | 3,119k | 1,370 |
| Inya Lake | 3,195k | 2,148 |

Not measured: frames per second and memory on a real phone.

## Last round of the day (good save: 2867, not published yet)
| What | How | Tool |
|---|---|---|
| Grey ground through the grass | concrete ground cells that touch grass turned to grass, two cells wide, heights kept | `tools/yangon/GroundEdge.luau` |
| Downtown divider | concrete with railing on 6 cells | `tools/road_surface/BarrierLook.luau` |
| Lit rooms at the Strand, City Hall windows | room layer per window | `tools/yangon/NightRooms.luau` |
| Rain, coin | finer drops with splashes, a drawn gold coin | `src/client/Weather.lua`, `fx_pictures.py` |
| Night | softer lamp pools, no glowing road lines, shop signs Glow 1.5 | `DayCycle`, `LampPools` |

**Second independent judge, stills, before -> after:** streets 6 -> 7, cars 6 -> 6.5, effects and rain 4.5 -> 6.5, night light 4 -> 5.5, famous places 6 -> 6.5, driving screen 7.5 -> 7.5, all together on a phone 6 -> 6.5. What is left is in [[2026-12-26 Everything that makes it real Yangon - the list]].

## Undo
- Good save before all of this: 2837. Attributes `Before26Dec`, `Night26Dec`, `Streams26Dec` hold old values where a tool changed them.
- Gate block record: `!H0640Bw40531f2odX3Q0YwWWVRXgVLaK0s0`.

## Lessons
- **Thin parts of big meshes: always Precise.** Check: count `RMeshL*`, `KGR_`, `KGG_`, `KWX_` that are not Precise = 0, and one picture from the car.
- **A plain paint has no ColorMap.** Check: a test ball next to a plain SmoothPlastic ball must be as bright and show the sky.
- Neon makes every tint stronger. One tone on every window looks like paper.
- White marble and SmoothPlastic blow out in the noon sun: 196 to 214, not 255.
- A Beam starts with Transparency 0.5. Its picture runs along the picture's height.
- Particles with `VelocityParallel` need `Rotation` 90.
- A Luau variable used above its own `local` silently becomes a global: `python tools/undeclared.py <files>` after every edit (it also names types; those are fine).
- Kit trees anywhere: one `Data_*` folder in `ReplicatedStorage.YgnKit`.
- `imports/sync` is huge: never list the whole folder. Tools into Studio: `tools/pack_tools.py`.
- **Judge a tree from a player's height.** From crown height the hidden shade sprays inside a crown show as bright streaks; from the road they don't.
- In Edit far places show a coarse grey ground: judge places in Play.
- Merging meshes loses each part's own material: a wall and its railing need two meshes.
- One Neon layer over a whole building at night looks like an orange sheet: light single windows.
- `PreviewRain` is true / false, not a number. Terrain work: at most 1.2 s per step, or Studio cuts the call.

## Not checked
- A real phone, two real players, a controller.
- Yellow side-street streaks in rain; streaks on a hill.
- Four pictures in the log say "No asset content representation": 118774164475350, 121181424877018, 78859170807616, 98777300110828.
