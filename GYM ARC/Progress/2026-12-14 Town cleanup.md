---
tags: [gymarc, progress, map]
---
# 14 Dec: Town cleanup (leftovers, empty lots, skate park on the beach)

Owner correction (14 Dec): after step 7 (FutureWorlds stored) the map wasn't finished. The Gem Mine's cave rock still stood by the street, the old gym sites were bare dirt with floating wreaths, and the beach was an empty sand strip. Saved **v3829, v3833, v3834, v3835** (Edit, Team Create). Not published, not Play-tested.

## What changed
**1. Leftovers cleared (v3829, v3833)**
- **Gem Mine cave rock:** Rock, Basalt, Salt and Slate terrain (x 96..206, z 78..162, up to y 34) cleared to Air. The ground is now flat paving at street level.
- **Dirt lots:**
  - the Golden Era lot, the old Powerlifting yard west of the club wing, and the strip in front of the VIP wing: Ground/Mud changed to Pavement;
  - all of them re-levelled to y 0 (a first fill left them 2 studs high).
- **Snow hills** west of the Winter Yard (x -330..-112): Snow changed to LeafyGrass. The Yard itself keeps its snow, because it is Christmas content.
- **Moved to `ServerStorage.TownLeftovers14Dec`**, each with a `StoredFrom` attribute:
  - 7 wreaths with no wall behind them, from StarterGym.Xmas.TownWreaths;
  - 6 path lamps inside the new lots;
  - 7 flower/bush clumps in the Golden Era lot.
- **Whole-map check:** I searched every Workspace part named gem / mine / golden / beachgym / strongman / powerlift / cave. The hits were the Winter Yard ice crystals, the Hall of Fame pedestal and the VIP plate tree, all of which belong where they are. I found no orphaned rock meshes.

**2. Empty lots filled with city (`Workspace.Town.LotFill`, v3833)**
- **GoldenEraLot:** an asphalt car park with 2×6 bays and 7 parked cars (black, graphite, navy, silver, one white), 3 lamps, and a small plaza by the Pump Shop with planters and benches.
- **BeachCarPark** (the old Gem Mine site): two asphalt car parks with 4×6 bays and 14 cars, plus a seaside row of planters, benches and lamps along the sand.
- **WestPark** (the old Powerlifting yard): a pocket park of 12 planter trees, 6 benches and 6 lamps, with one clear walk down the middle.
- Nothing in these lots is walk-in.

**3. Skate park grows onto the beach (`Workspace.Town.SkatePark.BeachExtension`, v3834-v3835)**
- A concrete pad from the sidewalk to z 206, x -78..44, laid as terrain Concrete. Sand and the water's edge (z 206..265) stay.
- West end: a skate bowl (an above-ground berm with its mouth toward the walk) and benches.
- The walk to the sauna (x -54..-42) is left clear, with lamps on both sides.
- Middle: a funbox with a rail, a flat rail and a ledge.
- East end: a mini ramp (two quarter pipes facing each other), a funbox, ledges and a long rail. Benches face the lines.
- A low black fence on the beach side, with a gap at the sauna walk.
- It is a hangout and clip spot with no machines, so it does not become a second gym.

