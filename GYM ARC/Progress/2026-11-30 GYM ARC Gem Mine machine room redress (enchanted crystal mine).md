---
tags: [gym-arc, progress, gem-mine, overhaul, map]
date: 2026-11-30
---

# Gem Mine machine room redress: "enchanted crystal mine" (30 Nov 2026)

Owner: "also in gem mine, this part of the gem mine feels plain and boring and the player will feel too grindy cuz the gem mine map is boring". Follows the overhaul bible (rooms: a focal landmark and designed sight lines, not even rows). No machine, mat, forge, stage, throne, stair, rail or Christmas piece was moved.

## Method
1. Four "before" shots at player eye height: `GYM ARC/Review/2026-11-30 gem mine room/before_A..D`.
2. Reference study (10 frames, 6 games and showcases): `Review/2026-11-30 gem mine room/refs/` + `reference-notes.md`.
3. ChatGPT paintover of shot A, then its build spec and a prop sheet: `GYM ARC/Art/GemMine/room/`.
4. Kit modelled to the sheet in Blender (`Art/GemMine/build_gemkit4.py`, sheet beside kit: `Art/GemMine/gate/k4_vs_sheet.jpg`).
5. Placed by code from the layout table below (`GYM ARC/Scripts/GemRoomDress.luau`, in the place as `ServerStorage._Builders.GemRoomDress`).

## Layout table (written before placing)
Room: x 69.8 to 212, z 96 to 166.2, floor y -26.3, ceiling 15 to 16 studs up at the edges (a dome up to 33 over the stage). Walls are flat Terrain. "Height" = studs above the floor. Every wall prop faces into the room; every floor prop rests on the floor.

| Zone | Object | Position | Facing / height | Size | Why here |
|---|---|---|---|---|---|
| East wall | **Giant geode** (landmark) | x 215 (in a 4-stud alcove cut into the wall), z 138 | faces west down the long axis | 16 x 15 | The far end of the room had nothing; it is on the line every player looks along, behind the tree, and stays when the tree goes |
| S wall | Timber frame + lantern | x 92, 124, 154, 184 | behind a machine each (a "bay") | 10.4 x 13.5 | Breaks the 142-stud wall into bays; the lantern lights the machine under it |
| N wall | Timber frame + lantern | x 92, 177, 206 | same | same | same |
| W wall | Timber frame + lantern | z 115, 160 | same | same | same (the pairs of crystal pillars keep the other W bays) |
| Walls | 13 gem seams | S 75 / 131.5 / 169 / 199, N 75 / 108 / 196, W 100 / 130 / 137.5, E 104 / 124.5 / 151.5 | 6 to 12.5 up | 3.5 to 8 long | Magenta west, cyan east; above machine height so nothing hides them |
| Ceiling | up to 10 gem seams | west and east thirds | on the rock, skipped where an old panel hangs in front | same | The paintover's ceiling seams |
| Walls | 11 ledges with crystals / gold ore | S 107 / 139 / 169 / 199, N 163 / 188, W 107.5 / 122.5 / 145, E 117 / 158 | 7, 8, 9, 10 or 10.5 up | 4.3 or 6.6 wide | Three heights, never the same pair twice in a row; you can jump onto them |
| Wall bases | 3 rock buttresses | S 116.8, S 192, N 101 | on the floor, in the gaps between machine mats | 7 x 9 x 3 | Breaks the flat wall plane at eye level |
| NE floor | Rock pillar (0.8 scale) + cluster | (193.5, 118) | floor to ceiling | 7 across | The only open floor with a low ceiling and no walkway through it; it hides part of the room so it is not all seen at once |
| Wall bases | 10 stalagmite groups | beside buttresses, frames and corners | on the floor | 1 to 4 tall | Rock at the foot of rock |
| Ceiling | 9 stalactites with lit tips | west (magenta) and east (cyan) thirds | 12.5+ studs clear below | 2.2 long | Paintover; lit tips mark the zone colour |
| Rails | 8 plank strips = 4 crossings | (146-148.6, 145), (122, 129-131.6), (160-162.6, 114.5), (184, 133-135.6) | across the rails | 5 x 6.2 each crossing | Where the walkways already cross the rails: the floor now shows the paths |
| Floor | 3 short plank patches | (111, 113), (166.8, 107.4), (189.6, 125) | flat | 3 x 2.6 | Under the crate groups |
| Floor | 4 crate / barrel groups + 1 barrel | stair foot (106, 110), N of the rails (166, 109), by the pillar (189, 123), NW (82, 97.6), S wall (113, 164.8) | against walls and the stair, never in an aisle | 1.8 cubes | Mining life; gold ore in the middle, crystal ore at the ends |
| Floor | 11 rubble groups | under each buttress, ledge and the pillar | on the floor | 1.7 to 2.8 | "Every group must look like it fell from a nearby rock" |
| S wall | Small glowing pool | (131.5, 163.5), between the two benches' mats | flat water in a ring of rocks | 6.3 x 3.7 | The only wall gap at the warm / cool border; no walkway there |
| Under stairs | Big magenta cluster | (131.5, 110.8) | on the floor | 5 tall | Dead space under the stairs |

Kept clear: every aisle (10 studs between machine columns), 4 studs in front of every machine, the whole centre plaza inside the rail loop.
