# Winter Legend + Grinder plan v2: build state (8 Dec 2026, PARKED for usage saving)

Founder-approved Grinder plan v2 (Research/2026-12-07 Grinder top-end cane goals.md). Install only AFTER the founder's publish is out.

## Ready (offline patches, not installed)
- `legend_patch.lua`: canes-lifted stat + backfill (AdventService), Winter Legend aura (Config.Auras, AuraVFX 3 presets, AuraService stage look), +1% EXP/stage forever (BoostService "WinterLegend"), badge at stage 3, CANES LIFTED board (Config.Leaderboards + LeaderboardService) + Top-100 badge at Advent.EndsAt. Badge ids 0 until the owner makes them.
- `legend_client_patch.lua`: Climb tab top-right Legend line + bar, HOW? card 4th row (modal 286 -> 346), "Legend" toast.
- `items_patch.lua`: Frost Mantle (Climb step 4, back, 10k, +15%) + Snowflake Halo (Sat 19 Dec, halo, 2,500, +6%), Seasonal.Stacks(), 4-column Climb. Needs the two models in ReplicatedStorage.XmasItems + card pictures (IMG table).

## Install steps (one short lock hold)
1. Run legend_patch, legend_client_patch (execute_luau, Edit). 2. Clone the FastestRun LeaderboardPanel into Gym.StarterGym.Xmas.Yard, Board = "CanesLifted", place with BoardPlacer, MapAudit. 3. Play with FreshPlayer + TestLifted 0/5000/10000/20000: aura stages, boost, toast, Climb line (check it doesn't overlap the top step's picture on phone), HOW? card. 4. Clear Test* attrs, save, DONE, push. 5. Kid sims (impatient + overstimulated) on the shots.

## Models (stopped mid-way to save usage)
- Frost Mantle: `Art/FrostMantle/` has the prompts + Gemini turnaround sheet only. Next: exploded sheet, headless Blender skinned cape + bone chain + LOD, glb, card picture.
- Snowflake Halo: `Art/SnowflakeHalo/gate/` only. Restart the build from the sheet.
