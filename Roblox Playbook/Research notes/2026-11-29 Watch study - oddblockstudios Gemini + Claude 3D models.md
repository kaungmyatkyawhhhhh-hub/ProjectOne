---
date: 2026-11-29
tags: [research, watch-study, 3d, blender, gemini, claude, tiktok]
source: https://vt.tiktok.com/ZSsUn92kF/ (TikTok 7711880879173274894)
---
# Watch study: @oddblockstudios, "how to make 3d models for your roblox game using ai (gemini + claude code + blender)"

The owner sent it on 29 Nov: "this guy is a master at using claude for roblox development". It's the same creator as the 16 Nov exploded-diagram clip ([[2026-11-16 Watch study - Claude Roblox VFX, exploded-diagram 3D, RNG reveal, UI design hacks]]). This video is his full method, shown as a 10-slide deck.

- **Stats:** 20,400 views, 1,747 likes (8.6%), 195 reposts, 57 comments. 53 s, posted 24 Nov 2026. Sound: "Bliss" by Klsr under an English voice-over.
- **How I watched it:** downloaded with yt-dlp, 106 frames at 2 fps, 6 scene cuts, Whisper transcript (English). Frames are in the folder `2026-11-29 oddblockstudios Gemini+Claude 3D/`.

## The method (his 10 slides; he showed slides 1-10, I read 6, 7, 8 and the end)
1. **"Google draws it, Claude builds it."** Gemini makes the reference images; Claude Code builds the model in Blender.
2. **Gemini makes several reference images, including an EXPLODED DIAGRAM** (a turnaround: left side, right side, top, front).
3. **Why Gemini for the pictures.** His table, "what gemini can do that claude can't":

   | | Gemini | Claude |
   |---|---|---|
   | make / edit images | yes | no |
   | use reference pictures to make new ones | **up to 14** | no |
   | look at images | yes | yes |
   | find parts in an image | **boxes + cutouts** | rough coordinates |
   | watch video | yes | images only |

   He feeds Gemini his OLD pictures so every view keeps matching.
4. **Gemini also writes the build prompt**: "I feel like Gemini does a lot better job at understanding images." The slide, "the prompt it wrote", shows a **3D Build Specification: Laser Speargun**:
   - overall size in Roblox studs: Length 5.59, Height 2.26, Width ~0.6;
   - each part as a share of the length: Stock 20.7%, Spear head 9.1%, Laser bands 26.3%;
   - a triangle budget: 5,000 max;
   - the build order: "28 mesh objects, back to front".
5. **Claude builds it** in Blender from the spec plus the images.
6. **Self-improvement loop, "compare and fix":** render, compare side by side with the Gemini image ("GEMINI IMAGE | FINAL 3D RENDER"), fix, and run again. "This is the first run, and this is about the third run": after about 3 runs it's close to one-to-one.
7. **Firing effects were also made in Blender** (muzzle flash, impact puff on a test cube).
8. Closing line: "google decides what it looks like. claude makes it real".

## What we already do vs what is new for us
- Already in our `roblox-3d-model-from-sheet` skill: turnaround + exploded sheets, render-and-compare gates (IoU), one object per labelled part.
- **New:**
  - **Gemini instead of ChatGPT for the sheets**, with up to 14 of our earlier pictures attached so views and later models keep the same style. Our memory already says Gemini for natural-looking art.
  - **A numeric build spec written by Gemini BEFORE modelling**: size in studs, every part as a % of the length, a triangle budget, and the object count and order. It's a contract Claude checks against, instead of guessing proportions from pixels.
  - **Gemini's part detection (boxes + cutouts)** to cut each labelled part out of the exploded sheet, instead of Claude guessing coordinates.
  - A visible **"run 1 → run 3" compare loop** with the Gemini image beside the render, about 3 runs.
  - **Weapon VFX made in Blender** (flipbook frames rendered), not only Roblox emitters.

## Video format (for our own TikToks)
- **Hook (0-3 s):** face cam, a logo strip (Gemini, Claude, Blender) with "Google + Claude (google draws it, claude builds it)" at the top, the final 3D render popped in as a card, and the first line "I use Gemini and Claude together to generate 3D models for my Roblox game".
- **Body:** a phone filming his laptop over his shoulder, pointing with a finger at a numbered slide deck ("6/10 the prompt it wrote", "8/10 compare and fix"). It reads as honest and unpolished, not an ad.
- **Captions:** ONE big white word at a time, bottom-centre, all caps.
- **Pace:** only 6 hard cuts in 53 s, but the camera and finger move constantly. The payoff (before/after renders and firing VFX) comes at 37-50 s, then "let me know what you want to see next" for comments.
- **For GYM ARC:** a "Claude + Gemini made my gym game's plates/items" clip in the same format: face or hands, a 6-10 slide deck, the run 1 vs run 3 render.
