---
tags: [gym-arc, progress, gem-mine, overhaul, map]
date: 2026-11-30
---

# Gem Mine machine room redress (30 Nov 2026)

Owner: "also in gem mine, this part of the gem mine feels plain and boring and the player will feel too grindy cuz the gem mine map is boring". Follows the overhaul bible (rooms: a focal landmark and designed sight lines, not even rows).

- **Saved as place version 2363** (Team Create save, never published). Earlier saves this session: 2342, 2346, 2348, 2350, 2352, 2354, 2357, 2358.
- **The lighting described under "Motion, light, sound" was replaced the same evening: see "Second owner correction: energy lighting" at the end.**
- No machine, mat, forge, stage, throne, stair, rail or Christmas piece was moved.
- Before and after, same four camera spots: `GYM ARC/Review/2026-11-30 gem mine room/` (`before_A..D`, `final/after_A..D`, `final/before_after_AB.jpg`, `final/before_after_CD.jpg`, `final/after_at_a_machine_phone_hud.jpg`).

## Owner correction during the work
After the first step (only the cave rock re-skinned with a purple faceted map, nothing else built yet) the owner saw it live: **"it look like u just slap on a layer of texture on it, it looks so bad"**.
- **Fix:** the rock maps are now neutral grey stone with faint, large facets (at most 1.3x between the lightest and darkest tone). The rock look comes from modelled meshes (ribs, buttresses, outcrops, hanging masses, the pillar, ceiling domes) and from light; purple and cyan come only from crystals.
- The lesson is in the Playbook Lessons note and in the `roblox-3d-model-from-sheet` skill.

## Method
1. Four "before" shots at player eye height.
2. Reference study, 10 frames from 6 games and showcases (DOORS The Mines, The Forge, MineIt, two Voxq caves, Cerulean Cave): `Review/2026-11-30 gem mine room/refs/` + `reference-notes.md`.
3. ChatGPT paintover of shot A, then its build spec and a prop sheet: `GYM ARC/Art/GemMine/room/` (`chatgpt_paintover_A.png`, `chatgpt_build_spec.md`, `chatgpt_prop_sheet.png`).
4. Kit modelled to the sheet in Blender, 28 props, 4,087 triangles: `Art/GemMine/build_gemkit4.py` (sheet beside kit: `Art/GemMine/gate/k4_vs_sheet.jpg`).
5. Placed by code from layout tables: `GYM ARC/Scripts/GemRoomDress.luau` (in the place: `ServerStorage._Builders.GemRoomDress`). Everything new sits in `Workspace.Town.GemMineGym.RoomDress`.
6. Three review rounds with ChatGPT and Gemini (before / after sheets beside the reference frames, "what looks amateur" first, score second).

## Review scores (same scale each round)
| | Before | Round 2 | Round 3 |
|---|---|---|---|
| ChatGPT | 4.5 | 7.5 | **8.6** |
| Gemini | 3.5 | 6.2 | **7.4** |

Not 10/10. After round 3 I built both reviewers' last lists and the owner's rock correction; **that final state has not been re-rated**. Shots per round: `Review/2026-11-30 gem mine room/round1..3`.

## What is in the room now
Room: x 69.8 to 212, z 96 to 166.2, floor y -26.3. "Height" = studs above the floor.

