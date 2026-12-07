# Frost Titan VFX (7 Dec 2026, worker lift-fx)
Owner: "frost titan needs 3d vfx". Built with the roblox-3d-model-from-sheet skill.
- `sheet/` ChatGPT exploded sheet + build_spec.json (FT_Shard, FT_Twin, FT_Cluster, FT_FrostRing, FT_Mist, FT_Flake)
- `trace_ft.py` -> `build_ft_vfx.py` (Blender 3.6, 2,072 tris) -> `mesh/FrostTitanVFX.glb` -> model 135789803341988 (`ids.json`)
- `gate_ft.py`, `look_ft.py` -> `gate/` (IoU + look checks)
- `FrostTitanFX.luau` (Shared.VFX.FrostTitanFX), `FrostTitanClient.client.luau` (StarterPlayerScripts), `make_install_ft.py` -> `install_ft.luau` (idempotent)
- `play/` Play screenshots (self_front, statue_side, statue_back, crit_frostkit; v1 rejected Glass look)
Decision: Decisions.md "FROST TITAN skin gets its own 3D VFX".
- Review round 2 (7 Dec, v3016): crust patch + crystals, 1.3x shards with glow, breath only off-front, Reduce Motion via Theme. Shots: play/review2_*.jpg
- HD pass (7 Dec, v3042, owner: skins not low-poly): `hd/` (sheet, spec, build_ft_hd.py, gates, install_hd.luau), asset 112560832872234, LOD HD <= 60 studs. Shots: play/hd_*.jpg. Decision: Decisions.md "FROST TITAN body FX is HIGH-DETAIL ice".
- Feet fix (7 Dec, v3061, owner "the bottom look a bit ugly"): soft frost patch decal + heel/toe HD crystals + foot mist (`feet/`), shards 60%/slim/no cracks. Shots: play/feet_*.jpg, play/*_before_after_phone.png.