## Kit
- **Blender:** `Art/TownFill/build_townfill.py` builds TownFillKit.glb (1680 tris, low-poly). It contains car, bays, lamp (amber neon lens + warm SpotLight #FFC07A), planter, bench, bowl, quarter pipe, funbox, rail, ledge and fence.
- **Roblox:** asset 103446948970656 (group). The clean kit is in `ServerStorage.TownFillKit`, one Model per prop, with a `Base` pivot at the bottom centre.
- **Palette:** charcoal concrete #5A5C60, black steel #1C1E21, dark oak #6B4A32, one amber accent.
- **Collision:** the bowl, quarter pipe and funbox concrete use PreciseConvexDecomposition.
- **Lesson:** after `insert_asset` the glb parts came in yawed -45.5° from the model's bounding box, so every placed prop sat diagonally. I straightened the kit and all placed copies by rotating the parts about `Base`. Next time, check part rotation against the pivot right after import.

## MapAudit (ServerStorage.Tools.MapAudit, all = true)
- WestPark and BeachExtension: clean.
- GoldenEraLot and BeachCarPark: 1 OVERLAP each, "Bays inside Car". That is the parked cars standing on the bay lines, which is intended.

## Before / after (Edit, same cameras)
| Spot | Before | After |
|---|---|---|
| 1 Gem Mine rock | ![[Art/TownFill/shots/Before_1_GemMine.jpg]] | ![[Art/TownFill/shots/After_1_GemMine.jpg]] |
| 2 Beach | ![[Art/TownFill/shots/Before_2_Beach.jpg]] | ![[Art/TownFill/shots/After_2_Beach.jpg]] |
| 2b Skate plaza (closer) | | ![[Art/TownFill/shots/After_2b_SkatePlaza.jpg]] |
| 3 West lot | ![[Art/TownFill/shots/Before_3_WestLot.jpg]] | ![[Art/TownFill/shots/After_3_WestLot.jpg]] |
| 4 Golden Era lot | ![[Art/TownFill/shots/Before_4_GoldenEraLot.jpg]] | ![[Art/TownFill/shots/After_4_GoldenEraLot.jpg]] |

## Not done / to check
- I have not Play-tested any of this. Still to check in Play:
  - skating and walking on the bowl and ramps;
  - lamp glow at night.
- Most of the west park sits behind the VIP wing in shot 3. It shows from the street but not from that camera.
- The Winter Yard's snow hills (east of x -110) were kept on purpose as Christmas content.
- Undo: delete `Town.LotFill` and `Town.SkatePark.BeachExtension`, and put the `TownLeftovers14Dec` items back where their `StoredFrom` attribute says. The terrain changes have no automatic undo.

## Part 2: owner's town requests (relayed by the replan session), saved v3838
The owner's words:
1. "just connect those 2 skateparks together, its supose to be one skatepark but a big one, u can move that little wooden house too"
2. "put the gym arc runway closer to the skatepark"
3. "continue the road near posing show too cuz it got blocked off by sand"
4. "the cars are on the pavements"

**What changed**
- **One big skate park** (x -164..44, z 170..256):
  - The old park's east fence (16 pieces) is stored in TownLeftovers14Dec.
  - The old slab is cloned across the beach half (`SkatePark.SlabBeach`, same top y 0.3). The beach-half props are raised onto it.
  - The new north half has a second bowl, a funbox, quarter pipes at both ends, two rails, a ledge, lamps and benches.
  - One beach-side fence line runs at z 256.
  - The sauna hut moved off the park to the open sand at x ~150.
- **Runway** moved 42 studs west (x 92..132 to 50..90), right beside the park. The code that uses its position moved with it (backups are in `Replan_Before14Dec`):
  - `Config.Town.Stage` centre X 112 to 70;
  - the posing-stage boardwalk entries;
  - the GoTo fallback (70, 0, 178);
  - `Config.Town.SkatePark`, set to the merged box.
- **Beach Road:** the sand terrain lay up to 2 studs over the road and both sidewalks from x 95 to 214. It is cleared, so the road runs through to the east edge again.
- **Cars off the pavements:**
  - The beach car park's bays reached over the side street's sidewalk (z 88..92). I rebuilt it inside the lot (z 92..145): bays at z 100 and 128 with a drive aisle between, lamps in the aisle, and the planter and bench row at z 140.
  - The terrain over that side street is cleared too.
  - The town has no other car models.
- **West park:** half of it sat past the town wall (`Town.Bounds` MinX -176). I rebuilt it between the wall and the club wing, with the walk at x ~-165.
- **Skating in the new lots:** `Town.IsOutdoors` no longer excludes the stored Golden Era and Gem Mine gym boxes, so skating works in the new car parks.
- **MapAudit:** BeachExtension and WestPark are clean. BeachCarPark only reports the cars on their bays, which is intended.

![[Art/TownFill/shots/After_5_OneSkatePark.jpg]]
![[Art/TownFill/shots/After_6_TopDown.jpg]]

## Arm-wrestle walk check (asked by the replan session after the hall layout)
- **The problem:** `StoryClient.walkToStage` walks you to the stage for at most 5 s at WalkSpeed 16, which is about 80 studs. The farthest machine rows (x ~151, z -28..-83) are 146–162 studs from the stage spot, and the hall's west and front edges are 85–88 studs. From the far rows you stopped ~70 studs short. That is outside the server's `WRESTLE_RANGE` of 40 around the stage spot and around the boss (+8), so ARM WRESTLE silently did nothing.
- **The fix:** the 5 s cap stays. If you are still more than 8 studs away at the end, you step straight to your side of his table (a client PivotTo) before the match is asked for.
- **Backup:** `Replan_Before14Dec.StoryClient_WalkSnap`.
- **Not done:** I did not line up the hall pendants and Pro lamps. The main hall is under the machines-one-design lock now.
- Not Play-tested.

## Part 3: "the skatepark colors are different" (owner), saved v3842
- **Cause:** the beach half used the late-night kit palette (charcoal ramps, black steel, black kit fence). The old half is light concrete (#A6A29A / #A8A49C), with graphite posts (#2B2C2F), slate lamp poles (#3E4247) and see-through mesh-panel fences with a top rail.
- **Fix:**
  - The beach half is recoloured to the old park's palette: ramps, bowls and ledges #A6A29A, rails and coping #C9CCD2, posts #2B2C2F, lamp poles #3E4247. Each changed part has a `Was14Dec` attribute.
  - Its fence is rebuilt like the old one (`BeachExtension.ParkFence`: cloned FenceMesh panels and FencePosts every 4 studs, plus a graphite top rail), with a gap at z 198..216 toward the Runway.
- **Divider rail:** the old dividing fence's top rail was baked into two merged meshes, `Remodel_mtown253` and `NorthExtension.FlatRail.Remodel_mtown255`.
  - I cut it out: the meshes were read in Studio, the 14 + 24 divider faces dropped, and the rest rebuilt in Blender with their vertex colours (`Art/TownFill/SkateParkRails/`).
  - The rebuilt meshes are uploaded as assets 116016594520295 and 133964690275158, applied to the same parts, and turned 180° to fix the import's flip. The probe vertex lands on its old spot (0.000 miss).
  - The originals are in `TownLeftovers14Dec` (`*_WithDivider`). 5 leftover divider posts and panels are stored there too.
- **Note:** the old rails are graphite in the mesh. They only look navy at night from the sky reflection.
- **MapAudit:** BeachExtension clean.

## Part 4: hall pendants and Pro lamps lined up (v3843)
- Light lines run between the machine rows (rows at z -28/-42/-56/-70/-83): z -22, -35, -49, -63, -76.5.
- **Starter hall:** 25 pendants in a 5x5 grid at x -30/-15/0/15/30. The 0 column is centred over the main aisle (x -6..6). 22 are existing pendants, moved, and 3 are copies.
  - The moved pendants carry a `Was14DecPos` attribute.
  - The copies carry `Added14Dec`.
- **Pro hall:** 30 Makeover lamps in a 6x5 grid at x 58/70/90/102/124/144, kept clear of the light bars at x 79/114/134.
  - The 3 spare lamps are in `ServerStorage.HallLights14Dec_Spare`.
- No overlaps with beams or walls. Light brightness, colours and the peer's low-graphics changes (v3841) are untouched; only positions changed.
