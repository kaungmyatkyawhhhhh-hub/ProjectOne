# Incline foot plate (6 Dec 2026)

Foot rest for the three 2.42-seat inclines (PL Heavy Incline, Golden Era, Gem Mine). Study: [[2026-12-06 Incline bench foot plate study]].

- `sheet_v1.png`: Gemini design sheet (SIDE, FRONT, TOP, EXPLODED). Parts: TREAD (grey, raised diamonds), RED EDGE, BOLT CAP x2, POST x2, FLOOR RAIL with flared end feet. Reference attached: `ref_pl_incline.jpg` (Studio shot of the bench).
- `build_spec.json`: Gemini's parts + our size overrides (tread 3.6 x 0.9, top 0.62 over the floor = rests on the bench rail).
- `build_footplate.py`: Blender 3.6 headless build, exports `FootPlate.glb` + CYCLES gate renders in `gate/`. 464 tris.
- Roblox: Open Cloud Model asset 123255820965877 (group). Colours set in Studio: frame 1e1e22, bolts c9ccd2, tread 3a3b40, diamonds 5a5c63, red edge b5231f.
- In game: `InclineFootRest` model inside each bench, bench attribute `FootTopY` = tread top (used by MachineClient's bench leg code).