| Zone | Object | Where | Why here |
|---|---|---|---|
| East wall | **Giant geode** (the landmark): rock shell, dark recess, a crown of three tall cyan crystals (the tallest 22 studs), magenta shards round the rim, base rocks. 1.6x scale | In an alcove cut 5 studs into the wall at z 138, with the ceiling raised 6 studs in front of it | The far end had nothing. It stands on the room's long sight line, above the Christmas tree, and stays when the tree goes |
| S, N, W walls | 9 **timber bays** with hanging lanterns: heavy posts on stone footings, knee braces, iron bands with bolts, a beam into the rock | S 92 / 124 / 154 / 184, N 92 / 177 / 206, W 115 / 160, each behind a machine | Breaks the 142-stud walls into bays; each lantern lights the machine under it |
| N wall | 2 **blocked-off tunnel mouths**, 6.4 wide, 6 deep, each with a small timber frame; one has a dim lantern, a crate and rubble, the other a faint cyan crystal | x 163 and x 187 | The mine seems to go on beyond this room |
| Walls | 6 **rock ribs**, floor to ceiling, with wide roots | S 100.5 / 176.5, N 168.8 / 196, W 130, E 109.5 | The walls are no longer flat planes |
| Wall bases | 4 **buttresses** | S 116.8 / 192, N 101, W 137.5 | Rock mass at eye level in the gaps between machine mats |
| Ceiling | 5 **domes** cut up into the rock (6.5 to 7.5 radius) and 5 **hanging rock masses** between them; 5 stalactites with lit crystal tips | west third, and (190, 116) | The ceiling was one flat lid |
| NE floor | **Rock pillar** with a cyan cluster and ore crate at its foot | (193.5, 118) | The only open floor with a low ceiling and no walkway through it; the room is not all seen at once |
| Walls | 8 **rock outcrops** with crystals or gold ore sunk into them (you can jump onto them) | S 107 / 139 / 169 / 199, W 107.5 / 122.5, E 117 / 158, at 7 to 10.5 high | Three heights, never the same pair twice in a row |
| Walls + ceiling | 7 **gem seams**: a dark crack with separate crystal fragments | magenta at the west end, cyan at the east; none near the geode | Mineral veins, above machine height |
| Rails | **Gravel bed** under the whole loop (18 pieces) and 4 **plank crossings** | where the walkways cross the rails | The floor shows the paths |
| Floor | 13 low **stone slabs** (0.3 high, walked over) | open floor, under the tree, pillar and pool approach | The floor is not one plane |
| Floor | 3 **mining scenes**: stairs (2 crates, barrel, crystal ore, rubble), forge (gold ore crate, crate, barrel), pool (rubble, plank jetty); plus an ore crate and barrel by the pillar and two crates in the NW corner | against walls and the stair, never in an aisle | Mining life |
| S wall | **Small glowing pool** in a ring of rocks | (131.5, 163.5), between the two benches' mats | No walkway there; seen from the bench |
| Wall bases | 13 stalagmite groups, 17 rubble groups | beside ribs, buttresses, frames | "Rubble lies under the rock it fell from" |
| Under stairs | Big magenta cluster on a rock base | (131.5, 110.8) | Dead space |

Kept clear: every aisle, 4 studs in front of every machine, the plaza inside the rail loop.

