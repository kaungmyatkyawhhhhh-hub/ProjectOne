---
name: "roblox-chatgpt-art-pipeline"
description: "Use when making Roblox game art (icons, UI frames, decals, textures, VFX, flipbooks): Claude writes one-try ChatGPT prompts, runs them in Chrome, then cuts, cleans and uploads."
---

# Roblox art via ChatGPT: the pipeline

ChatGPT (image generation, in the owner's Chrome) makes the RAW images from Claude's prompts. Claude does everything else: plan, prompts, cutting, cleaning, making textures seamless, QA, upload, wiring. Claude decides; it asks only about style direction, spending or publishing.

Vault references (read first if available): `Roblox Playbook\Prompt for a friend's Claude - ChatGPT art pipeline for Roblox.md`, game prompt notes such as `...ChatGPT UI art prompts...`, and `Assets\ui\hud` (the processed examples).

## 1. Plan + style lock
- List the needed assets and group them into SHEETS (one image = 4-16 related pieces).
- Write a STYLE BLOCK from the references the owner likes (e.g. "chunky glossy Roblox simulator UI like the hotbar: thick glossy bevelled coloured rims, very dark navy-violet glossy insides, thick dark outline, white top highlight, tiny sparkles"). Paste it into EVERY prompt. Save it in the game's notes.

## 2. One-try prompts (the owner's rule: they must work first time)
- "Create ONE image, 1536x1024" (2048x2048 for 4x4 icon grids). Exact layout: "TOP ROW: ... BOTTOM ROW: ..." or "an exact 4x4 grid", "each centred in its own cell with wide empty space, no overlap".
- "NO text, NO numbers, NO letters anywhere". Text is added in-game.
- Background rule:
  - UI frames, panels, buttons and decals with dark insides → flat solid MAGENTA #FF00FF, "no gradient, no shadow on it, no magenta in the art".
  - Icons and VFX (glow, sparks, smoke, auras, flipbooks) → pure BLACK #000000.
  - Tileable textures → "seamless tileable, edge to edge, no border, flat even lighting, top-down".
- Describe each piece concretely (shape, material, colour, what's inside), then the STYLE BLOCK, then "NOT a photo".
- Flipbooks: "an exact 4x4 grid of 16 frames of <effect>, left-to-right top-to-bottom, the same size and centre in every cell".
- Never "AI-looking": if a piece is off, rewrite THAT piece's description more precisely; no blind retries.
- Layout so cutting works: 6-9 pieces per sheet, well apart, NOT touching the frame edges, no drop shadows (touching or edge-touching pieces merge into one region).
- Key colour: magenta by default. If the art itself is pink/magenta, use pure green #00FF00 or cyan #00FFFF instead, and say "no <key colour> in the art".
- CONSISTENCY across batches: ChatGPT's current image model has no native transparent background ("transparent background" in a prompt usually gives a white box), so keep keying. For later batches, ATTACH the approved sheet as a reference image ("match this exact style") instead of only re-describing it. Paste the STYLE BLOCK unchanged.
- Flipbooks are ChatGPT's weak spot (frames drift). Treat them as key poses: re-centre/scale per frame, and prefer code-made VFX (particles, beams, tweened sprites) for smooth loops.

## 3. Run in ChatGPT (Claude in Chrome)
- Start a new chat per sheet, find the composer, type the prompt (one paragraph; Enter sends), and send. If the Enter didn't send, use the Send button.
- Poll with JS for `main img[alt^="Generated image"]` (screenshots may time out; use JS/get_page_text).
- Download: fetch the img src blob and click an `<a download="galaxy_<sheet>.png">`. It lands in the owner's Downloads folder (a connected folder), then stage it into the workspace.
- **No-download route (proven 11 Nov, MEGA BITE UI v5): do everything in the browser.** Fetch the generated image blob in the ChatGPT tab, key + cut it there with canvas JS (see 4b), then hand the pieces to a Roblox tab: chatgpt.com can't call apis.roblox.com (CORS) and `window.open` from script is popup-blocked, so inject a big button into the ChatGPT page whose onclick does `window.MB_child = window.open('https://create.roblox.com/dashboard/creations?activeTab=Image', '_blank')`, really click it (a user gesture), add a `message` listener in the new tab that stores blobs, then `MB_child.postMessage({name, blob}, 'https://create.roblox.com')` and upload from that tab (section 5).
- **Attaching references to ChatGPT:** the file input only accepts files this session may read: the vault (staged into `/mnt/user-data/uploads/...`) or attachments, NOT the outputs folder. Commit the reference into the vault first (e.g. `<Game>/UI/<version>/`), stage it, then `file_upload` it.
- **One chat per art set:** send the first prompt, then every follow-up in the SAME chat with "same exact style as the image you just made" = consistent pieces without re-describing the style.

## 4. Process (Python: Pillow, numpy, scipy)
- **MAGENTA key:** colour distance d to (255,0,255). Background = the connected component(s) of d<70 that TOUCH THE IMAGE BORDER (flood fill). Soft edge = a 3 px band, alpha = clip((d-45)/70). Un-mix the fringe: rgb = (src-(1-a)*M)/a in the band only. NEVER key every magenta-ish pixel: purple art inside the outline gets eaten (the purple gift box bug).
- **BLACK (VFX):** two files per piece:
  - `_add` (black kept; Roblox only with LightEmission = 1);
  - `_alpha` with a noise floor: alpha = clip((lum-16)/219)^0.85, colour un-premultiplied.
  - Icons: alpha from a black-border flood fill + fill small holes.
- **Cutting:** label components (size > ~400 px); if pieces touch, split at the minimum-coverage column/row. Trim to the bbox + 4 px.
- **Seamless textures:** ChatGPT never tiles. Fix with min-cut quilting or an offset + cross-fade + period crop, then CHECK a 2x2 tile at full size for seams. Derive normal (gradient), roughness and metalness maps. 1024².
- **Flipbooks:** cut on the empty gaps (not a blind grid), re-centre, keep equal frame sizes, rebuild an exact grid, and note rows x cols.
- **UI 9-slice:** write the SliceCenter Rect for stretchable pieces. Roblox stores images at most 1024 px wide, so give the SliceCenter in the stored size. Chips with an icon baked in → fixed aspect + a text area (fractions).
- **Defringe:** about 1% of edge pixels can still carry the key colour. Check on a DARK background; if a rim remains, erode the alpha by 1 px or re-run the un-mix with a wider band.
- **Busy or gradient backgrounds** (keying fails): use rembg with the Apache-licensed `isnet-general-use` model (`pip install "rembg[cpu]"`; its model downloads from GitHub). Do NOT use briaai/RMBG-1.4/2.0: non-commercial licence.
- **Upscale/sharpen art** before upload when a piece is small or soft: Real-ESRGAN x4 via `spandrel` (weights `ai-forever/Real-ESRGAN` RealESRGAN_x4.pth from Hugging Face; about 15 s per 300 px tile on CPU), then downscale to the target size. Good for UI and icons; NOT for space/star footage (it deletes faint stars as noise).
- **QA:** preview every piece on DARK and LIGHT backgrounds; look for black boxes or fringes. Show the owner a preview sheet.

## 5. Upload (Creator Hub in Chrome)
- Check the creator/group switcher BEFORE uploading (once a decal went to the wrong group). Assets belong to the game's owner group.
- Bulk: on create.roblox.com, put the files into a page `<input type=file multiple>` with the file_upload tool, then POST each to `https://apis.roblox.com/assets/user-auth/v1/assets` (multipart: `request` = {assetType:"Image", displayName, description, creationContext:{creator:{groupId}}}, `fileContent`). Get the x-csrf-token from the 403 response header and retry. Poll `/assets/user-auth/v1/operations/<id>` for the assetId + moderation.
- File inputs only accept session-readable paths (the uploads folder), not the outputs folder.
- Write an ASSET TABLE (piece | id | size | SliceCenter | use) into the game's vault note, and copy the PNGs to `<Game>\Assets\...`.

## 6. Wire in
Give the coding Claude: ImageLabel ScaleType Slice + SliceCenter; particles use `_alpha` (or `_add` only at LightEmission 1); FlipbookLayout grid; SurfaceAppearance/MaterialVariant maps; phone rules (no overlaps, text ≥14 px).

## 4b. In-browser processing (when the art never reaches the workspace)
- `MBkey(blob)`: magenta distance per pixel → border flood fill (d < 90) = background → a 2 px soft edge with alpha = clamp((d-45)/110) and the un-mix. Returns a canvas.
- **Then a soft GLOBAL magenta pass** for art with rings, swirls or gaps: enclosed magenta pockets (inside a star's swirl, a crown's ring) never touch the border, so the flood leaves them. alpha = min(alpha, clamp((d-40)/110)) for every pixel with d < 150, with the same un-mix.
- `MBruns(canvas, 'x'|'y', from, to)`: coverage runs to find the pieces (rows first, then columns per row); when pieces touch, split the widest run at its lowest-coverage column.
- `MBcut`: crop each box, trim to the alpha bbox, scale to ≤ 1024 px (Roblox stores max 1024 wide), and draw a preview strip on a dark navy background to check every piece for fringes before uploading.

## Lessons (11 Nov, MEGA BITE UI v5: owner "stone-age ui" → "modern, INSANE")
- **Objects that should break out of a frame: ask for the OBJECTS and the BACKGROUNDS as separate sheets.** One sheet of banners with the objects bursting out = the objects overlap the next banner and can't be cut. Separate = clean cuts AND the object can float, bob and tilt over its banner in-game (more alive).
- **Shop items are illustrated images, never a 3D ViewportFrame preview** (owner: "viewport frame is bad, use image instead with chatgpt"). For skins, render the real in-game model in each skin first (Studio lineup, fog/atmosphere off, side view), crop it into a labelled reference, attach it, and say "colours EXACTLY like the attached reference, in this order".
- Key reference for modern shop UI: the @.6ix13 "completely made by AI" Roblox shop TikTok (vault: `Research - Modern UI direction`): every product an illustrated card / banner with a saturated themed background, the product huge and breaking the frame, a patterned header band, themed corner ornaments, heavy cartoon titles (LuckiestGuy), lime price buttons, a swoosh on tab switch. Do NOT copy its fake struck-out prices.
- Window chrome sheet that works: one wide header band (rounded top, flat bottom, a faint themed pattern; 9-slice it with SliceCenter ~ (220,40,804,152) at 1024x192) + 4 different corner ornaments that match the game's world.
- In Roblox: preload every UI image at startup (a first-opened window showed blank pills), and give icons a self-heal retry: an image whose first fetch fails stays blank forever; re-request it once with a cache-busting suffix (`rbxassetid://ID&r=1`).
- After upload, check `moderationResult` with the assets API: thumbnails can say "Pending" for a while even when the asset is Approved and works in game.

## Lessons (18 Nov, Evolution game UI: ChatGPT art beat Figma vectors; owner: "texts are small, could be ALOT better")
- **OVERRULED later the same day:** after seeing the ChatGPT set in the game, the owner said "chatgpt one looks too ai, figma one ... has some hardwork and heart in it. use figma". Do NOT use ChatGPT art for UI frames, buttons or icons. UI is hand-built Figma vectors (see roblox-ui-pro). This skill stays for scenes, thumbnails, decals and textures. The notes below are kept for those uses.
- **A/B before committing:** build the same HUD + Shop twice (Figma vectors vs ChatGPT art) as phone mockups and let the owner pick. The owner picked ChatGPT art: themed carved frames read as hand-made; clean vectors read as plain.
- **Theme the frames with the game's world, not generic gold:** for the evolution game the style block was "carved warm sandstone + polished dark walnut rims, thick dark brown outline, deep chocolate insides, fossil (ammonite, trilobite) and leaf etchings, cream top highlight". ChatGPT added a monkey-to-human march on the window header unprompted; keep surprises like that when they fit.
- **Ask for ornaments ONLY in the corners** ("never in the middle of an edge; keep edges plain so they can stretch"). The first sheet put a trilobite in the middle of every row and button edge, which repeats on every 9-sliced copy and stretches.
- **Sheets that made a full shop in 4 prompts, one chat:** (1) frames: status panel, counter pill with a gem, 4 buttons (green, amber, red X, stone + padlock), a window with a header band, a row card, a bar track; (2) 5 HUD icons on black; (3) 10 shop item icons, an exact 5x2 grid on black (one per product: brain, hourglass, cradle, asteroid, 2x DNA, winged stopwatch, crown on a block, moon + pillow, fast-forward tablet, DNA jar); (4) card frames: a normal card, a GOLD + purple VIP card, a teal one for repeat products, a wide tab plaque, a small price plate.
- **Mock up in Python before uploading anything** (`nine()` 9-slice + Fredoka text with outline and drop depth), at **phone points x2**: a 1334x750 mock = a 667x375 pt phone, so text at least 28 px (14 pt), names and prices 30-32 px, titles 48 px. The first mock used 14-20 px text and the owner said it was too small.
- **A stone button with a padlock in the middle can't be 9-sliced into a wide button** (the padlock stretches); for "Owned" just dim the card instead.
- **Typing into ChatGPT:** the `computer type` action can arrive late or not at all. Use JS: focus `.ProseMirror`, `document.execCommand('insertText', false, prompt)`, wait about 1.5 s, then click `[data-testid="send-button"]`. Poll for `main img[alt^="Generated image"]` in 36 s chunks; the JS call times out at 45 s. When ChatGPT shows only the latest few images, the newest is the last `main img` wider than 800 px.

## Lessons (26 Nov, GYM ARC icon scan: owner "there is still placeholder icon, this trophy icon and then coin icon")
- An icon scan must include the UI kit's shared helpers (the coin, icon tiles, result/reward cards, toasts, the top-bar currency), not only feature configs: the owner found the coin and the win-card trophy after the first scan. Grep the kit for every place a line-icon NAME becomes an object picture, and fix it once there (a name → art map such as `UI.IconArt`); buttons, tabs and settings keep line icons.
- Cutting a grid sheet: ChatGPT's pieces cross the cell lines. Assign each piece to the cell its CENTRE falls in (label the whole sheet, glow to the nearest piece) instead of cropping cells; a tiny-size icon (the coin) keeps only its main body, no sparkles.

## Lessons (26 Nov, GYM ARC muscle picker: owner "buttons & background & frame look like placeholders", "same icons as cards")
- Card/tile backgrounds: "a radial glow" or "sunlit glow" makes ChatGPT draw SUNBURST RAYS (against GYM ARC's no-sunburst rule). Always write "NO sunburst, NO light rays, NO radiating stripes; a smooth soft radial glow" for card insides.
- A purple/violet piece on a MAGENTA key gets its pink centre eaten: purple art goes on a GREEN #00FF00 sheet with "no pink, no magenta".
- A picker / choice popup must not reuse the art of another system (the Run Cards emblems): draw each choice as the hero DOING the action (squat, crunch, pull-up) with the worked part glowing; readable and clearly new.
- (later the same day) the owner rejected that whole popup: the chunky glossy sheet style (gold rims, bolts, sparkles, glossy pills) reads as AI-made and NOT modern for UI chrome. Do not use ChatGPT for frames / cards / buttons of a modern screen: build them in code (flat colour, blur behind, see roblox-ui-pro's popup lesson). The owner now makes card pictures himself.
- (superseded) A whole popup in one sheet works: empty window panel (gold rim, bolts, diamond plate, chevron header band) + empty coloured cards + an empty gold pill; use the panel at its own aspect (no 9-slice) and place content in fractions of it.

## Lessons (26 Nov, GYM ARC card GFX: owner "gemini is better at generating images that dont look AI generated")
- For images that must NOT look AI-made (card illustrations, render enhancement, anything players judge by eye), use **Google Gemini** image generation in the owner's Chrome instead of ChatGPT. Same one-try prompt rules, same keying and cutting; attach the real render (Blender/Studio) as the reference and ask Gemini to keep its pose, character and clothing exactly.
- ChatGPT stays an option for raw sheets (icons, VFX on black) when Gemini can't do the layout; say which tool made each piece in the asset table.
- (27 Nov, owner: "he do exactly as you say, u just told him almost the same thing as the current state") Gemini follows the prompt literally. To ENHANCE or REDESIGN a screen, never describe the current look: give the screenshot as "content only, do NOT keep its look", attach 1-2 reference screens of the target style (e.g. TDS mode picker, RIVALS matchmaking), study them first, and describe the target design in detail (materials, type, alignment, which element is lifted, what to avoid). List the exact words and data to keep.
- (27 Nov, GYM ARC icons pass 3, owner: "use gemini to make the icons not look ai" / "give a good prompt, not just 'make it not look ai'") Two-pass icons: ChatGPT sheet first, then a Gemini restyle. Label every attachment: a real game's icon grid (e.g. PS99 gamepass icons) = STYLE; the ChatGPT sheet = CONTENT ONLY. Describe the target: chunky toy shapes, flat colour areas with 2-3 tone cel shading, one soft top-left highlight, thick outline in a darker shade of the object's own colour (never black/white), satin paint, gold = yellow paint not chrome. AVOID list: sparkles, flares, glow, bloom, rim light, white sticker borders, noise, metal reflections, hyper detail. Pure black background, no text, same grid.
- For the next batch in the same chat, do NOT attach the glossy sheet again (Gemini drifted back to gloss); write the pieces in text and say "exact same style as the first image you made".
- Chrome blocks Gemini downloads (download button, blob anchor, clipboard, fetch to localhost). Extract: inject a fixed black overlay, show the generated img at natural size, then `computer zoom` with save_to_disk at scale 1 (capture big images in halves and stitch). Cut with the centroid method (each piece goes to the cell its centre is in).
- Swap ids with one gsub over every script's source (old id → new id), then scan every `.Image` property for leftovers.

## Tool setup notes (the workspace is temporary)
- The tools live in a Python venv (numpy, scipy, Pillow; optional torch + spandrel, rembg). Hugging Face needs huggingface.co + *.hf.co allowed; GitHub release downloads need github.com.
- Check every model's LICENCE before use (commercial game). Prefer MIT/Apache/CC0/CC-BY.

## Rules
No brands, logos, copyrighted characters or baked text. Never buy, type passwords, spend Robux or handle keys without an explicit OK. Save every prompt, the style block, the cut files and the asset table in the vault.

## Lessons (4 Dec, GYM ARC side-menu icons: owner "ITEMS and STATS and MENU icons look ai generated")
- The 3 Dec ChatGPT set (flat vector shapes, bright flat colours, a thick ink outline, a sticker look) read as AI. The icons the owner accepted are soft matte 3D clay / vinyl toys (SHOP bag, TRAINERS whistle: `GYM ARC/Art/HudIcons/drawn/out`). Before drawing, ask which existing icons the owner LIKES and attach those as the style reference; never use the newest set as the reference by default. Prefer Gemini for anything judged by eye.

## Lessons (4 Dec, GYM ARC boost icons: owner "the icons dont match" + set_3dec flat ink icons "look AI generated")
- GYM ARC icon style = `GYM ARC/Art/HudIcons/drawn/out/shop.png` + `trainers.png` (soft matte clay/vinyl toy renders, no model-drawn outline, navy halo added in post). The flat cel-shaded thick-ink style reads as AI-made: don't use it.
- Gemini Create image (16:9) with those two PNGs attached as STYLE ONLY + one STYLE block per prompt, then later sheets in the same chat with "exact same style as the image you just made": 19 icons in 3 sheets, all one look. First send can error: "Try again" (redo menu) works.
- Gemini's key colours are not exact (#00FF00 came out about (28,242,15)): key on the median border colour, not the named hex.
- Cut by grid cell CENTRE (bolts, chevrons, confetti are separate blobs). Cutter: `GYM ARC/Art/HudIcons/drawn/boost_4dec/cut.py`.
- (same day, owner: "the outline of the new icons are so much and it dont look like gym game icons") Icon outline = a THIN ring (about 3 px at 256 px, round kernel, added AFTER scaling to 256, small holes left open), never the old 4.5%-of-size halo. And theme every icon to the game: gym side-menu = gym duffel bag, bicep + measuring tape, gym locker (not a generic backpack, clipboard, tiles).
- (same day, owner on the clay set: "too realistic and not like a roblox game's", "the tds icons ... not like an imagined icon in 3d with no lighting") GYM ARC icon target = TDS's menu icons: real in-game Roblox objects WITH LIGHTING. Every prompt spells it out: strong top-left key light, darker shadow side, rim light, contact shadows, SmoothPlastic, blocky R6 parts with Roblox-yellow skin, thin dark outline. Attach the TDS screenshots as STYLE (Gemini did it; ChatGPT matched when given the approved sheets as "copy the EXACT style").
- Gemini on a GREEN key sheet added text labels under every icon (twice). Use magenta + "NO words, NO labels, NO captions". Gemini has a daily image cap (hit after ~6 sheets): continue in ChatGPT with the approved sheets attached.
- Roblox asset uploads return `INTERNAL Unknown Error` after ~70 uploads in a day: pause 1-2 min and retry one at a time.

## Lessons (7 Dec, GYM ARC pass + product icons; owner: "gym league gamepass and product icons look professional and related to their game but our one looks like a cartoony kids gamepass product icon")
- **Paid-pass icons are not event gifts.** A glossy cartoon object with a thick outline and sparkle stars (the frost gift look) reads as a kids' event icon, cheap for a paid pass. Before making store icons, study the top game in the SAME genre's pass sheet (Gym League for gym sims: `GYM ARC/Research/gym_league_2026-12-07/`) and copy its LAYERS, not its art.
- **The pro pass recipe (4 layers, all high-contrast, on a dark field):** (1) one shared frame for the whole set, tier-colour bevel; (2) a tier-colour energy back glow (lightning / aura / snow), brightest behind the shoulders; (3) OUR game character, a real in-game render, posed for the benefit (AUTO REP = curling with a motion trail; 2X EXP = double-biceps with glowing eyes; VIP = crowned champion), lit with a hard rim light in the tier colour; (4) a heavy wordmark made in CODE (Montserrat Black, white line over a tier-gradient line, navy stroke, drop shadow, shine on the top half). Currency products = one hero object in the same lighting, frame and glow.
- **Getting our character right in ChatGPT:** attach a clean matte of the real in-game render as IMAGE 1 ("keep him EXACTLY: ..." + list the face, hair, clothes, proportions) and the top game's icon sheet as IMAGE 2 ("STYLE reference only for lighting and mood; do NOT copy their characters, frames or words"). Ask for a square, the character cropped at the waist filling the frame, a dark navy field, and "NO frame, NO text, NOT a cartoon drawing, NOT anime". ChatGPT kept the avatar on the first try. Then "Same character (image 1), same render look" for every next icon in the SAME chat.
- **No keying for framed icons:** generate on the dark glow field and clip it into the frame's field mask; frame + words are composited in Python (`GYM ARC/Art/StorePasses/v2/badge.py`, `icons.py`).
- **Batch in the browser:** a page-side async queue (send prompt, wait for a new `Generated image` and no stop button, download) runs 20 images unattended; poll `window.Q` instead of holding a 45 s JS call.
- **Wordmark sizing:** size every line from the WIDEST line (one common size, optional per-line scale for a hero number like "2X"), or short words come out giant. Keep the words off the face (eyes are the focal point).
- Check at 512 / 120 / 60 px on dark and light, and next to the reference game's icons (Gym League | old ours | new ours) before doing the rest of the set.
- (same day, owner: "the frame border just looks bad") No flat gradient bevel, knurl or grey ring. The frame is a THIN lit metal bevel: a height map from a distance field (ridge at ~40% of the bevel), Lambert light from the top-left, a small specular, faint brushed streaks, a navy groove before the art (`v2/badge.py frame_layers`).
- (same day, owner: "all the icon texts are not great") Wordmark = Gym League chrome: a chrome fill with a HARD horizon at ~52% (light top, dark band, tier bottom), a THIN dark outline (size/16), a solid extrusion down (size/11) in a darker tier colour, a top-edge highlight. It is smaller than you think (about 50-60% of the width) and sits low, clamped inside the frame.
- (same day, owner: "the hands look lowpoly") Every character prompt carries a HANDS rule: "high-detail smooth hands with clearly defined fingers, knuckles and thumbs, the same smooth high-poly quality as his arms, NOT blocky low-poly mitten fists". Zoom into every hand before building.
- For in-game cards drawn in code (steel card, no frame in the art), ship a second output: the same render with a soft superellipse vignette to transparent + the wordmark (`v2/cutout.py`). rembg failed on full-bleed glow renders (it ate the body).
- The page queue stalls when the ChatGPT tab is in the background (timer throttling), and one JS call over ~35 s drops the Chrome link: drive one image per call with a short `step()` (wait at most ~20 s, download if ready, send the next). The send button sometimes isn't there 2 s after inserting the text: retry finding it for up to ~15 s.
- Upload 44 images: an injected `<input multiple>` + file_upload in batches under 10 MB, then a page loop. Delivery checks on assetdelivery hit 429 when run 44 in parallel: check them one at a time.

## Lessons (15 Dec, GYM ARC parody posters: Roblox moderated the owner's account)
- A "PUMPIN' STEEL" retro poster showed a bodybuilder in posing trunks only. Uploading it got a **moderation warning on the account** (sexual content), and the next upload returned HTTP 403 "User is moderated".
- Rule: every image of a person or character that goes to Roblox shows them **clothed**: a tank top or tee, plus shorts. Never shirtless, trunks, thongs or "beach posing" outfits, even for bodybuilding art; a muscular build is fine. Write "fully clothed: tank top / t-shirt and shorts" into every prompt with a body in it, and check the result before uploading.
- Read every image before upload against Roblox's community standards, not only for looks. When unsure, use text signs or silhouettes instead.
- After a 403 "User is moderated": stop all uploads in every session, delete the flagged files so nobody re-uploads them, and wait for the owner to clear the account.

## Lessons (15 Dec, GYM ARC clothed-figures fix: owner "never use these icons again, theyre very ugly and doesnt fit our game")
- The Show Off pose icons (flat cartoon blank-faced tan figure in a glowing tick-ring on black) are BANNED in GYM ARC, in any outfit. Editing them to add a tee kept the ugly style. When a figure must be fixed, never re-dress a rejected style: redraw in the game's accepted character style (GYM ARC: our real avatar render, messy black hair, black tee + black shorts, coloured energy glow, as in the 2X EXP / aura cards), with that render attached as IMAGE 1.
- Safety rule (owner's account warned for "sexual content"): every person in UI art wears a tee or tank + shorts. No bare chest, no trunks/posing briefs.
- (same day, owner on a new run-card icon drawn to match its neighbours: "What are these?? i told u to never use these type of icons ever") The ban covers the WHOLE family: any cream/tan chunky glyph with a dark brown outline inside a glowing gold TICK RING on a sunburst (the old Run Card and Show Off icons), with or without a person. Never draw a new icon in it, even to match the other icons of a set. If a set is only in that style, use our avatar-render art or plain object art instead, and flag the rest of the set to the owner.

## Lessons (25 Dec 2026, Creature Tower Defense: Gemini finishes our own Blender renders; owner: "Use chatgpt for help in thumbnails and icons", then "Then use gemini")
- **ChatGPT out of pictures = art director.** Its picture limit can be used up for days while its text still works. Send it our renders and ask for exact places, sizes, light and colours, fix the Blender scene, then let Gemini finish it.
- **Finish, don't redraw.** Attach OUR full render and write: "Edit the attached 3D render into a finished picture for our toy video game", say exactly what is in it, then: "Keep every toy figure EXACTLY as in the render: same faces, clothes, colours, props, poses, places and crop. Change only light, materials, depth and background finish. Toy-like, not realistic. No text, no letters, no logo, no border, no light rays, no sparkles, no new objects."
- **Put ours above Gemini's and look for changes** every time. It kept faces, clothes and poses, but turned a thrown slipper into a flip-flop, eye shapes into fire, and a round sun into a dial.
- One chat keeps one look. Small fix: attach Gemini's own picture, "Keep it EXACTLY the same and change only ...". If it refuses, open a new chat and describe the figures as plain toys.
- Results are 1344x756 (wide) and 1024x1024 (square). Words are added in code. Tools: `Games/LegendsTD/art/store/gemini/take.py`, `overlay.py`.

## Lessons (27 Dec 2026, Creature Tower Defense: three thumbnails right after one small fix each)
- **One sheet of our real characters** (face big, whole body, props, all on one picture) + "copy them exactly" + one MOMENT + where to leave room for words. Three pictures, about a minute each, two small fixes in all. Prompts to copy: `Games/LegendsTD/art/store/gpt/prompts 27 Dec.md`.
- **Name the plain shape.** "Blocky hand" gave a hand with fingers; "one plain square block, WITHOUT any fingers, like his other arm" was right.
- **Compare small features with the sheet** (moustache, hands, belly): those are what gets lost.
- **One chat per picture, three tabs at once.** Saving: a black layer over the page, the picture at full width, two captures, then `gpt/take3.py`. Rest the mouse outside the picture.

## Lessons (27 Dec 2026, Creature Tower Defense: words inside the picture)
- ChatGPT adds lettering well as an EDIT of a finished clean picture: "keep the creature, light, colours, places EXACTLY, add only ...". Say what the letters are MADE of, which light falls on which side, what passes in front of and behind them, and the exact spelling. Both tries were right the first time, one minute each.
- Always end with: no cartoon bubble font, no outline, no sticker edge, no yellow-orange gradient, no other words. LuckiestGuy sticker words are rejected by the owner (see roblox-icon-thumbnail, 27 Dec); the LuckiestGuy tip further up is not for thumbnails or icons.
- Always keep the clean picture without words: it is the base for every later version.
- It turned flying beads into balloons (little knots) and a tongue into a ball: look at every small round thing up close, then one "change only these two things" follow-up.
- The Chrome link can drop during an upload or a click: read the page (images attached, address changed) before repeating.
- To swap lettering, first write down every word and arrow of the old picture, then ask for the same words in the new material, the joke line clearly bigger. One follow-up in the same chat kept the characters the same, 4 of 4.
- Sending: a click that says OK may do nothing while the page still loads. Check that the box is empty; if not, click the Send button by its place on a fresh screenshot.
