# 2026-12-24 Trees - realistic

Owner, 24 Dec: "These trees look so low quality" (rain trees and flame trees along Kabar Aye Pagoda Road). Goal: "make the game max realism and not lag the players in fps and memory and ping." It replaces the tree of [[2026-11-27 Trees - new broadleaf tree]].

**Status, 24 Dec: done and saved (version 2691).** 28,901 far trees, 80 placed trees and the near templates carry the fixed limbs (looked at in Play at 60 studs and from the road: no daylight in the limbs, no step at the trunk). The backup of the old tree is deleted; to go back use place version 2660.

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
Tool: `Games/CityLegends/tools/yangon/BroadleafTrees.luau` (`templates`, `placed`, `far`, `renew`, `count`, `undo`, `done`). `shared/YangonKitData` picks the shape (`KD.pick`): it went from 36,958 characters (commit 687b26e89) to 37,957, the same as the repo.

Same cameras, before and after (Studio Edit, middle of 60 frames):

| View | Draw calls | Triangles |
|---|---|---|
| Kabar Aye by Myanmar Plaza, day | 3,098 -> 3,116 | 5,219,457 -> 5,199,083 |
| Road with a row of trees, day | 2,130 -> 2,150 | 6,997,335 -> 7,044,622 |
| Kabar Aye, night | 3,098 -> 3,156 | 5,219,457 -> 5,216,993 (134 more street parts were loaded in the second one) |

So the new trees cost about the same as the old ones. FPS and memory were not measured.

![[2026-12-24 Trees - Kabar Aye by day, before and after.jpg]]
![[2026-12-24 Trees - tree road by day, before and after.jpg]]
![[2026-12-24 Trees - Kabar Aye at night, before and after.jpg]]
![[2026-12-24 Trees - under a street lamp, before and after.jpg]]

**Undo:** the old templates and placed trees sit in `ServerStorage.TreeSwapUndo` until the second step is judged. `undo` was run on the whole map once: 120 sampled far trees came back exactly.

**The palms beside them:** the new trees let more light into their shade, and the small fan palms (56, no roughness map) turned pale blue-white. Fixed the same day: roughness map 129339459957618 and colour 196, 186, 92.

## The fix after the review
A fresh reviewer looked at the final pictures: clearly better than before, good at night. He found two faults the maker had missed, both real:
- **Dots of daylight along the limbs.** The bark strip was used up to 1 pixel from its edge. From far away the picture is blurred and the clear pixels beside the strip mix in. Now the bark stays 40 pixels (top) and 16 pixels (bottom) inside. Calculated for a 400 pixel high picture with normal texture filtering: at 60 studs 1,973 open pixels before, 1 after; at 120 studs 1,020 and 5; at 200 studs 375 and 0. With no filtering at all some stay open, on faces seen almost edge-on.
- **A hard step where a limb meets the trunk**, and a sawn-off peg of trunk between the limbs. The limbs now start deep inside the trunk and the trunk closes flat under them.

Leaves, sizes and triangle counts did not change.

![[2026-12-24 Trees - limb joints, before and after (Blender).jpg]]

He also finds the rain tree crowns too solid and "combed". The crowns were approved as they are, so they stay.

## Asset ids (group 33151111)
| What | Id |
|---|---|
| Model "CL broadleaf trees 2" (the fixed one) | 79265110321988 |
| Model "CL broadleaf trees" (in the place until the fix goes in) | 86960032760134 |
| Leaf and bark picture, mid green (in use) | 77387285317844 |
| Leaf picture, yellow version (not used) | 79450250728338 |
| White roughness | 129339459957618 |
| Uploads not used | 97542587016677, 99002122886768, 130804258807952, 80789640974606, 110500542098115 |

## Lessons
- **Roblox shades a one-sided leaf card white when its normal points past the viewer.** Keep the normals close to the way the card faces; bend them to the crown only a little.
- **A crown of one-sided cards throws the shadow of a bare skeleton.** Add larger sprays inside the crown that look up at the sky: the street never sees them (their backs are not drawn), the shadow becomes full.
- **Judge a leaf picture under a white lamp too.** Its hue was 63 (yellow is 60). The blue noon sky hid that, the night did not. Rain tree leaves need about 76 to 80.
- **Test the last file, not the one before.** Laying the hidden sprays flat put two pairs of them on one plane in one tree; the overlap test caught it, but only after the upload.
- **The best start is found, not guessed:** the same tree from 8 random starts had between 7 and 41 bad cards. Run them all and keep the best.
- **Bark next to clear pixels needs a wide margin** (`tools/trees/seam.py`, `daylight.py`). Close up it looks perfect, from 60 studs it leaks.
- **After a swap compare the whole picture, not only the tree.** The palms next to them changed too.
- **Test the undo before the big run.** The first version brought about 1,900 stretched far trees back in the wrong size.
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
**Later on 24 Dec the palms got a version 2** (model 71632052131304, "CL Palms v2"): the leaf cards now end where the leaf ends. Triangles: CocoPalm 1,190, CocoPalmT 1,190, ToddyPalm 300. The picture is the same (86989180507805).
- Made by `tools/trees/palm_atlas.py` and `palm_tree.py`; put in with `tools/yangon/Palms.luau`, `P.v2()`.
- **The uploaded mesh came in turned half round.** With the numbers from the PC every coconut palm stood 6 studs off its place. The foot is now measured on the uploaded mesh.

**Precise, for palms and near trees.** Roblox's automatic detail throws leaf cards away, and the crown gets holes. All near trees and palms are set to RenderFidelity Precise (`B.precise()` in `BroadleafTrees.luau`).

## Not checked
- The fixed limbs at exactly 120 and 200 studs (calculated only; 60 and the road view were looked at).
- FPS and memory, before and after.
- Driving past the trees: shimmer, and the change from the far tree to the near one.
- Play, low-end mode and a real phone.

31 Dec: new crowns from round 3D leaf clumps, see [[2026-12-31 Trees - round leaf clumps]].
