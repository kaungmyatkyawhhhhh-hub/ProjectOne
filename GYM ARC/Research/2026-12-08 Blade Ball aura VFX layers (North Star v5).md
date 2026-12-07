---
tags: [gymarc, research, vfx, limited-aura]
---
# Blade Ball aura/sword VFX layers → North Star v5 LIGHT (8 Dec 2026)

Owner (8 Dec, North Star in the booth): "in bladeball, u see those crazy vfx and stuff like those. but in our gym arc, it just look like parts and not vfx".

Sources: our own Blade Ball frames in `Research/bladeball_limited_2026-12-07/` (`sheet_insane_new_limiteds.jpg`, `winter_chrome_dial_and_princess_fan.jpg`, `swing_*_4fps.jpg`) and [[Study - Blade Ball spider-blade VFX (limited aura bar)]]. A web search found no breakdowns (only asset-store packs), so the frames are the study.

## The layers they use
1. **Crescent swooshes:** wide arcs with a white-hot leading edge and a colour body that fades to nothing at the tail and the edges. They are gradient-alpha ribbons (Beam/Trail or mesh + texture), never opaque.
2. **Bokeh + glints:** many soft round dots of different sizes plus 4-point star glints that pop and fade (Starlit Halo Wings: a whole cloud of them). They twinkle at different depths.
3. **Hot core, coloured falloff:** every bright thing is white in the middle and the item colour round it (additive). Nothing is a flat colour fill.
4. **Ember/sparks:** small bright particles drifting off (Masked Horror: orange embers along the blade).
5. **Ground rings:** a thin glowing ring at the feet (gold rings round the player on the scythe ability).
6. **Motion everywhere:** the arcs sweep, the glints flicker, the sparks drift. A still frame still reads as light because of the soft edges.
7. **Value contrast in one hue family:** dark/soft body, bright edge, white core.

## What we had (v4) vs what v5 does
| Layer | v4 (read as parts) | v5 (light) |
|---|---|---|
| Gold North Star | Blender mesh, SmoothPlastic/Neon | sprite stack: warm halo + 8-point flare (`ns5_flare`) + white core, pulsing; the mesh only as a faint ForceField shape inside |
| Red sun | Neon 3D sun mesh | red halo + 8 turning thin rays + pink-white flare + white core |
| Orbit path | opaque green Neon ring + gold star nubs | 16 Beams, scrolling stardust ribbon (`ns5_ribbon`), brightest right behind the pair (comet), thin gold core line |
| Star tails | crystal blade meshes | light Trails (gold→red, pink→red→green) |
| Body shells | ForceField flame shells | 2 light ribbons spiralling up the body + twinkle glints in the volume + red/white sparks rising |
| Sigil | Neon ring mesh with stars | soft ground glow ring (`ns5_ground`) + faint gold sigil on a SurfaceGui, turning |
| Burst | (already v4 soft glow) | kept |
| Hands | comet trails | kept |

Rules kept: not blown out (cards Brightness ≤ 1.4, halos 50-60% transparent, one light at Brightness 1), emitter rates 8-9/s (half for others and phones), one set per player, LOD unchanged.
Files: `Art/NorthStar/NorthStarFX.luau` (v5), `Art/NorthStar/make_v5_textures.py`, ids in `Art/NorthStar/ids.json`. v4 backup: `scratch_v4mesh_NorthStarFX.luau.bak`.
