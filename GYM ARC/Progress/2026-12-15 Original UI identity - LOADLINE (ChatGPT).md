# Original UI identity: LOADLINE (ChatGPT, 15 Dec 2026)
The owner, seeing our Silver's-style inventory: "this is too close to silver's gym one, it will look like we are copycat".
Asked in a fresh chat: https://chatgpt.com/c/6b20ab29-6554-83ec-926a-a256d517ae91

**Diagnosis:** dark UI is fine. The copy is the combination: smoky brushed metal, white L-shaped brackets, a condensed uppercase tech font, flat buttons with an underline, thin white borders, gold cash. Recolouring won't fix it.

**ChatGPT offered 3 directions:** A LOADLINE (industrial gym equipment and premium sportswear), B AFTER HOURS (ivory/oxblood/olive, "Athlete Passport" stamps), C UNDERGROUND CIRCUIT (cobalt/rival red, versus cards). **It recommends A, LOADLINE**, scoring it 9.5 for distinction from Silver's, 9.5 phone readability, 10 fit with the gym.

## LOADLINE spec
- **Panels:** rectangular with ONE clipped bottom-right corner (10–14 px). Matte carbon with subtle directional light; no smoky metal, no brackets.
- **Frame motif:** a thick vertical identification strip beside major headings.
- **Fonts:** Montserrat ExtraBold for headings, Builder Sans Medium for body, Montserrat Bold for numbers. Sentence case for ordinary labels; UPPERCASE only for ranks and titles.
- **Buttons:**
  - primary: solid ember-orange slab, dark text, clipped corner; at most ONE per panel;
  - secondary: raised charcoal slab, white text;
  - selected: fully tinted surface, not an underline.
- **Icons:** bold filled silhouettes with occasional diagonal cutouts; 128 px canvas, 12% padding, monochrome.
- **Motion:** weighted compression, segmented meter fills, mechanical snaps.
- **Sound:** plate clinks, rubber thuds, selector-pin clicks.
- **Palette:**
  - carbon #101214 (background), graphite #1C2024 (panels), raised steel #292E34 (cards, buttons), seam #363B42 (borders, 1 px max);
  - chalk #F2F1ED (text), ash #A0A5AC (secondary text);
  - ember #F17852 (actions), brass #C49A48 (cash only), recovery green #65C69B (success).
- **Mix:** 60% carbon, 25% raised surfaces, 10% chalk/type, 4% ember, 1% gold.
- **Signature element, the ARC Gauge:** a 9-segment semicircle gauge like stacked plates. Used for pump, spurt progress, PR attempts and training intensity; the segments flash when it completes.
- **Borrow:** Underground's versus-card energy for arm-wrestle boss intros, and After Hours' passport stamps for the athlete record. All of it drawn with LOADLINE components, never 3 styles in one game.

## Remove from the current Silver-like UI
- white L-brackets, removed completely;
- smoky brushed metal, replaced by solid matte graphite;
- thin white outlines, replaced by dark 1 px seams;
- condensed tech font, replaced by wide Montserrat;
- all-caps everywhere;
- underline-selected tabs.

## Mistakes to avoid
- a recoloured Silver's (same shapes and proportions);
- everything metallic, scratches and bevels (matte with good type looks more expensive);
- every element angular (clipped corners only on major windows and primary buttons);
- going futuristic (no holograms, scanlines or cyan circuitry: "a gym, not a spaceship");
- overusing orange (it marks the ACTION only).

## Round 2: creativity (owner, 15 Dec: "this GUI looks good but it has no creativity in it")
Asked in the same ChatGPT chat. ChatGPT's verdict: "LOADLINE needs a signature, not more decoration". The inventory should feel like "your personal equipment locker". It names this LOADLINE / IRON CULTURE: borrow from the objects the game is about, not from other Roblox games.

**References, with the one detail worth borrowing from each:**
- Eleiko competition plates: weight-coded plate colours, used for rarity.
- Life Fitness Insignia: the weight-stack selector pin.
- Rogue Ohio Power Bar: knurling, in small grip zones only.
- Nike Metcon: smooth matte surfaces with small textured functional zones.
- Strong app: numbers dominate the descriptions.
- EA FC Ultimate Team: collectible item cards.
- RIVALS: the item art is the hero, not its frame.
- Persona 5: menus with expressive motion.

**ChatGPT's top 3:**
1. a plate-ring backing behind item art, plus plate rarity markers;
2. a stamped heading with a big cropped ARC watermark;
3. a weight-stack selector pin on the tabs.

**Also suggested:**
- knurled grip zones (3–5% of the UI at most);
- athletic tape for the worn state;
- rack and locker numbering (only when it's real data);
- a chalk-puff stamp on equip;
- the ARC Gauge for collection progress;
- plate-loading motion and sounds.

**Never add:** chains, decorative dumbbells, bolts or rivets, chrome, scratches, hazard stripes, glowing rarity borders, flames.

**Paintover:** not made. ChatGPT's upload control would not take our screenshot.

**Built as an Edit preview (not in the game yet):**
- **What it has:** all of the above except the numbering, the chalk puff and the motion/sound (plate ring, plate marker, knurl strip, selector pin, tape, cropped ARC watermark).
- **Rarity colours (IPF plates):** red = legendary, blue = rare, green = uncommon, white = common.
- **Files:** pieces in `Art/UIKit/loadline_15dec/` (`make_iron.py`, ids in `ids.md`); preview in `iron_culture_preview.jpg`.

**Paintover (round 2):** `Art/UIKit/loadline_15dec/chatgpt_paintover_iron.jpg`. It was made from a text description of the window because the attachment limit was hit. Compared with our preview it has: real item photos with an ARC logo on the plate rings, UPPERCASE item names, the ARC watermark visible behind the header and on the gym wall, the knurl strip beside the title, tabs as small slabs, the gauge beside the buttons with a divider, and a chalk tick on the selector pin.
