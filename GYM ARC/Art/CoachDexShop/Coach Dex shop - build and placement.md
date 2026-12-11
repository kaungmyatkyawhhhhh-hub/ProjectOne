# Coach Dex shop: build and placement (8 Dec 2026, worker dex-shop, saved v3202)

Owner: "move coach dex to the right side abit and also make coach dex look like a big shop, not just plate shop with only plates."

- Study: `GYM ARC/Research/2026-12-08 Coach Dex shop study.md`.
- Build: `build_dexshop.py` (headless Blender 3.6) → `DexShop.glb`.
  - 24 meshes (one per colour), 6,120 tris, low-poly faceted.
  - Open Cloud Model **136804674061778**.
- Place: `place_dexshop.luau` (Edit mode). The backup of the old desk and booth is in `ServerStorage.RemodelBackup.DexShop_8Dec`.
- Shots in `shots/`: before_front, after_front, after_door_side, play_hall, play_counter, play_prompt_opens_shop.
- Gemini sheet + silhouette gate: still to do when Chrome is back (founder will ping). The design came from my own spec and front elevation.

## Layout table (world; floor y 0; the wall face z -4.2; shop centre x 20.5, so 4 studs toward the door from the old desk's 24.94)

| zone | object | position (x, z) | ground y | facing | size (w x h x d) | why here |
|---|---|---|---|---|---|---|
| hall wall, x 11.35..29.63 | CoachDexShop back unit (fridge, tub wall, plate bay, dumbbells) | 20.5 - Bx, -4.2..-5.9 | 0 | -Z (hall) | 14.9 x 12.55 x 1.7 | in front of the solid wall only; stock up to 12.5 so it reads from the spawn |
| shop front | counter (old tagged FrontDesk.Counter reused as its invisible collider) | 21.85, -9.725 | 0 | -Z | 12.1 x 3.5 x 2.45 | counter height 3.5; keeps PlateForgeCounter tag so PLATE SHOP GO TO still works |
| shop top | awning + warm bulbs | 20.5, -4.2..-7.1 | top 11.3 | -Z | 18.3 wide | awning bottom ≥ 8 (headroom) |
| shop top | sign "COACH DEX" + "PLATES · SUPPLEMENTS · GEAR" (SurfaceGui, outlined text, no plate) | 20.5, -6.44 | 11.1..14.3 | spawn side via BoardPlacer | 16 x 3.2 | letters ~2 studs tall: readable from 60 studs |
| behind counter | Coach Dex (HRP) | 20.5, -7.4 | floor | -Z | giant | Quests.CoachSpot updated, he leans on the counter; bbox z -8.5..-6.43 clears the shelves (-5.9) |
| counter top | SignIn clipboard (moved from the old desk) | 26.8, -9.7 | 3.5 | as before | - | stays with the counter |
| window end | presents (in the mesh) | ~28.5, -9 | 0 | - | low | Christmas touch, below the window sill |
| in front | standing spot | 20.5, -11..-15 | 0 | - | 4 x 4 | free (checked with GetPartBoundsInBox) |

Doorway frame at x 5.2: the shop's door-side edge at x 11.35 = 6.15 studs away. Doorway path clear. No owner piece was moved (plant, bin, pendant lamp, garland stay).

## MapAudit
- OVERLAP lines against the Pendant, the wall Garland and the SignIn: false positives. Each colour is one MeshPart that spans the whole shop, so the audit's box test hits.
  - Checked by numbers: the unit top 12.55 sits below the garland bottom 13.25, and the plaque (z -6.1) is in front of the garland (z -5.35).
  - The pendant shade (z -8.4..-10.1, y 9.75-11.5) is in front of the awning edge (z -7.1) and above the counter.
  - The SignIn bottom is exactly on the counter top (3.5).
- SUNK into "Handle": Coach Dex's own accessory (he stands behind the counter).
- UNREACHABLE Xmas.FreeGift at z -139: not this area.

## Play check (v3202)
- E at the counter opens COACH DEX on PLATES.
- The Talk prompt reaches 8 studs with no line-of-sight needed.
- In Play, Dex stands at the new spot (before the fix he snapped back to the old desk through Quests.CoachSpot).

## Known
- The owner's pendant lamp at (24.8, -9.3) hangs in front of the "PLATES" word from some angles. It was left in place (owner layout).
- No phone-size (844x390) shot taken this pass.

## Fix pass (8 Dec, founder review, saved v3206)
- The pendant lamp that covered "PLATES" (`StarterGym.Pendants.Pendant`) moved from x 24.8 to x 30.5 (same y and z, attribute MovedBy). Founder asked for this.
  - Worked out from both views: from the spawn (6, 5, -26) and the front centre (20.5, -30), a lamp at z -9.3 stays off the sign (x 12.5..28.5) only when its x is ≤ 11.5 or ≥ 27.5.
  - x 30.5 is beside the shop's window end and lights the counter end.
  - Shots: shots/after_front_v2.jpg, shots/spawn_view_v2.jpg.
- No 3rd bay: there's no wall room. Door side: the 6-stud doorway gap leaves 0.15 studs. Window side: about 1.5 studs to the owner's plant (x ~31.2), then the TrashCan (34.4) and the GymCat bed (36.2). The shop is 18.3 studs wide, about 2x the old 9.3-stud desk.

## 3D sign (8 Dec, owner on the flat SurfaceGui plaque: "this is very placeholder"; saved v3207)
- `build_dexsign.py` → DexSign.glb. v1 Open Cloud Model 129613189871735 (6,578 tris, broken letters); **live: v3 = 110251039196407 (4,713 tris, all RenderFidelity Precise)**. It has:
  - extruded LuckiestGuy letters "COACH DEX" with a gold face, an orange return and a dark outline layer;
  - a steel banner backer with pointed ends, a chamfered lighter-steel edge and hex bolts;
  - a red weight-plate emblem (rims, hub, hole, bolts) breaking the left edge;
  - 39 Neon marquee bulbs on sockets along the top and bottom edges;
  - 2 ceiling rods with clamps and ceiling plates (rods reach the ceiling at y 16, checked by raycast);
  - a separate services plate hung under it, with raised cream Arial Black letters.
