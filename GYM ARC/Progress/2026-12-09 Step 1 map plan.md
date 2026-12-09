---
tags: [gymarc, map, step1]
---
# STEP 1 map plan (worker gym-banner, 9 Dec, offline)

Source: MASTER list STEP 1 "Map (within the owner's layout)", the study `Research/gym_games_play_2026-12-09/vs_7_maps.jpg` and §11 of `Research/2026-12-09 Why their games work and what we lack.md`.
Hard rule: the owner's hand layout (8 Dec) is the truth. Nothing the owner placed moves, and no placement script runs again. Studio work is 5th in the step-1 chain (after ui-polish).

## What the shots show (ours vs theirs)
- `ga_body_world1`, `ga_spawn_hud`, `ga_play_to_spawn_frames`:
  - From the spawn (6, -26) the top third of the screen is string bulbs, garlands, red/yellow lights and pendants.
  - The walls are red brick with garlands.
  - Plates are rainbow (blue, yellow, green).
  - The green stretch mat sits under spawn.
  - The only "where to go" signal is the big GO TO button.
- `ga_cam_roof`: when you zoom out, the camera hits the low ceiling at y 16. RoofCameraClient already holds the camera at 13.4.
- Power Lifters: a dark, muted room; ONE machine glows yellow, with green chevrons on the floor leading to it. Gym League and Gym Star have open sky or a big landmark.
- Already good:
  - The North Star stand sits at the end of the hall's long axis, straight down the aisle from the spawn (stand bay at z -108). That makes it a landmark visible from spawn.
  - The white outline square round the next machine already exists (the tutorial highlight).

## Plan per item
| # | Item | What I do (no owner piece moves) | Owner question? |
|---|---|---|---|
| 1 | Fewer ceiling decorations / more camera room | Inventory every hanging deco part above y 10 in the Starter hall (string bulbs, garland drops, ornaments, extra pendants). Then, only for NON-owner pieces from the Christmas pass (XmasHide / Winter decor scripts): keep the garlands on the walls and cut what hangs over the machine floor by ~60%. Keep one straight bulb run along each beam, none across the camera zone of a machine. Removed parts go to `ServerStorage.Step1_RemovedDecor` (reversible), never deleted. | If a hanging piece is in the owner's 8 Dec snapshot: list it, don't touch it. |
| 2 | Calmer palette around machines | Bulbs: only warm white plus a few red, no yellow/green/blue party mix; Brightness about -40% within 15 studs of a machine. Garland lights: same. Rainbow plates: keep the colour (real bumper plates are coloured), but no Neon or glow on them; check Material/Reflectance after the material pass. Red brick: one notch darker with less saturation (colour only, same parts, nothing moves). Low graphics (gfx 1) checked too. | No. |
| 3 | Only the next machine glows + floor chevrons | The next machine gets one warm yellow Highlight (Occluded, slow pulse), and all other machine glows go quiet while a guide target is set. A row of flat kit-style chevron decals (green, PL style, about 1.5 studs) on the floor from the player to the next machine, recomputed with PathfindingService, scrolling slowly. Hidden on the machine and in menus. GO TO button: it stays, but small and lower; it shows big only if the player stands still for 6 s with a target set (the tutorial step 03 loses 9%, so no blind removal). Coordinate with the tutorial / ui-polish owner of the GO TO button before touching it. | No (founder call on GO TO size). |
| 4 | One clear aisle kept free | Mark the aisle that already runs spawn → North Star stand (x about -2..10, z -30..-100): a subtle darker floor runner (a texture on the existing floor parts, or a 0.05-stud flat strip with no overlap or z-fight) and a MapAudit check that nothing loose sits inside it. Loose plates, benches and dumbbells left on the floor IN the aisle that are NOT owner pieces get moved to the nearest rack or into storage. | Every owner piece found inside the aisle: list it (name, position) for the owner. |
| 5 | Machines read as rows | No moving. Read rows with lighting and floor: one rubber mat zone (darker tile) under each row of machines, and one ceiling light run straight above each row (the bulbs cut in item 1 make room for this). Rows that are only angled, scattered pieces: list them as an owner question with a suggested row line drawn on a top-down shot. | Yes: the drawn row suggestion. |
| 6 | 1-2 big landmarks visible from spawn | Landmark 1 = the North Star stand at the end of the aisle (exists). Check at spawn eye height (5 up, FOV 70) that it is not hidden by deco, Legend or NPC tags. Landmark 2 = the Pro Gym glass doorway / next-gym gate, lit with one strong warm spot, if visible from spawn. No new big objects unless the founder asks. | If the spawn view is blocked by an owner piece: list it. |
| 7 | Short, open walks; you see where to go from spawn | It comes from 3 + 4 + 6. Measure the walk spawn → flat bench (tutorial step 03) and spawn → each first-5-minute machine. Target: under 25 studs, nothing blocking the line. Anything over that goes on the owner list. | Only from the measurement. |

## Studio steps (when my turn in the chain comes)
1. Take the lock (newest line on top), Edit mode.
2. Read-only inventory script:
   - hanging deco above y 10 in the Starter hall (name, parent, position, Neon/light, owner-snapshot yes/no);
   - every Light near machines;
   - loose objects in the aisle box;
   - machine pivots per row.
   Write it to `Progress/2026-12-09 Step 1 map inventory.md`.
3. Before shots: spawn eye (5 up, FOV 70), each hall entrance, top-down, one machine camera (zoomed out), gfx 1 and gfx 10, phone 844x390.
4. Changes 1 → 2 → 4 → 5 (map), then 3 (guide client, a new `GuideChevronsClient` + Highlight). Move each removed piece to `ServerStorage.Step1_RemovedDecor`.
5. Run MapAudit until it is clean (owner-piece lines reported, not fixed).
6. After shots from the same spots, then a side-by-side with `vs_7_maps.jpg` (PL row).
7. Play: tutorial from a fresh save. The chevrons lead to the flat bench, the glow moves to the next machine, and nothing flickers or overlaps.
8. Save, Edit, Test* cleared, lock DONE. Decisions entry, tick the MASTER list, push. Never publish.

## Owner questions (filled after the inventory)
- (none yet)
