# NORTH STAR GAUNTLET v2 (8 Dec 2026)
Owner: "gauntlet is very bad" (crop: Screenshots/owner_2026-12-08/gauntlet_very_bad.png: a plain white box on the hand, the
cuff buried in the muscle forearm). Rebuilt to match the store icon (icons/ns_gauntlets_icon.png) 1:1 with roblox-3d-model-from-sheet.
- Sheets: ../sheet/turnaround_v2_chatgpt.png + ../sheet/exploded_v2_chatgpt.png (ChatGPT, the icon's own chat; Gemini was overloaded).
- Spec: build_spec_v2.json (measured by analyse_v2.py, H = fist width = 358 px). Build: build_v2.py (Blender 3.6, -b).
- Gates (gate_render_v2.py + gate_compare_v2.py, at the sheet's exact scale H = 358 px): OUTER 0.903, FRONT 0.905, TOP 0.909 (after the founder's fixes).
  icon_vs_render_v2.png = icon | 3/4 render | outer render.
- 5,464 tris per hand (founder: <= 6k for phone servers; was 13,768), 46 pieces, no mesh glow strands (star glow = GauntletFX billboard + light), thumb ring flush (NSG_*; NSG_Ref = origin marker). Smooth-shaded bevelled (wearable rule: not low-poly).
- Cone texture: cone_stripes.png (make_cone_texture.py) = image 100135965371477 (decal 135081368365216).
- Studio: gear_fit_v2.lua (oversized fist k = max(1.45 x hand, 0.78 x forearm), cuff width c = max(k, 0.95 x forearm)),
  GauntletFX_v2.luau (v2 piece names, ruby + emeralds pulse to Neon on each rep).
Why v1 failed: fitted to the hand part (1.16x), so on muscled arms it was a small box under a huge forearm and the cuff sat
inside the muscle; the fingers/studs stayed inside the box outline; the star faced the thigh (fixed earlier).
