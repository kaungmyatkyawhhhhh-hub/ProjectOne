# Body re-UV for rich skins (plan B, founder GO 7 Dec 2026)

Why: the old body UVs are one stretched BOX template (4 flat panels per limb joined by long thin triangles, ~10% of
triangles), shared by every region, each limb using ~9% of the map. Painted detail smears into stripes; no bake possible.
Decision + founder conditions: `GYM ARC/Decisions.md` (2026-12-07, plan B).

## Pipeline (scripts here)
1. **Export** (done 7 Dec, read-only): `export_meshes.luau` ran as a TEMP server Script in Play (MCP execute_luau may not
   use HttpService), posting to `Assets/HallOfFame launch art/blender/receiver.py` (port 34998) -> `export/` (git-ignored):
   90 OBJ (LimbStages 28, BodyStages 62, mesh space, Roblox V flipped) + 278 MuscleData modules as JSON strings
   (`MD__<mesh>__<chunk><n>.json`; chunks are CSV floats; join chunks with ","). Throttle posts (HttpService ~500/min).
2. **Unwrap** `cyl_unwrap.py <region>`: U = angle around the limb axis (Y), V = height (top = 0), seam on the INNER side,
   same formula for live + every stage. Live meshes (one UV per vertex) get seam vertices DUPLICATED (all per-vertex
   chunks copied; stride 3 for base/max/nbase/nmax/vein, 2 for uv; tris re-pointed; triangle count unchanged).
   Stage meshes get per-corner UVs. Island = rect in its atlas, one turn = 94% of the rect width (copies spill right).
3. **Check**: `live_to_obj.py <region>` + `blender/check_uv.py` (checker) with headless Blender 3.6
   (`C:/Program Files/Blender Foundation/Blender 3.6/blender.exe -b --factory-startup -P ...`).
4. **Maps** `make_region_maps.py <look> <region>`: peaks = growth |max-base| rasterised into the island, creases = mesh
   concavity, veins = sharp tapered branching tubes on an isotropic canvas (circumference x length), periodic around the
   limb -> normal relief + a little colour; roughness glossy peaks / matte creases. `blender/render_look.py` renders it.
   (Blender AO bake `blender/bake_region.py` was nearly flat on a lone limb; pointiness only shows polygon edges.)
5. **Atlases** (1024 each, per look): A = upper arm (0.01-0.49 V) + forearm (0.51-0.99); L = shorts, thigh, calf;
   T = torso + waist. Left = exact mirror of right in the old template (u_R = 1 - u_L + 0.0068) -> same island.
   Hands / feet / head keep the old maps (Roblox meshes).

## Status 8 Dec
- forearm, calf: unwrapped (live + 7 stages each), Frost Titan maps + Blender renders (`check/ft_limbs.png`).
- NOT done: upper arm (unified, deltoid cap), thigh group (Quads/Hamstrings/Glutes live pieces share one frame; stage
  BS_*Leg_Skin is the merged mesh), torso (Unified 20,051 verts / 39,900 tris + uvfix/cap modules; stage torso is split
  Front/Back with their own recentred mesh spaces -> need the parts' offsets from BodyStages templates). Check whether
  *_Shorts pieces wear SkinStage at all (if not, skip them).
- Studio swap (only after the founder says the pre-ad-test publish is out): new MuscleData chunks (keep the old modules in
  ServerStorage), stage meshes via Studio's 3D Importer (creator = group; NOT Open Cloud FBX: boxes in Play),
  MuscleRig: pick `<look>_A/_L/_T` per part. Forearm first, end to end in Play (growth, other players, statue, mirror).

## Status 8 Dec 2026 (all body regions unwrapped, Frost Titan maps v2)
- Unwrapped: forearm, calf (cyl_unwrap.py), thigh group + upper arm (cyl2.py), torso (torso.py: new `__uvfix`, no vertex split; U = ellipse arc length, V = geodesic from the bottom rim, 349 own-corner faces), waist (waist.py: SnatchedLowerTorso 117 -> 137 verts).
- **Stage meshes sit rotated 180 deg about Y vs the live meshes** (shape fit; torso front normals face +Z). All unwraps now compute stage UVs on the turned copy (`cu.STAGE_TURN`). Torso stages take UVs from the live torso grown to that stage (k=4 nearest, circular U average).
- Maps: make_region_maps.py (all 6 regions, gradient from the FLEXED geometry, per-muscle normalised growth on unified meshes) -> make_atlas.py -> maps/frosttitan/{A,L,T}_{color,normal,rough}.png. Sheet: check/ft_all_regions_v2.png.
- Swap-time code notes: (1) unified meshes (upper arm, torso) go through MuscleRig `faceUVs` (SEAM_UV 0.035 collapse): torso is safe via own-corner faces; the upper arm needs the rule off for re-UV looks (its seam is split). (2) MuscleRig picks `<look>_A/_L/_T` per part. (3) Torso: replace MuscleData `UpperTorso__Unified__uvfix` (+ chunks) with out/cyl/torso/uvfix.json; keep the old one in ServerStorage.
