---
tags: [gymarc, research, vfx, limited-aura]
---
# Study: Blade Ball spider-blade VFX (owner reference, 7 Dec 2026)
Source: `owner_ref_bladeball_vfx_wings.webp` (owner). Founder: this is the bar for limited-aura VFX.

## What is really in the picture
- **6 legs** from the upper back: 3 per side, fanned **up / out / down** (about +55°, +5°, -40° from horizontal), mirrored left-right. Seen from behind they span about **2.5x the shoulder width** and about **1.6x the body height**. That makes the silhouette, not the body.
- **Each leg = 3 hard segments**: a thick root at the spine, an elbow kink, a thinner forearm. Faceted dark violet (#3A1FB0 to #5A2BE0), low-poly with sharp spiky flanges (thorn edges). They look like a 3-bone chain.
- **Each tip = a crescent blade** (a scythe arc about as long as the forearm), curved back, whiter than the leg. The core edge is **white-hot** (#FFFFFF into #E7C8FF) with a lilac glow fading out (Neon + a soft halo shell).
- **Trails** behind each blade: 2-3 fading lilac ghost copies or a Trail, sweep-shaped. They show the motion.
- **Lightning crackle**: thin white-violet zigzags along the legs (bright outline on the segment edges plus short Beam sparks). It gives the "electric" read.
- **One hue** (violet), with value contrast only: dark body, bright edge, white core. No second colour.
- **Motion** (from the shape and trails): slow sway / breathing of each leg, out of phase, with the blades twitching. Probably idle bob plus a snap pose on ability.

## Why it works (rules for our limited drops)
1. Big **3D silhouette** attached to the body, wider than the player: readable at 60+ studs and in a crowd.
2. Hard low-poly mesh shapes, not a particle haze (our owner's favourite style: mesh VFX, see [[vfx-as-blender-meshes]]).
3. A **bright core edge** on a dark body gives contrast against any background (sky, snow, gym).
4. One hue and value steps: premium, not a rainbow.
5. Constant gentle motion plus 1 accent (crackle, blade twitch) so it is always alive.

## How we would build it in GYM ARC
- **Model:** roblox-3d-model-from-sheet. Exploded sheet with ROOT, UPPER, FORE, BLADE, BLADE_EDGE (Neon), GLOW_SHELL per leg. One leg modelled, mirrored and rotated into 6 (instances, not 6 unique meshes). Budget: leg about 120 tris + blade 60 + edge 40 + shell 40, about **260 per leg, about 1.6k for 6**. Same as the Frost Titan kit (2.1k).
- **Attach (recommended): client-side CFrame rig, NOT welded parts.** Same pattern as FrostTitanFX / NorthStarFX:
  - each client builds the rig locally for nearby wearers (server only sets the `Aura` attribute), anchored, CanCollide/CanQuery/CanTouch off, Massless;
  - every RenderStepped: `UpperTorso.CFrame * backOffset * legPose(t)` per segment (3 CFrames per leg, 18 + 6 blade CFrames). Forward-kinematics in code = sway for free (sine per joint, per-leg phase), no Motor6D/physics, no network.
  - Why not Motor6D/WeldConstraint to UpperTorso: welded parts replicate, add mass/physics to the character, fight the giant-body scaling, and every other client pays for the replication. Anchored local parts cost nothing on the network, and LOD can hide them.
  - Alternative if we want it skinned: one skinned MeshPart with a 3-bone chain per leg (like the Santa hat wiggle), welded once and Bone.Transform set every RenderStepped. Fewer parts (1 vs 30), but the Animator clears Bone.Transform each frame (see the Santa hat lesson). Fine, but harder to tune. Pick the CFrame rig for drop 1.
- **Scale with our giant bodies:** size everything from the body height H (as FrostTitanFX: `H` = root-to-head height). Back offset = 0.12 H behind the UpperTorso, leg length about 0.55 H. A 7'0" giant gets proportionally huge legs. Clamp so the blades stay under the ceiling indoors (gym roof 16 studs: lower the up-legs when `floorUnder` finds a roof within 1.2 H).
- **Glow:** Neon edge + a 1.15x Neon shell at T 0.75; ONE PointLight per wearer (on you; others only within 45 studs), not per blade.
- **Trails:** Roblox `Trail` between 2 Attachments per blade (6 Trails, lifetime 0.25 s, width ramp), only for you and the nearest 2 others. Lightning: 2-3 Beams with a zigzag texture, randomly re-pointed every 0.1-0.2 s, near LOD only, off with Reduce Motion.

## Cost per player (estimate)
| | You (full) | Others near (<45 st) | Others mid (45-90) | Far |
|---|---|---|---|---|
| Parts | ~30 (18 seg + 6 blade + 6 shell) | 30 | 12 (6 blades + 6 fore, legs simplified) | 0 |
| Tris | ~1.6k | 1.6k | ~0.7k | 0 |
| CFrame writes / frame | ~30 | 30 | 12 | 0 |
| Lights / Trails / Beams | 1 / 6 / 3 | 0-1 / 6 (nearest 2) / 0 | 0 | 0 |
- In a 12-player server with the Frost LOD cap (full for the nearest 3 on PC / 1 on phone), the worst case is about 4 full rigs = ~120 CFrame writes + ~6.4k tris: about the same as one Frost Titan crowd. Use `workspace:BulkMoveTo` for the writes.
- Low Graphics / low-end / Others' Auras Off: you get blades + fore only, no trails/lightning; others none. Reduce Motion (Theme.ReducedMotion): half-speed sway, no lightning flicker, no blade twitch.

## Open questions for offer-design
- One-hue colour per drop (violet here; ours could be gold "North Star", ice, ember)?
- Does it snap to an "attack pose" on a lift / CRITICAL (like the Frost lift kit)? That is the best moment to show it off.
- Wearers in the Store preview: the stand avatar needs the same rig (like the North Star stand copy).
