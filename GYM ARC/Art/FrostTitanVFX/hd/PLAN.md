# Frost Titan HD ice: plan (7 Dec 2026, worker lift-fx)
Owner rule (7 Dec): "for skins we shouldnt do low poly. theyre designed to be rare and only a few people in the server will wear it". Low-poly stays for world props.

Test render: `test_hd_ice.png`, made by `test_hd_ice.py`. On the left are the current FT_Shard and FT_Cluster. On the right is the HD prototype shard and crystal cluster.

## What changes
| Piece | Now | HD |
|---|---|---|
| FT_Shard / FT_Twin (6 orbiting shards) | 106 tris, flat SmoothPlastic + Neon shell | Hex crystal with a pyramid tip, 3-segment bevelled edges (harden normals, auto-smooth 35°), a slight taper and natural facet tilt. About 360 tris including the core and cracks. |
| FT_Cluster (crust crystals) | 540 tris, chunky blobs on a 7-side base | 1 tall + 5 leaning bevelled crystals, no slab base (the frost patch is the base). About 2.8k tris, cut to about 1.5k by 2-segment bevels on the small ones. |
| Ring, mist, flakes | Unchanged (not part of this pass) | |

## Ice look in Roblox (Glass alone read as white blobs in Play)
- Each crystal is 3 MeshParts:
  - **ice shell:** SmoothPlastic, pale cyan, Transparency about 0.45, plus a SurfaceAppearance with a baked colour map: darker cyan core, light rim, white edge glints;
  - **inner core:** Neon, cyan, Transparency about 0.5. This is the "light inside the ice";
  - **2 crack planes:** Neon white, Transparency about 0.7.
- **Glass test:** try Glass on the shell as an A/B in Play under the gym lights and outdoors. Keep it only if it no longer reads as a white blob.
- **Core:** the test core is too strong (it reads like a tube light). It goes down to a thin, softer core.

## Size and cost
- One wearer, full LOD: 6 shards × 360 + 6 cluster crystals × about 250 = **about 3.7k tris** (old: about 1.3k). That's fine: only a few players wear it.
- **LOD:**
  - 0 = HD, within 60 studs;
  - 1 = the current low-poly pieces, 60 to 150 studs (and on others / phones past 30 studs);
  - 2 = nothing.

  Swap by toggling the two sets, with no re-parenting.

## Build steps (model-from-sheet skill, smooth wearable rule)
1. A Gemini HD sheet of the shard and the cluster (bevelled clear ice, inner core, cracks), plus a numeric build spec.
2. `build_ft_hd.py`, then gate (IoU) + look renders, then glb upload, then the 3D Importer.
3. FrostTitanFX: HD set + LOD swap.
4. Play: front, side, crowd of 6, low-end, Reduce Motion. Compare with the current version and with the statue.
