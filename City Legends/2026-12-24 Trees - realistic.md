# 2026-12-24 Trees - realistic

Owner, 24 Dec: "These trees look so low quality" (rain trees and flame trees along Kabar Aye Pagoda Road). Goal: "make the game max realism and not lag the players in fps and memory and ping." It replaces the tree of [[2026-11-27 Trees - new broadleaf tree]].

**Status: the trees are final as files. They are NOT in the game yet.** The swap in Studio waits for a free slot (see "The swap").

![[2026-12-24 Trees - owner picture, Kabar Aye Pagoda Road - before.jpg]]

## What was wrong
Blurry leaf pictures, big cards seen from the side as streaks, near-black patches, flat orange blobs for flowers, and every tree the same shape.

## What was built
- **Five shapes** in place of one: `RainA`, `RainB` (rain trees), `Shade` (tall round shade tree), `FlameA`, `FlameB` (flame trees). How often: 10 / 9 / 7 / 1 / 1. A tree takes its shape from where it stands, so it is the same shape near and far.
- **One 1024 leaf and bark picture** for all five, near and far (`tree_atlas.py`). The leaf sprays are rendered from CC0 leaf photos on real twigs (`spray_render.py`).
- **The mesh** (`tree_mesh.py`, headless Blender 3.6): trunk, limbs, branches, then about 800 small leaf cards. The computer looks at every tree from 48 eye points and turns, sinks or removes each card that shows as a needle, stands alone against the sky or pokes out of the crown.

| | RainA | RainB | Shade | FlameA | FlameB |
|---|---|---|---|---|---|
| near triangles | 2,050 | 2,034 | 1,988 | 2,032 | 2,022 |
| far triangles | 212 | 176 | 188 | 182 | 152 |

The old tree: 1,670 near, 220 far. Budget from the brief: 1,500 to 2,500 near, at most 220 far. Each near tree is one MeshPart.

![[2026-12-24 Trees - final shapes (Blender).jpg]]
![[2026-12-24 Trees - 27 Nov tree at 40 studs (Studio stage) - before.jpg]]
![[2026-12-24 Trees - rain tree at 40 studs (Studio stage) - round 3.jpg]]
![[2026-12-24 Trees - street (Studio stage) - round 3.jpg]]
(Round 3 is one step before the final: after it the pointed sprays on the top edge, the branch stubs and the yellow leaves were fixed.)

## The swap
Tool: `Games/CityLegends/tools/yangon/BroadleafTrees.luau` (`templates`, `placed`, `far`, `count`, `undo`, `done`). `shared/YangonKitData` picks the shape (`KD.pick`): Studio still has the old copy (36,958 characters, commit 687b26e89), the repo has the new one (37,957). Both must go in together with the templates.

## Asset ids (group 33151111)
| What | Id |
|---|---|
| Model "CL broadleaf trees" | 86960032760134 (the final file still has to be uploaded as its next version) |
| Leaf picture, yellow version | 79450250728338 (the mid green one still has to be uploaded) |
| White roughness | 129339459957618 |
| Uploads not used | 97542587016677, 99002122886768, 130804258807952, 80789640974606, 110500542098115 |

## Lessons
- **Roblox shades a one-sided leaf card white when its normal points past the viewer.** Keep the normals close to the way the card faces; bend them to the crown only a little.
- **A crown of one-sided cards throws the shadow of a bare skeleton.** Add larger sprays inside the crown that look up at the sky: the street never sees them (their backs are not drawn), the shadow becomes full.
- **Judge a leaf picture under a white lamp too.** Its hue was 63 (yellow is 60). The blue noon sky hid that, the night did not. Rain tree leaves need about 76 to 80.
- **Test the last file, not the one before.** Laying the hidden sprays flat put two pairs of them on one plane in one tree; the overlap test caught it, but only after the upload.
- **The best start is found, not guessed:** the same tree from 8 random starts had between 7 and 41 bad cards. Run them all and keep the best.
- **A test lamp must copy the game's lamp** (`Config.NightLamps`), or the night picture proves nothing.

## Real photos used to study the trees
![[2026-12-24 Trees - real photos (credits in the note).jpg]]
- *Samanea saman*, Kota Belud: CEphoto, Uwe Aranas, CC BY-SA 3.0 (2013)
- Kurigram, Bangladesh: Tanvir Rahat, CC BY-SA 4.0 (2022)
- *Samanea saman* 456122257: Sawyer Baran, CC BY 4.0 (2024)
- *Samanea saman*, Sukabumi: Afrogindahood, CC BY-SA 4.0 (2022)
- *Delonix regia* 5644 and 4257: Anna Anichkova, CC BY-SA 3.0 (2009, 2010)
- *Delonix regia*, Sunbury Street, Geebung: John Robert McPherson, CC0 (2025)
- *Samanea saman* 311327790 (bark): tilloo, CC0 (2023)

These photos were only looked at. The pictures inside the game come from CC0 textures: Poly Haven jacaranda leaves (Rico Cilliers) and camphor bark.

![[2026-12-24 Trees - leaf picture, yellow and mid green.jpg]]

## Palms
Compared with the new trees in the 27 Nov pictures: real fronds and bent trunks, not cheap next to them. Left as they are. The pale blue-white trunks of the toddy palms still need a look in Studio.

## Not checked
- The final file in Studio, by day and under the real street lamps.
- Triangles, draw calls and FPS on a real street, before and after.
- A real phone.
