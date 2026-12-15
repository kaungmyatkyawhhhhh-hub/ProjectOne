---
name: roblox-custom-textures
description: Use when a Roblox game's ground, floor, road, pavement, wall or other surface looks flat, blurry, plastic or "obviously a game": study the real surface first, then make our OWN tileable 1024 px colour + normal + roughness maps in Python (procedural, seeded, CC0 photo bases only), upload them, apply them as MaterialVariants that keep each part's colour, and check them at the player camera on phone. The method from City Legends' roads/kerbs/pavements (Nov 2026) and GYM ARC's starter gym ground (Dec 2026). Use it even when the user only says "make our own texture", "the floor looks cheap", "textures are blurry" or "the road doesn't look real".
---

# Our own surface textures (MaterialVariants)

Owner's words: City Legends, 27 Nov 2026: "the textures need to be ultra high quality like the asphalt texture rn"; GYM ARC, 6 Dec 2026: "for starter gym's ground, we should make our own texture like how we did for city legend's roads, concrete, pavements".

Worked examples (read before starting):
- City Legends: vault `City Legends/2026-11-27 Sharp textures - kerbs, pavement, road lines.md`, `City Legends/2026-11-27 Roads - realistic surfaces by road type.md`, `City Legends/2026-11-16 Research - Yangon materials and textures library.md`; tools `Games/CityLegends/tools/road_surface/road_textures.py`, `Games/CityLegends/tools/road_paint/worn_paint.py`.
- GYM ARC: `GYM ARC/2026-12-06 GYM ARC - Starter gym ground study.md`; tools `GYM ARC/Art/Ground/ground_textures.py` (6 sets, numpy + PIL), `GYM ARC/Art/Ground/GroundApply.luau` (apply + undo), `GYM ARC/Art/Ground/ids.json`.

