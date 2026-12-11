# Store art round 4 (gemini_s2), 9 Dec 2026

Owner/founder: "2X EXP (blue glow, flex, big in the card) is the target look. Full set, same style, each card its own glow colour."

- `base/` = our real in-game renders (rig v7). `set_anchor.jpg` = the approved 2X EXP (IMAGE 2 in every prompt, so all read as one set).
- `g_*` = finished art. Passes/Starter/Premium/AuraPack/AutoGainsPack + Inferno/BloodMoon/Galaxy auras: Gemini. Gemini hit its image limit (resets 15:28 local) -> Neon/NorthStar/Royal/Void auras + 6 skins: ChatGPT (owner rule: ChatGPT when Gemini runs out), same prompt + anchor.
- `up/` = upload files (1024; StarterPack/PremiumPack 512 because the Boosts full-bleed card code crops 512 squares). AutoLift / DoubleCoins zoomed in so the body fills the card.
- `contact_sheet.jpg`, `strip_60px.png` = set check (60 px on dark and light).

Prompt template: "IMAGE 1 is our Roblox character render: keep this exact character, pose, blocky Roblox proportions ... IMAGE 2 is the finished look of this icon SET: match its lighting rig and framing exactly (near-black field, strong rim light from behind, energy glow brightest behind the shoulders, soft glowing white eyes, character very big: cropped at mid-thigh, shoulders near the top edge) but in <COLOUR> instead of blue. Do not copy IMAGE 2's pose or clothes. <SPEC> Blocky Roblox 3D render look, not a painting. No text, no frame. Square 1:1."

Lessons:
- Gemini download button stops working after a few saves (Chrome blocks repeat downloads): use the image's "Copy image" button + `clip.ps1` (saves the clipboard), or for ChatGPT an `<a download>` on the blob image.
- Typing long prompts with the type action froze the tab: insert with `document.execCommand('insertText')` and click Send by JS.
- ChatGPT gave one side/back view (Neon): add "faces the camera" to every prompt.
- Two purple auras (Royal, Void) read the same at 60 px: Royal re-done gold-led.
