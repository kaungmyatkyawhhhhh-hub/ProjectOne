---
name: "roblox-icon-thumbnail"
description: "Use when making or judging a Roblox game icon, thumbnail or logo: research what kids click, render the real avatar, one-try ChatGPT prompts, add the logo in code, and test at real sizes."
---

# Roblox icon, thumbnail and logo

**Loop to use (owner, 27 Dec 2026):** skill `reach-the-reference`: a reference card first, three rough ideas, a blind checker, a written row for every miss, 3 rounds at most; the loop picks, the owner sees the finished one once. Its attention check shows what the eye sees first.

Read first (vault): `Roblox Playbook\Research notes\2026-11-05 PLAYBOOK - Roblox icon, thumbnail and logo recipe.md` (the full recipe + one-try prompt templates) and its three research notes (what the owner clicks, GFX logo style, 12 top games' thumbnails). Add every new lesson to the recipe note.

## What the owner clicks (his rules)
- ONE big hero, the player doing something (lunging, diving, biting at the camera), never standing still. Monster or transformation BEHIND him.
- The face is **bright white**, the brightest thing in the image, clean white key light, not tinted.
- Strong contrast, ONE colour scheme + its opposite; rare colours (pink, green, cyan) beat red.
- One glowing focal point; one huge number or "+1" stickers, or no text at all.
- The REAL classic Roblox avatar (Bacon Hair, smile decal, black jacket, blue t-shirt) in Roblox Blender GFX style; never a realistic human; nothing that looks AI-made, soft or slimy; objects that should be rigid look rigid; not too zoomed in.
- Original monsters only (no Venom or other known characters).
- **It must look like an EDITED thumbnail, not an in-game character** (owner 9 Nov: the 23x winner "actually looks like a thumbnail"; the loser "just looks like an in-game character with no edits"). Needs:
  - a story in the picture: transformation, attack or reaction, so it asks "what happens?";
  - GFX finishing: coloured rim light, the character lit to match the scene, depth (glow behind, dark falloff, DOF), painted details (cracks, glowing eyes, energy wrapping the hero);
  - one clear hero shape, with a background that supports him instead of competing.
  Fail test: if it could pass as a Studio screenshot with effects stickered on, redo the art direction, not just the colours.

## Modern style references (owner, 11 Nov: "match up to modern ui where everything is INSANE")
Vault: `Roblox Playbook/Research notes/MEGA BITE/2026-11-11 Research - Modern UI direction (owner feedback + all TikTok UIs)`. Read it before any icon, thumbnail or logo; it holds the owner's exact words and a breakdown of every TikTok he sent.
- **Reveal style (RNG Battlegrounds auras TikTok, @mojangopa):** a pitch-black backdrop, the subject lit dramatically by ONE hero colour, a clean bold white name label, and the game LOGO in polished chrome-metal letters with a bevel and a single gem. Use it for logos and for "dark" thumbnails (a monster or transformation reveal).
- **Bright style (the @.6ix13 AI-made shop TikTok):** saturated themed backgrounds with diagonal energy streaks, the hero object HUGE and breaking out of its frame, sparkles. Use it for bright, happy thumbnails.
- **Rejected by the owner:** the Shark Shop TikTok's UI and signage style (navy sign plate + marquee bulbs); only its MAP style is fine.
- Effects style (bbstudios / Claude-cutscene TikToks): one colour + darkness + emissive glow = premium; a black core + one hot colour + crescent slashes for energy.

## Watching TikTok references
Watch in the browser, never download: seek the `<video>` element, draw N frames onto a canvas contact sheet laid over the page, and screenshot it (zoom in on single frames for UI detail). When TikTok answers "Access Denied" in the owner's Chrome (a rate limit after ~11 videos), use the built-in browser (a separate profile) instead. Save each breakdown to the vault as you go.

## Thumbnail correction (owner, 7 Dec 2026, GYM ARC remake)
Owner, on three new thumbnails set in our real in-game Christmas gym and town (Gemini, from in-game screenshots): "these new thumbnails look like no one would click on it". He pointed at the 5 Dec "7'0"" one as "the best looking thumbnail rn and it looks similar to other popular games".
- What the winner has: a bright saturated flat colour background (blue sky + white light rays bursting behind the hero), a tiny shocked kid next to the giant (before → after), a huge glossy toy-like giant with a big toothy grin, ONE glowing focal point (golden glow), sparkles, a big sticker number (white italic, navy outline, yellow border), a light seasonal touch (Santa hats, snow drifts, candy-cane plates).
- What lost: realistic in-game scene backgrounds (brick gym, dusk town). They make the picture muddy and busy at small size, and they look like a game screenshot, not an edited thumbnail.
- Rule: for GYM ARC thumbnails, NEW ones are variants of the winning template (ChatGPT, the winner attached, "EXACT same style ... change ONLY ..."), not new art directions. In-game screenshots are a reference for the character and the props only, never the background. "Make it look like our game" means our avatar and our items, not our map.
- Before uploading, show the owner (or run the Owner eye) the new ones next to the current winner at phone size and ask "would a kid click this over the winner?"
- **Two separate sets in Creator Hub:** the Home Page set (personalization test; this is what drives clicks) and the Experience Detail Page set (max 10). Uploading to one does NOT change the other. Always upload to BOTH, tick Active on the Home page, Save Changes, Start, keep the best-qPTR one on as the control. Home upload = POST `thumbnail-personalization-api/v1/universe/{id}/thumbnails/uploads` (field "files"), then GET `.../uploads/status?operationIds=...` (the poll adds them to the pool). Detail-page delete via the develop API returns 200 but does nothing: use the row ⋮ > Delete.
- **All by API, worked first try (25 Dec 2026, Myanmar City; only after the owner's yes):** Studio's `open_cloud_invoke`, files in the approved upload folder. (1) Each picture: POST `/assets/v1/assets`, assetType "Image", `assetPrivacy` "OpenUse", then GET the operation for the id. (2) Icon: PATCH `/assets/v1/assets/<place id>?updateMask=icon`, multipart, `{"request":{"assetId","icon":"assets/<id>"}}`. (3) Game page: the same with `updateMask=previews` and the FULL ordered list (it replaces everything: read the old list first). (4) Home page: POST `/thumbnail-personalization-api/v1/universes/<universe>/thumbnails/uploads` (field `files`), GET `.../uploads/status?operationIds=`, then POST `.../personalization/create` with the home page thumbnail ids (it ends the running set; `/update` keeps its numbers). (5) Check the PUBLIC page: `thumbnails.roblox.com` pictures against our files, and open the game page. No version of the place is made. Guide: Roblox docs "Manage experience icons and thumbnails".

## Car and city games (owner's six faults, 25 Dec 2026, Myanmar City)
The 24 Dec set passed the judges, but the owner found six faults the judges never named. Check these BEFORE the judge test:
- **Real car shapes.** Removing badges is not enough: "looks exactly like a real Lamborghini". Give the car its own front, lights, bumper, wheels and vents. **Own lights and bumper are still not enough: the body gives it away** (a flat wedge with the cabin pushed forward, gills in the side, a thin light band with three lamps, a big black wing). Change the proportions too: longer bonnet, cabin further back, own nose height, round arches.
  - **The test, on the car alone and BEFORE any scene is rendered:** show 4 to 6 fresh judges a 3/4 and a front picture and ask "Which real car is it, or is it made up? Give chances." Pass = "made up" at 60% or more from every judge and no real car above 20%. On 25 Dec the first try went out as "fixed" and was still called a Lamborghini at 80%; a new light band then became, by accident, the face of another Lamborghini (57%). It took seven versions of the car; the last one got 53 to 80% made up (average 67%). Two round lamps in a slanted pod read as DC Avanti / Zenvo; three square light cells and a grille with two cross blades did not. Look in the logo picture too.
  - **The own car costs taps, so measure again after every car change.** With the Lamborghini-like car the new chase was level with the old one (3 of 6); with our own car it came first once in 6, the icon never. Say this to the owner; never put the copied car back to win a test.
- **The logo never covers the car.** Car 70 to 90% of the width, low camera, coming at us. Logo about 55% of the width, at the top, off the lights and the front.
- **60 pixels turns to mud** when sky, houses and smoke all have their own colour. One dark colour, one glow, clean light on the car, few things.
- **No warm smoke beside a landmark:** gold-lit tyre smoke next to the pagoda read as fire. Leave it out or keep it grey and low.
- **A clean icon can be too clean:** car + tower on one dark blue lost 0 to 6 against an older, muddier icon with smoke, street lights and big letters ("cars and city at once"). Keep one sign of the city and one sign of speed. **Proved the same evening:** the same car on a Yangon street, turned into a drift with tyre smoke, went from 0 of 6 to 8 of 12 against the same old icon. What made it work at 60 px: the whole street coloured blue, only signs, windows and the landmark warm, one gold glow, the car the only big bright thing.
- **Car close-ups that look cheap, and the fix (icon, 25 Dec):** a melted-wax bonnet comes from the edge of a small light in the paint: use one very large soft light (9 x 7 m) over the car. A front wheel that shows only a black sliver makes the car hover: turn the front wheels outwards until the rim and the brake show. Tyre smoke needs a bright and a dark side and a start at the wheel, or it reads as fog. Shop signs: blur them so little that the word is still right, or a reader sees a spelling mistake.
- **A landmark is shown with its real detail** (tiers, gold, night lights), sharp against the dark, with the glow low behind the car. A glow behind the tower melts it.
- **Characters:** normal Roblox head, hair that doesn't cut into the face, real clothes, bent arms, one big clear expression.
- **The place must be recognisable** (real signs, bus, taxi, shop), soft in the background. A native reader checks every word, also for political meaning.

What the test taught:
- Kids tap what HAPPENS: chase, sparks, flying money, a clear prize, a face. **A car that stands still loses**: a clean crate opening lost 0 to 6 against an older, uglier close pass with speed and sparks.
- Dark empty sides lose. A grey "sad" half looks dull: tint it cold blue.
- Orange light screened over blue turns pink: mix the colours. A key in a hand read as a knife. Loose sparks and notes look like litter unless they are lit like the scene.
- **Test old against new on the SAME page**, places swapped on a second page, 6 judges, and count who comes first. "Top 3" on separate pages called the crate better than the old picture; side by side it lost every time. Look at the place too: with two equal pictures the one higher on the page wins.
- Do this side-by-side test in round 1, not after the last round.
- Tool: `pair.py` next to this file (needs `home_shelf.py` and a folder with this week's rivals).

## Workflow
1. Research: what the owner clicks + 10-20 live thumbnails/icons of the top games in the genre (thumbnails.roblox.com API in the browser). Save refs in the game's `Assets\...\refs\`.
2. Render the real avatar in Blender (Cycles, white key on the face, strong coloured rim lights, dark background, DOF).
3. ChatGPT makes the final art from a ONE-TRY prompt (templates in the recipe note): attach the render, ONE style reference, the logo for colours. Magenta/transparent rules as in the art pipeline. Attachments must come from the vault (commit the render into the vault, stage it, then upload); the outputs folder is rejected. Keep follow-ups (variants, the logo, a second thumbnail) in the SAME ChatGPT chat with "same exact style".
3b. **Two-pass finish (owner, 27 Nov 2026, GYM ARC icons: Gemini-only art "look very bad"):** ChatGPT first, to enhance the picture (composition, polish, GFX finishing). Then give ChatGPT's result to Gemini to make it NOT look AI-generated and enhance it once more. Never ship a single-pass Gemini or ChatGPT image as an icon.
3c. **Icons are not thumbnails (owner, 27 Nov 2026: two rounds rejected, "the reference image and the prompt is bad", study icons first).** Before any icon:
   - Pull 20 live icons of the genre + the top charts (`make_sheet.py`) and measure them. Copy what the top ones share, not what our thumbnails do. Study: `GYM ARC/Research/2026-11-27 GYM ARC - Icon study (gym icons + top CTR).md`.
   - One character, waist-up or closer, 70-90% of the frame, head big in the upper half, a face with eyes and an open expression (grin, shout, shock) that reads at 60 px. Hair over the eyes or a tiny decal mouth kills it.
   - Show the hook as ONE before -> after (small vs giant), not two equal full-body figures.
   - Bright, saturated, softly blurred background unless the genre is dark.
   - Seasonal icon = the same layout, props and background swapped, so returning players still recognise it.
   - **The reference is a LAYOUT MOCK**, not an old thumbnail: our real avatar cut out and placed at the exact sizes and positions, on the right background, with the logo zone left empty. The prompt names every position, size, expression and colour.
   - **Fill the frame (owner, 27 Nov 2026, v3 -> v4: "way better but other game icons still look better").** v3 had a full-body giant + a tiny kid: head 18% of the icon width vs 34-37% on the top gym icons, character saturation 87 vs 160-177, flat light, three things to read. v4 fixed it: waist-up, head ~35% of the width, double-biceps flex with the arms filling both edges, eyes to camera, hard warm key + coloured rim light, a saturated radial background (royal blue; festive red for Christmas), ONE hook prop (a height ruler on the edge, candy-cane striped for Christmas), no second character. Before showing the owner, build a one-row sheet of ours vs the 5 best genre icons and get an unanchored critique (a subagent measuring head width % and saturation) plus ChatGPT's; fix every gap first.
   - **Aesthetic build (owner, 27 Nov 2026, v4 -> v5: "our character's build look ugly because its not aesthetic", "study about bodybuilding aesthetics first").** Puffy balloon muscles and a boxy shirt read as ugly. Use classic proportions (study: `GYM ARC/Research/2026-11-27 GYM ARC - Bodybuilding aesthetics study (for character art).md`): shoulders about 3 head-widths, waist about half the shoulder width (drawn), hips about 0.6x shoulders, upper arm no bigger than the head, capped delts, flaring lats, crisp separations, fitted shirt. Attach a simple proportion-guide diagram (`v5/proportion_guide.py`) with the identity image, then measure the V-taper on the result and send one "keep EXACTLY, only fix X" follow-up. Crop mid-thigh so the waist shows; this beats the 35% head rule when the body is the selling point.
   - **Correction (owner, same day, on v5): "the arms and the waist is too small ... because of the obliques. it looks weird"; "powerlifters icon build is aesthetic"; "david laid at 16 was aesthetic".** Textbook ratios over-applied look wrong. Natural waist about 2/3 of the shoulders (about 1.5 : 1) with thick obliques and serratus, never a vacuumed 2 : 1 pinch; arms big (biceps about head-wide, thick forearms); dense, deeply separated 3D muscle. Use the owner's named examples (a top icon he likes) as the build reference over generic formulas, and ask which physiques he finds aesthetic before a body redesign.
   - **Second correction (owner, same day, during v6): "for roblox, the build should look robust".** Keep the V and natural waist, but the whole frame is sturdy and chunky to match the blocky head: thick neck, wide solid torso, heavy round shoulders, thick limbs, solid hips and thighs. Never lean or slim.
   - **Third correction (owner, same day, v6–v7):** he chose the aesthetic build over the robust one, with bigger legs (big quads, outer sweep); arms and legs must be the same material and colour. He called the Muscle Legends small-vs-giant before/after layout "sloppy, i want professionalism": for GYM ARC use ONE polished hero and show the hook through the scene (low camera, towering over the gym, a clean ruler), never a second small character with comic effects. When the owner says the icon "doesn't make sense", fix the hook in a professional way, not by copying a cheap genre layout.
   - **Fourth correction (owner, same day, v7):** "our one isnt focused on the character, its focused like 30% character, 30% logo, 30% background". The character IS the icon: waist-up, about 80% of the frame, head about 40% of the width, a small logo (about 28% wide), and a background that is only a soft blur. Gym League's focus is good, but it's too messy. Use one skin tone that harmonises with the palette (warm tan on blue), not gold limbs that clash with the face. A close crop must keep a long torso with a visible taper, or the character looks fat.
   - **Fifth correction (owner, same day, after v7e "looks bad"): "just try to have gym star's character physique, its aesthetic".** For GYM ARC, attach the Gym Star icon as a physique-only reference: smooth, rounded, toy-like muscle with soft simple shading and warm peach-tan skin; never hyper-detailed or veiny. Lesson: after two text-only body corrections fail, stop describing and attach the owner's named reference image.
   - **Sixth note (owner, same day, on v7i): "we need him to do some actions and make him the real focused zoomed in like how powerlifters does it (i actually think powerlifters icon is the best in there)".** A static flex is not enough: show the hero mid-action (a lift), zoomed in tight, with a big prop in the foreground for depth. Borrow only the framing from the reference; change the prop and colours so the icon does not look like a copy.
   - **Seventh note (owner, same day, on v8): "logo too small, they wont be able to read it. look at powerlifters gradients and colors and logo size".** Power Lifters logo: about 55% of the icon width. Two tones: the top word in a gradient matching the hero prop, the second word white, a thick dark outline, a warm neon border contrasting the background. GYM ARC: logo at 0.55 of the width, recoloured gold (`icon_render_25nov/recolor_logo_gold.py` makes `gymarc_logo_v11_gold.png`) to match the gold dumbbell and pop on blue. A logo matching the background colour disappears. Grazing the hair is fine.
   - **Eighth note (owner, same day): "the gradients are so ugly, all the options dont have a good color theme/palette".** A hue-shifted flat saturated background is not a palette. Measured recipe of the good icons (k-means): Power Lifters is 32% near-black plum base, saturated purple only as glow accents (~17%), plus warm orange skin; Gym Star is a dark teal base, cyan light, warm skin. So design palettes as: a DARK base of one hue with a vignette, the bright version of that hue only as light sources and rim light, a warm rim light plus warm skin as the contrast, and a white key light on the face. Render each palette in ChatGPT (background and lighting only), never with a code hue-shift. Logo: a designed vertical 2-stop gradient (light top to deep bottom) in the palette accent, a warm border, a dark plate in the base colour (`icon_render_25nov/recolor_logo_palette.py`).
   - **Ninth note (owner, same day): "i still dont like the gradient".** It was the chrome look: hard metallic bands and highlight stripes inside the letters. Power Lifters letters are clean, near-solid fills with only a soft top-to-bottom fade, the second word plain white, a black plate and one thick neon border glow. Use `icon_render_25nov/logo_clean_fill.py` (output `gymarc_logo_v13_<palette>.png`). Never chrome or striped text fills on GYM ARC logos.
   - **Tenth note (owner, same day): flat clean fills were "even worse"; he wants the shiny gradient of the Power Lifters 400 KG weight plate.** That plate is vivid glossy colour: light tint at the top, a soft bright sheen streak across the upper third (slightly diagonal), deep shade at the bottom, a neon edge glow and a pale edge line. It is NOT grey chrome with hard stripes and NOT a dark core. Code: `icon_render_25nov/logo_clean_fill.py`. Ask which "plate" the owner means before guessing.
   - **Eleventh note (owner, same day): he sent our ORIGINAL logo (gymarc_logo_v10_blue_simple.png) and said "like this gradient".** The original cyan-to-blue gradient logo was fine all along. It only looked weak because it sat on a flat bright blue background. Fix the background (dark palette) before redesigning a logo the owner already approved, and compare against the original before replacing it.
   - **Twelfth note (owner, same day): in a logo gradient, the lightest colour must not be pure white but a "SUPER SUPER light blue" (a very light tint of the logo hue, saturation about 0.16).** `icon_render_25nov/logo_tone.py <deg> <out> 0.16`.
4. Claude adds the logo in code (never let ChatGPT draw it), keeps the original resolution, saves everything to the vault.
5. Small fixes: "keep EXACTLY the same, only change X"; otherwise fix locally (e.g. brighten the face by masking light low-saturation pixels).

## Tests before showing the owner (measure, don't guess)
- **Small-size test:** view the icon at 150, 100 and 60 px side by side with the current icon and 2-3 top games' icons. The hero and the hook must still read at 60 px.
- **Contrast numbers at 64 px:** about 10-15% near-white (lum > 215, low saturation) and 40-50% near-black (lum < 45). Busy bright art with < 30% dark fails: the face melts into the background. **These are for dark/reveal THUMBNAILS only. Icons: measure the genre first** (`measure.py` in `GYM ARC/Research/icon_study_2026-11-27/`). Gym icons, 27 Nov 2026: median luminance 0.51, near-black 11%; our dark 0.34 / 33% icons were rejected.
- **Blur test:** blur it; every key shape must still read.
- **Finishing / grade check (owner 9 Nov: same character render, but the losing icon's lighting, VFX, background, colours, contrast and exposure were all worse, and it got ~23x fewer clicks).** The render is not the icon; the grade is. Measured on his winner vs loser:
  - exposure: mean luminance about 0.28 (winner) vs 0.46 (loser, washed out and over-exposed);
  - blown highlights: < 20% clipped pixels (loser 25%);
  - colour: 1 colour family + its opposite, about 2 main hues (loser had 5 fighting hues). Strong saturation is fine inside one family;
  - face vs background: face about 20x+ brighter than the corners (winner 24x, loser 10x); corners near-black (lum < 0.05);
  - VFX sit around and behind the hero, never on top of the face, and never more than one glowing focal point.
  If a ChatGPT result fails these, fix the grade (darken/vignette the background, cut the hues, pull the exposure down, keep the face bright) before showing it.
- **Framing:** icon face ~70-80% of the width, everything 8% from the edges (rounded corners), no text/logo on the icon. Thumbnails: nothing important in the bottom ~15% (player counts), top-left free for the logo, test at 384x216.
- **Home page test, every game (from @nebula.blx, 23 Dec 2026).** Start with about ten ideas, one game moment each, then 3 to 4 versions of the best two. Put each on a fake Roblox home page among 11 real rivals: `python "Roblox Playbook/Tools/home_shelf.py" OUT --ours a.png b.png --rivals FOLDER`. Same rivals and same spot for each of ours.
  - One fresh judge per page, not told which is ours: "You are 9, on a phone, 2 seconds. Which 3 do you tap first, which 2 never?" Never the maker, never one judge for two pages.
  - Pass = top 3 on most pages and better than the live thumbnail. Otherwise fix the named weakness and retest, 3 rounds at most, then change the idea.
  - It is only a filter. Roblox's own test against the live winner decides. Use this week's rivals. Study: `Roblox Playbook/Research notes/2026-12-23 Watch study - nebula.blx Opus 5.6 thumbnails (home page test).md`.
- Judging two options: score both on these tests and say which wins and why, with the numbers.

## Lessons (25 Dec 2026, Creature Tower Defense, blind tests next to live rivals)
- Render our own models in Blender, then let Gemini finish light, materials and background only (recipe: roblox-chatgpt-art-pipeline skill). It beat the plain render every time.
- One big face or one huge idea (LVL 1 -> MAX) beats a scene with several small things. Props must be recognised at 240 px: a flying slipper was read as a pizza.
- Put the old and the new version on the same shuffled page of rivals. Never compare scores from different judges.

## Lessons (26 Dec 2026, Creature Tower Defense, home page test)
- **A hit that lands beats a pose.** The slipper smacking an enemy, with a burst, averaged 5.5 of 12; the posing boss face in the same slot got 10.
- **LVL 1 -> MAX was the only picture of ours in the top 3 (1st).** A "better" version with grey rain and gold got 6th: bright flat colours won. Don't touch a winner.
- **Icon: whole hat outline + burning eyes on dark blue (6.5)** beat a tighter crop (9), an orange background and a pale blue one (both 11).
- **A thin black outline did not lift our rank** (icon 11, hit 7, wave 7). It makes shapes clear at 100 px, but without glow and rich light the picture reads as cheap beside the rivals.
- **Two fresh judges per picture at least.** The same picture got 3rd and 8th, or 4th and 10th. One judge proves nothing; differences under 3 places are a tie, and on a tie the live one stays.
- **Save the test pictures, check that they exist, THEN start the judges,** in a later message.
- Judges tap known names first (Goku, Skibidi). We can't use those, so aim to be the first ORIGINAL game on the page.

## Lessons (26 Dec 2026, Creature Tower Defense, ten ideas -> "BOSS 1 HP!")
- **Words that state the situation were the biggest lever.** The same picture went from 10.9 to 6.9 with words; the slipper hit plus "BOSS 1 HP!" reached 1.8 (small judge). Three words at most, big, top left. Say WHOSE HP it is: "1 HP!" alone made kids think they had one life.
- **Ask every judge "what do you do in this game?"** It caught a false winner: the boss held a bone flute and kids saw a cannon. Without the "cannon" the same picture fell from about 7 to 11. A picture that wins by being misread is out.
- **Check the winner with a second, stronger judge model.** Haiku put the new thumbnails far above LVL 1 -> MAX (1.8 vs 6.0), Sonnet put them level (7.6 and 6.9 vs 6.8). Haiku mostly rewards words. Report both numbers; only claim what both agree on.
- **Always put the live picture in the same run.** The same live thumbnail averaged 7.3 in one run and 3.9 in another. Never compare across runs; 12 judges per picture for a final.
- **Ten rough ideas first (45% size, no finish), then ten small changes of the best.** Funny stories without words were called "babyish"; more lightning and purple didn't help, half the page is purple already.
- **Show a prop from its best-known side.** The slipper seen edge-on was "a sword"; with its top to the camera it reads.
- Tool: `Games/LegendsTD/art/store/judge.py` pastes our picture into one captured home page and asks N small judges in parallel (about 15 seconds per 8 judges), far cheaper than agents.

## Lessons (27 Dec 2026, Creature Tower Defense, "LEGENDARY 5%!")
- **A number needs its meaning beside it.** Same picture: "ONLY 5%!" was read as a sale or a trick (6.3 small judge), "LEGENDARY 5%!" as a rare catch (2.1), in the same run.
- **Use the game's own rarity word.** "SUPER RARE" would have been wrong: he is Legendary, and Rare is a lower step in our game. Check the config before writing a word.
- **Words can have a second meaning:** "MINE!" was read as mining by some.
- **Check who the crowd is.** A mob of angry monsters in the clothes of one country reads as that country's people.
- **Look at every corner at full size:** the browser capture had the mouse pointer in it.

## Lessons (26 Dec 2026, GYM ARC, icon + 3 thumbnails)
- **OWNER REJECTED THIS SET: "It looks bad"** (26 Dec). The live icon and thumbnails stay until the next try. The reason wasn't given, so don't invent one. What it proves: about 40 versions, 28 AI judges and "wins with both models" didn't predict the owner's eye. So:
  1. **Show the owner early:** three rough pictures in clearly different looks, before any finals. Finish only the look they pick.
  2. AI judges only sort ideas. Never write "wins" on the sheet as if it settled how it looks.
  3. These finals already came out of ChatGPT (from our Blender render). More ChatGPT turns on the same look are not a new try: change the look itself. Fresh viewers had warned about the "AI-looking" shine; a warning like that stops the finals.
  4. Start the next try from the pictures the owner liked: the live 7'0" set ("i think this is the best looking thumbnail"), with true numbers (6'6"), the new body, no Santa hats.
- **A story beats a pose, every time.** Too big for the door, a kid beating a sweating boss, a slam that throws kids in the air: all far above every posing lifter, icon and thumbnail.
- **Icon: the same boy before and after with two true numbers** (5'0" -> 6'6") plus two small "+500" was the best of about 40 versions. In the run that picked it, it led the live icon with both judge models; on new pages it won with the small one (2.0 against 4.3) and only tied with the stronger one (2.8 against 2.6). Without the +500 the stronger model put it behind.
- **Four judges are noise.** The same picture got 2.2 and 3.7. Use 12 per picture, both models, live picture in the same run. After picking from many versions, run the winner once more on new pages; only that number is fair.
- **Ask the judges WHY and build that.** "Big weight in my face, numbers going up" told us what the live icon did better.
- **The logo on a thumbnail cost places** with the small model and did nothing with the stronger one: logo on the icon only (Roblox prints the name beside it).
- **Path to a clean finish:** our Blender render of the real bodies -> ChatGPT finishes it, the whole set in ONE chat ("same look") -> words, numbers and logo by code. One fault per follow-up: "same picture, change only these three things". A blurry shirt edge in the render comes back as dirt on the skin: clean the render first.
- **Account safety:** ask for a HIGH round neckline, loose pants, and something in front of the hips (a broken door). A fresh viewer flagged tight pants I had not seen.
- **Arm wrestling:** ask for two clearly separate hands in two skin tones, both elbows on the table, else the fists melt together.
- **Letters by code:** fill the holes of 6, 0 and between logo letters with the dark edge colour, or white specks show.
- **Don't change pictures while judges load them, and one judge job at a time** (7 at once left 0.08 GB of memory).
- Tools + prompts: `GYM ARC/Art/Icon_2026-12-26/`.

## Lessons (27 Dec 2026, GYM ARC, rounds of ten)
- **Finish = ChatGPT from the chosen rough, with our earlier finished picture attached for the people.** Blind, same idea: 3rd to 4th of 12; Blender film render + one ChatGPT pass 6th; pure render last (many small arm bulges and stock hands that cannot grip turn to mush at phone size). Use a render only as the guide for pose and hands.
- Words that worked: "arms strong but simple, two or three big clean muscle shapes", "three thick fingers and one thumb", "simple flat printed toy face", "the two hands really hold each other", a very bright white-orange glow behind a black figure.
- **Action beats a big calm face, one joke beats two.** Winner: the arm wrestling table breaks and the boss flies at us, cat on his helmet.
- Logo: small (0.29 of the icon's width, 0.15 of the thumbnail's), in the corner with the least story. At 0.36 to 0.42 it covered the face and the hands. With the small logo the icon did as well or better than without.
- What still beats us: weak to strong side by side ("I get it instantly"). Growing is our real game: make that thumbnail next.

## Upload
**Uploading from Chrome (25 Dec 2026):** the page's one hidden file input only listens after its Upload button is pressed. Set `input.click = () => {}` in the page (so no Windows file window opens), press the button, then use `file_upload`. The Detail page takes one picture at a time and puts new ones on top (drag the best to first, Save Changes); Home takes up to 5 at once, then tick Active, Save Changes, Start. The icon's input works without the button.
Creator Dashboard > Places > Thumbnails. Home page: 2-5 active (thumbnail personalization ranks by Qualified Play-Through Rate); keep an old one 2-3 days as a baseline; don't touch until the next update. Detail page: the same thumbnails + 3-5 real gameplay screenshots (+ gameplay video). Check the experience's maturity label too: a higher age label hides the game from younger players.
## Lessons (27 Dec 2026, Creature Tower Defense: the lettering)
Owner: "The texts and fonts are kinda throwing the thumbnail and icons off, because its the font and the exact one that every claude uses."
- **Never stamp words on a picture in LuckiestGuy (or Bangers, Fredoka) with a white or yellow-orange fade and a thick dark outline.** It is Claude's default, so it makes good art look machine-made.
- **Swapping the font is not the fix.** On the home page captured that day, none of the 11 rival tower defense games had a slogan: no text at all, the game's own drawn logo, or numbers that belong to the scene. Start every picture with NO words; the picture must work like that first.
- If words are needed, two ways that sit inside the picture: (1) **a real object in the scene** (5% as solid gold pieces flying out of the chest, lit by the chest, coins in front and behind); (2) **lettering drawn for this one character** (LEGENDARY in bone-white letters cut like his fangs, partly behind his ear). Never the same lettering on two different characters.
- An icon tells it with the face and the hit (squashed cheek, crown flying off), not with "BOSS 1 HP!".
- **Judges mislead here:** small AI judges reward words and read the slogan back as the idea. They pushed us to stamped words. Use them to compare two scenes, not to decide about lettering; the owner sees the looks side by side before any is finished.
- Measured (10 strong judges each, place out of 12): stamped font 6.0, drawn letters 6.2, no words 6.6, gold number 6.9 = no real difference, so the words were not buying clicks. A number alone ("5%") reads as a sale or free money.
- **The owner picked lettering drawn for the one character ("C, claw letters").** That is the default way now: bone claws for the Chupacabra, knitted wool for the grandma, purple felt and gold for El Silbon, ice with snow for Kappa.
- **Change the lettering, keep the story words.** Cutting "LVL 1" + arrow and "1 HP!" and leaving only MAX / BOSS dropped the pictures to places 8.2 to 11.4 of 12; with the same words back in the new letters they were about level with the old ones (7.0 to 8.2 against 6.3 to 7.5; 6 judges, so noise).
- **Ask fresh judges what the main object is, at 150 px, before anything else.** The sandal read as a wooden mallet 4 of 4; redrawn with the open foot hole and strap it read as a slipper 4 of 4.
- An icon with no words can fail too: "silly duck, can't tell what the game is" (8.8, with the ice words 5.8). Loose round beads near a mouth read as food or Christmas.
## Lessons (27 Dec 2026, Creature Tower Defense: 45 icons in four rounds)
- **A person AND a creature together, coming at you, plus the game's name** beat everything else (5.2 of 12). One creature or one face alone, however well drawn: 7 to 10, "cool, but I can't tell what the game is".
- **The name beats a slogan on an icon.** "CREATURE TD" in real material made judges describe the game right; "BOSS 1 HP!" made them expect an easy boss game.
- Two strong colour halves (red to cyan) read at 50 px; dark red on dark red turns into "a muddy blob". Name in the lowest third, light steel or light stone, big; one calm background.
- Grandma faces lose on icons ("is this a cooking game?"), a lone hat boss reads as a robot or a mushroom.
## Quality bar (owner, 27 Dec 2026, Creature Tower Defense): "i liked that icons quality"
- About `Games/LegendsTD/art/store/gpt/in10/owner_pick.png` ("the best one by far"): the finish, not the idea. What it has: soft rounded edges, a fine surface on every material (felt hat, wood grain, cloth), light from the glowing thing falling on hands and face, a coloured rim light, clean toy plastic, few things in the picture, sharp. ChatGPT drew it. Attach it as the quality reference for every final icon and thumbnail and compare side by side before showing.
- Check a unit's level looks in the game's own icon sheets before drawing: the picture tool invented gold gloves, a leather jacket and a bullet belt.
## Letter gradients (owner, 27 Dec 2026, on the gold MAX letters): "These gradients are bad. Use the gradients from the studgui pack"
- What was bad: the picture tool's gold, orange to yellow and back to orange with a light band in the middle.
- The pack's text gradient is always TWO colours, straight down, no bands: white on top, one strong colour at the bottom. Read out of the file: yellow #FFF947 (also #FCFF54), cyan #3AEFFF, green #53FF61, purple #EE33FF, orange #FFAE3C, red #FF0004 to #B30003, title grey #888888, blue number #00FFFF to #54C3FF, green number #8AFF05 to #2AFF2A.
- Put it on in code, never by prompt: trace the flat fronts, fill them with the exact gradient, one even dark gold line round them, keep the drawn sides and shadows (`Games/LegendsTD/art/store/gpt/pack_letters.py`).
- Only the gradient comes from the pack; the pack's font stays off pictures (owner, same day).
- Same day, owner: "Yes, the icon too" (steel CREATURE TD). On big letters take the pack's LIGHTER white to grey, #FFFFFF to #B0B0B0 (its SHINY and REQUIREMENTS): the window-title grey #888888 looks dull that large. Curved or arched words: give every letter its own white top and grey bottom, or the outer letters turn darker than the middle (`gpt/pack_letters_icon.py`).
- **Creator Hub thumbnails in Chrome (27 Dec 2026):** the file input ignores files until its own Upload button was pressed, and that button opens a Windows file window. Run `HTMLInputElement.prototype.click=function(){}` on the page first, press the button, then `file_upload` to the input. Home takes 5 files at once and at most 5 active ones (untick old before ticking new); the game page takes one at a time and puts each new one on top, so drag the order after. Then compare Roblox's public pictures with our files.
- **Deleting on the game page (27 Dec 2026):** row menu > Delete > Delete. The window can stay open 10+ seconds and the page's list goes stale, so never click the next row by position: check `games.roblox.com/v2/games/<universe>/media`, reload, look, then do the next. One of three deletes silently did nothing and had to be repeated.
