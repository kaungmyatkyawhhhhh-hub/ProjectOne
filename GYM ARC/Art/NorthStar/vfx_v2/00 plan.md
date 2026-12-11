---
tags: [gymarc, plan, vfx, northstar]
date: 2026-12-10
---
# North Star VFX v2: plan (north-star, 10 Dec 2026; NEXT UPDATE, not the v3595 publish)
Founder order: study, then a redesign as low-poly Blender MESH VFX with timing keys (roblox-3d-model-from-sheet strictly: Gemini sheet + build spec first). Replace the 2 spinning stars entirely. One hero idea, readable on phone, no more than 3 flashes a second. It must work with the serpent and the new lifting unleash. Show a render / turnaround sheet to the founder BEFORE any Studio work.

Study: [[01 study - top auras]].

## Hero idea: the POLARIS COMPASS
One big faceted 8-point compass star (the North Star itself) floats BEHIND the upper back, inside two thin tilted armillary rings, like a gyroscope.
- **Who does what:** the serpent is the creature (it coils on the shoulders and circles when lifting); the compass is the emblem behind it. One hero, one companion.
- **Shape:** 4 long rays (N/E/S/W, N longest = the "north" star) + 4 short diagonal rays, faceted, a gold body with an ice-white core gem.
- **Size:** about 1.6x the shoulder width. Centre at the shoulder blades, 0.9 studs behind the back, so it never covers the face from the play camera.
- **Rings:** 2 thin flat bands (not beams, not ribbons; the owner called the old ribbon ring ugly) at 70 and 110 degrees tilt, with small notch marks like a compass bezel.

### States (timing keys, as in the lift VFX)
| State | Star | Rings | Other |
|---|---|---|---|
| Idle | turns 1 rev / 12 s, breathes 0.97 to 1.03 scale over 3 s | counter-rotate slowly | nothing else |
| Lifting (a rep in the last 1.5 s) | glows a step brighter, rays extend +15% | spin up 3x | the serpent's steady glow (v3595) |
| Unleash (every 2.5 s while lifting, synced with the serpent's unleash) | ray tips flare: 8 shard blades shoot out 1.2 studs and come back (0.35 s) | one ring pulse | a compass sigil stamps on the floor (ring + 8 ticks), fades 0.6 s |
| Crit | full flare: star scale 1.0 to 1.35 to 1.0 (0.5 s), shard blades to 2.5 studs | both rings snap flat into a halo for 0.4 s | big floor sigil, 1 flash |

- Flash budget: 1 flash per unleash (0.4/s) + crit. Never more than 3 a second.

### Pieces (one Blender object each; names = MeshPart names)
| Piece | What it is |
|---|---|
| NSC_Star | gold body, faceted |
| NSC_Core | ice-white gem, in the middle, proud of the body |
| NSC_RingA, NSC_RingB | thin bands with notches |
| NSC_Shard | one ray-tip blade, cloned 8x in code |
| NSC_Sigil | floor ring with 8 ticks + N mark, flat |

Budget: under 1,500 tris in all. Low-poly faceted props style (6-8 sides), flat colour + Neon only on the core and shards.

## Steps
1. **Gemini sheet** (owner's Chrome, gemini.google.com; ChatGPT if Gemini stalls).
   - Attach as style refs: `LiftFX/sheet/liftfx_sets_sheet_chatgpt.png`, the serpent's sheet (`NorthStarDragon`), and a render of today's North Star.
   - Ask for a turnaround (front / side / back-on-a-figure) + an exploded view (each piece labelled) + the 4-state timing strip, on flat magenta #FF00FF.
   - Then ask Gemini for the numeric 3D Build Specification (sizes in studs, ray lengths as % of the span, tris budget, piece list).
   - Save: `vfx_v2/sheet/`, `vfx_v2/sheet/build_spec.json`.
2. **Trace + build** in Blender headless: `vfx_v2/build_polaris.py`.
   - Gates: silhouette IoU >= 0.85 per piece against the sheet; parts' share of the length +-3% of the spec; no open edges; normals outward (the gold-inside-out lesson from v1).
3. **Renders for the founder:**
   - turnaround sheet `vfx_v2/gate/turnaround.png`;
   - a 4-state strip on a stand-in figure WITH the serpent mesh draped (to show they read together) `vfx_v2/gate/states.png`;
   - a phone-size crop.
   - STOP: the founder judges before any Studio work.
4. **After the founder's OK (a Studio hold):**
   - upload (3D Importer, group);
   - NorthStarFX: remove the 2 spinning stars + their trails;
   - add the compass on the timing keys;
   - hook the lifting state + unleash to DragonAura's lastRep / unleash (one clock, so they hit together).
   - Stand + Store preview + wearers. Compile-check, save, no Play test (owner tests).

## Don't
- No beam ribbons or flat band loops (the owner's "ugly ring", removed in v3558).
- Nothing in front of the face from the play camera.
- No per-rep flash.
- No sprite-card stars as the hero.
