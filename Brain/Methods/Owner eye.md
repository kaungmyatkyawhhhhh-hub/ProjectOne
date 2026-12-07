---
tags: [brain, method, gate]
created: 2026-12-06
---
# Owner eye: catch what the owner would catch, before he sees it

Owner, 6 Dec 2026: "just replace me already. why do i keep having to say u so many things. replace me and keep improving that version of me". Every correction he had to make is a check I skipped. This method is his eye, written down. Run it on EVERY piece of work before calling it done, and add a line every time he still has to correct something (that means this list missed it).

## When
Before building anything (steps 1-2), and before reporting anything as done (steps 3-5). In founder mode, always.

## 0. The IMPORTANT rules first (owner, 6 Dec: "NEVER SKIP 'IMPORTANT'")
The vault's CLAUDE.md is marked IMPORTANT and overrides habits. Every task, before any building: read `Brain/00 BRAIN.md` and follow the method that fits (say which in one line), read the game's CLAUDE.md, read `Roblox Playbook - Rules for every game.md` for features/art/UI. Skipping these is how the plate mistake happened (the Real-world look match method already said "study the real thing first").

## 1. Study before building (never skip)
- A real object (plates, bars, machines, food, buildings): [[Real-world look match]]. Search its real parts, sizes, materials and finishes first. Write a short study note in the game's `Research/` folder.
- Anything judged by eye (UI, icons, effects, a screen): [[Reference study]]. Look at the best Roblox game that has it (vault Research first, e.g. UTG for plates, TDS for UI) and list what makes theirs look good.
- Only then build, and build TO the study, not to a guess.

## 2. Look questions the owner always asks
- **Does it look like the real thing?** Right parts (a bar has two sleeves, collars, end caps, knurling), right shape (plates are flat with square edges, not donuts or car rims), right SIZE differences (a 5 LB plate is much smaller than a 45).
- **Is it premium?** Shine = real reflections and gloss (PBR roughness/metalness, environment reflections), never a gradient that goes dark-light-dark, never the Reflectance property's flat mirror bands.
- **Is it detailed up close?** Zoom into every button, icon and part (see [[polish-means-close-up-ui-pass]] in memory). Thin line icons, plain boxes, empty bars, a white dot on a square = placeholder = bug.
- **Is it branded and ours?** Our name on our things (plates say GYM-ARC), our UI kit only, our art style.
- **Does it look like the same game as the best screens** (Store, Pump Shop, Coach Dex)? Phone-size screenshot side by side.
- **Is it a SALES screen (store, offer, pack)?** Then calm glass is wrong. Product art is the biggest thing (about half the card), lit from behind in its own theme; contents read at a glance (icon + big number + word, never "x3" / "2x 30m" codes); price on the kit buy button with the Robux icon; text never over art; one card is the hero and the rest step back.
- **Locked / empty / disabled states** look designed too (not a dark box with a thin orange padlock).

## 3. Play questions the owner always asks
- What does a kid on a phone see and feel right now? Anything confusing, any jargon ("(PASS)"), any two things on screen at once?
- Does every system still earn its place, or is there a simpler version (owner: one PLATE SHOP, not a shop + a forge)? Simple beats complex.
- Can anything get stuck (joystick after leaving a machine, a camera, a hidden HUD)? Test the way back out, not just the way in.

