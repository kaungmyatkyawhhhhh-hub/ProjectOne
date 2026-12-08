---
tags: [gymarc, thumbnail]
---
# Blockout-first thumbnail (9 Dec 2026), NOT uploaded (founder shows the owner first)
Method from [[00 Study]] (carpe.stds): pose and frame the shot in Blender first, then paint the final over it.

- **Concept:** one hero, one thing, one rival. Big smug lifter pressing a giant plate-stacked barbell that bends, the snow floor cracking, three gold "+1" pops; a small shocked kid behind on the left. A variant of the bright 7'0" winner (same sky, rays, snow, Santa hats, glossy toy look), never our map.
- **Steps:** `blockout.py` (headless Blender 3.6, grey R15-style box rigs, stand-in bar/plates, cracks, 22 mm low camera, 1920x1080; the Blender MCP wasn't connected) -> `blockout_v2.png` -> Gemini (blockout + winner + our-avatar ref) `gemini_v1.jpg` -> ChatGPT glossy-3D + giant-plate pass `chatgpt_v1.png` -> logo in code (`finish.py`) -> **`GYMARC_thumb_blockout_final.png/.jpg`**. Prompts: `prompts.md`.
- **Check:** `check_sheet_phone.png` (NEW, LIVE 7ft gift, Gym League, Power Lifters, Gym Star at 340 px and at the real 170 px tile, plus a blur test). At 170 px the hero and the giant gold plates read at once, and the blur test keeps hero + plates. The rival and the "+1"s are small at tile size: secondary on purpose. `blockout_vs_final.png` shows the camera and poses kept.
- **Not done:** no fresh in-game avatar render (Studio was on the release-candidate hold; the winner + `ref_our_avatar_xmasA.jpg` carried the character look); not uploaded; no Gemini "de-AI" second pass.
- **Lesson:** Gemini kept the blockout's layout but drew flat 2D and wouldn't scale the props on follow-ups. ChatGPT, given Gemini's frame + the winner + the blockout, kept the layout AND matched the winner's glossy 3D in one try.
