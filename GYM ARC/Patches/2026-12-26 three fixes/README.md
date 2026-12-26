# 26 Dec: the owner's bug reports (session gym-arc-three-fixes)

Base: v5076. **Installed** 26 Dec in four steps, saved after each (v5081, v5082, v5083, vSAVED). Don't run it again.

- `edits.luau`: all repairs. Run in Edit; `DRY = true` only says what it would do. Skins off (old Body Alters too), no skating indoors,
  NPCs apart, own body in Physique, Bag pictures, rank numbers, faint own outline.
- Checks: blocks `skins`, `skate`, `bag`, `apart` in `Roblox Playbook/Tools/GymArcCheck.luau`. All four FAILed on the old code and PASS now.
- Not for this version: `stand.luau` and `oldbody check (on hold).luau`. (`stand.luau` was run on 27 Dec with the October body, v5089.) The owner picked the October-November body (row A); session
  gym-arc-october-body rebuilds it lighter for a later version. No body swaps until then.
- Leave alone: `IconMenus.Tilt` and `SpeedTestClient` (gym-arc-speed, which also makes the final save and the publish sheet).
