---
tags: [gymarc, progress, ui, map]
date: 2027-01-02
---
# Visual hierarchy, screen and map (10-minute job)
Owner: "the game dont have a good visual hierachy overall", "also in the map too".

| Level | Screen (walking) | Map (main gym) |
|---|---|---|
| 1 | growth card: gold title, bigger line, thicker bar | area and door signs: Brightness 1 to 1.7 |
| 2 | SHOP + MUSCLES: gold icons, solid glass | machines and plates: unchanged |
| 3 | other tiles, BOOSTS, full stamina: soft grey, see-through (bright again with NEW, "!" or in use) | brick walls: saturation x0.8, brightness x0.68; race + weekly boards 0.85 to 0.55 |

- Code: `IconMenus.Nov` (MAIN, Nov.Quiet), `IconMenus.Calm`, `StatCard`, `GymRaceClient`, `WeeklyBoardClient`. Old scripts: `ServerStorage.Hierarchy_Before2Jan`; old wall colour: attribute `Was2Jan` on each wall.
- Shop page looked at, already clear, not changed. Lighting, lifting screen, Members and VIP rooms not changed.
- Checked: one Play on PC, no client errors, TESTFLAGS and ArchCheck PASS. Not checked: phone, FULL.