## 4. Check side by side
Screenshot ours next to the reference (the real object photo or the top game's frame). Ask: "what makes ours look amateur next to it?" Fix the worst thing first. Repeat until nothing stands out.

## 5. Report only after 1-4
Then log the decision (game's Decisions note), and if the owner still corrects something: add the missed check to section 2 or 3 here, a Lessons entry, and keep going without waiting.

## Log (every owner correction this list missed)
- 6 Dec: plate icons were round-edged same-size discs (no study) -> section 1 + "right shape / size differences".
- 6 Dec: "shiny" done as a gradient; owner means reflective, glossy, premium -> "Is it premium?".
- 6 Dec: bar had no far sleeve / plates -> "right parts".
- 6 Dec: plate icon button, thin X, AUTO REP (PASS) padlock, empty GROWTH SPURT bar, SEE TITAN's thin X, the blobby physique icon, the locked plate tile -> "detailed up close" + "locked states".
- 6 Dec: brand the plates GYM-ARC -> "branded and ours".
- 6 Dec: remove the Plate Forge, one PLATE SHOP -> "every system earns its place".
- 6 Dec: joystick on a machine; never get it stuck -> "the way back out".
- 6 Dec: plate prints blurry ("4k quality texture") -> zoom into every texture in game; draw big, then downsample to 1024.
- 6 Dec: plate menu moved / resized with the camera, and ran under the GROWTH SPURT card -> "test the UI while you move the camera and hover", and lay out from still things only.
- 6 Dec: bright blue GROWTH SPURT card was hard to read -> "can a kid read every word on it at a glance?".
- 6 Dec: Santa hat floated above the head -> try every wearable on a real player in Play, close up.
- 7 Dec: owner's real phone (2.17:1) found HUD collisions and a see-through mirror window -> section 3: check a WIDE phone (896x414) + 844x390 + PC, open every window over the HUD, prompts hidden under windows.
- 6 Dec: "why are u not using fork" -> split independent fixes into parallel sessions from the start.
- 7 Dec: Store + glass STARTER PACK card "still dont look tempting ... starter pack is even worse now" -> section 2 "Is it a SALES screen?": info cards are calm glass, offers are not. An offer shows the product big and lit (themed glow behind it), its contents as icon + big number + word, the kit buy button with the Robux icon, names never over art, badges on the frame edge, ONE hero card. Study top games' offer details first.
- 7 Dec: progress bar with a see-through white slab on top ("another bar that is transparent white on top") -> "Is it premium?": no white overlay hacks on fills; highlights in the fill's own hue; fix the kit component.

- 7 Dec: pass icons: our cartoon gift-style icons vs Gym League's "professional" ones -> study the genre's top pass sheet first; paid passes = our character render + tier light + one frame + wordmark.
- 7 Dec: pass icon frame "looks bad" (flat plastic app-icon rim, pale grey ring, moire knurl) -> frames are a thin LIT metal bevel (height-map shading, specular ridge), never a flat gradient band.
- 7 Dec: "all the icon texts are not great" (flat pale fill inside a thick navy blob) -> wordmarks copy the top game's text build: chrome fill with a hard horizon, thin dark outline, solid 3D extrusion, soft shadow, smaller and off the face.
- 7 Dec: "the hands look lowpoly" (blocky mitten fists in the renders) -> zoom into hands/fingers on every character render; prompts ask for defined fingers, knuckles and thumbs.
- 7 Dec: loading-screen PLAY off-centre on the owner's phone -> the layout maths was right but its INPUT was stale (a guard loop had disabled the safe-inset probe gui, so it read 800x600). When a layout is wrong on one device, print the numbers it is built from (AbsoluteSize, insets) before touching the maths; measuring guis get GuardSkip.
- 7 Dec: forged plates 100-240 rebuilt in the approved 5-45 moulded style with SOLID colours -> "look like they have no design but i like how they are reflecting". When a set has a premium tier, "same family" means same shape, letters and finish, NOT plain: the heavier plates still need the surface design the owner chose for their weight band (fleck / swirl / speckle / camo refs). Keep what was praised (reflection) and add the design on top.
- 7 Dec: Candy Cane + Snowflake auras "looks so bad" (flat peppermint/snowflake billboard discs in a straight row behind the back) -> an aura is energy ON the body (wisps spiralling up, glow, sparkles at different depths), same family as the approved auras; themed objects are small low-poly 3D models orbiting at varied heights, never a row of flat stickers. Check every new aura front/back/3-4 next to an approved one.
- 7 Dec: plate designs "blurry and not sharp" -> a procedural pattern must have CRISP edges: build its noise at full working res (4K) and cut it with a narrow threshold (1-2 px AA), never a wide alpha fade or upscaled low-res noise; render UI pictures at 2x and Lanczos down (Cycles denoise smears fine flecks). Zoom 3x into the map and the icon before sending.
- 7 Dec: SATURDAY tab "doesnt look good at all" after I patched the founder's 4 points one by one (square photo on a panel, blue locked button, lone calendar in an empty half) -> fixing listed points is not done: after patching, look at the WHOLE screen fresh (composition, dead space, hero, colour clash) and redesign if it reads as parts placed, not designed.
- 7 Dec: owner's "exclusive lifting VFX" idea was built as 5 separately sold LIFT FX sets -> wrong: they meant custom Blender lift effects as part of LIMITED-stock auras (what makes a limited worth it). When an owner idea comes right after talking about a specific item (here North Star), read it as about that item first; restate the idea in one line before starting a worker on it.

## What passed with no owner help (creativity, not a recipe)
- 7 Dec: the CANDY CANES! first-time card (great-xmas-event worker, made by itself; owner: "omg we are finally improving ... made a ui by itself without needing my help for visual reworks"). Then the owner corrected me for calling it a recipe to copy: "u know that was something called Creativity ... if another one is exactly same with this one, that wouldnt mean creativity".
- **Rule:** never clone an approved screen as a template. What passed was the THINKING: start from what this player doesn't know yet (blind kid sims), then invent a layout that fits this one moment, inside the kit's style (kit frames, buttons, fonts). Each new screen gets its own fresh idea; the kit stays the same, the design doesn't.
- 7 Dec: the FROST GIFT icon (a crystal-blue faceted ice box with a gold ribbon and bow, four gold sparkle stars around it, and a dark navy outline; it reads on dark and light backgrounds) and the Blender-made lifting VFX. Owner: "i really like how this looks and also the lifting vfx made in blender too". What passed: one clear material idea per object (ice crystal facets vs gold ribbon), a strong silhouette with a thick outline, and VFX built as real Blender art rather than stock emitters. These are proof the pipelines work (art + Blender VFX), not shapes to clone.
- 7 Dec: the new NEXT BOSS card (glass panel with a lit rim, a portrait tile, a small grey label "NEXT BOSS" over a big white title, one grey detail line, one big green kit button) next to the old STARTER PACK card (ornate gold frame, painted orange background, red price button). Owner: "up is the new, bottom is the old. the new style really looks so much better". So the house STYLE is now the glass kit (calm see-through glass, clean type hierarchy, one strong kit button); ornate painted gold frames are the old look and get replaced. Style, not layout: each card still gets its own idea.
- 7 Dec (correction): I sent the FROST GIFT as the "quality bar" for the Store pass icons, and the new set came out as cartoon objects (a lightning bolt, a coin pile, a crown). Owner: "gym league gamepass and product icons look professional and related to their game but our one looks like a cartoony kids gamepass product icon". **Rule:** pass and product icons are about THIS game. Show our buff GYM ARC character (the body is the product) in one shared premium frame, with a tier-colour energy glow, a rim light and a big stroked wordmark or number ("2X", "+1"). Follow the icon recipe in [[2026-12-07 GYM ARC - Gym League monetization study]] §4. A liked icon for one job (an event gift) is not the style for another job (paid passes).
- 7 Dec: the 10 AD CREATIVES passed ("ngl they look actually so great"). They were made in ONE ChatGPT chat with the 7'0" winner attached ("EXACT same style, change ONLY ..."). What passed: one template (bright sky + light rays, glossy toy giant with a big grin, tiny shocked kid, one sticker word or number), with each creative changing only the hook and the sky colour (pink +1, red arm wrestle, ice FROST, gold GOLD, orange TOO HEAVY!). File: [[2026-12-07 Ads - 10 creatives for the 300 USD test]].
- 7 Dec: the new AURA icons passed. These are the real in-game aura rendered on our buff character, tier-coloured light on a dark field, in the steel card frame (offer-design worker). Owner: "i like how our aura icons look now". This is proof that the game's own character + real effect + tier light works for our paid icons.
- 7 Dec (correction): the North Star limited (799 R$) shipped to Studio as "Look only" because of my kid-safe "cosmetic only" rule. Owner: "NOO, players wont buy if its look only". **Rule:** premium and limited items must GIVE something big. Lead the card with the boost numbers. Kid-safe means honest (real stock, real numbers, free progress never blocked), not powerless.
- 7 Dec (correction): the owner pointed at a spot by screenshot ("the north star stand should go to there"). The worker put it on the OTHER side of the doorway. Owner: "its on the wrong side". **Rule:** when the owner gives a spot by screenshot, name it with 2 anchors visible in their shot (e.g. "left of the doorway, under the REST poster, right of the Muscle of the Day board"), send the worker that sentence AND the image, and compare the result shot against the owner's shot from the same angle before accepting.
- 7 Dec (correction): I cut North Star stock 500 -> 25 from the sim (~13 sales/30 days). Owner: "WAIT WHAT 25 IS TOO LITTLE atleast 100". **Rule:** limited stock is never below 100. Small-traffic FOMO comes from the end date and the live count moving, not from tiny stock. Sim numbers set the direction, not the floor.
- 7 Dec (correction): the Frost Titan SKIN was given a lift-VFX kit. Owner: "skins shouldnt have lifting vfx, auras can have lifting vfx". **Rule:** a skin = the body look (it may have body FX); lift VFX kits belong only to auras. A paid drop with a lift kit is always an aura.
- 7 Dec (correction): the boost chips on the North Star board (coloured plates with icons: +100% EXP / 2X COINS / STARLIGHT / LIFT FX), the Store buttons and the label frames were rejected: "these look so bad ... u see in blade ball, there is none of that and even if there is, it looks good. our game style is good but that design ... doesnt look good". **Rule:** do not stack small framed chips. Blade Ball shows the art big and almost no labels; what text there is is bold white outlined words straight on the art or on one strong slanted tile. Labels without frames beat many little plates.
- 7 Dec: the owner on Gym League's shop (flat dark-red panel, potion tiles in a grid, a 899 Meal Pack and a 652 Ultra Potion Pack with coloured line lists): "clean but i dont like, its not that tempting". **Rule:** clean is not the goal; tempting is. Each product must make you WANT it: big hero art doing its thing, a glow or motion, a live preview (TRY), urgency only when it is real (limited stock/timer), and the reward shown as a feeling (a giant you, a lift effect), not a list. Clean tiles + a line list = forgettable.
- 7 Dec (correction): I offered TITLES as grinder rewards. Owner: "u forgot we completely remove titles?". **Rule:** GYM ARC has no titles. Before proposing a reward type, check it still exists (Decisions.md / Current State). Rewards must be visible things: cosmetics, auras, world items, badges, leaderboard spots, small boosts.
- 7 Dec (correction): "for skins we shouldnt do low poly. theyre designed to be rare and only a few people in the server will wear it". **Rule:** low-poly is for props, decor and the world. Rare skins, their FX and rare wearables get high detail, with an LOD beyond ~60 studs.
- 7 Dec 2026 (GYM ARC North Star card): the owner gave a target card and asked for it "exactly the same". Card art needs more contrast and saturation (grade it, a flat portrait looks dead); the title fills the card width; LIMITED is a red slant and the timer a navy slant; Buy is a gradient yellow button plus a separate square Gift tile; a thick gold frame with an animated Roblox UI glow. The buy and gift button art comes from ChatGPT, not code (overrides the earlier "frames in code" rule for buttons). Files: GYM ARC/Research/shop_buttons_2026-12-07/owner_northstar_card_TARGET.png.
