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

## Nobody in front of the camera (same day, owner: "ok sure do it")
- Gym size stays: peak is about 6 players of 12 (owner).
- The big man in the lens was the player's OWN trainer: `Config.Trainers` FollowBehind 3 to 0, FollowSide 2.6 to 4.5, so he stands beside you.
- `NpcPath`: gym people give way at 6.5 studs (4.5), pick standing places 8 away (5.5), leave the space behind a standing player (`InWay`), and plan round an invisible `PlayerView` box there (`GuardViews`). In front is allowed: you may want to talk. `GymGoerService.linger` ends a chat or rest early when he blocks a view.
- Checked, one player on PC: one placed behind the player left in 2.8 s; nobody else in view for 70 s; no errors. Not checked: phone, several players, trainers 2 to 4. Old scripts: `ServerStorage.NpcDistance_Before2Jan`.