- Shop mesh rebuilt without the flat plaque: Model **82536792660118**.
  - The old meshes are in RemodelBackup.DexShop_8Dec.Meshes_v1_plaque.
  - The SurfaceGui face is backed up as SignFace_flat_v1.
- Studio: `CoachDexShop.CoachDexSign` (pivot at the bottom-centre, facing -Z), placed with BoardPlacer (proxy island + IslandSpawn in the hall). It has one warm PointLight (SignLight) and the attributes Floating (hangs from rods) and PartOf.
- Checks:
  - Grey-box render (gate/sign_grey.png) still reads as a made object.
  - Raycasts from the spawn eye to 4 points on the sign are clear.
  - It renders in Play.
- Shots: shots/sign3d_closeup.jpg, sign3d_spawn.jpg, sign3d_front.jpg, sign3d_play.jpg.
- Still owed: the Gemini sheet + silhouette gate when Chrome is back (built from my own spec + front elevation).

## Stock with game assets (8 Dec, saved v3213)
- Script: `stock_dexshop.luau` (swaps the shell to v4 = asset 94243008110947, builds `CoachDexShop.Stock`). Old meshes backed up in `ServerStorage.RemodelBackup.DexShop_8Dec.Meshes_v2_generic`.
- Groups: JarWall (Mo jars), TopShelf (held tubs), Fridge (held drinks), Plates (hall PlateTree clones), Dumbbells (hall rack pieces), CounterTop, PriceTags (kit bar5 + coin + price), RegisterScreen (menu_shop icon), BoxLogo.
- Plates: clone `workspace.Gym.StarterGym.Props.PlateTree.PlateNN` (Print SurfaceAppearance). GymAssets.Plates show bare.
- Shots: `shots/stock_front.jpg`, `stock_spawn.jpg`, `stock_counter_closeup.jpg`, `stock_plates_closeup.jpg`.

## Sign letters fix (8 Dec, owner: letters looked shattered / holes)
Causes found:
1. **LOD.** Every sign MeshPart had RenderFidelity Automatic, so Roblox showed a decimated mesh at distance. All sign parts are now **Precise** (4.7k tris total, fine).
2. **Font fill.** Blender's font fill made sliver triangles. The outline (curve `offset` 0.15) also crossed itself: 50 non-manifold edges and 14 flipped edges.
   - Now `letters/extract_glyphs.py` (Blender) dumps the fill. `letters/clean_glyphs.py` (shapely) unions it into clean glyph polygons, makes the outline as a true `buffer(0.15)` and triangulates every cap with constrained Delaunay.
   - `glyph_solid()` extrudes watertight solids (0 non-manifold edges).
3. **Backfaces.** The old `panel()` extrude kept a duplicate face, and `make()` re-guessed normals on the open per-colour pieces. The steel backer's front came out back-facing, so Roblox culled it and brick showed through the letter holes.
   - Now each primitive is oriented as its own closed solid before it is split by colour, and nothing is re-guessed afterwards.
   - New gate in the build: a 361×61 grid of rays from the front must hit no back-facing face (11,895 hits, 0 back).

Old version kept: `letters/build_dexsign_v1_fontfill.py`, `letters/DexSign_v1_fontfill.glb`, `ServerStorage.RemodelBackup.DexShop_8Dec.Sign_v1_fontfill`.

## Detail pass (8 Dec, owner on the counter close-up: "there no details here"; saved v3228)
- Gemini 12-prop sheet `detail/propsheet_gemini.png` -> `detail/build_dexdetail.py` (8,049 tris, 75 meshes, every prop 0 back-facing on the front-ray gate) -> pack v2 asset 73642644306510. Silhouette IoU vs sheet: TipJar .94, ChalkBucket .82, DisplayCase .75, SampleTray .72, PegboardGear .68, Gloves .68, Scoop .65, Scale .60 (KickPlate/MenuBoard slot-sized, PegHook view differs).
- Shelves: mixed Mo jars (2 sizes, some turned) + held tubs + GYM ARC boxes, one gap, kit price tags on a modelled rail per shelf. Bottom shelf = boxes (counter hides it).
- Fridge: modelled COLD DRINKS sign + mixed drinks. Back wall: chalk menu board (image 84259245333891, prices from Config.PumpShop; `detail/make_menu.py`).
- Counter: GYM ARC logo plate, diamond kick plate, glass case with mini jars (X -4.85, clear of the owner's SignIn clipboard), sample cups + scoop, tip jar, scale, shakers.
- Gear: pegboard (bands, gloves, LiftBelt) on two GYM ARC boxes at shop X -8.1/-6.62, Y -1.1 (x>26.5 world is a window opening: nothing there). Kettlebells on the floor. Plates: pegboard with 25/10/35/5 rails.
- Dex name tag (baked NameTag on Workspace.NPCs.Coach Dex.Head) disabled: it sat on the shelf jars; the big COACH DEX sign names him. Santa hat on in Play.
- Shots: `shots/detail_before_owner.png`, `detail_after_owner_edit.jpg`, `detail_play_close/15/30.jpg`, `detail_gear_wall.jpg`.
- Don't: put the "grey blocks behind Dex" on the list again: that is Dex's Edit-mode body (red shirt in Play). Don't re-run place_dexdetail.luau whole: the gear wall / case moves above were fixed in Studio after it.