### Motion, light, sound
- **The four mine carts roll round the rail loop** (4.5 studs a second). They wait when you stand within 7 studs, so a cart never drives through a player. Client only: `StarterPlayerScripts.GemMineLifeClient`, runs only while you are in the mine.
- **Light:** 9 warm lantern pools (#FFC074, 1.6 by the forge, 1.35 elsewhere, they breathe 5%), the geode's cyan core (pulses 11% over 5 s) and magenta rim, 4 wide neutral fills over the machines, small crystal and pool lights. 20 new lights, none casts shadows; 44 lights in the mine in all, all off when you are in another gym (the game's own light scripts).
- **Glints:** 6 slow emitters (geode, two outcrops, gold ore, pool), about 5 particles a second in all. No dust across the room, no rays.
- **Sound bed** (our own synthesis, `GYM ARC/Sounds/GemMine/make_mine_ambience.py`, 10 files, all Approved): cave tone, crystal hum at the geode, water at the pool, forge fire, cart wheels, a water drop every 3 to 8 s, a far pickaxe every 14 to 30 s. Group: Gameplay (the SFX slider).

### Count
16,046 triangles, 561 mesh parts (28 unique props, so they batch), 47 unseen colliders. ChatGPT's own phone budget was 12,000 triangles; I am over it.

## Every detail fixed (beyond adding props)
1. Cave rock: grey photo-texture Terrain -> neutral faceted stone maps on three terrain materials used nowhere else (Cobblestone walls, Sandstone floor, Salt ceiling), matte.
2. Machines hard to read: 509 frame parts a step lighter (#30313E -> #454A5E).
3. Pad rims: neon purple -> dim amethyst, not glowing (both reviewers: "glowing runway strips").
4. Old crystals' white glow strips hidden (73 parts; ChatGPT: "futuristic batteries").
5. Old ceiling panels (61) and old wall boulders (14) parked: the rock itself has form now. Old stalactites, rubble, stage rim and the wedge under the stairs re-tinted to the stone palette.
6. Three white chandelier lamps: 1.8 / range 54 -> neutral 0.95 / range 40 (they flattened the room).
7. Room mood (`GymMoodClient`): a darker neutral indoor fill inside the mine only (#6C6F86), tint #F4F2FF, saturation 0, specular 0.1. `Config.GymLighting` gem look: saturation 0.12 -> 0.
8. **Old bug found and fixed:** `Config.Town.AreaOf` called the cave's south strip (z > 162) "Beach", so every light on the south wall reached nothing, and the whole cave went dark when you stood behind the south machines. The cave is "Town" now.
9. **My own bug, fixed:** in version 2346 my edit to `GymMoodClient` left a comment in the middle of a table line and the script stopped parsing (no gym mood anywhere). Fixed in 2348. I now parse-check edited scripts and Play-test before saving.
10. The hum at the geode did not start when that end streamed in late: the client now rescans every 3 s.

## Checks
- Play, 5 runs: no client errors, carts move, 6 sound loops play, lights pulse. 58 to 61 fps on this PC at 976 x 584 in the first four runs.
- At a machine, eye height, phone-size HUD: `final/after_at_a_machine_phone_hud.jpg`.
- Low graphics quality: `final/after_B_low_graphics_quality.jpg` (flat light, the forms still read).
- MapAudit on the round 2 build: no floating or facing flags; its flags were props inside their own colliders and intended pairs (lantern in frame, crystal on ledge).

## Not done / not checked
- The final state was not re-rated by ChatGPT and Gemini, and neither gave 10/10.
- I never heard the sounds (only measured loudness).
- No real phone. The last Play run showed 15 fps while the PC had about 350 MB of free memory and a second Roblox client running; I could not re-measure.
- Not tested with 2 players, at night, or with a very tall avatar under the lanterns (bottoms about 11 studs up).
- MapAudit not re-run after rounds 3 and 4.
- Kit props were compared with the sheet by eye; no IoU gates.
- Reviewers also disliked the Christmas garlands on the rafters and the size of the machine prompt icons: not this task, untouched.
- Studio crashed once (out of memory in another session's Play test, 14:29); nothing of this work was lost.

## Undo
- Everything new: delete `GemMineGym.RoomDress`; park `GemMineLifeClient`.
- Parked pieces: `ServerStorage.RemodelBackup.GemRoom_WallRocks`, `GemRoom_CeilPanels`.
- Old colours / materials: attributes `GemRoom_OldColor`, `GemRoom_OldMat`, `GemRoom_OldTransparency`, `GemRoom_Old` (lamps); carts: `GemRoom_WasAnchored` + `LoopWeld`.
- Terrain: Cobblestone / Sandstone / Salt -> Slate in the cave box; the cuts (geode alcove, ceiling domes, tunnel mouths) are listed in Terrain attributes `GemRoom_*`.

## Second owner correction: energy lighting (30 Nov evening, version 2363)
Owner, after the warm lantern version: **"the lighting in the gem mine has to not be cozy or chill because thats what makes players feel sleepy or bored"**.

Built to a new ChatGPT paintover of our own shot, lighting only ("Crystal Power Gym: a high-energy underground sports arena powered by gemstones"): `Art/GemMine/room/chatgpt_paintover_energy_lighting.png`. Before / after of this change: `Review/2026-11-30 gem mine room/energy lighting/cozy_vs_energy_AC.jpg`.

| Light | Was (cozy) | Now (energy) |
|---|---|---|
| Room fill (mine only, `GymMoodClient`) | #6C6F86, exposure -0.02, saturation 0, contrast 0.05 | **#8995C2, exposure +0.14, saturation 0.18, contrast 0.12**, no haze |
| Light on the machines | 4 dim neutral fills (0.4) + 3 lamps at 0.95 | **9 white key spotlights** (#F2F7FF, 2.4, range 26) over the aisles in front of the machines + the 3 lamps at 1.6 |
| 9 hanging lanterns | amber #FFC074, they flickered | **ice-white #D5EDFF, 1.5, steady**; the glass is white too |
| Crystal colour | 2 small shelf lights | **12 accent lights** beside crystal groups: 5 cyan #24DFFF (1.8), 4 magenta #EB38FF (1.4), 3 violet #8054FF (1.2); the 6 old wide pale crystal lights retuned to the same colours |
| Geode | cyan core 2.0 + magenta rim | **core #35E5FF 3.2**, magenta left, blue right, pale top fill |
| Machine pads | dim amethyst, not glowing | **glowing again**, violet #6A2FE0 (the first try, #7A3DF0, bloomed pink) |
| Movement | lantern flicker, slow geode pulse | crystal lights and geode **breathe 12% in a wave that runs down the room every 2.4 s**; no strobe; off with Reduced Motion |

- 63 lights in the mine now, none casts shadows. Measured in Play: the frame rate was the same with all my lights on, the key spots off, and all my lights off (34 to 35 fps on a loaded PC at full quality), so the lights are not the cost.
- Checked in Play: no client errors, 7 sound loops, pulse runs, no light with range 0.
- Not checked: this lighting was not shown to ChatGPT or Gemini for a rating; no phone; night time; whether the pulse is too much or too little for the owner's eye.
- `Config.GymLighting` gem look: tint white, saturation 0.06.
