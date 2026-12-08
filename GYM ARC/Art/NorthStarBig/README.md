# NorthStarBig (North Star aura add-on, "Bigger and flashier", 8 Dec 2026, worker lift-fx)
Flow: sheet/sheet_gemini.jpg + sheet/build_spec.json (Gemini) → sheet/trace.py (masks) → regions.py (2D colour regions fitted to the masks, gate/gate2d.json) → build_nsb.py (Blender 3.6 headless: prisms per colour, mesh/NorthStarBig.glb, gate renders + build_report.json) → upload (Model 106547922437151, Approved) → make_install.py → install_nsb.luau (run in Edit after insert_asset 106547922437151).
Pieces: Blade (gold/white/ice), Ring (ice/gold/red), Vortex (red/gold/ice/white), Flash (gold/red/white), Spark (ice/gold). Glb axes: profile in XY, thickness Z.
Runtime: NorthStarBig.luau (wings, halo/crown, vortexes; Piece() helper), NorthStarKit.luau (= Shared.VFX.LiftKits.NorthStar rep/crit bursts).
