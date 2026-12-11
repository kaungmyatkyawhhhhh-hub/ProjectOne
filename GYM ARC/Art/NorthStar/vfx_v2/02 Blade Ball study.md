---
tags: [gymarc, vfx, study, northstar]
---
# Blade Ball skin VFX study (10 Dec 2026, worker north-star)

Owner: "make vfx like blade ball skins for north star aura and serpent". Watched in Chrome as frame grids (muted, frames only, no download; sound not studied):
- [BEST NEW Swords in Blade Ball!? - Update Showcase](https://www.youtube.com/watch?v=xGIJLN_cLVg) (official Blade Ball channel, 10K views). Sakura limited set: thorn sword, Cherub, the pink dome explosion, a red ring explosion.
- [INSANE New Limiteds! - Update Showcase](https://www.youtube.com/watch?v=x4jVz4EjWEw) (official, 6.7K). Angel-wing sword, Neo-Neko pack, a cloud explosion, a white tiger with ice trails, a star-flash hit.
- [BEST SWORDS IN BLADE BALL! - Update Showcase](https://www.youtube.com/watch?v=5E4tYNtntFc) (official, 4.5K). Primordial Blade / Lance: crimson crystal + neon core, a vortex explosion.
- [Spending $8.4M On The SERAPHIM Sword](https://www.youtube.com/watch?v=n6PhTOQpstA) (Foltyn, 1.1M): mostly facecam, little usable VFX. Skipped.

## What makes them read as EXPENSIVE (seen in the frames)
1. **A solid hero mesh with a dark body and a NEON core.** Primordial Blade = deep crimson faceted crystal with a hot-pink/white neon spine. Thorn sword = a black thorny body with pink neon edges. The dark body gives the neon something to glow against. Never all-bright.
2. **Two-tone glow: a white-hot core, a saturated colour, then a darker edge.** Every slash ring, dome and vortex is white in the middle, saturated pink/red around it, and a darker red/magenta rim. Some add a thin complementary rim (cyan on the pink vortex, 199 s).
3. **One theme carried through EVERY layer.** Sakura set: pink trims + petal particles + pink dome + 4-point sparkle stars. Cloud set: white puffs + pastel stars + a white comet trail. Primordial: crimson + pink-white + one ice-blue accent (the tip streak). Nothing off-theme.
4. **Idle is always alive, but small.** A pulsing 4-point lens sparkle at the blade tip (Primordial 143 s); a few petals drifting off the sword; a short ice streak trailing off the tip. 3-6 small things moving, nothing big.
5. **Motion leaves TRAILS.** Swings leave a crescent ribbon (thick → thin, fades in ~0.4-0.6 s). The dash leaves a long curved comet of puffs + petals (x4j 233-236 s). The tiger leaves cyan speed streaks. Trails make speed readable on a phone.
6. **Wisps / ribbons wrap the hero.** Angel-wing sword (209 s): thin white-pink ribbons curl round the blade and the arm. Primordial: red cloth ribbons + sparkle dust.
7. **The big moment = anticipation → burst → linger** (frame-timed):
   - **Anticipation 0.3-0.5 s:** a small glow builds at the source, a few sparkles converge (xGI 328-329 s, 5E4 198-198.5 s).
   - **Burst 0.1-0.2 s:** ONE white 4-point star flash with a horizontal lens streak (x4j 234 s, xGI 329.5 s), then the big shape: a dome (pink, see-through, textured), a vortex ring (spinning, white-hot inside, dark rim), or a ground shockwave ring.
   - **Linger 0.8-1.5 s:** the shape fades from the inside out; sparkles and petals keep drifting and shrinking; a ground ring stays a moment.
   - One flash per burst. Never strobing.
8. **4-point stars everywhere.** Sparkles are 4-point lens stars (white core, coloured tips), not round dots. That is the "Blade Ball look", and it matches our own North Star (a 4- and 8-point star) perfectly.

## Applying it to the North Star (our art, no copied design)
Theme = **North Star at night: polar gold + ice-white starlight + candy red** (the serpent). Layers, each in the theme:

| Layer | Compass | Serpent | Roblox build |
|---|---|---|---|
| Hero mesh, dark + neon | gold star; the DEEP gold #8A5A12 halves darken so the white Neon gem / ray-tip glints pop | red/white body (unchanged), Neon star tail | MeshParts (Blender) |
| Soft glow behind | a large faint gold-white disc glow behind the star (Neon, 85% see-through, no bloom spam) | none | 1 MeshPart (flat disc) |
| Idle sparkle | a 4-point lens glint pulsing on the N ray tip every ~1.2 s | 4-point sparkle dust off the head while circling (2-3/s) | Tail_Glow star mesh clones (already pooled in DragonAura) |
| Trails | thin gold→white Trails off the 4 long ray tips when the star turns (lifetime 0.35 s, width 0.25→0) | a gold→mint→transparent Trail along the tail third (lifetime 0.5 s) + the existing tail-star trail | Trail between 2 Attachments |
| Wisps | 2 thin white-gold ribbons orbiting the rings (Beam, curve, 1.5 s per lap) | one energy wisp spiralling up the body on the crit rear-up | Beam (CurveSize) / Trail on an orbiting Attachment |
| Dust | slow gold + ice sparkle dust drifting off the rings (4/s mine, 1.5/s others) | dust off the head | ParticleEmitter, 4-point star texture (ours) |
| UNLEASH burst (every 2.5 s while lifting) | anticipation 0.3 s (the core brightens, the shards slide in) → ONE white 4-point flash + horizontal streak → a gold shockwave ring on the back plane (0 → 2.2× in 0.35 s, fades) → 8 shards fly 1.5× further (1.8 studs × scale) and back → lingering dust 0.8 s | the serpent's own unleash stays as it is (star flash + spark ring), timed to the same clock | flash = Neon star mesh; ring = the Ring A mesh scaled; shards = NSC_Shard |
| CRIT | rings snap into a halo (60% see-through over the head) + a bigger shockwave + floor sigil fades in 0.15 s, out 0.6 s | the rear-up gets an energy wisp; the roar = a burst (flash + ring of sparks; exists) | same parts |

Rules: max 3 flashes a second (unleash 0.4/s + crit); the owner's own aura at full strength; other players at 40% particles and no trails past NEAR_DIST; low graphics halves particles and drops wisps; everything sits behind the back or round the serpent (nothing in front of the face).
