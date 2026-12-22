---
date: 2026-11-12
tags: [stomp-evolution, titan, armour, stone-set, bundle, studio]
status: STONE v6 IN STUDIO (saved, version 12, not published). Owner on v5: "way better but korblox still looks way better".
---
# Stomp Evolution: Stone set v6 (full cuirass, crystal crests)

Follows [[2026-11-12 Stomp Evolution - Stone set v4 in Studio + corrected sheets]].

> **v7 to v12 followed:** see [[2026-11 TITAN ARC - merged log]] (Stone v12: model 138252396562248).

## v6 as built (12 Nov, 13:00)
Files `Art\Stone\stone_v6.py`, `stone_v6_paint.py`.
- Full stone cuirass over the torso with raised top and bottom rims; chest straps removed.
- Stone plate on the upper arm under the pauldron (no suit showing).
- Three green crystals on each pauldron, mirrored (silhouette like Korblox, our own shapes, top below the hair).
- Paint: light rim on every plate edge, darker crevices.
- UpperTorso 2.53 wide (Korblox 2.41), LowerTorso 1.64.
- Assets (Myanmar Builders Club): model `118479513000221`; Torso colour `113491146669083` (TextureID); Arms `97310338748240` / glow `108676499561812`; Legs `84827377445998` / glow `133277814429064`.
- v5b template kept in `ServerStorage.StompEvolution.Raw.Stone_v5b`.

## How the set works (bundle-style body, from v5)
Owner (12 Nov, 03:14): "in titan simulator, its not like mesh parts, its like bundles which mean it replaces the bodyparts".
- Each of the 14 pieces is ONE MeshPart named after its R15 body part, with the standard rig and accessory attachments copied in, and a SurfaceAppearance (colour map + emissive glow mask, EmissiveStrength 2.2). No separate glow parts, no welds. The torso is the exception (see Lessons).
- `ArmourKit.Apply(character, "Stone")` switches the player to the standard body (scales 1), then `Humanoid:ReplaceBodyPartR15` for every piece. The player's head, face, hair and hats stay. Tested in Play (v5): 15 animation joints intact, idle and walking work.

## Proportion rule (every set)
Owner (03:17): "the hips are wide and it look feminine ... the classic titan simulator catalog bundles look WAY WAY WAY better".
**Lower torso narrower than the chest, never wider; upper leg 0.75-0.95; forearm 0.9-1.1; hand 0.6-0.8; the shoulder piece is the upper arm (1.0-1.4 wide), boots 0.8-1.05 wide.**

Real bundles measured in Studio (studs, standard R15 at scale 1; loaded with `AssetService:GetBundleDetailsAsync` + `GetHumanoidDescriptionFromOutfitId`, no head, no hats). They stood in `Workspace.BundleRefs` for comparing; later moved to `ServerStorage.StompEvolution.Raw.BundleRefs`.
| Bundle | UpperTorso W | LowerTorso W | UpperArm W x H | LowerArm W | Hand W | UpperLeg W | LowerLeg W | Foot W x L |
|---|---|---|---|---|---|---|---|---|
| Korblox General (256) | 2.41 | 1.99 | 1.25 x 1.99 | 0.90 | 0.71 | 0.74 | 1.04 | 1.00 x 1.38 |
| Redcliff Elite Commander (229) | 2.00 | 2.16 | 0.98 x 1.47 | 0.88 | 0.74 | 0.86 | 0.95 | 0.79 x 1.35 |
| Knightmare (241) | 2.20 | 1.91 | 1.41 x 1.81 | 1.06 | 0.76 | 0.94 | 0.90 | 0.86 x 0.99 |
| Divine Guardian (168) | (wings) | 2.06 | 1.06 x 1.44 | 0.94 | 0.59 | 0.83 | 0.95 | 0.89 x 1.42 |
| Dark Avenger (193) | 2.13 | 1.88 | 1.25 x 1.32 | 1.14 | 1.04 | 1.09 | 1.04 | 1.05 x 1.53 |
| Stone v4 (bad) | 1.94 | 2.37 | 0.94 | 1.10 | 0.94 | 0.89 | 0.96 | 0.97 x 1.35 |
| Stone v5b | 2.33 | 1.64 | 1.17 x 1.25 | 0.94 | 0.79 | 0.75 | 0.96 | 0.91 x 1.35 |

## What Korblox General does (close-up study, `Art\Stone\v6\korblox_general_closeup.jpg`)
1. Armour covers the whole torso up to the collar: one big carved block, no under-suit above the belt.
2. Strong silhouette: tall crystal spikes on BOTH shoulders (symmetric), up past the head.
3. Every plate edge has a light trim band (pale blue strip) = crisp shapes at any distance.
4. Carved pattern bands (key / meander) on collar, belt and skirt; one focal design on the chest (carved face with crystal eyes).
5. Dark base colour + ONE bright accent (ice crystals). Plain gloves, plain dark thighs.
6. One classic TextureID per part (no SurfaceAppearance).

## Lessons
- **A texture used before Roblox approves it is cached as a failure for the whole Studio session.** Wait for `moderationState = Approved` (poll the assets API) BEFORE putting the ID on anything; if it already failed, upload a fresh copy.
- **The torso SurfaceAppearance did not render in Play (plain grey) even with fetch status Success**, while arms and legs did. The torso uses the classic `TextureID` (like the catalog bundles); `ArmourKit.Apply` sets those parts and the torso body colour to white, or the texture is tinted by skin colour. Torso glow is baked into the colour (no bloom).
- The dark wedge on the chest in Blender renders is the head's shadow from the render light, not a texture bug.

## Why Korblox still wins (v6)
Later answer from the owner: "korblox models are not blocky, thats the main reason" (v7).
1. Our colours read muddy in Studio's light (beige-grey on grey); Korblox is near-black with bright trim and crystals = high contrast.
2. No carved pattern bands; our surfaces are plain.
3. No single strong focal design on the chest (our gem is small).
4. Our crystals are small and thin next to Korblox's.
Noted at v5: texture density is low at Studio zoom (one 1024 per region); not checked on a phone.

## Next (in order, as of v6)
1. Higher contrast: darker stone body + pale sandstone trim bands on every plate edge as real geometry (not only paint).
2. Carved pattern band on collar, belt and skirt; a bigger carved chest emblem with the gem.
3. Bigger crystals (still symmetric, top below the head top).
4. Try a ChatGPT hand-painted texture sheet for the stone surfaces (the owner's pipeline) instead of procedural paint; a 2048 torso map if Roblox allows it.

## History
- v5 (12 Nov, 03:20-03:45; Studio version 9, not published): proportions fixed against real bundles (v4 had wide hips): no hip flare, slimmer closer legs, arms straight down, three overlapping rounded stone lames as pauldrons (mirrored), tapered forearm gauntlet with wrist cuff and elbow rim (fist ~0.8), fewer cracks. Files `Art\Stone\stone_v5.py`, `stone_v5_paint.py`; pictures `Art\Stone\stone_v5_bundle_proportions.png`, `Art\Stone\v5\studio_stone_v5_vs_bundle.jpg`, `studio_stone_v4_vs_bundle_before.jpg`. Assets: model `137859819763218`; Torso colour `116778631356359` / glow `114580731849324`; Arms `125055424923198` / `115752952221635`; Legs `130172701288575` / `122944050653881`. Older v4/v5a uploads are unused; the welded v4 template is in `ServerStorage.StompEvolution.Raw.Stone_v4_welded`. Its gaps (dark under-suit on chest and upper arms, plain outline) led to v6.
