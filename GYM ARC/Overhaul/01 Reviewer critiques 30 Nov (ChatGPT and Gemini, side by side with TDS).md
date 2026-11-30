# Reviewer critiques, 30 Nov 2026: our game beside TDS

Prompt: an art director's blunt critique, no scores, of `compare_tds_vs_ours.jpg` and `ours_flow.jpg` (in `GYM ARC/Review/2026-11-30 overhaul audit/`). The ten causes are summarised in `00 Overhaul bible`. This note keeps the parts of each answer that the bible doesn't repeat.

## ChatGPT
Chat: "Art Direction Review" (chatgpt.com/c/6b0cc989-24d4-83ec-8533-c74cc8cba47b).

### Its verdict
- "A looks like a game with an established visual identity. B looks like a Roblox map with a collection of independently designed UI components placed on top."
- The assets are not low quality: Benny, the Frost Titan and the logo have strong potential. The game has several competing identities:
  - a competitive sports logo;
  - a generic dark dashboard HUD;
  - a premium gold store;
  - a semi-realistic brick gym;
  - a colourful low-poly Christmas world;
  - a dramatic cinematic intro.
- "Stop polishing individual components in isolation. Establish one art bible and rebuild everything against it."
- The next milestone is not more content: "making a single ordinary gameplay screenshot look unmistakably like GYM ARC, even with the logo removed."
- Build a reusable component kit before migrating screens, or each rebuild adds another slightly different style.
- "Do not start another round of tweaking snow particles, button highlights or statue materials. Those are not the bottlenecks."

### Direction: "Saturday Morning Sports Arcade"
- **Icons:**
  - 76 px buttons with 8 px gaps, and 48 to 52 px artwork inside;
  - 12 to 14 px bold labels;
  - one three-quarter camera angle for every icon;
  - soft bevels, chunky geometry and satin materials;
  - one bottom lip, no metallic frame;
  - "collectible toys, not software symbols".
- **Store:**
  - the window takes 76 to 82% of the screen width;
  - product art fills 55 to 65% of each card;
  - 16 to 24 px padding and 12 to 16 px corners;
  - every pass has its own silhouette.
- **Starter gym:**
  - navy beams and light warm-grey walls, with brick as an accent only;
  - blue and red equipment on charcoal rubber flooring;
  - oversized sports graphics;
  - thick machine frames and oversized plates, so each machine is recognisable from across the room.
- **Winter Yard:** keep the landmarks; add pale blue snow shadows, stronger foreground planting and warmer landmark lights.
- **Lighting start values (tune in Studio):**

| Setting | Start value |
|---|---|
| Indoor key | RGB 255, 235, 213 |
| Indoor fill | RGB 190, 213, 245 |
| Outdoor | RGB 240, 247, 255 |
| Shadow softness | 0.65 to 0.85 |
| Saturation | +0.05 to +0.12 |
| Bloom | 0.10 to 0.18 |

  Don't bathe rooms in orange.
- **Characters:**
  - Benny is the benchmark: big shoulders, readable silhouette, colour-blocked sportswear, satin skin.
  - Keep the small starter body, because growing is the premise, but give it personality through animation and clothing.
  - Replace the see-through trainer follower with an opaque companion that fades only while it blocks the camera.

### Delete or simplify
- The permanent starter pack ad: show it in context, later.
- The duplicate AUTO REP card.
- All eight outline icons.
- Gold borders: keep them for legendary rewards only.
- The store's rings and double borders.
- The trainer title overlay, crew welcome toast and event chip during the intro.
- The permanent INVITE button: move it into CREW.
- The extra collapse arrows.
- Italic on descriptions and small labels.
- Brick on every wall.
- Full-screen gradients.

"The goal is not to remove game features. It's to stop exposing every feature at the same time."

### Opening sequence
1. Menu: keep the flyover but add close shots of powerful characters training.
2. PLAY, 0 to 0.6 s: a clean transition with all unrelated HUD suppressed.
3. Benny, 0.6 to 3 s: low angle, Benny fills 55 to 65% of the screen height, one name plate, one line.
4. 3 to 5 s: the small player opposite Benny. The size difference is the joke and the motive.
5. After 5 s: control back, the first objective, the rest of the HUD revealed gradually.

### Rebuild order
1. HUD.
2. Starter gym and lighting.
3. Character and trainer presentation.
4. Opening.
5. Store.
6. All other windows.
7. Winter Yard.
8. Animation and micro-polish.

## Gemini
Chat: "Roblox Game UI/UX Redesign" (gemini.google.com/app/8f906b23fbba5d5b).

### Points beyond ChatGPT's
- Lighting is the most damaging item for Gemini: chalky grey-blue snow and brick, no rim light, no depth separation.
- The intro banner is cut off, the whiteboard uses a thin font and the subtitle a small tinted font: "typography soup".
- Benny's balloon limbs with heavy shading don't match the clean player avatar or the Frost Titan: three character styles.
- Christmas props dominate the frame while the core hook ("lift to grow taller") is left to small taglines.
- The coin counter in the store is small and plain.

### Direction: "Stylized Toybox Gym"
- **Type:** one bold rounded display font plus one clean sans, a strict three-size scale (36 to 44, 18 to 22, 13 to 15 px), and no clipped text.
- **Panels:**
  - 12 to 16 px corners with a 2 to 3 px border;
  - a 4 px bottom lip;
  - translucent navy fill (about 86% opaque).
- **Colour:**
  - cyan `#00D4FF` and green `#22E584` for growth;
  - coral red `#FF4757` for PLAY and GO;
  - gold `#FFB800` for currency;
  - navy `#111622` backs.
- **Lighting:** a bright key (`#FFF4E0`) from the upper front left, a cool bounce fill (`#9CC5FF`), and a rim light on active stations and NPCs.

### Delete or simplify
- Cut the ten-button rail to four or five buttons at 48 to 56 px, and put the rest in one drawer.
- One contextual prompt at a time on the right.
- Cut the dark-doorway moment after PLAY: a tight 1.5 to 2 s pull onto the player and the nearest station with one prompt.
- Remove the whiteboard wall of text from the intro shot. Fix the banner. Use one bold callout with a SKIP button.

### Rebuild order
1. Lighting and materials.
2. HUD.
3. Title screen and entry flow.
4. Intro framing and character consistency.
5. Store.

## Where they differ, and the call
- **First step:** Gemini says lighting, ChatGPT says HUD. Call: the first 30 seconds and the HUD (this session) run in parallel with lighting (the revamp session).
- **Font:** Gemini wants a rounded display font; ChatGPT keeps Montserrat with italic reserved. Call: keep Montserrat, because the logo is a sports italic and Montserrat matches it. If the side-by-side review still reads as dashboard after the rebuild, test Fredoka for labels.
- **Accent:** Gemini wants cyan and green growth accents; ChatGPT wants blue for progress. Call: blue `#3885F6` for progress and green `#36C875` for done or owned; cyan stays for ice and Frost Titan items only.
