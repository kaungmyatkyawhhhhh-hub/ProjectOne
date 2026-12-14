# Silver's Gym body study from YouTube (14 Dec 2026)

Owner: our v6 SDF giant "looks so bad", so go study Silver's Gym videos.

Videos watched in Chrome (frames only, no download):
- "Roblox Silvers Gym lets play and many Codes" (youtube.com/watch?v=l7uSH-Svt40). A shirtless mid-level player, close-ups at 6, 17 and 63 s.
- "Trying to get to get max level (40) in Silver Gym" (vAa2-Kmo3n0). Low resolution, and the player wears a suit.
- "Part one of maxing everything in silvers gym" (-gITW5TS5z4). Mostly bench press from behind.
- Plus our older `Art/BodyMid/sheets/ref_giants.jpg` (Mammoth and Silver NPCs).

Frames are in `Art/BodyMid/silvers_study/`.

## What their bodies really are

1. **A few huge, simple masses, not many muscles.**
   - Mid level: the torso is one rounded box. Each delt is a giant rounded BLOCK sticking out past the chest, about 1.5 head widths per side. The arms and legs are chunky rounded boxes.
   - It is the Blocky R15 avatar puffed up with big soft bevels, so it stays on-brand with the Blocky head.
2. **The small detail is painted, not modelled.** The abs, the pec line and the six-pack read from texture shading (light bellies, soft dark lines), on a flat front.
3. **Giants (Mammoth, Silver).**
   - About 10-14 huge, smooth, OVERLAPPING masses: boulder delts bigger than the head, trap humps, a pec slab, side abs stacked like cushions, arm boulders.
   - Deep dark creases appear ONLY between the big masses, darkened in the texture (baked AO).
   - The surfaces are very smooth, with no bumps inside a mass.
4. **Silhouette:** shoulders about 3x the head width, the waist small and boxy, the legs short and chunky. The silhouette reads first, the detail second.
5. **Material:** matte, soft light, a warm skin tone with a slightly darker tint in the creases.

## Why our v6 SDF giant looks bad

- **Every small muscle is geometry.** That gave 120 bumps of similar size, so it reads as a bag of balloons, with no hierarchy of big and small forms.
- **It isn't Blocky.** Its anatomy-blob style doesn't match the Blocky head, hands and feet.
- **No darkened creases.** The flat skin colour leaves the creases weak in soft light.

## Rebuild plan (what changes)

- **Geometry is only the big masses, merged within each group:**
  - torso box;
  - pec slab;
  - traps;
  - delt boulders;
  - upper-arm and forearm masses;
  - lats wing;
  - glutes;
  - quad mass;
  - calf.

  Give them rounded-box shapes (superellipsoid exponent about 3-4, not 2) and big overlaps, joined with a small smooth-min (k ~0.04) for crisp creases.
- **Every small muscle goes into a painted texture plus a normal map.** That covers the 3 delt heads, the biceps and brachialis, the triceps heads, the quad heads, the hamstrings, the calves and the abs: belly highlights, soft dark separation lines, and AO in the big creases. That is how Silver's Gym shows definition, and it costs no triangles.
- **Uneven training still works:** each big mass scales by its own game stat. Small-muscle detail sits in the texture regions of its mass.
- **Keep the Blocky DNA:** box-ish torso and limbs, the Blocky head, hands and feet.

## Their Genes screen (owner: "great color combos and it matches their map")

- **Look:** dark navy glass panels; bold buttons in red (spin), purple (luck), yellow (buy) and dark navy (auto roll, stops on); big white bold text; red accent strips and outlines; a yellow "Legendary" tag.
- **Why it works:** it uses the same palette as their underground gym, a dark room with red neon lines, so UI and map read as one world.
- **Lesson for GYM ARC:** pick UI colours from our own map's lighting (one dark base and one neon accent from the map), plus a few bright action colours.
