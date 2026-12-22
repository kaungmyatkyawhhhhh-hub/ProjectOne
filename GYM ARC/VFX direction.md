---
tags: [gymarc, vfx, direction]
date: 2026-12-22
owners: auras + reveals + growth + boss moments = VFX lead; lifts + North Star = lifting
---
# GYM ARC VFX direction: "LOADED"

**Idea:** power is weight. An effect looks like iron being loaded onto you: a heavy shape arrives, locks in, and heat comes off it. Never "light around a person".

**Why the old ones read generic (code read, 22 Dec):** all 10 rolled auras are one recipe (twinkles + flame shell + thin spiral trails + outline) with the colour changed. Rarer = more layers of the same soft glow, so no aura has a silhouette. The shapes the owner liked (7 Dec lift meshes) were the opposite: a fat teardrop flame, chunky slabs, hard edges.

**Tried and dropped (22 Dec, offline render):** one big flame mantle behind the body. With an ink outline it looked like a tent, without it like a row of bananas. Single tongues low at the feet work; the metal back piece carries the silhouette.

**The test for every effect:** fill it solid black. Can you still tell which effect it is, and that it is from a gym game? If not, the shape is wrong; colour won't save it.

> **22 Dec, first hero test (v4624): LOADED did not win.** Living Legend old vs new, blind: worn 6.75 vs 6.25, roll 5.5 vs 5.75 ([[setup]] in Art/VFX/loaded/compare). Raters like the back-piece silhouette and miss the energy. Until a second hero wins: don't roll this style out. FLAME TONGUE is out as a foot effect, and "no glow" becomes "light only from the object".

> **Same day, lifting's North Star lift kit lost too** (as reported by lifting: ChatGPT 6.5 new vs 7.8 old, Gemini 5 vs 6; [[2026-12-22 North Star lift v3 vs v2 (blind)]]). Solid hard-edged gold read as a sticker on the floor and tires the eye when it repeats every second; the see-through ring won on premium and calm. So: solid meshes only for worn pieces and rare moments, see-through light for anything that repeats. Inserting: `insert_asset` can turn a model (about 41.6 degrees around Y), and new meshes need `ContentProvider:PreloadAsync` before a capture.
>
> **22 Dec, second round: both second versions won.** Living Legend v2 (one solid back plate, light pouring out of its rim): worn 6.25 vs 5.0, roll 6.25 vs 3.5 (4 blind Gemini chats, [[result]] in Art/VFX/loaded/compare2). Lifting's North Star lift v4 (as reported by lifting): Gemini 7 vs 6, agent 6 vs 4.5. **So the rule for the rollout: a solid shape AND light that comes out of it.** Weakest parts left (round 3): the flat laurel wreath and the plain title words. A rebuilt, brighter build-up only tied (compare3/result.md), so the old one stays, with its loading and cut-off faults repaired. **Claude rates VFX, not Gemini (owner, 23 Dec).**

## 1. Shape language (4 shapes, nothing else)
| Shape | What it is | Use |
|---|---|---|
| **ARC** | a thick, BROKEN plate arc (150-300°, never a closed ring), bevelled like a weight plate, one end clipped at 45° (the LOADLINE corner) | the signature: behind the back on auras, on the floor for hits |
| **FLAME TONGUE** | fat teardrop with one curled tip, 2 hard tones + bright edge, no blur | energy: rises from the feet and back |
| **CHIP** | knurl diamond, 2:1, hard edge | every small particle (replaces sparkles, dots, stars) |
| **CHALK** | lobed puff, 2 tones, uneven lobes | contact, dust, the settle |

- An aura's THEME changes how the arc is made (forged steel, cut gem, ice, trophy gold), not which generic icon floats about.
- North Star keeps its own 8-point star as centrepiece, on the same rules (hard edge, white core, gold trim).
- **Hero meshes from the next aura on (22 Dec, 3D skill section 1e):** start from the one-page seven-panel sheet (hardest feature exploded as a sum, one reusable piece to copy), then two polish passes. Baked shadows only on solid, lit parts, never on Neon or glowing ones. No black outline.
- **Banned:** plain closed rings, sunburst rays or spikes, soft round glow as the main shape, default sparkles, thin spiral trails, icon stickers, emblem pops.

## 2. Colour
Three values per effect: **core** (near white, at most 10% of the area), **body** (the saturated hue, about 60%), **edge** (the same hue, dark, about 30%). The dark edge makes it read in our bright gym. One accent hue at most.

