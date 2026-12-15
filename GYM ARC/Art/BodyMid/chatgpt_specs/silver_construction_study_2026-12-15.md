# How Silver's Gym muscle bodies are built (study, 15 Dec 2026)

**Sources:**
- my own close look at the 1-hour play frames l3, l9, l11, l19, s25, s41, s48, s93, s94;
- refs 1 (Iron Vik) and 2 (Mammoth/Silver);
- a fresh ChatGPT temporary chat ("senior 3D character artist"), which reached the same reading independently.

The owner rejected v11-v17 ("nothing like Silver's Gym"). The root cause is the construction method, not the numbers.

## What we did wrong (v11-v17)
- We sculpted **one anatomical bodybuilder** (smooth-min SDF, k .05-.25, superellipsoid p 2.1-2.5), then warped it down onto the Blocky boxes.
  - The result is melted, superhero-clean anatomy.
  - The blend radius rounds off the boxes, so the flat Blocky faces disappear by GS5.
- We made muscles big and few, with soft shallow grooves.
- We tuned percentages from blind ratings without changing the method. Scores stuck at 7.0-7.4.

## What Silver's Gym actually does (seen in the frames)
**Low level (l3/l9/s25/s94):**
- Stock Blocky boxes stay completely unchanged: flat faces, square corners, stock size.
- Muscles are **separate small pebble-shaped lumps pushed into the box faces**:
  - each lump is a squashed, slightly irregular ellipsoid, smooth-shaded with no fibres;
  - about 55-75% of each lump is buried in the box;
  - the line where lump meets box is **hard, with no blend**, and there is a dark contact shadow under each lump.
- **Pecs** = 2 rounded-square pillows (about 0.43W x 0.28H of the torso box).
- **Abs** = a few small pebbles low on the belly (sometimes 1 wide oval belly lump), plus tiny dots on the box.
- **Arms** = 4-6 pebbles per arm on several faces (delt cap, 1-2 biceps, triceps, 2-3 forearm), each 0.2-0.35 of the box width, spaced apart with flat box showing between them.
- **Legs:** small lumps at the bottom of the thighs and on the shins.
  - The **shorts are the same leg lumps coloured black** (lumps show under the cloth); they are not a separate smooth garment.
- The patch note "FIXED no more spots/holes in muscles" is consistent with separate intersecting muscle meshes.

**Giants (Iron Vik, Mammoth, Silver):**
- The same system, scaled up: dozens of **overlapping inflated rock/cushion masses** that swallow the boxes (0-5% flat box left).
- In each group there is one dominant mass, 1-2 secondary masses (45-65% of its size) and filler masses (20-35%). Never equal sizes, which reads as grapes.
- Creases are **deep and narrow**: about 8-18% of the smaller blob's diameter deep and 2-5% wide, with local blend only 1.5-4% of the diameter and AO darkening of 25-40%.
- Each mass is smooth inside, with only broad 6-12% shape wobble.
- Arms are as thick as the torso. Forearms are huge. Thickness grows far faster than height.
- The head stays stock and small.
- Mass counts per side:

  | Group | Masses |
  |---|---|
  | Delt | 3-4 |
  | Upper arm | 5-6 |
  | Forearm | 4-6 |
  | Pec | 2-3 |
  | Side torso | 4-6 |
  | Mid-back | 3-5 |
  | Thigh | 4-5 |
  | Calf | 2-3 |
  | Abs (total) | 6-8 |

## The correct build method (v18 onward)
1. **Keep the R15 Blocky boxes as real, unchanged geometry.** Never blend into them.
2. **Each muscle = a list of blobs:**
   - each blob has: parent part, anchor on a box face, base radii, rotation (8-22°), group (primary/secondary/filler), activation threshold, noise seed, and noise amplitude (4-12% of its radius, 2-3.5 waves per diameter);
   - each blob is an icosphere ellipsoid with low-frequency displacement.
3. **Growth per blob:** `scale = max * smoothstep((g - act) / (1 - act))`.
   - Activation thresholds: primaries 0.08-0.15, secondaries 0.2-0.35, tertiaries 0.4-0.55, fillers 0.55-0.75.
   - A blob starts fully inside the box and emerges as it grows. Its buried depth goes 72% → 20%, and its centre moves out along the face normal.
   - The muscle level (from the per-muscle levels) drives g for that muscle's blobs. The Growth Spurt drives only height: 5'0" to 6'6" (owner rule, not ChatGPT's 1.2).
4. **Union:**
   - stages 1-3: separate intersecting meshes, or a hard SDF min (k = 0);
   - late stages: local smooth radius of 1-4% of blob diameter at most. **Never a global smooth union.**
5. **Paint:** AO in the contact creases only; no painted outlines; smooth skin, roughness .55-.70.
6. **Shorts:** the thigh boxes and their lumps tinted dark grey/black, with a waistband line.
7. **Arms hang straight down against the body.** Thickness targets at the top stage:
   - shoulder span 2.5-3x the starter span;
   - arm thickness 3-4x;
   - torso depth 2.5-3x.

## 1:1 accuracy method
- **Build ONE arm first** (ChatGPT's advice). Validate the 6 stages front, side, back and three-quarter before doing the torso and legs.
- **Match the camera.** Render our body with a camera posed like the reference frame (l9 = arm close-up from behind-right; s94 = front menu shot; ref 1 = Iron Vik on the bench). Put the two side by side, then run the pixel-check skill.
  - Blender shows background references only in ortho/camera views, so use the camera view with the reference as background at about 50% opacity.
- **Compare silhouette and lump count, not "a score":**
  - count the lumps per face in the reference and in ours;
  - measure the lump size as a fraction of the box width;
  - check that the flat box is visible between lumps.
- Only then run a blind review.
