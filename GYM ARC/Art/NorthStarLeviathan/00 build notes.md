---
tags: [gymarc, 3d, northstar]
---
# North Star set, Christmas redesign (23 Dec 2026, lifting)
Owner: "THe north star serpent needs redesigning too, like completely" and "north star is a christmas aura so it must look like that theme too. we can remove / do changes to the north star serpent too btw. and to the gauntlet too".

**Idea:** the serpent is a living Christmas tree. Picture of the set: `gate/xmas_set.png`, old against new: `gate/old_vs_new.png`.

| Piece | New look | File | Triangles (was) |
|---|---|---|---|
| Serpent | fir-green scales, thick snow on the back, red chest and belly, white fur collar and fur-edged red ribbon bands, big string lights, star on the tail, head held beside the shoulder, clear of the face | `mesh/PolarisLeviathan.glb` | 19,832 (3,028) |
| Compass | the gold star in front of a fir wreath with baubles, lights and a red bow | `../NorthStar/vfx_v4xmas/mesh/PolarisCompass_v4.glb` | 8,106 |
| Gauntlets (v5, 23 Dec) | red armoured fists with real finger joints, gold knuckle caps, fir plate with the North Star, holly belt, white fur | `../NorthStarGauntlets/v4xmas/mesh/NSGauntletR_v5.glb`, `L` | 11,668 each |

**State: offline only, nothing is in the place.**
- Game side written, compiles, never run: `DragonAura_v7.luau` (head clear of the face, longer on wide bodies, twinkling bulbs, snow-blue sparks), `install_leviathan.lua`, `joints.json`, `../NorthStar/vfx_v4xmas/PolarisCompass_v4.luau`, `../NorthStarGauntlets/v4xmas/install_templates_v4.lua` (old fists go to ServerStorage.GearBackup).
- `install_leviathan.lua` returns the new model only: moving the old serpent to GearBackup is still by hand.
- Small and biggest body: `gate/fixes_small_and_big_body.jpg`.
- Install waits for: the Studio and upload hold (23 Dec), the owner's yes to the look, and the heavy lift going first.
- **Gate:** all three pass model_gate.py (23 Dec), backfaces clean. Sheet for wreath + fists: `../NorthStarGauntlets/v4xmas/sheet/xmas_wreath_fists_gemini.jpg`; fist against sheet: `../NorthStarGauntlets/v4xmas/gate/sheet_vs_render.jpg`. Outline match: fist front 0.91, side 0.84; compass front 0.90, side 0.75 (our hoop is tilted and turns in the game, the sheet's is flat; our fist is deeper, to fit the hand). The gate only checks that a sheet exists, so these numbers are the real comparison.
- **Fists v5 replace v4:** made from the three-quarter fist on the Gemini sheet (local image-to-3D, then `build_v5.py`, `finish_v5.py`: painted by region, 950k down to 11.7k triangles, baked colour, normal, metal, roughness at 1024). Install with `install_templates_v5.lua` instead of v4; `Gear.luau` and `GauntletFX` find the pieces by name, no code change. Gate: no FAIL, shade read by eye; backfaces clean on both hands. Pictures: `../NorthStarGauntlets/v4xmas/gate/v5_views.jpg`. Never seen in Studio yet; v4 files kept.
- **Upload look (23 Dec), every texture and model small, no label:** first fresh eyes: wreath and serpent fine; fist palm "a bare hand" (medium) and the red texture on black "blood" (medium). Fixed: quilted green palm pad with a gold star, empty parts of the fist sheets pine green (second fresh eyes: glove clear, low; red filler still 'gore' low to medium, so green now, not looked at again yet). The serpent sheets read as "collage / beads" (low). Repeat this look right before the upload if anything changes.
- 19.8k triangles is six times the old serpent: check frame rate with several wearers on a phone before it goes live.

**Build:** `head_import.py`, `head_fit.py`, `head_paint.py`, `head_look.py`, `build_head.py`, `make_paint.py`, `build_leviathan.py`, `bake_export.py`; `pose_test.py` puts it on a dummy with the game's own shoulder path.

**Blind looks (fresh judge each time, old against new):** new picked 85%, 80%, then 65% (age 8) / 80% (age 15) with sides swapped, 23 Dec. Last scores new / old: distance 6/6, sculpt 7/4, expensive 7/4, Christmas 8/7, tough 7/5. Open flaws: small scales and lights blur at distance; the fist is boxier and plainer than the serpent.
