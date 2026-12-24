# Street corners fixed: holes, spikes, ridges, smeared concrete (24 Dec 2026)

Owner, with a picture of a street corner (34702, 26300): "Fix what we need to fix too, like these for example". So: the same faults everywhere, not only there.

## What was wrong and why
| Seen | Cause | Fix | Before -> after |
|---|---|---|---|
| Grass "stars" in pavement curves, white spikes on the road | Kerbs, pavements and lines were tens of thousands of loose little pieces; Roblox's automatic level of detail threw some away | `road_clean.py`: every surface one clean shape, triangulated again | 4,035 old meshes out, new ones in for the whole map |
| Pinholes that sparkle on phones | Corners of one triangle lying on another's edge | `road_tjoin.py` | test cell: 25,511 -> 732 studs of slit |
| Grass blocks 5 to 10 studs high along pavements | Ground lowered for the road and for the house lot, the strip between them forgotten | ridge cut (terrain) | 467 cut |
| Dark slivers on the concrete along kerbs | Smooth terrain slopes up through the street | `StreetGround.luau` | 118 -> 0 at the owner's corner, 167,799 spots over the whole map |
| Dark asphalt blotches in the grass | Terrain painted Asphalt beside the pavement | the same tool | 222,237 spots painted grass |
| Smeared concrete at bends | The picture follows the street's middle line; at a bend many triangles got one point of it | `rc_uv.py` | 1.28 million square studs -> 0 |

Tools: `Games/CityLegends/tools/road_surface/`. Undo for the old meshes: `meshes_before_24dec.txt` or place version 2660.

## Myanmar Plaza pavement edge (24 Dec)
The city pavement ended about 1.5 studs before the mall's paving, which stands 1 stud higher: ground showed in the gap. Three kerb parts now close it (`Yangon1to1.Landmarks.MyanmarCentre.ForecourtEdge`, `YgnKerb`, z 27300-27556.8, 27577.6-27594.8, 27615.7-27700) and 6 terrain spots were lowered. **Made in Studio only:** a rebuild with `MPFront2026.luau` would lose it.

## Learned
- **Look at phone quality in Studio:** `settings().Rendering.EditQualityLevel = Level03`, then back to `Level21`. The holes only showed there.
- 18 MB `.glb` files upload fine by Open Cloud (the old note said 5 MB).
- After `Terrain:WriteVoxels` wait 0.3 s before measuring with rays, or you read the old ground (I got "35,285 still high" and it was wrong).
- The land near (27820, 28850) is a thin skin: a cut can open a hole. Measure again after every cut.
- The first picture after moving the camera shows terrain and meshes that are not loaded yet. Wait 8 to 10 s.
- A picture from the car's height shows different faults than one from above. Take both.

## Still there
- A few open wedges of grass where two pavements nearly touch, small jagged kerb ends.