| Tier | Core | Body | Edge | Finish |
|---|---|---|---|---|
| Common | #FFF1DC | the aura's hue | hue at 45% value | flat |
| Rare | #FFFFFF | the aura's hue | hue at 40% | flat, brighter edge |
| Epic | #FFFFFF | hue | hue at 30% | two-tone |
| Legendary | #FFFFFF | hue | dark metal #2A2622 | metal / gem material |
| Mythic | #FFFBEA | hue + one accent | dark metal #1E1A16 | polished metal, lit inlay |

Gold is #FFC24A body, #FFF3C8 core, #8A4B12 edge. North Star: gold plus ice #B5E8FF. UI rarity colours are unchanged.

## 3. Timing curve
| Beat | Small (equip; reps see below) | Big (spurt; set end see below) | Reveal (Legendary / Mythic) |
|---|---|---|---|
| **Anticipation**: shapes pull IN and dim, no flash | 0.06 s | 0.20 s | 0.8 / 1.4 s |
| **Hit**: full size in 1-3 frames, 10% overshoot, sound on frame 0 | 0.05 s | 0.08 s | 0.10 s |
| **Hold**: nothing moves | 0.03 s | 0.08 s | 0.25 s |
| **Settle**: ease out, shape breaks into chips, chalk falls | 0.20 s | 0.50 s | 0.9 s |

- **Lifts (rep, critical, set end): anticipation is 0.** The push is the anticipation; hit and sound land on the lockout frame. A rep is hit 0.05 + hold 0.03 + settle 0.20 = 0.28 s, always under 0.3 s.
- Hit = Back/Quint Out. Settle = Quad In on transparency. Never linear.
- Things leave by **shrinking or breaking**, not only by fading.
- Idle auras move slowly and heavily: the arc turns 12-20°/s, with a small "clunk" of 8° every 4 s. Nothing orbits fast.

## 4. Tier ladder: one new thing per step, each visible in the silhouette
| Tier | Adds | Meshes | Emitters | Live particles, own / others / phone | Light |
|---|---|---|---|---|---|
| Common | flame tongues at the feet, to the knee | 0 | 1 | 8 / 4 / 4 | 0.8 |
| Rare | + chips; tongues to the hip | 0 | 2 | 14 / 7 / 7 | 1.0 |
| Epic | + tall tongues that reach the shoulders' outside | 0 | 2 | 20 / 10 / 10 | 1.3 |
| Legendary | + the ARC behind the back, in its material | 1 | 2 | 22 / 11 / 11 | 1.6 |
| Mythic | + a second, counter-turning arc with a lit inlay; the arcs LOCK together on Burst | 2-3 | 3 | 26 / 13 / 13 | 2.0 |

- Meshes: up to 1,200 triangles each. Exclusives use the budget of their own tier and get their own arc.
- Lifts (lifting's half): rep = 1 mesh + 6 particles; set end or crit = 2 meshes + 16 particles; at most 2 textures on screen each.
- Graphics 1 and phones: **meshes stay, particles halve.** The silhouette must survive with zero particles.

## 5. Hard limits
- At most 2 flashes a second; full-screen white never above 45% opacity.
- Nothing in front of the face, bar or HUD. Arcs sit BEHIND the body, up to 1.9x the shoulder width.
- ReducedMotion: arcs stand still, no flash, no particles, no shake.
- Reveals can be skipped with a tap. Every effect removes its own parts (Doctor REVEAL must pass).
- Clothed bodies in every picture.

## 6. Art list
| Asset | Type | Who | Used by |
|---|---|---|---|
| `tongue_4x4` | flipbook, 16 frames, white 2-tone + edge, tinted in game | lead | all auras, reveals, growth |
| `chip` | single, knurl diamond | lead | everything |
| `chalk_4x4` | flipbook: burst, hang, thin out | lead | hits, landings, set end |
| `legend_back` | Blender mesh: broken plate arc + champion's wreath (each Legendary+ aura gets its own back piece) | lead | Legendary+, boss title card |
| `arc_floor` | flat broken arc, Blender mesh | lead | growth, boss, lift hits |
| `star8` | mesh or texture, 8-point | lifting | North Star |
| lift-only shapes | as needed, same 4 shapes | lifting | LiftKits |

Files: `GYM ARC/Art/VFX/loaded/` (sources, renders, `ids.md`). Shared ids go in `ids.md`; use those instead of uploading twice.

## 7. How we decide
Hero first: **Living Legend** aura and its roll reveal. Old against new, blind, same camera and light, frame strips, order hidden. New wins: roll it out tier by tier. New loses: change the premise, don't polish. An old effect that beats its replacement stays.

- **23 Dec (v4683):** Elemental = half basalt, half ice back piece (LoadedAura look `elemental`). Two-sided looks use `falls = {left, right}`, per-part heat colours and turned light sheets. Both Mythics are done; next Forged, Gemstone.
