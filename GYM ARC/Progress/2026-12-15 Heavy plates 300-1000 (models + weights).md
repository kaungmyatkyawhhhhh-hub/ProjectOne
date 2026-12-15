# Heavy plates 300-1,000 LB (15 Dec 2026)

**Weights (v3981, v3990):** Config.PlateTiers 9-13 = 300 / 400 / 500 / 750 / 1,000 LB plates, each with `needBar` (Black Iron, Black Iron, Titan, Juggernaut, Juggernaut). PlayerData + PlateForgeUI refuse the plate without its bar. A machine's steps grow x `HeavyGrowth` 1.59 a tier past 240 LB (PLSquat / PLDeadlift top 16,009; PLBench ~10.9K), so the top step fits a JUGGERNAUT sleeve of 1,000s (16,045). Ladder + TotalGate extended. Prices set by the money session.

**Models (v3990):** one machined calibrated plate per weight, built by script in `Art/Plates/heavy/`:
- `heavy_ink.py`: lettering masks + glyph loops (GYM ARC top, weight bottom, Bahnschrift Bold)
- `heavy_mesh.py`: lathe profile (chamfered steel sleeve, hub collar, recessed field, tier ring sunk between two rubber shoulders), 3 grip slots (boolean, rounded mouths), raised letters, ~5.5k tris
- `heavy_tex.py`: per-tier PBR (charcoal rubber body; steel / bright steel / bronze / gold / bright gold on ring, hub, letters)
- `heavy_render.py`: review renders (`review/`, renders at the game's 1.5x VisualStretch)
- `asset_ids.json`: model + map ids

In game: GymAssets.PlateMeshes.forged_<lb> (RenderFidelity Precise: Automatic LOD hid the slots at range) + PlatePrints.forged_<lb> SurfaceAppearance. PlateLook.Fx glints forged300..1000.

**Review (unbiased, fresh chat each round, renders + neutral question):** R1 ChatGPT 7.2 / Gemini 7, R2 7.8 / 6, R3 7.5 / 6, R4 **ChatGPT 8** / Gemini 6.5, so it stopped at 8 per the 15 Dec rule. Gemini's remaining points: no wear/scuffs, the plates are not much thicker per tier (the sleeve rule fixes the thickness), the extruded letters cost triangles.

The 100-240 premium plates (owner-approved 10 Dec) are unchanged.
