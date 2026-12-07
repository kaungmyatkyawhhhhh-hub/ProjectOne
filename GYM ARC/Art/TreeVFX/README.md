# Winter Yard tree VFX (7 Dec 2026, worker lift-fx)
Owner: "the tree should have 3d vfx and glow too". Built with the roblox-3d-model-from-sheet skill on top of the existing tree (Art/XmasTree, model 73495178738460).
- `sheet/treevfx_sheet_chatgpt.png` (ChatGPT, same chat and style as the Frost Titan sheet) + `sheet/build_spec.json`: TX_Halo, TX_Rays, TX_Sparkle, TX_GlowRing, TX_Bulb, TX_Flake
- `trace_tx.py` (paints out the sheet's pivot dots) -> `build_tree_vfx.py` (Blender 3.6, 1,156 tris) -> `mesh/TreeVFX.glb` -> Open Cloud model **137361489261199** (group 33151111, Approved)
- gates: `gate_tx.py` IoU Halo 0.967, Rays 0.967, Sparkle 0.98, GlowRing 0.875, Bulb 0.957/0.935, Flake 0.971; `look_tx.py` -> `gate/look_all.png`
- `tree_points.py`: recomputes bulb/bauble spots from build_tree.py (bulbs matched the mesh; baubles did not), so the install reads the REAL positions from the tree's meshes (EditableMesh, clustered) into `Shared.Config.TreePoints`
- `TreeFXClient.client.luau` (StarterPlayerScripts), `make_install_tx.py` -> `install_tx.luau`
- `play/` before/after screenshots
- Installed + Play-checked 7 Dec (v3016): play/after_spawn, after_close, after_spawn_night, after_close_v2_softer_halo. Reduce Motion via Theme.ReducedMotion.
