---
name: "roblox-3d-model-from-sheet"
description: "Use when making a 3D model (shark, fish, creature, prop) for a Roblox game in the owner's Blender: ChatGPT turnaround, exploded-view and face detail (eye + mouth cutaway) sheets first, then trace, check face landmarks and look, then export."
---

# Roblox 3D model from a design sheet

**OWNER RULE (27 Nov): use this skill for LITERALLY ANYTHING 3D, not only creatures.** Props, decor, stalls, trees, statue armour and details: every build is a low-triangle Blender mesh imported as MeshParts, never an assembly of Roblox Parts/Wedges/Cylinders built in code (owner: "if the model is built in blender greatly with low triangles, it lags less than builds with parts and look better"). Code-built spikes on the GYM ARC Frost Titan were rejected as ugly. Existing Part builds get converted.


**OWNER CORRECTION (16 Dec 2026, GYM ARC shop + agency): a feature build is a storefront set into the room's edge, not a box on the floor.** A 32x50 island (portal frames with neon posts, two names on one stall, a blank back wall facing the machines, empty floor with benches) got "no creativity ... take up so much area and ruins player experience". What passed (v4158, `GYM ARC/Art/CoachDexShop/alcoves/build_alcoves.py`): two 9-deep alcoves on the window line under a soffit, each with its own story props (supplement bar: floating oak shelves with warm strips, a backlit glass fridge, a dark stone bar with a blender and shaker, a chalkboard menu; coach wall: slim gold-edged gallery, frosted locked frames, an oak and carbon desk with a lamp and a clipboard, a chair), one sign each, warm downlight pools and no neon frames. Move the gameplay hooks (prompt parts, NPC spot config), never rebuild them, and path-check from spawn.
Then (same day) the alcoves were "messy and not spacious ... people want a breathable space": no side walls and no soffit box. Use low back panels against the glass with a gap between them, fixtures pushed back to the window, one slim sign plate each, and few props (3 tubs per shelf, one row of 5 portraits). What passed is v4162, `alcoves/build_storefronts_v2.py`.
**Avatar BODIES (GYM ARC, owner 14 Dec 2026): start from the exact default R15 Blocky and grow by smooth fields.** Read the real Blocky sizes from Studio (`Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), R15)`, read and destroy, don't parent). Each part = that box on a grid (`create_cube` + `subdivide_edges` cuts 3-6), SMOOTH-shaded (crisp only at joint-end rims; owner: faceted bodies "look low poly", the low-poly rule is props only); muscles = wide overlapping Gaussian displacement fields along the box normal x growth g (g = 0 must be the plain Blocky), joint ends held flat. Rejected the same day: an organic loft (lost the Blocky identity) and convex muscle hulls stuck on the boxes (the Silver's Gym "grows in blobs" flaw). A voxel union + decimate of hulls gives noisy facets. Small anatomy (every small muscle, grooves, fibre striations; owner wants Silver's Gym / Codex-level detail) goes in a NORMAL MAP baked from a dense copy (cage extrusion must exceed the detail height, 0.16, or the bake leaves flat blotches). Examples: `GYM ARC/Art/BodyMid/build_body_morph.py` (4,228 tris), `build_body_detail.py` (bake).

**Avatar bodies, update (owner 14 Dec 2026, later).**
- **Displacement on a box cannot make the big stages.**
  - The 25-spurt ladder built that way turned into flat stacked slabs from GS11 on.
  - Silver's Gym looks better with far fewer tris because every muscle is its OWN rounded volume overlapping its neighbours. That gives deep creases with undercuts, and a heightfield can never make an undercut.
- **Build each muscle as a separate volume.**
  - Union them by voxel remesh, then decimate.
  - The owner allows 10-15k tris per body; the old live mesh was 122k.
- **ALWAYS make the EXPLODED-VIEW sheet (step 1a) for bodies too, before modelling.** Skipping it and guessing muscle shapes gave legs like stacked donuts.
- **Split the body exactly into the game's muscle stats.** Players train muscles unevenly, so each one must grow on its own value.
  - GYM ARC has 18 muscles: UpperChest, MidChest, FrontDelts, SideDelts, RearDelts, Lats, Traps, Rhomboids, LowerBack, Biceps, Triceps, Forearms, Quads, Hamstrings, Glutes, Calves, Abs, Obliques.
  - They sit on a neutral core body.
- **Efficiency (owner):** one generator script for all stages beats forked sessions. A fork re-reads the whole long conversation.

**Avatar bodies, final stage (owner 14 Dec 2026: v7 big rounded masses = "super trash for final stage").** What fixed it (v8, `GYM ARC/Art/BodyMid/sdf/build_paintover_v8.py`):
- **ChatGPT paints over OUR render first** (attach our render + the benchmark: "paintover of OUR body, same T-pose, same Blocky head/hands/feet/briefs"). Measure the paintover's half-width per height row and build to those numbers; compare with `compare_paintover.py` (paintover | ours, front and back) each round.
- **Masses must OVERLAP, not sit side by side**: ~44 superellipsoid eggs per side (p 2.3, crisp smooth-min k 0.04-0.08, rotation per egg), soft cores (k 0.15-0.3) underneath. Side-by-side boxes with equal grooves read as quilted pillows.
- **Top-heavy**: traps + delts + arms one continuous wing ~3 studs tall, pecs that overhang the abs, waist about +-1.4, legs a step smaller than the upper body.
- **Warm saturated skin** (linear 0.62, 0.19, 0.06) and **shadows from SDF ambient occlusion** (march the field along the normal at 0.08/0.18/0.32/0.5 studs; occluded where field < 0.78 x step). Painted crease LINES read as stitching; mass-distance creases alone shade only ~5% of the surface, the paintover needs ~25%.
- **Exploded sheet for the body too (owner: "use the exploded diagram reference method")**: ask ChatGPT to explode the paintover into labelled muscles (back + front). It showed the true shapes: lat = triangle (wide under the armpit, point at the waist), lower trap = triangle pointing down, upper trap = wedge, hamstrings = crescents, calves = hearts. Round eggs for every back muscle read as a bubble cluster (owner: "the back look different"). Back muscles are long and FLAT (thin depth, p 2.5-2.6, hug the ribcage) and use a taper `tp=(axis, driver, t)`; keep |t| <= 0.5 or the tips poke spikes, and no taper on the upper trap (makes a flat shelf).
- **Judge from side and 3/4 angles too, not only straight front/back** (owner: "the back looks flat from this angle"). Flat back muscles on a plain ribcage = a flat wall from above-behind. Add a soft back-thickness core (UpperBackDome, back as deep as the chest) and sit the back muscles on it with real depth (y half 0.4-0.6). Render views `VIEWS = (('back34', 145, 35), ('side', 90, 0))` in `blender_render_views.py`.
- **Same for limbs (owner: "same for the legs")**: a big soft limb core swallows the heads (quads stood only 0.13 proud = a smooth sack from 3/4). Keep the core small (thigh core ~70% of the limb) and let every head stand 0.3+ studs proud; keep the front width by moving heads outward, not by growing the core.
- **Growth ladder from the final body (v9, `sdf/build_stages_v9.py`)**: map every final-stage egg onto a skeleton that lerps from the exact Blocky (t = gs/25; the giant frame scaled so its head = the Blocky head) with a region warp (trunk / legs / arms), keep the Blocky boxes as the core, and grow each egg by g_i = g(gs) x the muscle stat. Inflating an egg from its own centre = pills popping out of the boxes (the Silver's Gym blob flaw): sink the centre toward the bone axis and grow it from a broad low dome (size 0.6 -> 1, offset (1-g)^2, big smooth-min while small).
- **R15 split of an SDF body (v10, `sdf/build_stages_r15.py` + `blender_r15_bake.py`)**: cut the FIELD, not the mesh: each piece = max(field, half-space) -> marching cubes gives closed flat caps; overlap neighbours ~0.06 stud so no seam opens. Mesh the arm as its own field in T-pose (so it never fuses into the lats), paint it, then turn it down about the shoulder (Blocky straight, giants ~14 deg out), put its top on the torso's own shoulder line (not the T-pose delt top: that left the delts floating at head height) and slide it out until it clears the body; mirror for the other side. One bake per stage on the joined pieces, split back by a face attribute, KitRef markers, one glb per stage (build +x = Left). Do NOT turn the scene 180 deg yourself: Studio's glb import already turns it 180 deg about Y (our own turn put every part backwards inside its frame); check one import first (part CFrame rotation must be identity, KitRefX on +X). Open Cloud Model uploads insert (insert_asset) as packages: clone the MeshParts out into a fresh rig and destroy the import. A ModuleScript that requires script.Parent.X can't be required as a bare :Clone() (no parent): parent the clone next to X first. Name-prefix region tests bite: `BicepsFemoris` matched 'Biceps' and was warped as an arm until LEG was tested first.
- **Open Cloud uploads only read approved folders** (Assistant Settings -> MCP Permissions). Never copy files elsewhere to dodge it; ask the owner to approve the output folder.
- Bake: Cycles selected-to-active DIFFUSE colour + NORMAL to 2048 maps on a 22k decimated smart-UV copy; it looks the same as the 635k high-res.


**Import with Studio's 3D Importer, not the Open Cloud Model upload (27 Nov, GYM ARC Frost Titan armour).** An FBX uploaded through Open Cloud (`/assets/v1/assets`, assetType Model) gave Mesh assets that drew in Edit but failed in Play ("Asset type does not match requested type"), so every piece showed as a box in game. Re-importing the same FBX with the 3D Importer (open it with `open_plugin` MeshImporter, then pick the file in the dialog; creator = the game's group) fixed it. To swap meshes onto pieces already fitted, use `part:ApplyMesh(imported)` and restore `Size` (MeshId can't be written by script). Always check the model in **Play**, not only Edit.

**No PBR SurfaceAppearance on faceted toon props (29 Nov, GYM ARC held items).** We gave the 14 held items box-projected UVs (`Art/HeldItems/build_helditems_uv.py`, 1 UV = 1 stud; per-item glbs via Open Cloud DID load in Play) and tiled metal/gold/plastic PBR maps tinted with `SurfaceAppearance.Color`. In Edit it looked richer; in **Play** side by side with the originals it lost: glossy/metal facets each reflect one patch of the warm city, so faceted low-poly turns into a blotchy brown checker (with or without a normal map, and with fine maps), while matte SmoothPlastic flat colour bands read clean and on-style. Reverted. For this style keep flat colour + SmoothPlastic and get "richness" from geometry (trims, bevel bands), glow and VFX. Only try SurfaceAppearance on smooth-shaded meshes, and always judge it in Play next to the old version.

**OWNER CORRECTION (7 Dec 2026, GYM ARC North Star stand v6: "too low poly", "3d vfx look low poly", "old-roblox style and not modern").** Showpieces and their 3D VFX are high-detail: swirl ribbons 64+ segments with a curved, tapered section, a smooth 128-segment ring, bevelled stars and shards, white-core -> colour -> transparent gradients; let ParticleEmitters (a big FacingCamera disc), Trails on arm tips and Beam bolts carry the wispy part instead of more mesh. What worked: (1) one exploded sheet of all stand + VFX pieces on magenta, IoU per piece in `gate/` (swirl gated as mesh + particle disc); (2) budget: flat-backed ribbons and a particle halo instead of a second mesh layer took a swirl from 13.5k to ~3k tris (stand total 17k, VFX 14k, LOD past 60 studs); (3) export every piece at the glb origin with one shared rotation and map them in Roblox with a FRAME (up = base thin axis, front = bezel -> neon tube) so `at * CFrame.new(rel.Position*s) * rel.Rotation` places any piece at any scale; (4) Blender gotcha: glTF-imported objects use quaternion rotation, set `rotation_mode = "XYZ"` before writing euler or the rotation is ignored. Modern look = dark glass + ONE neon colour + thin neon tubes (0.15-0.2 studs) + full-bleed art; no thick coloured trims. Example: `GYM ARC/Art/NorthStarStand/v6/`.

**OWNER CORRECTION (7 Dec 2026, GYM ARC LIFT FX sets: "did u even use the skill"): loading the skill is not using it.** The 30 LIFT FX set meshes were built from ONE overview sheet with shapes and sizes I invented in code (procedural rings/spikes/emblems), no exploded sheet per set, no build spec, no silhouette or render-vs-sheet gate, and the script header even claimed a Gemini spec that did not exist. Rule: before the first mesh, every piece has (1) its own sheet panel (exploded view per set, Gemini first), (2) a `build_spec.json` written from that sheet, (3) a traced silhouette the build reads; after the build, (4) a "SHEET | RENDER" side-by-side per piece with the gates of step 4 passed and saved in `gate/`. Never write a header or a report that names a file or step that does not exist. VFX meshes are not exempt.

**OWNER CORRECTION (14 Dec 2026, Fix a Bot wire kit: "for modeling, always use the skill ... redo ur wire model with the skill"): small parts are NOT exempt.** I modelled a plug and panel jack straight in Blender code (nice-looking, but invented shapes), with no sheet, trace or gate. EVERY model goes through the pipeline, however small or "quick". What the redo did (`Roblox Playbook/Fix a Bot - Art/WireKit/`, gate 0.92-0.96):
- **Sheet:** exploded sheet with the PLUG parts in strict orthographic side view, stacked on their axis, and the jack's assembled TOP VIEW; attach an earlier sheet of the same game as the style reference. When Gemini's daily image limit is hit, use ChatGPT at once (same prompt).
- **Trace = the lathe:** `trace.py` stores every part's outline row by row; the build turns the rows into lathe rings (half-width / mean of flats and corners for an N-gon, then RDP 1.5 px). The drawing shows each flat end as a thin ellipse: trim those rows and extend the end ring half the trimmed height (that is the true end).
- **Gate per part** (`gate_v2.py`): open the sheet mask 7x7 to drop the dashed alignment lines, keep see-through holes for rings, allow only a +-14 px position shift (never scale), and test colour regions by HUE (an RGB threshold misses the sheet's shaded and highlighted colour).
- **Sizes come from the drawing, not from code you used before.** My first collar size was "measured" off the red pixels; the outline and shine ate some of them. Check the region IoU, then move the value until it passes.
- Report real sizes (no 1.1 import scale), and give the in-game code the build report's centres (`build_report_v2.json`).

**OWNER CORRECTION (14 Dec, GYM ARC skate park: "the skatepark colors are different"): a new build that extends or joins an existing area copies THAT area's palette, not the general style palette.** Before colouring the kit, sample the neighbour's materials (BasePart colours, and the vertex colours of merged Remodel meshes via `AssetService:CreateEditableMeshAsync` + `GetFaceColors`) and use them. Thin graphite cylinders can look navy at night (sky reflection), so read the real colour from the mesh, not from a screenshot. To cut a piece out of a merged mesh: read it with EditableMesh, drop the faces, rebuild in Blender with a CORNER byte colour attribute, and export ONLY that object (`use_selection`, `export_vertex_color`). Blender's default Cube rides along otherwise. On import the glb came back yawed 180° (x and z negated): `ApplyMesh` the new MeshPart onto the old one, set Size to the new bbox, then CFrame = old * offset * `Angles(0, pi, 0)`. Check one known vertex lands on its old world spot (0.000 miss). Studio's `AssetService:CreateAssetAsync` for meshes is not available yet (14 Dec), so use Open Cloud.

**OWNER CORRECTION (14 Dec 2026, Fix a Bot): "only the robot base looks good rn, the parts of it dont look good, for example the battery pack, the wheels and more".** An art pass on a model covers EVERY part the player looks at (wheels, battery, hatch, tray, lights), not only the new props or the main body. Before an art pass, list the model's parts from Studio and screenshot them up close; anything that is a plain block or a placeholder goes on the sheet. What worked (`Fix a Bot - Art/ShopKit/build_botparts.py`):
- One exploded sheet of the service parts (attach a screenshot of the model as the style ref) + a numeric spec with the REAL part sizes from Studio.
- Swapping onto parts that scripts already move, clone, fade and tint: make each part ONE MeshPart with a flat-colour PALETTE texture (UV every face to its colour cell, `interpolation = Closest`), then `part:ApplyMesh(new)`, `part.TextureID = new.TextureID`, restore Size + CFrame. No script changes. Apply to every copy by matching the OLD MeshId, but skip backup folders. Textured parts ignore `.Color`, so a broken-part tint needs a Highlight.
- Fit the part to the game, not the sheet, where the game decides (posts on the face the job clips onto, a handle folded so the part keeps its size, hinges where it really swings); write each such change in the script header.
- Silhouette IoU only makes sense where the part keeps the sheet's proportions (wheel 0.90). For parts the game forces into another shape, judge side by side in Studio instead.
- `screen_capture` can return a stale frame right after ApplyMesh; take a second angle before judging.

**OWNER RULE (28 Nov): LOW-POLY STYLE for props and decor.** "trying to make non low poly style model is making the model look ugly". Build in the faceted paper-craft low-poly look (reference: a candy cane with 8 sides, big flat triangle facets and whole diagonal stripe bands): 6-8 sided tubes, rings spaced about one diameter apart (2 ring segments per colour band), alternate rings staggered half a step so the faces are triangles, every face flat shaded, each colour region a whole run of facets (never a fine twist or many thin stripes), small seeded vertex jitter (about 6% of radius) so facets catch the light differently. No smooth or high-segment detail (rope twists, 16+ sides, dense clumps). It also cuts triangles (giant cane 1,880 -> 392). Example: `lowpoly_example_cane.png`, script `GYM ARC/Art/GiantCane/build_cane_lowpoly.py`. Silhouette gates still apply; the stripe/facet pattern follows this rule, not the sheet's fine detail.

**OWNER RULE (7 Dec 2026, GYM ARC): SKINS and rare wearables are NOT low-poly.** "for skins we shouldnt do low poly. theyre designed to be rare and only a few people in the server will wear it because its rare". The low-poly rule above is for props, decor and world pieces (many copies, always on screen). Rare skins, their body FX, and rare wearable showpieces (mantles, limited attachments) get HIGH detail: smooth-shaded or finely bevelled shapes, more segments, real materials and glow, and up to ~10-20k triangles per piece, because only a few players wear them at once. Still cap the per-player cost (LOD: simpler mesh beyond ~60 studs) and check it in Play on phone.

**OWNER RULE (7 Dec 2026, GYM ARC North Star stand): low-poly is ONLY for things that repeat a lot.** "low poly is suppose to only be for the things that repeat alot, not for these high quality ones. and also the 3d vfx look low poly and not high quality too". Showpieces (selling stands, limited displays, statues) and their 3D VFX meshes are high-detail: smooth-shaded ribbons with 64+ segments, real thickness, tapered tips, soft emissive gradients (white-hot core to colour to transparent edge), bevelled stars, plus ParticleEmitters, Beams and Trails for the glow. A flat-shaded one-colour VFX mesh reads as paper. Grouped floating pieces bob on ONE shared slow clock (about 4-5 s period), never each on its own.

**OWNER CORRECTION (6 Dec 2026, GYM ARC Santa hat): wearables are NOT low-poly.** The low-poly rule above is for world props and decor only. The low-poly Santa hat got "dont make santa hat lowpoly". For anything a player WEARS (hats, accessories, cosmetics): ask the sheet for a smooth premium UGC look (velvet/fur, soft folds, puffy lobes), build smooth-shaded tubes/lathes (36-72 sides) with displacement for folds and tufts, ONE skinned mesh, and bake one colour map (velvet tone + fur grain + AO) at 2048 then Lanczos to 1024, plus a normal map; SurfaceAppearance in game. Budget about 6-8k tris. Wearables that hang (a hat tip, a tail, a scarf) get a bone chain in Blender so a client spring can make them wiggle on walk / jump (owner idea, same day). Gotchas: a droop pressed into the crown side self-intersects and bakes dark scribbles (move it out; check with a BVH overlap test); glb skin bones import fine via Open Cloud Model upload; the character's Animator clears Bone.Transform every frame, so set it every RenderStepped and judge the motion by video, not by reading Transform in Heartbeat. Example: `GYM ARC/Art/SantaHat/build_santahat_smooth.py` + `HatWiggleClient.lua`.

**FOUNDER CORRECTION (10 Dec 2026, GYM ARC Fairy Lights aura): aura CHARMS and VFX meshes are PROPS, not wearables.** A smooth 5.2k-tri bulb charm was sent back: many charms × many players = lag, and charms follow the low-poly rule. Charms: faceted, 6-8 sides, staggered rings, flat shaded, **≤ 300 tris each** (the bulb: 270, IoU 0.912; `GYM ARC/Art/FairyLights/build_bulbs.py`). Worn items stay smooth but keep a lean budget (the Blizzard Board back item: 10k → 2.5k tris, same look). **Before EVERY upload run `GYM ARC/Art/NorthStarDragon/check_backfaces.py -- <file.glb>` and fix until `FLAGGED {}`** (inside-out / open shells drew one-sided in game). Close lathe tips with an apex vertex, never a tiny open ring. Also: the glTF import turns a model 180° about Y (its "behind" comes in as -Z), so turn the attachment back (`CFrame.Angles(0, math.pi, 0)`) and check part offsets against Blender.

**LESSON (15 Dec 2026, GYM ARC arm table r9, accepted by owner): when blind scores plateau, change the method, not the knobs.** r1-r8 tweaks sat at 4.5-5.5. r9: ask ChatGPT (temporary chat) for a BUILD RECIPE from a real-equipment reference (WAF table ratios, per-part shape, bevel, hex, roughness, wear), and a paintover in a normal chat (temporary chats can't make images). Build to the ratios, then bake colour+AO, NORMAL, ROUGHNESS and METAL (EMIT pass) atlases per group and use ONE prototype SurfaceAppearance per group. Gotcha: the recipe's hex palette (#30-#41) rendered light beige under warm indoor lamps; the colour atlas needed x0.5 (silver parts too, or mount plates flare white) to match the paintover. Fresh image ids also draw flat grey for ~1 min: wait before judging. Example: `GYM ARC/Art/ArmTable/build_armtable.py` (r9), `ArmHallBuild.luau`.

**OWNER CORRECTION (8 Dec 2026, GYM ARC North Star serpent dragon): thin, shapeless or limbed = not cool.** Owner on v3: "serpent body is too thin and looks like skinny bone ... no shape ... a stick with a head of an old dragon". On v4: "dont put legs and hands on the dragon. he still dont look cool or tough". What the passing version (v5) does:
- **Body.** LOFT the body from the sheet's measured per-column profiles: side top/bottom with a robust poly fit (spikes rejected) or the raw median-smoothed belly line for a keel, plus the top-view half-width. Never use a uniform tube with a hand-set diameter. A creature body swells at the chest and tapers to a fin tip.
- **Cool and tough** is in the prompt and in the build:
  - heavy brow ledge, narrow slanted glowing eyes, an open jaw with upper and lower fangs, cheek spikes;
  - tall blade spikes with two facets a flank plus a white leading edge;
  - a darker red on the lower half of the colour bands for weight;
  - no limbs unless asked, no whiskers or beard (they read "old").
- **Check the sheet's views against each other before building.** Gemini's v4 top view put the legs 100-160 px away from its side view, and drew the crest as a disc in all three views (a ball, which read as a beach ball). No model can pass both gates then. Ask Gemini in the prompt to "keep side and top views consistent (same spike positions, same widths)"; v5 then passed both (0.919 / 0.902).
- **Width-only changes are free for the side gate.** Skull x-scale, mane blades tilted out so they have width from above, a thicker tail fin and a body width factor raised top IoU without touching the side.
- Scripts: `GYM ARC/Art/NorthStarDragon/profile_v5.py`, `build_dragon_v5.py`, `fit_head_parts_v5.py`.

**OWNER CORRECTION (6 Dec 2026, GYM ARC bumper plates): real objects have MOULDED detail; a flat shape with painted rings and lettering reads as a placeholder.** "im pretty sure that 5-45 lb plate is not just a flat plate and it have some designs and details in the model". Before modelling any manufactured object, list what is MOULDED / CAST / STAMPED on the real thing (lips, steps, bosses, grooves, raised or debossed lettering, inserts) with sizes as a share of the main dimension, and model each as geometry. Paint only colour. How it was done (`GYM ARC/Art/Plates/plate_mesh_v2.py`, `trace_ink.py`, `plate_gates_v2.py`, `iou_v2.py`):
- **Raised lettering that matches an existing print:** trace the print's ink alpha (cv2 contours with holes, approxPolyDP ~0.001 of the size, coarser on small items), extrude tops + walls (no bottoms, sunk below the surface so nothing is coplanar), and give the tops the same planar UVs as the face: the ink lands exactly on the letters. Walls take a see-through texel so the body colour shows (moulded rubber letters, inked tops).
- **Ask Gemini for the build spec, but measure its SHEET's section yourself:** its written spec called the plate centre "recessed" while its own section drew a raised hub boss. Profile thickness row by row from the white cut faces; the sheet wins. Compare the section only on the cut faces (the panel also shows the face colour and the bore behind the cut).
- One mesh per variant when the letters differ (each weight); pool parts by a shape key that includes the variant, or a pooled 45 turns into a 10.
- **(7 Dec) A set's higher tiers keep the approved shape AND get their own surface design.** Rebuilding the 100-240 LB plates in the approved 5-45 shape with plain solid colours got "they look like they have no design but i like how they are reflecting". "Same family" = same mesh language, letters and finish; each tier still carries the pattern the owner picked for it (fleck / swirl / speckle / camo refs). Keep what was praised, add the design, and show a line-up of the whole set before swapping. Patterns must be crisp ("blurry and not sharp"): full-res noise + narrow threshold, no wide fades; icons rendered 2x then shrunk.
- Build at the object's real aspect (not a unit cube that Roblox stretches), so smooth normals stay right.
- Budget ~3k tris: 32 sides at the hub, 48 at the rim (the silhouette), bridged on a flat annulus; letters on the face the game shows.

**Wearable import gotchas (7 Dec 2026, GYM ARC Blizzard Crown):**
- In a multi-piece Accessory template kept outside workspace, WeldConstraints don't hold when it's cloned: the pieces stay at the template's spot. Use `Weld` with `C0 = handle.CFrame:ToObjectSpace(part.CFrame)`.
- Blender +Y front imports as the handle's local +Z, so rotate the HatAttachment 180° about Y.
- Fit the height in Play on an R15 head: move the attachment y until the band sits on the forehead, not the eyebrows.
- An Open Cloud "Decal" upload id is not an image id. `InsertService:LoadAsset(decalId)` gives the Decal's Texture id; use that for ImageLabels.

**OWNER RULE (9 Nov): ALL models must be HIGH QUALITY.** No placeholder or "good enough" model ever ships; a model is done only when every gate in step 4 passes, it looks Fisch-level from the game camera, it moves smoothly, it works in Studio, and the owner approves it. The full checklist is in the game's home note (MEGA BITE: "RULE: ALL models must be HIGH QUALITY").

The owner's rules: no Creator Store models, no AI model generators (Meshy, Tripo, Hyper3D, Hunyuan). Claude is the artist. ChatGPT is fine for 2D design sheets. Read first: vault `Brain\00 BRAIN.md`, the game's art notes (for MEGA BITE: `Shark art research`, `Art style guide`), and `Roblox Playbook\Research notes\MEGA BITE\2026-11-09 Research - Blender modelling skills for Claude.md`.

Toolkit: roble3/cc-blender-skill (MIT) is unpacked in the vault at `Tools\cc-blender-skill`, with the same files at github.com/roble3/cc-blender-skill. Read `plugin/skills/reference-to-3d/SKILL.md`, `landmark-fit-repair`, `reference-look-calibration` and `multiview-fit-loop` before the first model of a session. Their scripts (template_analyzer.py, silhouette_validator.py, landmark_fit_report.py, look_fit_report.py, multiview_fit_report.py) need Python with opencv, numpy, scipy and Pillow. In a cloud session, stage them from the vault or clone the repo.

**Modelling tools (vault: `Roblox Playbook\Research notes\MEGA BITE\2026-11-09 Research - Modelling tools for Claude (round 2)`)** - geometry and measuring tools only, never AI model generators:
- `pip install bpy` = full Blender in the cloud workspace. Build, render and compare LOCALLY (seconds per loop); only send the finished script to the owner's Blender.
- `pip install mitsuba` (variant `llvm_ad_rgb`, CPU) = differentiable rendering: optimise vertex positions/colours so renders match the sheet views (silhouette + RGB loss, Laplacian/edge/normal regularisers; see PyTorch3D's fit_textured_mesh tutorial).
- `pip install libigl` = ARAP/biharmonic deformation: move named landmark vertices (eye, lip, jaw) to their targets and the head bends smoothly.
- `trimesh` for mesh checks; Blender's UV Project / projection painting to put the sheet's exact colour regions on the mesh.
- Optional: the official Blender Lab MCP (searches the Blender API docs). The community "MCP for Blender" has Hyper3D/Hunyuan/Tripo generators: NEVER use them.

## 1. Design first (never invent shapes in code)
- In Gemini (preferred since 29 Nov, see 1d; ChatGPT as the fallback) in the owner's Chrome, make ONE one-try prompt for a **full turnaround sheet**: 1536x1024, flat MAGENTA #FF00FF background, orthographic; TOP ROW the side view (nose right); BOTTOM LEFT the top view, same length and directly under it; BOTTOM RIGHT the front view. Include the style (e.g. Fisch-like low-poly, flat shading, 2-4 flat colours) and every feature with its colour.
- Then a second **head close-up sheet**: side and front of the head only, big, the same style, so the face can be measured accurately. The head is where players judge quality.
- Download it via fetch(blob) and an `<a download>` link into the owner's Downloads. Copy it into the vault with the Blender Python (Downloads is not a connected folder), then stage it.

## 1a. EVERY model gets an EXPLODED-VIEW sheet (props AND creatures; owner, 18 Nov 2026: "cover them")
This step is NOT optional and not only for hard-surface props: make the exploded sheet for sharks, fish and every creature too, in the same turn as the turnaround sheet (step 1), before any modelling.
- **Creatures split into their real parts**, each drawn separately and labelled: body/torso, head, upper jaw, lower jaw, teeth row, tongue and gums (open mouths), eyes, each fin (dorsal, pectoral L/R, pelvic, anal), tail/caudal fin, gills, horns/spikes/accessories. Pull them apart along the body axis (nose to tail) with dashed alignment lines.
- Parts that move (jaw, tail, fins) must be separate objects so they can be rigged and animated; the exploded sheet is what shows their true shape and hinge position.
- Mark each part's hinge/attach point on the sheet if it moves (a dot and a short label), and measure it in the landmarks JSON.
- Everything below (prompt, analysis, one Blender object per part, names, image routes) applies to creatures unchanged.

### Original method (from props)
From the "Exploded Diagram Method" (@oddblockstudios, 16 Nov watch study: a turkey-gun "GOBBLE RAIL" prop, Blender to in-game in ~20 min). A turnaround sheet hides parts behind each other. An exploded view shows **every part separately, at its true shape, pulled apart along its assembly axis, with a label**.
- **One-try ChatGPT prompt:**
  - "technical exploded-view diagram of <prop>, <style> (e.g. Roblox low-poly, flat colours, 2-4 colours per part)";
  - "every part separated along the barrel axis with thin dashed alignment lines, each part labelled with a short name, orthographic side view";
  - "flat MAGENTA #FF00FF background, no shadows, no perspective, 1536x1024".
- Make it **in addition to** the normal turnaround sheet (the turnaround gives the assembled proportions; the exploded view gives each part's shape).
- Analyse each labelled part on its own: key the magenta, take its silhouette, and use the label as the part name.
- **Build one Blender object per part, named after its label.** Model each from its own silhouette, then slide it back along the explosion axis to the turnaround's assembled position. The part names become the Roblox MeshPart names, ready for VFX attachments (muzzle, hopper) and for animating moving parts.
- **Image routes (owner, 16 Nov 2026: "using chatgpt and building a couple of exploded diagrams reference images for the 3d model and using openrouter"):** (1) ChatGPT in the owner's Chrome (works now); (2) OpenRouter with the OWNER's key: the owner sets `OPENROUTER_API_KEY` once with `setx` and tops up credit; Claude never types or sees the key, and the script caps calls per run (`Games/CityLegends/tools/exploded/openrouter_exploded.py`, job json with real reference photos). **Real places (City Legends 1:1):** always ATTACH the real photos and say "copied exactly from the attached photos"; the sheet gives the PARTS and their shapes, real sizes / colours / counts still come from the photos and research notes.

## 1c. FACE DETAIL sheets: EYE AREA + MOUTH CUTAWAY (owner, 18 Nov 2026)
Why: the exploded view fixed the PARTS, but the eye area and the front-view mouth, tongue and teeth stayed wrong (Livyatan T6). Turnaround and exploded sheets show OUTLINES only; they never show DEPTH: how deep the socket sits, how far the brow overhangs, what is inside an open mouth seen from the front. A cut-through SECTION does for depth what the exploded view does for parts. Make both sheets in the same ChatGPT chat right after step 1a, attaching the card and the turnaround, before any modelling.
- **EYE AREA sheet, one-try prompt:** "technical detail sheet of the EYE AREA of the creature in the attached images, copied exactly (same style and colours). Four panels, same scale, each labelled: SIDE (eye seen straight on, brow, socket, cheek), FRONT (face seen from the front, both eyes), HORIZONTAL SECTION cut through the eye centre seen from above (socket depth, lens dome, brow overhang), VERTICAL SECTION cut front-to-back through the eye (brow ledge profile, socket floor, cheek). Cut faces filled flat WHITE. Flat MAGENTA #FF00FF background, orthographic, no shadows, no perspective, 1536x1024."
- **MOUTH sheet, one-try prompt:** "technical detail sheet of the OPEN MOUTH of the creature in the attached images, copied exactly (same style, colours, tooth count). Four panels, same scale, each labelled: FRONT (looking straight into the open mouth: both tooth rows across the front, gums, tongue, roof, dark throat), SIDE CUTAWAY (the head cut in half down the middle: palate, tongue shape and position, tooth roots in the gums, throat depth, jaw thickness), LOWER JAW FROM ABOVE (tooth U-row, tongue outline), UPPER JAW FROM BELOW (palate, tooth U-row). Cut faces filled flat WHITE. Flat MAGENTA #FF00FF background, orthographic, no shadows, no perspective, 1536x1024."
- The exploded sheet (1a) must also list **TONGUE** and **UPPER/LOWER GUMS** for any creature with an open mouth. The tongue is its own part and rides on the Jaw bone.
- **Measure:** scale every panel by the head height shared with the turnaround. Eye sections give the socket depth, brow overhang and lens dome height (no guessed push distances). The side cutaway gives the tongue loft, the palate, the throat depth (the mouth interior must reach that deep: NO see-through gape from the front) and how far the tooth roots sink into the gums. Tooth COUNT: the turnaround wins if the sheets disagree; tooth SHAPE and the U-row layout come from the jaw panels.
- **Gates (add to step 4):** render the model in the same panels at the sheet's framing (section renders: bisect a copy of the head and fill the cut white). Colour-region IoU at least 0.85 per region (lens, socket, teeth, tongue, mouth interior), and crop each panel side by side with the sheet and look. Front view: no magenta shows through the gape.

## 1d. GEMINI draws + writes the BUILD SPEC, Claude builds (@oddblockstudios full method, 29 Nov 2026 watch study)
Source: `Roblox Playbook\Research notes\2026-11-29 Watch study - oddblockstudios Gemini + Claude 3D models.md` (20.4K views, 8.6% likes). The owner calls him "a master at using claude for roblox development". His line: "google decides what it looks like, claude makes it real".
- **Make the sheets in GEMINI first, not ChatGPT** (owner's Chrome, gemini.google.com). It is also the owner's rule for art that must not look AI-made. Gemini takes **up to 14 reference pictures**: attach the game's earlier sheets, icons and renders of the same set, so every view and every new model keeps one style. ChatGPT stays the fallback.
- **Ask Gemini to write a numeric "3D Build Specification"** from its own images before any modelling. Gemini reads images better than Claude, so it is a contract Claude checks against, not guesses at. It contains:
  - overall Length / Height / Width in Roblox studs (e.g. 5.59 / 2.26 / 0.6);
  - every labelled part as a % of the length (Stock 20.7%, Spear head 9.1%, Laser bands 26.3%), plus its colour;
  - a triangle budget (e.g. 5,000 max);
  - the object count and build order ("28 mesh objects, back to front").

  Save it as `build_spec.json` next to the landmarks JSON. The build script reads it, and step 4 checks every part's measured share of the length against it (±3%).
- **Part cutouts from Gemini.** Ask Gemini to box (and cut out) each labelled part on the exploded sheet: it returns boxes + cutouts, where Claude only gives rough coordinates. Use those crops as the per-part silhouettes in step 2 instead of guessing where a label's part starts.
- **Compare-and-fix loop, about 3 runs.** Put the Gemini image and the render side by side ("GEMINI IMAGE | FINAL 3D RENDER"), list what is off, fix, re-render. Keep run 1 and the final run: the before/after pair is also our TikTok clip (see the research note's video format).
- **Weapon/prop VFX can be made in Blender too** (render muzzle flash / impact frames to a flipbook sheet for a Roblox ParticleEmitter), not only stock Roblox emitters.
- **OWNER FAVOURITE (7 Dec 2026): VFX = low-poly 3D MESHES, not sprite cards.** On the lift VFX (`GYM ARC/Art/VFX/lift_vfx.py`: crested shock ring, crack ribbons, bevelled shards, flame-bulb shells, tapered speed blades) the owner said "these vfx made in blender ... was so good, i rate it the best one in game rn". For any premium effect, build each layer as a closed low-poly mesh piece (one MeshPart per colour region), tint it Neon / ForceField in Roblox, and drive scale + opacity from timing keys designed with the sheet (`Transparency = 1 - alpha`; ForceField shells stay faint, alpha 0.15-0.3, or the body washes white). Sheet prompt: attach the lift meshes + the lift sheet as the style reference and ask for an exploded mesh sheet + a 4-frame timing strip, then a numeric spec (sizes, counts, colours, timing keys, tri budget). Sprites (Blender glow) only as a small extra behind a mesh. Example: `GYM ARC/Art/NorthStar/build_ns_meshvfx.py` + `NorthStarFX.luau` v3.
- **OWNER RULE (7 Dec 2026, GYM ARC North Star): EVERY VFX layer is made in Blender, not only the mesh.** "the vfx sucks. we gotta make all vfx in blender and not just the star". Glow sprites, lens flares, trail strips, aura flame loops, ground sigils and bursts are EEVEE renders (emission + Blender bloom), never Python-drawn gradients or stock Roblox textures. Render on BLACK with bloom (bloom never reaches a transparent film's alpha), then only key black to alpha (alpha = brightest channel) and pack flipbooks outside Blender. Set bloom per shot: a big bloom on a full-frame shot leaks a visible square haze (sigil, burst flash). A looping flame = two noise fields scrolled one loop apart and crossfaded over 16 frames. Example: `GYM ARC/Art/NorthStar/render_v2.py` + `pack_v2.py`. Other fixes from the same job: a still-looking "part floating" star needs its own glow + flare sprite and Neon on the core, not only a mesh; Reduced Motion must CALM a paid aura (half speed), never freeze it; tone-split pieces need `DoubleSided`. **Decal uploads return a Decal id that does NOT load in ImageLabels/emitters:** the usable image id is the child operation's asset (poll the child op; while moderation is pending its id is in the error's `ids`). Check every id with `ContentProvider:PreloadAsync` before wiring.

## 1b. Check the sheet is consistent BEFORE modelling
- Scale the side and front views to the same head height and draw horizontal guide lines (eye centre, top of mouth, lower jaw top, chin). If the front puts features at different heights than the side, NO 3D model can match both 1:1. Show the owner the guide-line image and ask which view wins (default: split the difference).
- ChatGPT ignores guide-line templates (tested 9 Nov), so regenerating the sheet doesn't fix a mismatch. Fix it in 3D instead.

## 2. Analyse (the sheet is the contract)
- Key the magenta with a border flood fill. Split the views into components. Measure in pixels: body top/bottom per column (side), half-width per column (top), the section shape (front). Get fins by subtracting the body from the silhouette, then cv2.approxPolyDP.
- Write a `reference_manifest.json` and a **landmarks JSON**: named points per view for eye centre, brow ends, mouth corner, upper lip line, lower lip line, each tooth tip, gill slit ends, fin tips, nose tip, tail tips.
- Sample the flat colours from the sheet (median per region) for the palette.

## 3. Build in Blender (by code, in its own scene "MEGA BITE" or the game's name)
- Body: loft cross-sections (12-vert faceted ring) from the measured side and top profiles, triangulated with alternating diagonals. A constant colour threshold in the band row gives a clean zig-zag countershade line.
- **Head as its own pieces:** upper head + brow, white lip band, lower jaw, a maroon mouth interior set inside the cheeks, and separate tooth rows (upper and lower). Never build the head as a squashed body section.
- Fins: faceted plates (thick root, thin edge, raised inner outline) from the traced outlines, with roots pushed into the body. Black tips use the distance to the named tip points.
- **Runes, glyphs, glowing lines and armour markings are MODELLED, never flat decals or textures** (owner, 18 Nov, Livyatan: "these details should be modelled instead of just slapping on a texture"). Build each glyph as a solid raised inlay: resample its traced outline every ~6 px (holes as extra loops), fill with `geometry.tessellate_polygon` (no inner vertices, no per-triangle grid: that makes T-junctions), ray-cast every outline point onto the skin, push the top out ~2.5 px and the floor ~1.5 px into the skin along the skin normal blended 50/50 with the glyph's mean normal (glyphs that straddle a groove fold otherwise), add walls on boundary edges, and give it ONE winding per glyph. Don't weld the rune mesh (touching glyphs merge) and drop the triangle fan round any vertex the outline passes twice after misses (non-manifold walls). Gate runes like any part: zero open edges; per glyph the signed volume must be positive (flip a glyph that comes out inside out; the centroid test misfires on thin curved strokes). Never `bmesh.ops.solidify` them (spikes). Only truly flat paint (gill slits, a countershade line) may stay a thin ray-cast decal.
- **Brow, eye socket and other face forms are CARVED into the head, never stuck-on slabs** (owner: they looked like separate parts). Subdivide the head around the eye, bisect it along the traced brow fold, crease and socket lines, push the brow band out (0 at the fold to max at the crease) and the groove in (deepest under the crease and at the back, so its floor faces forward), and colour the groove faces black on the un-carved positions. **Eye area (owner, 18 Nov, Livyatan: "eye area is inaccurate"):** smooth per-vertex pushes inside an ellipse make a soft smudge, not the sheet's hard socket. CUT first (`bmesh.ops.bisect_plane` on the side faces only, along the brow's lower edge, the brow top and the socket's back, front and bottom), THEN push: the socket as a flat recessed panel, the brow as a ledge proud at its edge (slope it down toward the snout if the sheet does). Seat the lens on the panel with its flat top under the brow. Compare a close-up render of the eye against the card's and the sheet's eye crops before reporting. Glow strength stays saturated (EEVEE ~3.5 + small lights): 7 + bright lights blew the lens out to white.
- Eyes: a domed glowing lens SEATED in the groove, turned about 45 deg between side and front (widen it by 1/cos45 so the side size stays), so it reads from the side, the 3/4 view and the front. Measure the eye outline from the sheet's cyan pixels.
- Mouth: cheek walls that are visible through the gape are mouth-coloured on BOTH faces (a white face read as a slab). Teeth count and size from the sheet; the chin keeps a real thickness (no razor-thin jaw tip).
- Flat shading. Keep the scripts in the vault (`<Game>\Art\<Model>\`) and rebuild from the script, never hand-edit.

## 4. Check before showing the owner (hard gates)
- Render ortho side/top/front at the sheet's framing, then **paste the renders into the sheet layout on magenta** and compare side by side at the same size.
- Silhouette IoU ≥ 0.90 per view (do NOT stretch the render's bbox to the sheet's; keep the aspect). Render ortho at the sheet's EXACT pixel scale (account for different x/y scales in the head sheet) and score per colour region (white, black, maroon, cyan IoU) plus a mismatch map; check every change by these numbers, not by eye.
- Backface check: render with backfaces in magenta from 6 angles (Roblox draws one side only). Orient normals per island (ray parity), with a slice-by-slice rule for bevelled wings such as a hammerhead's cephalofoil and a convex rule for teeth and brows. Zero open edges (`MEGA BITE\Art\holes.py`). **MeshPart.DoubleSided can NOT be set by script or MCP (GYM ARC 10 Dec: not scriptable), so fix the mesh itself.** Owner bug 10 Dec (GYM ARC serpent: "some parts only show one sided"): 4 whole body segments were INSIDE OUT, spike shells half-flipped, frills / whiskers open, 4 head plates zero-thick, and the gate never caught it. Run it on the EXPORTED glb, not only the Blender scene: merge by distance first (glb splits flat-shaded verts per face, so every face looks like its own island), then per island: signed volume > 0, zero open edges, min extent > 0.01 (else a 0.03 closed shell), small convex bits (<= 24 faces) faced away from their own centre. Tools: `GYM ARC/Art/NorthStarDragon/check_backfaces.py`, `render_backfaces.py`, `fix_backfaces.py` (UVs kept, sizes unchanged, so ApplyMesh drops straight in).
- **Fin attachment gate (owner, 10 Nov: "the side fins ... like levitating")**: every fin island must have vertices INSIDE the body, measured per fin with `MEGA BITE\Art\fincheck.py`. Sink the roots 15-25 px into the body; side fins start from the body's real width at that height (ray-cast), never a constant offset; side fins drawn ON the flank have their front third rooted in the body. Look from BELOW and the FRONT too, never only the side view.
- **Face landmarks checked separately** (landmark_fit_report.py): eye, brow, lip line, mouth corner and teeth within ~2% of the head length. A passing body outline does not mean the face is right.
- Look calibration last (look_fit_report.py): camera framing → background → base colours → glow → exposure. Never hide bad shapes with lighting.
- **Face detail gates (step 1c):** eye-area and mouth panels rendered at the sheet's framing, colour-region IoU at least 0.85, no see-through gape from the front.
- Crop the HEAD from both images side by side and look at it. If it doesn't read as the same character, fix it before showing anything.
- Then load into the owner's Blender (exec the vault script) and use `look` with angles.

## 4a. Per-part landmark fit + size to the player (GYM ARC North Star dragon v3, founder review 8 Dec 2026)
The v2 dragon head scored side-IoU 0.69 and was rejected ("crude flat slabs", "huge head sitting on the player", "fat tube on the floor", "zig-zag stripes noisy"). What fixed it:
- **Build the head in sheet units.** Use y = (px - neck_px) / 100, z = (row0 - row) / 100. Trace every part from a 4-5x zoom of the sheet with a px grid:
  - a skull loft: 11 stations of top row, bottom row and half-width (half-widths from the front view, scaled by the skull height);
  - a separate lower jaw;
  - horns as tapered tubes on traced centrelines, with sharp gold tips;
  - the mane as separate sharp blades (root, tip, width), never one flat traced slab;
  - whiskers on traced paths.
- **Carve the eye.** In the loft profile, push the socket vertex in and the brow-ledge vertex out, only at the stations over the eye. Set the lens below the ledge line, or its top pokes through. Add a slit pupil.
- **Per-part landmark fit.** Tag each part's vertex range (`mark(m, name)`) and dump its side-view triangles. `fit_head_parts.py` then runs a coordinate descent of a small shift per part (|d| <= 10 px) on the side IoU and saves `head_offsets.json`, which the build applies. Result: 0.69 -> 0.83 (hand tracing) -> 0.917 (fit). Gate the head on its own, cropped at the neck, so a body deliberately slimmed from the sheet doesn't count against it.
- **One disc can't be full-face in the side, top and front views.** If the gate is the side view, stand it up as a crest wheel facing sideways, with the star on both faces.
- **Clean candy stripes.** Slant the interior rings (y += tan(34 deg) * z), keep the end rings straight, and colour by `ring // 2` (2 ring segments per band). Never colour by a per-facet helix: it reads as zig-zag noise.
- **Creature auras are sized to the player, not to the torso.** Set the scale from the player's Head height (skull ~1.35 x head height). Set the coil radius as torso radius + 2 studs + the creature's half-width, and measure the clearance in Play. Keep heights between the hips and just above the head; a camera-side dip never goes below the hips.
- **Parent client VFX models to a client-made workspace folder, not CurrentCamera.** A menu PLAY button can swap the camera object and take the model with it.
- **Multi-piece import with no GUI:** export one glb with every piece, POST it to Open Cloud `/assets/v1/assets` as assetType Model (group creator), then `insert_asset`. Each piece arrives as `<Name>_Node.<Name>` MeshPart and it works in Play. Delete the PackageLink by rebuilding the model.

## 4b. Techniques that passed owner review (MEGA BITE, all 7 evolutions approved 10 Nov 2026)
Reference generators to copy from: `MEGA BITE\Art\GreatWhite\greatwhite_v2.py` (sharks), `Art\Minnow\minnow_v3.py` (round fish, closed mouth), `Art\Piranha\piranha_v3.py` (underbite, two-tone back band), `Art\Barracuda\barracuda_v3.py` (long fish, stripes).
- Face markings, stripes and glow lines are TRACED from the sheet's pixels and ray-cast onto the body (glyphs and runes as raised solid inlays, see the rule above; BVH needs `bm.normal_update()` first). Domed decals (eyes) get interior rings; long stripes are sliced every ~50 px so no flat chord cuts into the curved body; a mark that sits on the front (a smile) is projected from the FRONT view.
- Each colour band boundary (countershade, grey back band) gets its own ring row so the edge is clean; a jagged belly line is a clean synthetic zig-zag rather than the traced noise.
- The snout keeps one continuous section past the chin (no seam); end the nose with a small tapered station, not a flat cap.
- Clip modules: reuse the shared clips re-scaled by SEG and add only the model's ability clip (6 KB instead of 16 KB to paste into Studio).

## 4c. Swapping a Part assembly for one mesh (props, GYM ARC Gem Mine, 28 Nov 2026)
- Build in the old parts' frame (Roblox units, Blender X = Roblox X, Blender Z = Roblox Y, Blender Y = -Roblox Z) and add two tiny markers far from the prop: KitRef at (0,-30,0) and KitRefX at (100,-30,0). After `insert_asset`, read the import yaw from them: `dx = KitRefX.Position - KitRef.Position`, `th = atan2(-dx.Z, dx.X)`, `origin = CFrame.new(KitRef.Position) * CFrame.Angles(0, th, 0) * CFrame.new(0, -h, -30)` (h = how far the marker's centre sits above its base, 0.15 for a 0.3 marker). Each part goes to `anchor * origin:ToObjectSpace(part.CFrame)`.
- **Anchor on a stable PART (`BackWall.CFrame * offset`), never `Model:GetPivot()`.** The Plate Forge's model pivot had drifted and flipped, so the mesh came in mirrored 180° in Play.
- Keep the old parts at Transparency 1 for collision and the scripts' names; back them up in `ServerStorage.RemodelBackup` and record old values in attributes (`OrigTransparencyR5`).
- A big flat wall still reads as "a tall box" to reviewers. Step the top courses in, add a sloped cap, a mid-height ledge and corner pilasters (0.6 deep). A plain faceted face isn't enough.

## 5. Roblox export
- Triangles under 20K per mesh (Roblox limit); **aim 5-15K for the whole creature** (owner, 18 Nov). One material: bake the colours into one 512 px texture. Up to 4 bone influences per vertex; the root bone at the origin. FBX with Add Leaf Bones off and embedded textures; import with the 3D Importer.
- Rig: 8 spine bones plus a Jaw bone, weights by position along the body, a Swim action (carangiform; thunniform for big sharks).

## 5a. Props that already have the owner's picture (GYM ARC held items, 29 Nov 2026)
- **Before remodelling, check whether the item's icon / card picture is the owner's own art** (look for "owner's art" comments in the config, e.g. `Boosts.Art`). If it is, the picture is the contract: copy its lid, rings, bands, colours and emblem into the 3D model. Never replace the owner's picture with a render of your model (done once and reverted). Reviewers' top blocker was "the inventory art and the 3D item don't match"; matching the owner's icons took the score from 7.6 to 9.3.
- Build the icon sheet first (`_owner_art.png`: all icons side by side, same order as the 3D lineup) and review the two rows together.
- Check left/right: a Blender front view from +Y shows +X on the viewer's LEFT. Mirror loops, spouts, gauges and straws so they sit on the same side as in the picture.
- **Open Cloud "Unknown Error" on a .glb upload:** a single concave n-gon face (an up-arrow emblem as one 7-gon) made every file containing it fail, while the service itself was fine (an old glb uploaded OK). Build emblems from convex pieces only. To isolate a bad mesh, export one glb per item and upload them in parallel; a rare one-off "Unknown Error" can also be flaky, so retry once before bisecting.
- Held items (welded to a Tool): never `Glass` material (it hides see-through things behind it). Use SmoothPlastic with Transparency ~0.6 and a PointLight in the liquid. Wide items (spiked bases) need a per-template grip tweak (`HeldYaw`, `HeldPush` attributes in GYM ARC's `ItemService.buildHeld`) so the fist does not clip them.

## 5a2. Worn gear on avatars (GYM ARC boss belts, wraps, hard hat, 29 Nov 2026; reviewed to 10/10 in 5 rounds)

**Export and import**
- Export .glb from a TEMP scene holding only the wanted collection, with `use_selection=True` and `use_active_scene=True`. Otherwise the export can pick up other scenes' objects.
- Blender Z is Roblox Y. Note in the build script which way each piece faces after import, plus any flip the fitting code applies (e.g. wraps turned 180° about X).

**When the spec and the sheet disagree**
- Gemini's written spec sometimes disagrees with its own sheet (sizes, which side a tab sits on). **The sheet wins.**
- Reviewers sometimes ask for opposite changes (buckle bigger vs smaller). Keep the sheet's value and tell both reviewers why.

**Fitting it to the avatar**
- A belt in the wearer's own top colour vanishes. Darken it (×0.6 V).
- A thin waistband fitted to the chest depth reads as a floating hoop. Fit it to the hips (≈1.02 × 1.06 of the hip box).
- Hats on Roblox classic faces: the eyes sit high on the head, so a level brim hides them. Tip the hat back ~18° and seat it deep (head * (0, 0.6, 0.13)).

**Attaching it**
- An accessory with no matching attachment gets a legacy HeadWeld, or none at all on cloned rigs. Use a Model of parts joined by WeldConstraint to the body part, or weld by hand at the template's offset (`partCF = newHead.CFrame * templateHead.CFrame:ToObjectSpace(templateHandle.CFrame)`).
- **In Edit, setting CFrame on a welded part drags the whole assembly**, anchored body included. Disable the WeldConstraint, move the part, then re-enable it.

**Review shots**
- Lineup clones only get the game's client-built muscles if they are parented where the muscle script looks (GYM ARC: `workspace.NPCs`, within 180 studs of the character).
- Strip the clones' tags so the NPC scripts leave them alone.

## 5b. Owner's device
- `device_commit_files` can report success but NOT overwrite an existing file. Write each version to a NEW file name (reef_shark_v6.py) and check the size in Blender before running it.

## 6. Save
Add to the vault the sheet PNGs, the prompts note, the build script, the analysis JSONs, the check renders, and a line in the game's home note.

## 5c. A whole-room prop kit (GYM ARC Gem Mine machine room, 30 Nov 2026; ChatGPT 4.5 -> 8.6, Gemini 3.5 -> 7.4 in 3 rounds)
Example: `GYM ARC/Art/GemMine/build_gemkit4.py` (28 props, 4,087 triangles), placed by `GYM ARC/Scripts/GemRoomDress.luau`.

**Order of work (owner correction: "it look like u just slap on a layer of texture on it")**
- Paintover of our own screenshot first, then its build spec, then ONE prop sheet for the kit. Build the landmark and the big forms first, surfaces last.
- Never re-skin a room's surfaces as a first visible step. A tiling "facet" map on flat Terrain reads as wallpaper. Keep such maps neutral and faint (1.3x lightest to darkest), and get rock form from meshes: wall ribs with wide roots, buttresses, outcrops that grow out of the wall, masses hanging from the ceiling, domes and tunnel mouths cut into the Terrain.
- Reviewers called saturated violet rock "purple soup": rock stays neutral stone; colour comes from crystals and light.

**Faceted props by code**
- Every solid is a convex hull (`bmesh.ops.convex_hull`); its triangles go into a light / mid / dark tone mesh by their normal (up = light, down = dark, sides by a fixed light direction). Flat-colour facets, no textures, one MeshPart per tone. Coplanar triangles get the same tone (hash the rounded normal).
- Crystals: tip facets light, body split main / dark by facing. Neon only on the tip tone: a whole Neon crystal washes out to white, and a one-tone body reads as "neon plastic".
- Gem seams: a dark crack with a rock lip and separate crystal fragments, never a continuous glowing zig-zag ("RGB gaming lights").
- The sheet wins over my guess: my first shoring frame was a single post with an arm; the sheet showed a two-post bay.
- A stack of separate boulders reads as a cairn: build a column as overlapping hulls over ring profiles.

**Getting it into Studio without pasting**
- Kit: Open Cloud `.glb` -> Model asset -> `insert_asset`; markers KitRef / KitRefX give the import yaw; one Model per prop with `WorldPivot` at the prop's origin, then `:Clone()` + `:PivotTo()` (+ `:ScaleTo()`).
- Scripts: pack `.luau` files into a binary `.rbxm` with lune (`roblox.serializeModel`), upload as a Model, `insert_asset`. Open Cloud refuses `.rbxmx`; Studio's HttpService cannot reach localhost.
- A fresh image used as a MaterialVariant map shows white until it is Approved: set `ColorMap` again after approval.

**Checks that bit me**
- Parse-check every edited script (`loadstring(src) ~= nil`) and Play-test BEFORE `save_place`: a comment added mid-way through a multi-line table swallowed the closing brace and a shared client script was dead in a saved version.
- Things placed far from the player stream in late: a client script that collects sounds / lights / carts once misses them. Rescan every few seconds.
- Lights that seem off: check for a script that zeroes `Range` by area (GYM ARC `LightAreaClient` + `Town.AreaOf`). The cave's south strip counted as "Beach", so its lights reached nothing.
- Lantern and fill values tuned live in Play were lost on the next run until written into the builder; tune live, then bake.
- Studio ran out of memory with Blender, Chrome and a Roblox client open: save before every Play, close browser tabs.
- `screen_capture` calls sent in parallel return the same frame: one call at a time.
- **2026-12-08, patterns wrap the edges (owner, GYM ARC plates):** "on plates like these, there is the texture on the sides too and its also thick, but in our game there is no texture on the side". A patterned prop (speckle, camo, marble) carries its pattern round every visible edge, never a plain band pointed at one texel. With no spare texture room, give the edge UVs a strip of the face print that is plain pattern AND at least as wide as the edge, and wrap it a whole number of times round (the plates' rim samples the boss ring r 0.17-0.243 twice: same pattern size, no seam). Two tries that failed: (1) a thin ring folded at mid-rim read as mirrored "butterflies"; (2) slanting through the thin ring made streaks, because both rim directions sampled nearly the same texture direction. Always render the edge close up next to the owner's reference before uploading.

**Avatar bodies: SDF muscles, never shading-emboss (owner, 14 Dec 2026, GYM ARC giant).** Pressing a sheet's luminance into a mesh as height (marching cubes + normal displacement) came out "choppy": shards, spikes, stair-steps, pits, crinkled abs (the drawing's shadows/highlights are not height). What works: `GYM ARC/Art/BodyMid/sdf/build_sdf_body.py`. Get a T-POSE front/side/back sheet from ChatGPT first (arms hanging in a side view make the torso fat). Measure landmarks from it (heights, widths, depths per row; arm thickness per column). Build soft core volumes that reach just under the outline (smooth-min k 0.2-0.3), then EVERY muscle as its own asymmetric superellipsoid egg (a, b, two cross radii, belly t0, exponent ~2.1-2.3) joined with a polynomial smooth-min k ~0.06-0.12, so creases stay but nothing looks like a balloon. Owner wants ALL sub-muscles: 3 delt heads, biceps long/short + brachialis, 3 triceps heads, brachioradialis/extensors/flexors, upper/mid/lower traps, rhomboids, infraspinatus, teres, lats, erectors, abs rows, obliques, serratus, glute max/med, rectus femoris, vastus lateralis/medialis, sartorius, TFL, adductors, gracilis, biceps femoris, semi-membranosus, both gastrocs, soleus, tibialis, peroneus, patella. Each carries its game stat id so stats scale it alone (uneven training). Thickness radius points OUTWARD from the body (wrong hint = lats standing off the back like boards). Briefs/shorts are their own shell (body field inflated 0.045, cut by waistband and leg-opening planes), not painted on. Voxel 0.03, gaussian 0.6 voxel, Taubin 4 x (0.45/-0.47), then Decimate: body 25k + briefs 2k + Blocky head/hands/feet = about 28.4k tris for the late-game giant (owner allows up to 30k there).

## 5d. Muscle bodies on avatars (GYM ARC, 14 Dec 2026, owner correction)
The owner rejected whole custom body meshes welded over the R15 parts. They gave custom hands and feet, seams, and glitches during lifts ("those muscles are very ugly ... use blocky r15 and adding muscles to it").
- Keep Roblox's own Blocky R15 parts untouched: head, hands, feet, joints and animations. Add the muscles as smooth **pads** welded onto the block faces, one small dome mesh per muscle (about 220 tris), scaled per muscle by its level. Small muscle and fibre detail goes into one shared colour + normal atlas tinted to the skin (Silver's Gym method). Never a full-body mesh.
- Pads clip through benches and bars. Every frame near a machine, cast a few rays along each pad's normal against the machine's parts and flatten the pad to stay just clear. Don't test the body's own blocks: a pad pushed into another block hides inside it.
- Grow each box by how far its part moved last frame; that covers the one-frame lag.
- Skip any part whose box contains the lifter. A hollow rack mesh's box wraps the whole body, and testing against it flattens every pad.
- Glb import check (EditableMesh): protrusion = local +Z, and the mesh is recentred to its bbox. Do the maths with bbox depth = (1 + skirt) × D.
- Example: `GYM ARC/Art/BodyMid/blocky_muscles/` (build_pads.py, make_atlas.py, BlockyMuscleClient.luau).
- Round 2 review (14 Dec): limb pads must be ellipsoid bellies, h = sqrt(1-rho^2) on a round footprint. Square flat-topped domes read as slabs or knee pads; a peaked profile (EDGE 1.6-1.8, power 0.75-0.8) read as spikes or buttons. Back-load the growth curve (f^1.3) so the rarest size is clearly the biggest. Pads tinted near-black lose all shading, so give cloth tints a brightness floor and never change skin.
- Round 3 owner correction (14 Dec): NO muscle pads or blobs stuck on Blocky parts. The owner said "grows like silver gym ... not with a oval sphere sticking out".
- Round 4 owner correction (14 Dec, GYM ARC bodies): "the blocky character never goes away, its just that muscles cover it" (the Silver's Gym method, but done well).
  - Keep the stock Blocky R15 parts untouched at every stage, and weld ONE smooth shell per part on top. No muscle = no shells.
  - Build each shell as an SDF morph from the stock boxes (superellipse) to the max muscle field (smooth union of the boxes and muscle eggs), q = (gs/25)^0.85. The muscles then swell together instead of popping out as ovals.
  - Bake each part only against its own hi shell, or the overlapping pieces bleed into each other.
  - Gotchas:
    - Recalculate the face normals outward before export. Inside-out shells look see-through in Roblox because the front faces are culled.
    - A client that rebuilds the shell folder must also re-fit it. The bench rebuilds it at the same stage, which left the shells unscaled.
  - Check: a stock-vs-GS0 lineup, low/mid/max front and back next to the paintover, and the bench at max with a pad-top clip probe.
  - Owner correction 4b: "our entire character scaling is supposed to be bigger, not just height".
    - Taller = bigger in every direction: Width = Depth = Height (and Head) scale at every height. Check it in Play through the real growth path (join, spurt, alter, respawn), not with a test ScaleTo.
    - Make sure no proportion or width script still runs on the plain Blocky body (GYM ARC: the player character needed the BlockyBody attribute).
  - Growth = whole smooth deformed MeshParts for the 10 body parts (torsos, upper and lower arms, upper and lower legs), blended through stages.
  - Keep the stock Blocky head, hands and feet, with their stock wrist and ankle C1.
  - Bake colour maps as neutral grey shading and tint the SurfaceAppearance with the player's head colour (divided by the map's skin grey) so every skin tone matches.
  - Check the max stage against the paintover SILHOUETTE before uploading:
    - shoulder span vs waist;
    - traps;
    - lat V;
    - quads;
    - a real back (not the front mirrored);
    - shorts as their own mesh region.
  - Arm meshes must overlap the torso so no seam or gap shows.
- Round 7-9 owner corrections (15 Dec): "just ask chatgpt for help, dont figure out things by ur own that u dont know. tell chatgpt to not be biased" and "ask him for advice and methods and tips and everything in detail, not just measurements, because u dont have the right method on modelling it".
  - When the look is not landing, do NOT guess fixes yourself: send ChatGPT our renders next to the reference, tell it to be unbiased (score as if a stranger made it), and ask for the MODELLING METHOD (step by step, as scriptable operations), pro tips and common mistakes, not only a measurement table.
  - Tell ChatGPT the hard constraints up front (stock Blocky part lengths: upper arm 1.16, forearm 0.65; code-only, no hand sculpting); its first tables assumed long limbs and made a forearm "disc".
  - Lessons so far: many separate ellipsoid balls + carved grooves = "stacked armour" (2.8/10); heavy smoothing of the same = featureless with pinches (2.4/10); a linearly interpolated loft = stacked rings (use monotonic cubic). Judge in grey clay before any texture work; validate ONE arm before the body.
- Round 5-6 owner corrections (15 Dec, GYM ARC bodies; "blobs", "fat covering", "jeans with a pillow stuffed in", "our one need to be like silvers gym", "the skin texture is different"):
  - **Copy the reference style, never tweak our own mesh.** When the owner names a reference game, ask ChatGPT with the REFERENCE screenshots first and tell it not to anchor on our model. Its first paintover only inflated our body, and the owner called it biased. Ask for a turnaround in the reference style, a mass list (name, W×H×D, position, shape) in our units, and groove depths. Keep asking for the details of the details (proportion ratios, joint sizes, skin recipe) until every number is code-ready.
  - **Build from muscle volumes inward.** Use a thin base (just covers the stock box, joints ~1.0-1.15 of the stock limb) plus ~70 named masses: cushion pecs, boulder side delt, 2 biceps + 2 triceps, 3 forearm wedges, 3 quads + 2 hams + adductor, 2 calf eggs, huge traps / teres / lats, 6 puffy abs. Use a small blend radius (k ≈ .06) so the masses stay separate, plus rounded valleys of .08-.20 stud depth. Don't build one big tube and carve lines into it.
  - **Limb masses run along the limb, and each is roughly as tall as it is wide.** Blocky limbs are short. Spec heights given in limb lengths came out as flat horizontal pillows, and a fusiform stretched along its widest axis became a sideways sausage. Force the long axis to z for limb masses.
  - **Limbs wider than deep at the belly.** Depth/width ≈ .86 for the arm and .94 for the thigh; a limb deeper than it is wide reads as a stuffed pillow. Taper into the joints, and measure cross-sections from the OBJ before showing anyone.
  - **No striation or fibre texture** (the owner read it as denim). The skin is smooth.
  - **Skin = soft-matte golden tan** (base #D0AB7C). Creases are WARM brown (darkest painted #9D734B, never black; dark only in the inner ~25% of a groove). Add a RoughnessMap: .72 on skin, up to .80 in creases. Metalness is 0. No pores or veins. Real lighting makes the deep shadows, so never bake them in.
  - **Contact squash must ignore moving props.** Skip the bar, plates, dumbbells and anything that moved in the last 30 s. Otherwise the torso shell follows the arm on bench and the chest vanishes.
  - **Show every change in the owner's live Blender** (Blender MCP, a scene per project) with lighting from the reference: key front-left, fill .25, rim .4.
  - Example: `GYM ARC/Art/BodyMid/sdf/build_shells.py` (round 6 block) and `shells_neutral.py`. The ChatGPT sheets are in `Art/BodyMid/round5_shots/`.

**Lessons (15 Dec 2026, GYM ARC bars).** (1) `insert_asset` drops an Open Cloud Model package at the camera with the WHOLE model turned: take every piece's CFrame relative to one reference piece (`ref.CFrame:ToObjectSpace(p.CFrame)`), never world X. (2) Render and build into a scratch folder (env var for the output dir), not the vault: other sessions' git operations swapped tracked files mid-build, and the Read tool caches same-name images, so give every round's renders a new name. (3) Metal SurfaceAppearance in a dark interior reads matte beige; polished parts need a low roughness map (~0.1-0.18), so check it in Play.

**Lessons (15 Dec 2026, GYM ARC torso v2 + legs; relief-patch generator in `GYM ARC/Art/BodyMid/r16/`).**
(1) **Thin patches.** A rotated thin patch, or one with a high peak on a small footprint, comes out as a claw, fang or spike. Skew instead of rotating, keep the aspect at 2:1 or less, and keep the peak in proportion to the footprint.
(2) **Normal-map bake.**
  - Apply the high-poly's modifiers (convert to mesh) BEFORE copying it to the low-poly. A live remesh modifier wipes the UVs ("No UV map found").
  - Then: decimate the copy, smart UV project it, and carve only the high-poly.
  - Bake in Cycles, selected-to-active, with cage .08 and max ray .2.
  - Grooves are Gaussian, wide and shallow, and they curve. Thin straight ones read as panel lines.
(3) **Loader variables.** A loader exec'd by a render script shares its namespace, so never name a variable `out` (or anything else the caller uses).
(4) **Shorts on a leg mesh.** Make ONE closed mesh. The shorts are a material index above the hem, plus a vertex group that drives:
  - cloth smoothing (Laplacian, volume-preserving);
  - fold displacement (band-noise WOOD texture);
  - a raised hem band.

  Bisecting into two meshes and smoothing the open edge gives hem spikes.
(5) **Reviews.** Near-identical models swing about ±1 point between fresh reviews, so keep the best version's files snapshotted before you iterate.

**Muscle bodies, owner rejection 15 Dec 2026 (r16 "looks very bad").** Relief patches carved onto the stock boxes gave a cauliflower pile of small lumps, arms glued to the torso, box walls still showing and dripping calves. What works instead (r17, `GYM ARC/Art/BodyMid/r16/gen_m2.py` + `export_m2.py`):
- Build each region (torso, each arm, each leg) from about 6–15 BIG ellipsoids in a signed-distance field, with a smooth union inside the region (k .14 → .22) and a near-hard union between regions (k .035). This gives Silver's balloon masses, and the arms hang apart from the torso with a crease. Marching cubes (skimage) at .03, then remove doubles + make normals consistent (otherwise black specks).
- Grow smoothly by lerping the SDF from the exact stock box (stage 1) to the muscle field; don't switch the box off at a stage (that pops).
- Game parts: one closed mesh per R15 part. Each upper part runs .06 past the joint plane; each lower part is inset .012 in the overlap so it doesn't z-fight. No open cuts, so no jagged teeth.
- Big, not wide: stretch the height per stage (×1.0 → ×1.3) and add mass forward and up (pecs, traps, arm depth), not sideways.
- Delts belong to the torso region so they blend into the traps.
- **Owner, 15 Dec 2026 (later): the r17 "big smooth balloons" bodies = "why is it so ugly".** That build broke this skill's own rules: a wide smooth-min (k .14-.22) with ~15 round eggs per region gives inflated pool-toy sausages, with no paintover reference, no exploded sheet, flat skin and no AO. Never shortcut a body with a quick procedural field. Start from the approved v8 paintover body (`GYM ARC/Art/BodyMid/sdf/build_paintover_v8.py`: ~44 overlapping superellipsoid eggs per side, crisp k .04-.08, warm skin, SDF AO), its v9 per-muscle ladder and its v10 R15 split, and fix only what the owner named.

**LESSONS (15 Dec 2026, GYM ARC arm wrestling table, 8 blind Gemini rounds: 5.5, 4.5, 5.5, 5.5, 4.5, 5.5, 5, 5.5; target was 8).**
- **The sheet beats the spec**, and real proportions stay compact: a slab that's too wide reads as a desk.
- **Never convex-hull a rim or ring.** The r2 amber "Accent" hull filled the whole tabletop orange. Use `loop_tube` rings.
- **Bright chrome and neon amber read cheap.** Dark gunmetal, near-black satin leather, thin muted amber (#7A5016-#A86A1A) and dark seams read premium. Neon piping got called "glowing painted stripes" every round.
- **MaterialVariants don't render in Studio screen captures**, so the parts look like plain plastic there. Judge looks only from captures.
- **Tiled 1024 PBR SurfaceAppearances (1 UV = 1 stud) render as camo blotches**, because Studio samples a low mip. Studio also makes a TexturePack upload for every new SurfaceAppearance combination, which hits HTTP 429 "Rate limit exceeded for TexturePack". Until a pack uploads, the part falls back to its built-in Leather/Rubber texture, blown up through the mesh UVs. `SurfaceAppearance.Color` tint showed no change.
- **What worked:** one BAKED colour + AO atlas per prop group, e.g. table / stool / mat (`ATBAKE=1` in `GYM ARC/Art/ArmTable/build_armtable.py`).
  - Multi-object `smart_project` into one atlas.
  - Cycles DIFFUSE bake (direct + indirect + colour) under a white world.
  - One SurfaceAppearance ColorMap per group, cloned to every part, so only 3 texture packs are needed.
  - The low-frequency AO survives low mips and made the props read as finished.
- **Plain Metal without a variant is very non-linear in Studio.** #16181C renders black, #3A3E45 renders light grey, and up-facing faces under a lamp read near white. Use SmoothPlastic for parts that face up, or bake the colour into the atlas.
- **Package-insert KitRef nodes:** the inserted model has `KitRef`/`KitRefX` Model nodes. Destroy the PackageLink, rename the inner part to the node name and the node to `<name>_Node`.
- **When blind scores plateau, ask the reviewer for a paintover of OUR screenshot and build to it.**
  - Gemini's r6 paintover kept our geometry almost exactly and changed only the finish.
  - Reviewers keep asking for detail that already exists (gussets, levelling feet, knurled grips) when flat shading hides it. That is a shading/material problem, not a geometry one.
- **A Studio-capture ceiling remains.** r8 (baked atlas) scored 5.5 even though it matched the paintover closely. The next lever is a baked NORMAL atlas (bevels, stitching, leather grain at low frequency), plus judging in Play at max graphics.
- **Avatar body ladders (owner, 15 Dec 2026):**
  - Arms hang STRAIGHT DOWN, pressed against the lats, on every stage. Silver's Gym giants never spread their arms out, so don't add an outward hang angle or a clearance gap.
  - Height comes only from the game's height rule (GYM ARC: 5'0" stock at stage 0 to 6'6" = x1.3 at the top). The head stays stock size, and the body under it is scaled to that height.
  - Check the arm pose and total height against the rules BEFORE showing the owner.
- **Copying another game's look 1:1 (owner, 15 Dec 2026: v11-v17 "nothing like Silver's Gym", "study modelling for 1:1 accuracy"):**
  - Before tuning numbers, find out HOW the reference is constructed: separate pieces or one sculpt, hard or blended joins, what stays from the base mesh. Zoom into the clearest frames yourself, then ask ChatGPT ("senior 3D artist, explain exactly how this is built, don't rate").
  - Seven rounds of percentage tweaks on the wrong construction method never got past 7.4.
  - Build ONE part first (e.g. one arm through all stages). Render it with a camera matched to a reference frame, compare side by side (pixel-check), count lumps and measure their sizes, and only then build the rest.
  - Muscle bodies in the Silver's Gym style: unchanged Blocky boxes + separate pebble lumps with hard intersections, growing and overlapping by per-blob activation thresholds. See GYM ARC/Art/BodyMid/chatgpt_specs/silver_construction_study_2026-12-15.md.
  - **Compare across the WHOLE range (owner, 15 Dec 2026: "why are you using the reference image of a small newbie, there are so many more").** Before tuning, make a contact sheet of every reference image and pick one per level: newbie, mid player, high-level player, boss. Compare each of our stages with its matching level, never all stages against newbies only. Silver's high-level players (silvers_ref/21.webp, 22.png) have a tight 8-10 pad ab grid, serratus fingers, many crowded medium lobes on the arms and thighs, and big calves; that is the target for GS15-25.
  - **Lump shape (ChatGPT guide, chatgpt_specs/silver_lump_guide_2026-12-15.md):** an asymmetric inflated cushion (flat crown, heavy underside tucking back in), not an ellipsoid. Newbie pecs are .46 of the torso width with a 2-4% gap. Temporary chats cannot make images; use a normal chat for reference sheets.
  - **Old-version refs are banned (owner, 15 Dec 2026, said many times):** a game's OLD look (Silver's smooth pillow arms, e.g. midbody_closeup) must never be used. Check every reference shows the CURRENT style before using it, and move old ones into an `OLD_..._DO_NOT_USE` folder so they can't be picked up again.

## Lessons 16 Dec 2026 (GYM ARC bodies v21, owner: "there are 220 refs, why only 9")
- **Use EVERY reference, not a handful.** Pack all frames into numbered contact sheets (~37 per sheet) and show all of them to both me and ChatGPT, along with our own ladders. Picking 9 "key" frames missed the biggest problems: legs far too small, flat back, and shorts reading as one tyre.
- **Ab pads:** width/height must be about 1.6:1, with rows pressing into each other. At 4:1 they read as sausages or rolls. Debug a muscle group by building it alone (SIZE json zeroing every other muscle).
- **A mirrored pec can't get wider than twice its centre offset** (sternum clamp), so it grew tall instead. Fix: drift the lump centre outward with growth (X2), so it widens and overhangs the box edge.
- **Shorts hem goes below the thigh lumps.** If the hem crosses a lump, it reads as a tyre. Give the shorts a satin sheen (lower roughness on the dark vertex colour) so their lobes show.
- **Silver's-style limbs and back (owner, 16 Dec: "the arms aren't the same, and the back and legs too"):** growth must add MORE medium cushions packed edge to edge on every face, a quilt of about 2 columns × 3-4 rows per face, switching on progressively. Don't inflate a few big lumps, which turns them into smooth balloons. Keep the cushions round and deep (no flatten), cap the old big limb lumps, and give the back two tall masses beside a spine groove plus stacked lat lobes. Compare arms, back and legs separately against close-up refs, not only the front of the torso.
- **Traps (owner, 16 Dec: "our traps are messed up"):** a lump on the TOP face grows straight UP, so a depth multiplier there turns into a dome that swallows the head. Use one rounded mass per side, centred at the neck edge (half hidden under the head), with a capped rise of about a third of the head's height, rolling down into the shoulder. No ball on the shoulder, and no flat flange. Check traps in a close crop, front and back.
- **Trapezius is ONE kite on the back** (owner's diagram, `GYM ARC/Art/BodyMid/chatgpt_specs/owner_traps_anatomy_2026-12-16.png`). Upper traps run from the neck to the shoulder tips; the middle traps carry that wide band across to the shoulder blades; the lower traps narrow to a point on the mid-spine. Build it per side from a wide flat-topped upper lump (reaching the shoulder edge) plus a tilted lower lump making the V, using a 'kite' profile (wide top → point). From the front, only a low rounded mass shows beside the neck. Never two separate teardrops or a hump.
- **Lower back (owner markup, 16 Dec, `GYM ARC/Art/BodyMid/chatgpt_specs/owner_lowerback_markup_2026-12-16.png`):** one big rounded mass per side, with a deep U crease round it: up the spine on the inside, along the waist below, and up the lat edge outside. Never a row of small bumps. **Traps:** exaggerate them, making the kite wider and deeper than anatomy, because the owner wants muscles exaggerated.
- **Back target (owner's photo, 16 Dec):**
  - wide traps from the neck to the shoulder tips;
  - a deep spine groove running all the way down;
  - lobed shoulder blades;
  - lats sweeping out into a V-taper;
  - thick erector columns hugging the lower spine, each with a U crease.

  The lower-trap V is a subtle flat band, never separate prong fingers. Mirror each lump's surface wobble too (multiply local x by side), or the left and right traps look asymmetrical.
- **v22 bodies into Studio (16 Dec):**
  - **Winding:** the r22 marching-cubes meshes came out inside-out (signed volume < 0). In Roblox they drew as hollow boxes: you saw the inner back faces. Always compute the signed volume of the closed source mesh before export, and flip the faces when it is negative. Check one stage in Studio before uploading all of them. That cost one wasted round of 26 uploads.
  - **Volume check:** the backface checker's volume sign is meaningless on open cut pieces (hands, lower torso).
  - **Faster pipeline:** split an already-hanging-arm build into R15 parts by z-planes with a 0.06-stud overlap (`sdf/v22_to_r15.py`). It feeds the v10 bake and builder unchanged.
  - **Inserting in bulk:** `InsertService:LoadAsset(id)` works in Edit for the group's own models, so all 26 stages build in one Luau loop. No `insert_asset` call per stage.
  - **Module cache:** `require` caches a ModuleScript instance. After you change a data module's Source, recreate the instance (clone it, then destroy the old one), or the old table comes back.

## Lessons 16 Dec 2026 (GYM ARC bodies v23, owner in Play: "looks like I'm wearing a muscle suit rather than having muscles")
Four causes, all fixed in v23 (`GYM ARC/Art/BodyMid/sdf/build_v23.py`, `v23_to_r15.py`):
- **Skin must match the stock head exactly.** Bake the skin NEUTRAL grey (0.86) and tint it in the client from the head colour (`sa.Color = head.Color / 0.93`). The builder does not set the `SkinTint` attribute on SurfaceAppearances: set it after building every rig, or nothing gets tinted.
- **Limbs are rounded bodies, not a box with cushions.** Round the base box hard (rounding grows with stage), keep limb lumps shallow (depth ×0.75-0.95) and the creases soft. Flat lumps on a sharp box expose the box faces = suit look.
- **Taper into the stock hands and feet.** Warp the forearm and calf toward the wrist/ankle (half-width about 0.54 × (1 + 0.3t), smoothstep from mid-limb) plus a small pinch at the elbow and knee. A thick forearm ending in a small stock hand reads as a glove.
- **Close the hip gap.** Add a hidden plug on each thigh top (the top 0.4 studs copied, raised into the shorts, narrowed to a cone) so no hole opens between shorts and thigh when the leg swings.
- **Baked shorts must not cross a part boundary that the outfit layer doesn't cover.** The skin tint multiplies the whole SurfaceAppearance, so dark baked shorts on the LowerLeg came out as a brown band under the black outfit shorts. End the baked shorts at the knee (recolour the LowerLeg vertices back to skin) and let the client "Fit" layer be the shorts.
- **Outfit layers:** use SmoothPlastic. Fabric's knit grain on a muscle mesh reads as a sweater.
- **Test ONE stage in Play before uploading all 26.** Check the skin against the head, the wrist/ankle, the hip during walking and the outfit edges. Uploaded maps show nothing until moderation approves them, so judge colour only after that.
- **Play test stage:** the server rewrites `MuscleG` on the player. Set it from the Client datamodel to preview a stage.

## Lessons 16 Dec 2026 (GYM ARC bodies v26, owner: "make it 1:1 to Silver's Gym, except progression must not look like separate pills on a flat box")
Blind ChatGPT max-stage 6.4 -> 7.2, progression ~8.2 (`GYM ARC/Art/BodyMid/sdf/build_v26.py`, `v26_to_r15.py`, `blender_r15v26_bake.py`, `make_r15v26_compact.py`):
- **When scores plateau, get a ChatGPT PAINTOVER of our render** (regular chat: temporary chats cannot make images) and copy its numbers: deeper quads/calves (D×1.15-1.25), chunkier 4-row abs, deeper chest/delts/biceps (D×1.12-1.2).
- **Clamp lump tips, or forearms and calves grow fangs.** `tip = min(tip*DS, CAP*min(rx, rz))`; keep limb lumps below Y+H/2 ≤ .80 (arms) / .86 (legs); remove the knee discs.
- **Skirt-looking legs:** shift the segment split (`ul .14-.6`, `ll .56-.34`) and cut the outer-face depth (O D×.45, front/back W×.8); the baked shorts hem sits at the R15 knee (`zL + hL*.372`).
- **Torso V-taper** after smoothing: `x *= 1 - .1*t*clip((-z/h-.1)/.9)`.
- **Roughness map:** baked colours are display-space, so mask the shorts by brightness (`mean < .45` -> .8), skin .50 + .12 noise. Builder sets `RoughnessMap` when the data row has one.
- **Blender bake with foreign objects in the file:** rename same-name objects `__held` during export and restore them after; strip `.001` suffixes when naming parts. Switch the window scene to the body scene first ("ViewLayer does not contain object").
- **ChatGPT upload limit** (~8 images per round, a few rounds) locks uploads for hours: merge the 6 Silver's refs into one sheet (`REFS6.jpg`) and our front+back into one image, so a rating costs 2 uploads.
- **R15 vs R6:** stayed R15 (Gym League/Powerlifters use R15; the muscle mesh needs the extra joints). Decided with the peer session, 16 Dec.

## Lessons 16 Dec 2026 (later): GYM ARC switches to R6; the "pads" method replaces the 3D lump SDF
- Owner: "ok lets do r6". The "stay R15" line above is outdated. R6 bodies are 5 whole boxes: Torso 2x2x1, arms and legs 1x2x1. No elbow or knee splits.
- Owner on Silver's: "irregular shapes that look rough and they dont stick out ... like muscle flaps put on a body"; "shaped like inflated cushions / padding ... realistic, study human muscle anatomy". The v26-v30 superellipsoid lumps (best blind score 7.2) and ChatGPT's own v30 were all rejected as pills/blobs.
- Method: `GYM ARC/Art/BodyMid/sdf/build_pads.py`.
  - Each muscle is a 2D anatomical outline (ellipse/teardrop/cushion-rect with a wobbly edge) on a face of the R6 box.
  - Overlapping pads are split by argmax, so touching pads press together with a crease.
  - Each pad is inflated by a cushion profile from its 2D distance transform (round rim, gently domed top, low relief).
  - The pads become slabs on the box SDF, then marching cubes.
  - Growth: outline size .6 + .8g, thickness g^1.25 * (1 + .7g).
- Gotchas:
  - The voxel margin must exceed the thickest pad (.75), or holes punch through the pad peaks.
  - Keep only each pad's largest connected piece, or specks appear.
- Close-up arm references: `silvers_ref_live/my_captures/o1_1, o1_6, b1_15`. Those show the real pad shapes; the contact sheets are too small to read them.
- Owner 16 Dec (red line on the arm): pads barely stick out past the box; the outline hugs the box. Default HS .45 (max pad about .25 studs), early stages g**.85 so they still show.
- Owner 16 Dec (high-level Silver's player close-up): at high stages the pads cover the whole box, packed tight with soft wavy creases; only hands and feet stay bare. build_pads: FILL grows each pad's territory from g .35 up; domed tops (.45+.55*(d/dmax)^.6); wavy borders. First try gave flat tiles with straight seams.
- Owner 16 Dec 'smaller cushions': split big pad cells into sub-cushions from g .75 up (farthest-point seeds, CELL .50 studs, rim .13). CELL .30 looked like a stone wall and lost the muscle shapes; abs never split.
