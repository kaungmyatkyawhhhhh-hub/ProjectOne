# 26 Dec: the owner's bug reports (session gym-arc-three-fixes)

Base: v5076. **Installed** 26 Dec in four steps, saved after each (v5081, v5082, v5083, v5086). Don't run it again.

- `edits.luau`: all repairs. Run in Edit; `DRY = true` only says what it would do. Skins off (old Body Alters too), no skating indoors,
  NPCs apart, own body in Physique, Bag pictures, rank numbers, faint own outline.
- `edits part 5.luau` (27 Dec, on v5089): NPCs walk in place / get stuck. `NpcPath`, `GymGoerService`, check `roam`. Six steps, each run on its own. Saved: v5094.
- `edits part 6.luau` (27 Dec, on v5094, saved v5102): North Star set, belts and wraps on the October body, the offer after its end, shirt from above. Seven steps.
- Checks: blocks `wear`, `offer` (part 6), `roam` (part 5), `skins`, `skate`, `bag`, `apart` in `Roblox Playbook/Tools/GymArcCheck.luau`. All but `offer` FAILed on the old code (`offer`: the old state is only proven by a picture) and PASS now.
- Not for this version: `stand.luau` and `oldbody check (on hold).luau`. (`stand.luau` was run on 27 Dec with the October body, v5089.) The owner picked the October-November body (row A); it is in
  the place since v5088.
- Leave alone: `IconMenus.Tilt` and `SpeedTestClient` (gym-arc-speed, which also makes the final save and the publish sheet).
