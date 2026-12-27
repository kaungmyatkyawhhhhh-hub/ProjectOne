---
tags: [city-legends, yangon, landmark, sedona]
created: 2026-11-28
---
# Sedona Yangon: the current sign, and what else differs (28 Nov 2026, night)

Owner (28 Nov, paused list): "Myanmar Plaza, Melia and Sedona interiors are inaccurate; also the Sedona exterior and its SEDONA sign." Rule: current dated photos only (2023-2026, newest wins).

## Done tonight: the road sign (in Studio, saved v2467, not published)
- The roadside sign on Kabar Aye Pagoda Road was the **old blue board with white letters**.
- It now wears the hotel's **current logo**: slate and taupe serif SEDONA with an orchid in the O, YANGON under it, on a white board with a taupe cap and plinth.
- Source: sedonamyanmar.com, the site logo (files uploaded 2023-12 and 2026-06). Real brand signs are allowed for Sedona (owner's rule in `Games/CityLegends/CLAUDE.md`).
- How: `tools/yangon/SedonaSign.luau` builds `Landmarks.IrlSigns28Nov.Sedona_RoadSign` round the old board (the old mesh is untouched inside it). Face picture `imports/signs/sedona_sign_face.png` = Image **131324883898621** (group 33151111). Undo: `SedonaSign.undo()`.
- **Not certain:** the real board's shape. I found no dated photo of the roadside sign itself, only the logo.

![[2026-11-28 Sedona - road sign with the current logo (Studio).jpg]]
![[2026-11-28 Sedona - front before (old blue sign, Studio).jpg]]

## 29 Nov: the look pass (in Studio, saved v2482, not published)
Owner (29 Nov, after the Novotel): "now do the same for sedona and the central".

The model was one-colour meshes: a white grid with blue squares, dark navy roofs, a bare grey pool deck. Done on top of it (`tools/yangon/SedonaLook.luau`, everything new is in `Landmarks.SedonaLook`, 696 parts; `undo()` puts the old look back):

| Area | Before | Now |
|---|---|---|
| Garden Wing walls | white grid, blue square holes | a window tile on every wall (cream render, a wide green-tinted window per bay, sills), fitted to the model's own walls and floors; green glass base |
| Roofs | dark navy | tile red (Mar 2025 drone photo); five stepped end towers with their own two-tier tiled roofs |
| Inya Wing | plain | glass-wall and checker tiles on the two outer slabs |
| Pool deck | bare grey, 3 brown boxes | salmon pavers (Jun 2026 photo), a pool bar in the water, 33 pairs of teak loungers, 16 red parasols, 11 toddy palms with shrubs, a dark-roofed pavilion. **The deck had no floor to stand on: one is added** |
| Front car park | empty bays | 10 parked cars, palms along the wing |

- **Made for this:** 3 texture tiles (`tools/yangon/city/landmark_textures.py`, files in `imports/textures/sedona/`), 4 mesh props in `ServerStorage.SedonaKit` (pool bar, pavilion, red parasol, teak lounger). Nothing from the Toolbox.
- **Photos used:** 19 new dated outside photos (2023-07 to 2026-10: drone videos, guest photos), on this PC only (`build/landmarks/sedona/refs/ext_*`, `SOURCE.txt`).
- **Still different from the real one:**
  1. The real pool bar has a dark shingle roof; ours is thatched.
  2. The real walls are a pale warm off-white with a white ledge at every floor; ours read whiter and flatter.
  3. The real roofs step down toward the wing ends and the spire has three tiled tiers; ours keep the old single long roofs and the old spire.
  4. The Inya Wing's middle slab and crown are untouched.
  5. The porte-cochere, the sign wall at the gate, the flagpoles and the chequered water wall are not redone.
- Interiors: done the same day, see the next section.
- **Not checked:** not walked in Play (this PC runs out of memory).

![[2026-11-29 Sedona - before and after.jpg]]
![[2026-11-29 Sedona - car park after (Studio).jpg]]

## 29 Nov, later: the lobbies and the linkway (in Studio, saved v2490, not published)
Owner: "Yes, do lobbies". Built by `tools/yangon/SedonaLobby.luau` (`ClaudeTools.SedonaLobby`: `build()`, `undo()`) into `Landmarks.SedonaLobbies` (247 parts). The hotel was a hollow shell with no floor, no rooms and no way in, so a door is cut for each lobby.

| Room | From | What |
|---|---|---|
| Garden Wing lobby | photo Sep 2025 | marble hall with dark diamond insets, dark marble steps up to the Lobby Lounge, a gold elephant on each side, two big teak columns, carved relief walls, a lit gold band, reception desks |
| Lobby Lounge | same photo | patterned red-brown carpet, club chairs round marble tables, gold lattice ceiling with crystal chandeliers, the pastry case, the Lobby Lounge sign, a piano, garden windows with blinds |
| Linkway | photo Jan 2024 | off the lobby's right side: timber panels with brass joints, glass screens between timber piers, sculpted layered timber benches, pale wood pebble seats and one orange, lit panels at the end |
| Inya Wing lobby | photo Dec 2023 | beige stone walls and big piers, cream marble, a timber staircase that flares at the foot up to a gallery, wall lamps, wing chairs, reception |

- Doors: Garden Wing on the Kabar Aye side under the canopy, about (34872, 26890); Inya Wing on the south-east face, about (35195, 27044).
- Made for this: 8 mesh props in `ServerStorage.SedonaKit` (Elephant, CrystalChandelier, PastryCase, ClubChair, WingChair, LinkBench, PebbleSeat; Staircase unused), 4 materials (SedonaRelief, SedonaCarpet, SedonaStone, SedonaEmperador). Nothing from the Toolbox.
- **Still different from the real ones:**
  1. The real linkway joins the two wings; ours is a 40-stud hall off the Garden Wing lobby (the old model's glass partitions cross any hall through the tower).
  2. The linkway's glass is plain green, not fluted; the Inya lobby has no glass art poles; the Garden lobby's relief is a leaf pattern, not the real lotus carving.
  3. The steps and elephants are close; the elephants are a brighter yellow gold than the real dark gilt.
- **Not checked:** not walked in Play (can a player get in through both doors, up the stairs, into the linkway). After a Studio restart the tinted props (elephants, benches) and the red roofs showed without colour for a minute until their textures loaded: watch for this in a live server.
- A rebuild of `SedonaLook` needs `SedonaLobby.build()` again (the lobby splits one of its wall panels for the door).
- Real / ours sheet: `Games/CityLegends/build/landmarks/sedona/compare/lobbies - real and ours.jpg` (this PC only).

![[2026-11-29 Sedona - Garden Wing lobby (Studio).jpg]]
![[2026-11-29 Sedona - Lobby Lounge (Studio).jpg]]
![[2026-11-29 Sedona - linkway (Studio).jpg]]
![[2026-11-29 Sedona - Inya Wing lobby (Studio).jpg]]

## Dated sources found (the hotel's own, newest first)
| What | File on sedonamyanmar.com | Date |
|---|---|---|
| Logo | `2026/06/SedonaLogotransparent.png`, `2023/12/SEDONA-Yangon-RGB.png` | Jun 2026, Dec 2023 |
| Garden Wing lobby and Lobby Lounge | `2025/09/Lobby-Lounger-Banner.jpg` | Sep 2025 |
| Linkway between the wings | `2024/01/Linkway.jpg` | Jan 2024 |
| Inya Wing lobby | `2023/12/IW_Lobby_011-scaled.jpg` | Dec 2023 |
| Garden Wing from the pool | `2023/12/Pool-edited-copy.jpeg` | Dec 2023 |

Copies are only on this PC: `Games/CityLegends/build/landmarks/sedona/refs/` (not in git: the hotel's pictures).

## What the photos show against the game (for the rebuild)
**Outside (Garden Wing, Dec 2023 photo):**
- Real: the roofs are in **many tiers**: each wing ends in its own small gabled roof pavilion, the roofs step down toward the ends, brown-red tiles. Game: one long flat hip roof per wing.
- Real: **green-tinted ribbon windows** in long horizontal bands with white sills. Game: separate blue square windows in a white grid.
- Real: the wings wrap the pool in a shallow U with the tall spire pavilion in the middle. Game: has the spire pavilion; the U needs checking in Play.
- Real: a thatched pool bar pavilion in the middle of a curvy lagoon pool, dark-shingled Burmese pavilions round it, red umbrellas, toddy palms.
- The floor count needs a count on a straight-on photo (the game has about 12 rows of windows; the pool photo shows about 8 to 9).

**Garden Wing lobby (Sep 2025 photo):** wide dark marble steps up to the Lobby Lounge; two huge dark teak round columns; a **gold elephant statue on each side**; white carved relief walls; a coffered gold ceiling with a crystal chandelier; patterned brown carpet; the "Lobby Lounge" stand; a pastry case.

**Inya Wing lobby (Dec 2023 photo):** beige stone walls and square piers, a wide dark timber staircase with carved posts, cream marble floor, a coffered ceiling.

**Linkway (Jan 2024 photo):** sculpted layered timber benches, tall green glass fins, cream marble floor, dark timber wall panels.

## Not done, and why
- **The outside and the interiors are not rebuilt.** The Sedona model is made by `tools/yangon/city/sedona3d.py` from `build/landmarks/refs/sedona/sedona_model.json`, and that input is not on this PC (only `site_1to1.json` is). The rebuild has to run on the PC that has it.
- On this PC, Play runs out of memory (16 GB), so nothing could be walked through.
- To do there: roof tiers, ribbon windows, the three interiors above from these photos, side-by-side sheets.
- **27 Dec:** the fence was cut free of the wall sign (two meshes, old ids in attribute `OldMesh27`), and the eight blob bushes at the corner became real ones (`tools/yangon/city/Bushes27.luau`). The board on the gate roof is still blank white.
