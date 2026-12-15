# GYM ARC benches (15 Dec 2026)

Flat, incline and crunch benches as Blender meshes, fitted on all 18 bench machines: Gym.Machines, Town.MembersGym, Town.VipGym and ProGym.ProMachines.

## Files
- `build_benches.py` is the current build (r3). `build_benches_r1.py` is the first build.
- `Benches.glb` is the output, about 16k tris across 3 variants.
- `gate/` holds the renders, the Studio shots for each round, and the ChatGPT reference sheet `sheet_chatgpt.png`.

## What each bench has
- Stitched vinyl pad with piping, a double top stitch, a side seam, a board and T-nut bolts.
- Steel frame with gussets, weld rings, end caps, bolts and rubber feet.
- Hole ladder with a pop-pin, and J-hooks with liners.
- Incline: an adjustment ladder with pins.
- Crunch: a floor rail and a gusseted plate stand.
- A GYM ARC badge (SurfaceGui) on the front leg.

## Studio
- Kits: `ServerStorage.GymAssets.Bench_Flat`, `Bench_Incline` and `Bench_Crunch`, stored kit-local. Each machine holds a `BenchMesh` model placed at the machine's pivot × the kit's CFrame.
- The live parts (Bar, Plate*, Load, SpotPoints) stay as they are.
- The old parts are hidden, marked with the `PreBenchT` / `PreBenchHide` attributes for undo. The crunch `Load` peg is now a chrome cylinder (old shape and colour are in `PreBenchShape` / `PreBenchColor`).
- Mesh assets: r1 71887660046957, r2 100714316848569, r3 98650524546965 (live). Place saved as v4005.

### Look

| Part | Material | Colour | MaterialVariant |
|---|---|---|---|
| Frame | Metal | #2C2E32 | GA_PowderCoat |
| Pad | Leather | #2A2B2E | GA_Vinyl |
| Piping | Leather | #5E6167 | GA_Vinyl |
| Stitch | SmoothPlastic | #7A7D83 | none |
| Steel | Metal | #5F656D | GA_BrushedMetal |
| Chrome | Metal | #C4C8CE | GA_Chrome |
| Rubber | Rubber | #1E2023 | GA_RubberGrain |
| Label | Metal | #7C8088 | GA_BrushedMetal |

## Review
- Round 1, Gemini: 5.5/10. Its notes were pads too thick and boxy, missing hardware, a flat material read, a crunch foot block that looked detached, and chunky tubes.
- Round 2 fixes: a slimmer, rounder pad, under-board bolts, the incline ladder and pins, and the crunch floor rail with a tie-in. The steel ladder plates rendered white in Studio whatever their colour, so they moved into the Frame mesh (r3).
- Not reviewed after the fixes: ChatGPT silently dropped every uploaded image (an upload cap), and Gemini was capped until 11:28. The 8/10 loop is still open.
