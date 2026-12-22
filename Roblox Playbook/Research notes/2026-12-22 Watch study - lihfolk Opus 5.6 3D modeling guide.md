---
tags: [roblox, 3d, research, video-study]
date: 2026-12-22
source: https://www.tiktok.com/@lihfolk/video/7722050705250356494
---
# Watch study: lihfolk, "Opus 5.6 3D modeling guide"

For **every game**, not only GYM ARC (owner, 22 Dec).
Posted 22 Dec 2026, 3:40, 23.2K views, 2,309 likes, 1,425 saves, 337 shares, 47 comments (same day). 21K followers.
**How it was watched:** in the browser, all 6,603 frames decoded at 30 fps. Every frame was measured for change; I looked at one frame per second plus all 431 frames where his screen moved, and zoomed into the text. Sound was measured, and his words read from TikTok's captions (not heard). TikTok's captions say "big shadows"; the labels on screen say **baked shadows**.

## The method, in his order
1. **Reference sheet first (0:42).** "Basically a mandatory thing." An exploded diagram, or a sheet that breaks the model into parts. His three good models (nine-tail fox, yeti, wolf) used ChatGPT sheets. The bottom row was one plain prompt: wonky eyes, bad feet, undefined body parts.
2. **Polish passes (1:01).** A sheet doesn't guarantee a good model. Do several: (a) a general pass that scans the whole model for anything broken or missing; (b) a targeted pass: screenshot the bad area, paste it, "fix the hand". His yeti's hands were left unpolished and it shows.
3. **Baked shadows (1:28).** Shadows painted into the texture instead of made by the engine. On the fox they show in the neck fur, mane and tail roots. Looks better and costs the game less.
4. **Black stroke (1:50).** A thin black outline round the silhouette. Cartoony, stands out from the background, survives bad lighting and colour clash. He limits it: "depends on your game", good for slap-style games.
5. **2D face art (2:32).** Eyes, face and body markings are drawn images, not left to the model's own guess. "The worst thing you could do" is a bad face. Always tell Claude to use the 2D art from the sheet for the face.
6. **Paste the sheet and build (3:11).** Shown in his own app, FolkGPT, on Opus 5.6 Medium.

## What the screen shows that he doesn't say
- **His sheet is the real trick.** "The Hollow Watcher", one page, seven labelled panels:
  - A hero render, 3/4 view, with key info: type, theme, scale against a player, style, triangle target, design highlights
  - B orthographic views: front, right, rear, left
  - C **untextured grey blockout + the rig parts**, limbs split at the joints
  - D head exploded: mask, skull base, eyes, antlers, tufts
  - E the hardest feature exploded as a sum: core + left ribs + right ribs + collar = finished chest
  - F close-ups: hand, claws, foot from three sides, a feather mantle and **one reusable feather**, antlers, surface detail
  - G colour swatches with material words (matte, emissive) + the marking shapes
- **The result:** 12,298 triangles (the sheet asked for about 12k), about 25 studs tall, idle (8 s) and walk loops, .blend and .glb, **6 min 30 s and $2.17**. His prompt was the sheet plus "no stud style".
- **"One shot" is generous.** The log shows 7 + 12 + 4 small steps with check renders between them, and a self-fix ("his claws no longer dip into the floor"). It also says the Roblox import was **not tested**.
- **A useful test layout:** the same model, camera and light in four columns: baked / none / baked + stroke / stroke only. He also re-rendered when noses were cut off at the frame edge.
- **He misreads his own chart (2:23):** he says the left column has nothing applied. The label says baked shadows only; "nothing" is the second column.

## My judgement
- Baked shadows is the best tip for us: the difference is clear in the neck fur and tail folds, and it helps players on low graphics.
- The stroke separates the yeti's arms and legs nicely, but it is a style choice. **Use:** cartoon, simulator, slap games. **Don't use:** realistic games (GYM ARC).
- The gap between his rows is not only the sheet: the good three also got polish passes, so the comparison isn't clean.
- He never shows a model inside Roblox.

## New for us vs already in our skill
| His tip | Our skill |
|---|---|
| Exploded sheet | Had it (1a) |
| Grey blockout + rig-part panel, "hardest feature as a sum", one reusable piece | **New** |
| Polish passes | Had compare-and-fix; the screenshot-one-area pass is **now named** |
| Baked shadows | Only used on some GYM ARC props; **now a default step** |
| Black stroke | **New**, by style |
| 2D face art | **Partly new.** Our rule that glowing runes and armour lines are modelled stays; flat eyes and fur markings on stylised creatures may be 2D art |

## Video craft (for our own clips)
- Face on top, screen below, title for the first 5 s, word-by-word captions with the current word on a red box.
- A finished creature moving on screen at 0:00, before any talking point.
- About 32 screen jumps in 220 s (one per 7 s); the screen is still 82% of the time, so the voice carries it.
- Voice only: no music or sound effects found. Mono, steady level, only 7 pauses longer than 0.2 s.
- 1,425 saves against 2,309 likes: people keep guides. Two Discord asks (title and end).

## Second watch: measurements, and our legends tower defense (22 Dec, another session)
Done separately, before seeing the note above. All 6,603 frames were decoded and compared; I looked at all 919 frames where the screen half changed, plus the whole video at 5 frames a second. Same findings, so only the additions are here.

**How strong his effects are (measured on the fox, video pixels, so approximate):**
- Baked shadows: the model is only about **6% darker overall**. About a third of the surface is more than 10% darker, a tenth is more than 25% darker, and the deepest folds are about 35% darker. So: strong in the folds, almost nothing on open surfaces.
- Black stroke: about **3 px on a creature more than 350 px tall**, under 1% of its height. Thin.
- Sound: one voice (middle pitch about 103 Hz), average level -22.6 dB, no music or effects found. His mic meter goes into the red in the last second.
- A second creature in the same chat (Mossback Tortoise) has 11,586 triangles, so 11-12k is his normal size for one creature.

**For our legends tower defense:**
- **We didn't have baked shadows when this was written.** `Games/LegendsTD/art/silbon.py`, `colour()`: a height fade, some noise and darker undersides, but nothing that knows where parts meet.
- **Proposal, tested the same day (result below):** work out the shadow per corner in Blender (short rays out from the surface; more hits = darker) and multiply it into the corner colours we already export. No texture and no extra triangles. Start from the numbers above. Large flat faces have too few corners to show it, so check those.
- **Try it on one legend first** with his four-column test, then look at it in Studio at the real camera distance. Units are tiny on our maps, so it may only be visible on bosses, the entrance and icons.
- **Result on El Silbón (22 Dec, in the game):** a small gain close up, almost nothing from the game camera. About 1,100 extra triangles were needed on the shirt and sack, or the shadows smudged. What helped far more was turning off automatic detail (`RenderFidelity` Precise), which had been removing his feet, feather and belt at game distance. Picture: `Games/LegendsTD/art/silbon_shadows.jpg`.
- **Stroke:** a test for the boss or the selected unit only, not everything. Our icons already have a dark outline.
- **Sheet:** use his panel layout for the next legend, mainly the grey blockout with the limbs split at the joints, and the hardest part drawn as a sum.
