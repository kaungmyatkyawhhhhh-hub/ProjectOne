# Hex dumbbells + rack (15 Dec 2026)

Owner order (via Replan): hex rubber heads, embossed numbers, knurled chrome handles, end caps; rack with angled steel saddles, labels, bolts. Target "try 8/10".

## Result
- Review (fresh ChatGPT chat each round): r1 6.8 -> r2 7.0 -> r3 **8.0** (stopped).
- Live in Studio, saved v3988. All 11 `*DumbbellRack` models: `HexDumbbells` (260 dumbbells) + `RackFrame` mesh; old Head/Handle/Leg/Foot/Shelf/ShelfLip hidden with `PreHexT`.
- Weight numbers: SurfaceGui `WeightNum` on each end cap (5-120 LB per rack, ranked by head size), Montserrat Heavy, LightInfluence 0.5, MaxDistance 28.
- Held dumbbells: `MachineService.dumbbellModel` uses `ServerStorage.GymAssets.DumbbellKit` (backup of the module in `ServerStorage.HexDB_Before15Dec`).

## Assets
- Dumbbell r1 113562288933040, r2 136071459784005, r3 93788130539794 (live). Rack r1 104050753097834, r2 113648158583265 (live).
- MaterialVariants: GA_Knurl (normal 136371173430582, rough 98963687855395), GA_RubberGrain (normal 135121189878025, rough 115563949095385). Maps from `make_maps.py`.
- Colours: rubber #292B2E GA_RubberGrain; cap #33363B; chrome #A5A9AD GA_Chrome; knurl #9CA1A8 GA_Knurl; rack frame #36393D GA_PowderCoat, saddle/feet rubber #1E2023, label #2B2D31.

## Files
`build_dumbbell.py` (r3; r1/r2 copies), `build_rack.py` (r2; r1 copy), `make_maps.py`, `maps/`, `gate/` (Blender views + Studio shots per round).

## Left on the table (reviewer's r3 list)
Knurl band still reads as a lighter stripe; heavier pairs on the lower tier; matched pairs; double concentric cap border; rack gussets/bolts at joints more visible.
Swap trick: kit pieces must be stored kit-local (`origin:ToObjectSpace`) or ApplyMesh re-placement throws dumbbells off the racks.
