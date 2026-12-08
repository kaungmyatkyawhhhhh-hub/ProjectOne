---
tags: [gymarc, research, vfx, north-star]
---
# Claws v3 study: Blade Ball claw close-up (8 Dec 2026, worker lift-fx)
Owner on our v2 side by side (verbatim): "the blade ball one looks sharp quality, not blurry, high details and it even shows the tiniest bit of details and also the vfx quality is nice. our one dont even have the sharp tip spike with vfx looking nice".
Source: `Research/bladeball_2026-12-07/owner_ref_bladeball_vfx_wings.webp`, zooms in `study/z_lowleft.png` (lower claw, 2x) and `study/z_topright.png` (upper claw tip + trail).
Earlier full study: [[Study - Blade Ball spider-blade VFX (limited aura bar)]].

## What the close-up really shows
**Leg (spine), 3 segments:**
- **Root plate:** a wide, flat, faceted shield at the back, with 2-3 THORN spikes on its outer edge (a bat-wing edge).
- **Upper segment:** a hexagonal-section bar with 2 raised BAND RINGS (joints) about 1/3 and 2/3 along. Each ring is a slightly wider short collar.
- **Forearm:** thinner, with a small kink and a flange spike on the outer side.
- **Faceted, flat shaded,** saturated dark violet, with lighter facets where the light hits. Not glowing.
- **A thin bright WHITE OUTLINE** runs along the silhouette edges of the segments (1-2 px). This is the "crisp" read: dark body, white hairline edge.

**Mount:** a blocky angular head (like an axe socket) where the forearm meets the blade. Darker, with a small spike on the back.

**Blade:** a CRESCENT scythe, about 1.2x the forearm length, curving back and down.
- It has a thick base at the mount and tapers to a NEEDLE TIP: a real point, thinner than 1 px.
- The body is a translucent violet-lilac gradient: light near the core, deeper toward the outer edge.
- A **WHITE-HOT CORE STRIPE** runs along the inner (concave) edge, from the mount to about 70% of the length. It is the brightest thing on screen (pure white, clipped).
- A darker violet RIM runs along the outer (convex) edge.
- Small NOTCH teeth sit on the back edge near the mount (2 small spikes).

**VFX on the blade:**
- **Afterimage streaks:** 3-4 thinner, fainter crescent copies fanned behind the blade (each copy lower alpha), with fine speed-line wisps at their tips. They read as motion even when still.
- **Light rim glow:** a faint lilac haze only right around the blade (no big bloom ball).
- No particles visible in the still frame; the crispness comes from the hard geometry + the white core + the white outline.

## Why ours lost (v2)
- Our pieces were stretched spark diamonds. No segments, no outline, no core stripe, no needle tip: they read as soft lozenges ("blurry").
- No afterimage streaks and no bright core: nothing "VFX" about them.

## Our version (North Star colours)
- **Spine:** crimson / dark red faceted segments (#5A0A16 body, lighter facets #8E1A2A), gold band rings at the joints, a root thorn shield, a thin white-gold outline (a Neon hairline shell or edge strips).
- **Mount:** dark gold socket block (#6B4A12).
- **Blade:** gold-to-white crescent with a needle tip. The core stripe is white (#FFFFFF) along the inner edge, the body warm gold (#FFD45A to #FFF1C8), and the outer rim a thin dark gold (#B07A10). Neon, with a crisp emissive texture so the stripe and rim stay sharp.
- **Afterimages:** 2-3 thinner crescent copies behind, at alpha 0.6 / 0.35 / 0.2 (meshes, not sprites).
- **VFX:** small sharp 4-point spark particles off each tip, a thin Trail along the blade edge when it moves, and short lightning crackle Beams on rep/crit. All crisp textures, LightEmission 1, small sizes.
- **Budget:** each claw (spine + mount + blade) at most 250 tris, plus the afterimages.
