---
tags: [gymarc, thumbnail]
---
# Blockout-first thumbnail (9 Dec 2026), LIVE as #2 + in the home-page thumbnail test (owner: "Yes, add it")
Method from [[00 Study]] (carpe.stds): pose and frame the shot in Blender first, then paint the final over it.

- **Concept:** one hero, one thing, one rival. Big smug lifter pressing a giant plate-stacked barbell that bends, the snow floor cracking, three gold "+1" pops; a small shocked kid behind on the left. A variant of the bright 7'0" winner (same sky, rays, snow, Santa hats, glossy toy look), never our map.
- **Steps:** `blockout.py` (headless Blender 3.6, grey R15-style box rigs, stand-in bar/plates, cracks, 22 mm low camera, 1920x1080; the Blender MCP wasn't connected) -> `blockout_v2.png` -> Gemini (blockout + winner + our-avatar ref) `gemini_v1.jpg` -> ChatGPT glossy-3D + giant-plate pass `chatgpt_v1.png` -> logo in code (`finish.py`) -> **`GYMARC_thumb_blockout_final.png/.jpg`**. Prompts: `prompts.md`.
- **Check:** `check_sheet_phone.png` (NEW, LIVE 7ft gift, Gym League, Power Lifters, Gym Star at 340 px and at the real 170 px tile, plus a blur test). At 170 px the hero and the giant gold plates read at once, and the blur test keeps hero + plates. The rival and the "+1"s are small at tile size: secondary on purpose. `blockout_vs_final.png` shows the camera and poses kept.
- **Not done:** no fresh in-game avatar render (Studio was on the release-candidate hold; the winner + `ref_our_avatar_xmasA.jpg` carried the character look); not uploaded; no Gemini "de-AI" second pass.
- **Lesson:** Gemini kept the blockout's layout but drew flat 2D and wouldn't scale the props on follow-ups. ChatGPT, given Gemini's frame + the winner + the blockout, kept the layout AND matched the winner's glossy 3D in one try.

## Uploaded (9 Dec 2026, owner approved "Yes, add it" via founder)
- **Experience Detail Page:** image asset **86555213959176**, slot **#2**. The live 7'0" winner (75161817983569) stays #1. Public API state: Completed (approved).
- **Home Page (thumbnail personalization test):** homepage asset **125645069120081**, Active.
  - "Start new thumbnail test" was pressed, so the active set is 5: the new one + the 4 that were already active (98598572000531, 127105545445133, 105681526851719, 96695396504231; 96695396504231 is the 27k-impression 7'0" winner).
  - Read the results after about 7 days (Roblox's advice), not before.
- **Moderation:** both approved. The new thumbnail shows as slot 2 in the public game page carousel. Screenshots: `upload_homepage_test_list.jpg`, `upload_public_page_slot2.jpg`.
- **Cost:** 0 Robux; no terms accepted.
- **How it was done:**
  - The dashboard's hidden file input ignored injected files.
  - Detail page: POST `publish.roblox.com/v1/games/{universe}/thumbnail/image` (field `request.files`), then a keyboard drag (Space, Up, Space) on the Detail Page list to put the winner back to #1, then Save.
  - Home page: POST `apis.roblox.com/thumbnail-personalization-api/v1/universe/{universe}/thumbnails/uploads` (field `files`), then tick Active in Edit active thumbnails, then Save, then Start.