## 1. Study first (owner rule: always study before doing)
- List every surface in the area: the part names, sizes, current material and colour, and whether a MaterialService override already exists for that material.
- For each, study the real thing with sources (product sheets, photos, the owner's clips): size of units (tiles, blocks, boards), joints, grain/fleck/stones, wear patterns, finish (matte / satin / glossy). Note what the best Roblox games in the genre do at the game camera.
- Work out px per stud from the camera: phone 844x390, FOV 70, camera ~10-15 studs away ≈ 25-40 screen px per stud on the ground near the player, ~90 when zoomed in. Big floors ~64 px/stud; small close-up parts (kerbs, platform wood) 128-170 px/stud. A 1024 px map over S studs = 1024/S px per stud.
- Write `<Game>/<date> <Game> - <area> ground study.md`: the surface table, the real things, the target look per surface (one clear idea per surface), the set table (variant | base material | studs per tile | px per stud | look).

## 2. Make the maps (Python, procedural, seeded)
- 1024 px, tileable (wrap-around FFT gaussian blur for noise so edges match), seeded so it rebuilds identically. Three maps per set: colour, normal (from a height map), roughness. No 2048 maps (phones).
- Bases: procedural, or CC0 photos only (Poly Haven); check the licence. Never AI image generators for these.
- Colour maps are near-neutral; the Part colour sets the shade (apply sets Part.Color = old colour / map mean, so brightness stays the same).
- **Sharp, not noisy:** hard-edged small detail (chips, stones, joints, 1-3 px), never big soft blobs (they read as smudges up close; City Legends' first worn paint failed this way).
- **No visible repeat:** low-contrast large variation (wear blotches 3-8 studs), and NO unique features inside the tile (a single crack or stain repeats as a pattern: City Legends' asphalt crack every 9 studs).
- Match the game's art style: a stylised game (GYM ARC) gets clean, calm, readable detail; a realistic city (City Legends) gets real tones (measure real colours from the owner's clips).
- Make a preview sheet (1:1 crop + 2x2 tiles) and look at it before uploading; check the 2x2 for seams and repeats.

## 3. Upload and apply
- Upload the images under the game's owner group (check the creator first). A fresh image can show flat grey for a while ("Asset content representation is being generated"): wait and recheck; to refresh a variant, clone it, destroy the old one, parent the clone.
- One MaterialVariant per set in MaterialService (name prefix per game, e.g. `GA_`, `Ygn`), StudsPerTile from the study, BaseMaterial unchanged (so footstep sounds and physics stay the same).
- Apply by script to the listed parts only (MaterialVariant name + colour fix), store `OldVariant` / `OldColor` attributes on each part for undo, keep the apply script in the vault. Reuse a few variants; never one per part.
- Don't touch seasonal meshes, equipment, or other areas unless asked; never car models.

## 4. Check (before reporting)
- Screenshots at the player camera at phone size (844x390): close up and at normal distance, before/after, same spot and lighting. Check: no blur, no repeat, no z-fighting (seam strips above the floor by ≥0.015 or merged), the area keeps its brightness, it fits the game's style.
- Judge under the game's real runtime lighting (per-zone exposure scripts can change it).
- Log in the Decisions note: each surface, variant, image ids, studs per tile, screenshots, what's not verified.

## Lessons
- (27 Nov 2026, City Legends) Kerbs and pavements on built-in materials with a 1024 px map over 22 studs looked blurry next to a car: raise px per stud on close-up parts (6 studs per tile = 170 px/stud).
- (27 Nov 2026, City Legends) A unique crack inside a 9-stud asphalt tile repeated as rows of cracks: no unique features in a repeating tile.
- (6 Dec 2026, GYM ARC) Built-in Rubber reads as a flat plastic smear; a gym floor needs tile seams + per-tile tone + soft wear (and only faint fleck, see 7 Dec) to read as rubber tiles.
- (6 Dec 2026, GYM ARC) Fresh images: ids that went through moderation "Reviewing" returned HTTP 502 to Studio, and Studio kept that failure for the id for the whole session (re-setting the id, cloning the variant and re-assigning the part's MaterialVariant did not help), even after the API said Approved and assetdelivery served it. Ids approved at once loaded after ~4 min. So: upload, wait 4-5 min BEFORE assigning, check the log for `HTTP 502` / "Unable to generate"; if an id 502s, upload the file again as a new id. Never hold a shared Studio lock while waiting: save, release, come back.
- (6 Dec 2026, GYM ARC) While a colour map is missing, the part shows its raised colour (old colour / map mean, e.g. 3x brighter): a black floor turns flat beige. Apply the colour change in the same step as a variant whose maps already load, and check the screenshot, not GetAssetFetchStatus (it said Success while the variant still rendered empty, and Failure while one rendered fine).
- (6 Dec 2026, GYM ARC) First gym floor: 15% fleck with chips up to 0.98 tone at 64 px/stud read as loud granite and pixel-y up close. Stylised games: fleck contrast ~2x the base (not 4x), few white chips, and 128 px/stud (8 studs a tile) on the floor.
- (7 Dec 2026, GYM ARC, owner) "the starter gym ground rn looks more like white dust scattered across the floor and the grass blends in with the scattered white dust floor". Cause: high-contrast fleck (grey + white chips, 15%) on a dark floor reads as dust or dirt at the normal camera, and a green crumb mat with the same speckle merged with it. Rule: judge fleck / speckle at the NORMAL camera distance (phone, ~15 studs; squint test), not only close up. A floor reads as a floor through its STRUCTURE (tile seams on a ~1 m / 4-stud grid, per-tile tone, soft wear); then the owner's fix: "the white dust should be darker": keep the fleck amount (~13-15%) but make it dark grey, only a little lighter than the base (0.30-0.38 on a 0.22 rubber), no white chips. Mats / turf next to it get their own texture, colour and value, never the floor's speckle.
- (7 Dec 2026, GYM ARC, owner) The owner sent a picture: "this floor would be nice for starter gym" (`GYM ARC/Art/Ground/refs/2026-12-07 owner floor reference.webp`: big charcoal tiles, per-tile mottled tone, thin crisp seams, no fleck, satin). Rule: when the owner gives a reference image, MATCH IT and drop your own study's direction (fleck, etc.). Read off it: tile size against a known object, base value, per-tile variation, seam width, finish (roughness), wear. Compare at the player camera side by side with the reference (reference | before | after).
- (7 Dec 2026, GYM ARC) Per-tile tone in a texture repeats as a checker: put many tiles in one map (8 x 8 tiles over 32 studs = 64 tones) when the surface has no fine detail that needs high px per stud.

- (7 Dec 2026, GYM ARC, every-gym material pass) Re-uploading the SAME file after an HTTP 502 returns the SAME broken id (upload dedupes by content). Change one pixel (`*_v2.png`) to get a new id.
- (7 Dec 2026, GYM ARC) Painted metal (door frames, machine frames): my orange-peel normal + scuff lines at 256 px/stud read as hammered metal with white tick marks. Real enamel is smooth: use NO normal map and a flat low roughness map (reuse a proven gloss map, e.g. GA_Lacquer's), metalness 0, and no colour map (the part keeps its colour). Gloss on near-black paint only shows at grazing angles (Fresnel sky sheen on the edge faces): judge it from an oblique player view, not face-on.
- (7 Dec 2026, GYM ARC) Bare / brushed metal: metalness 1 + grain along U in normal and roughness (2 studs a tile) reads as brushed steel on posts and rails; gold-coloured parts turn saturated brass, check they don't read as yellow paint.
- (7 Dec 2026, GYM ARC) Upholstery vinyl: cells ~12 px with normal strength 1.6 and dark valleys read as coarse tar paper on a bench. Fine grain (cells ~6-8 px at 512 px/stud), normal ~0.45, light valleys, roughness ~0.4 for a satin sheen.
- (7 Dec 2026, GYM ARC) Replacing Part.Reflectance gloss: Reflectance shows as black-white-black stripes on boxes. Put such parts back on Metal with a PBR MaterialVariant and Reflectance 0 (keep old values in attributes for undo); never on floors (footstep sounds).

- (15 Dec 2026, GYM ARC, owner "some of our textures are blurry") The walkway concrete (soft blotches only, 64 px/stud) read as a brown smear up close. Fix: 1024 px at 8 studs (128 px/stud), crisp 1-2 px round aggregate (~1% cover, ±0.05 tone), fine grain (sigma 0.8, ±0.03), broad mottling ≤3% (more repeats as blobs in the 2x2), and a 3 px saw-cut joint on the tile edge for structure. Audit blur with AssetService:CreateEditableImageAsync(Content.fromUri(id)).Size (map px) / StudsPerTile = px per stud; it fails ("no permission") on images another creator uploaded. Warm-up: put the new variant on one small test part and screenshot it until the maps show, THEN assign the real parts (the first assign showed flat beige).
- (15 Dec 2026, GYM ARC, owner: bars looked like "flat glowing white tubes", wanted "silvers gym chrome bars") Roblox metal (metalness 1, Metal base) INDOORS mirrors the hazy sky, so it renders flat cream-white at any tint (even #4E545E) and EnvironmentSpecularScale didn't fix it. What reads as chrome: a SurfaceAppearance with NO metalness map (dielectric), roughness ~0.2, and a colour map with BAKED reflection bands (dark floor reflection, mid band, one hot streak) running along a lathe's UVs, neutral-cool tint (#B8C3D4). For world-tiled MaterialVariants (no usable UVs), drop to metalness ~0.35 and a dark colour (#464B53) = satin steel. A SurfaceAppearance added by script to an existing MeshPart may not render at all (rack mesh): check the screenshot. Example: `GYM ARC/Art/Bars/chrome/`.
- (15 Dec 2026, GYM ARC arm table) **Tiled SurfaceAppearance maps on small props failed in Studio captures.**
  - The fine 1024 px/stud grain drew at a low mip as camo blotches.
  - Every new SurfaceAppearance combination makes Studio upload a TexturePack, and that hit HTTP 429 (rate limit).
  - `SurfaceAppearance.Color` tint did not show.
  - For props: bake one colour + AO atlas per prop group in Blender and share one SurfaceAppearance (few texture packs). Keep tiled maps for big surfaces, via MaterialVariant.
