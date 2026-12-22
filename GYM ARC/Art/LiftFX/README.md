---
tags: [gymarc, art, vfx, monetization]
---
# LIFT FX sets (7 Dec 2026, worker lift-fx)

> **SHELVED 23 Dec 2026 (v4694):** taken out of the place, no aura drew any of the 30 pieces ([[2026-12-23 Lift effect meshes - who sees what]]). Meshes: `mesh/LiftFXSets_v4.glb`, Roblox model 98001459720976, single mesh ids in `shelved_v4_mesh_ids.csv`. They fail the 3D gate (no baked shadows, no view pictures): redo before using them again.

Owner idea: "exclusive vfx change these lifting vfx and also more 3d modeled vfx in blender". Study + design + prices: [[2026-12-07 Lift FX sets study and design]]. Decision: [[Decisions]] 7 Dec lift-fx.

## Sets (Config.LiftFX)
| Key | Name | Price | CRITICAL chance | Avg EXP |
|---|---|---|---|---|
| Frost | FROST SHATTER | 149 | 10% | +3% |
| Inferno | INFERNO STOMP | 299 | 12.5% | +7% |
| Thunder | THUNDER SLAM | 449 | 14% | +10% |
| Galaxy | GALAXY RIFT | 699 | 17% | +14% |
| Gold | GOLD TITAN | 999 | 20% | +20% |

## Pipeline (roblox-3d-model-from-sheet)
1. Blockout by code: `build_liftfx_sets.py` (6 pieces per set: Ring, Floor, Spike, Bit, Aura, Emblem; 6.5k tris total).
2. Design sheet: Gemini stalled twice (no image after 5+ min), so ChatGPT (vault rule) made `sheet/liftfx_sets_sheet_chatgpt.png` from the default sheet + the blockout. The sheet kept every silhouette; it showed Thunder's ring reading like Frost's, so Thunder got a bolt crest.
3. Renders: `gate/pieces_all_v2.png` (pieces), `gate/moments_v2.png` (each set's CRITICAL at ~0.12 s around a stand-in lifter, `render_moments.py`).
4. Upload: Open Cloud Model to group 33151111 (`ids.json`).
5. Game code (vault copies = exact Studio sources): `LiftFX_v3.luau` (Shared.VFX.LiftFX), `Config_LiftFX.luau` (Shared.Config.LiftFX), `LiftFXService.server.luau` (ServerScriptService).

## Rules baked in
- Spikes / bolts only in the far 240 degrees from the camera: nothing stands between the camera and the lifter.
- Others: max 4 set effects at once, within 70 studs; past that the default plays. Debris + camera kick are yours only.
- Reduce Motion (Theme.ReducedMotion): no kick, no Neon flash core, 0.65 size, 0.7 speed, never frozen.
- Store try-on: `LiftFX.Preview(character, key)`.
