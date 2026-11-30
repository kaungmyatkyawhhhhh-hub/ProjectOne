# GYM ARC overhaul bible: why it looks bad, and the one direction

Started 30 Nov 2026. Every session working on the quality-of-life update follows this file. Evidence images: `GYM ARC/Review/2026-11-30 overhaul audit/`.

## The owner's mandate (30 Nov)
- "TDS before revamp was a piece of crappy old game. and after the revamp, it became the #1 tower defense game because no other game could catch up to it." GYM ARC gets the same kind of overhaul.
- "u can change any thing in the game, it just needs to be perfect. i dont care if the system changes, the art style changes, economy changes, monetization changes."
- "u need to do to the things that i dont mention too, like literally everything in detail."
- "never have placeholders too."
- Every text is ugly (the Frost Titan sign was only an example). The whole game is boring: "i cant even bare to play the game for 2 minutes".
- Reviews by ChatGPT and Gemini on everything, and only 10/10 from both passes.

## Why it looks bad (the thing the owner couldn't describe)
I put the real game next to the TDS lobby and store and asked ChatGPT and Gemini for a blunt critique with no scores. Both said the same thing, and I agree:

**The game looks like a map with separately designed UI parts placed on top. It was polished piece by piece, so the pieces are detailed but don't belong to one game.** More polish on single parts will not fix that.

| # | Problem | Where it shows |
|---|---|---|
| 1 | No focal point. Many things shout at once and the player's own character is the least interesting thing on screen. | HUD: starter pack, gift-lift chip, next-boss card, banner and ten buttons all compete. |
| 2 | The HUD looks like an office dashboard: thin white outline icons in identical charcoal squares. TDS uses colourful 3D objects you recognise without reading. | Left button column. |
| 3 | Nothing sells the fantasy of getting huge. The player is a plain avatar seen from behind in a dark corridor. Benny looks more exciting than the player. | Spawn, walking around. |
| 4 | The first five seconds are a pile-up: a story line, a cut-off toast, the gift-lift countdown and a trainer title, all at once over a blurred dark doorway. | `ours_first5s.jpg` |
| 5 | The store sells card decoration, not products. Icons are small on ringed backgrounds, and AUTO REP appears twice. | Store window. |
| 6 | Everything is charcoal, gold and red whatever its job, which reads as a casino. Colour decorates instead of telling functions apart. | All windows and chips. |
| 7 | Every heading is heavy italic, so nothing stands out, and small labels are tiny. | All text. |
| 8 | Rooms look built, not designed: repeating brick, even rows of machines, wide empty snow. | Starter gym, Winter Yard. |
| 9 | Lighting has a different mood in every scene (muddy brown, strong yellow, cold blue, dark navy). | Menu, spawn, intro, yard. |
| 10 | Decoration is used as polish: rings, double outlines, metallic borders, badges and glows on every surface. | Store, chips, cards. |

Smaller things seen in the same shots:
- the intro banner is cut off ("CHRISTMAS STRONGMA");
- the gift-lift chip covers the next-boss card;
- the ghost trainer smears over the player;
- name tags stack on each other;
- the menu flyover passes a big dark wedge.

## Why the earlier 10/10 reviews were wrong
The sign revamp scored 10/10 from ChatGPT and the owner still called the signs ugly. The reviewers were shown our work alone and asked for a score, so they graded it against itself. From now on:
- Every review image puts our screen **beside a real frame from a top game** (TDS, Pet Sim 99, +1 Venom Evolution, Silver's Gym).
- First ask "what makes ours look amateur next to it?", fix that, and only then ask for the score.
- 10/10 from both still required, but a score without the side-by-side doesn't count.

## Direction update, 30 Nov evening: liquid glass
The owner rejected the navy "Toy Sports Arcade" surfaces and the block-model icons below, and chose: black, see-through liquid glass (like iPhone's and TDS's), drawn icons of real objects, and UI that moves and sounds. Where this section and the older text disagree, this section wins.
- Surfaces: black glass over the world, a soft dark edge, light on the top rim. No navy, no blue accent on panels, tiles or pills.
- Icons: drawn art of the real object in the style of the owner's shop icons. Never built from primitives in code.
- Colour by job still holds for buttons and rewards (green go / buy, red close, yellow rewards).
- Motion and sound are part of "finished": idle motion, light sweeps, hover pops, ticks.

## The one direction: Toy Sports Arcade
Both reviewers landed on the same idea (ChatGPT: "Saturday Morning Sports Arcade"; Gemini: "Stylized Toybox Gym"). A premium sports toy line turned into a Roblox world: chunky, athletic, colourful, tactile. Not casino, not realistic, not black-and-gold luxury.

### Colour by job (not decoration)
| Colour | Hex | Job |
|---|---|---|
| Midnight navy | `#142239` | panels, replaces charcoal |
| Slate blue | `#263C57` | secondary surfaces |
| Championship red | `#F04444` | PLAY, REP, the one main action |
| Electric blue | `#3885F6` | strength, training, progress |
| Energy yellow | `#FFCA42` | coins and rewards only |
| Victory green | `#36C875` | go, buy, success, owned, done |
| Warm white | `#F5F7FC` | text |

Gold is a reward colour, never a default border.

### Type
- Two families, one job each (settled 30 Nov, `Shared.UI.UIFonts`):
  - **Montserrat for display:** `Display` (Heavy Italic), `Section` (upright ExtraBold, a card's or window's big words) and `Number` (upright ExtraBold).
  - **Builder Sans for small words and sentences:** `Label` / `Chunky` (ExtraBold) and `Text` (Bold). It is narrower than Montserrat, so pills and tabs don't overflow, and it stays sharp at phone size.
- Heavy italic is reserved for the logo, the main action, boss intros and achievement titles.
- Everything else is upright.
- Three sizes per screen, and no label under 13 px on a phone.
- Text never touches or leaves its frame.

### Icons
- No outline icons anywhere.
- Every icon is a render of a real chunky 3D object (a dumbbell, a shaker, a trophy) from our own low-poly Blender models: one camera angle, one light rig, satin material.
- One colour identity per button.

### Panels and cards
- Navy fill, 12 to 16 px corners, one bottom lip for depth, at most one border.
- No rings, double outlines or metallic frames.
- In a shop the product picture fills its card. Cards show a plain price row; the one buy button is in the detail panel. The product's colour is a soft glow behind the picture, never the whole card. (Store rebuilt 30 Nov: ChatGPT 9.8, Gemini 9.0, TDS 9.0 / 7.5.)

### HUD
- At most five permanent buttons; the rest go in one MENU drawer.
- One prompt on screen at a time: quest, event and offer take turns through one queue.
- The middle third of the screen stays clear, and the player's character is the star.
- Offers live in the Store, not on the HUD.

### World and lighting
- **Owner, 30 Nov evening (Gem Mine):** "the lighting in the gem mine has to not be cozy or chill because thats what makes players feel sleepy or bored". Rooms where players train are lit to feel awake: bright white on the machines and the players, saturated accent colour, light that moves. Not warm-dim. (That it applies to every gym, not only the mine, is Claude's reading.) Where this and the "warm key light" line below disagree inside a gym, this wins.
- One lighting personality: a warm key light, cool fill, soft shadows and the same exposure indoors and out.
- Each room gets a focal landmark and designed sight lines, not even rows.

### Character
- The player's body is what the game sells. Spawn and menu cameras show the player from the front, well lit.
- The ghost trainer no longer overlaps the player.

## What to delete or simplify
- The ten-button left wall (keep five, drawer for the rest).
- The right-side stack of event chip, quest card and starter pack.
- The dark-doorway moment after PLAY: go straight to a clear shot of the player and the first machine.
- The duplicate AUTO REP card and the ringed card backgrounds.
- Heavy italic on ordinary labels.

## Rebuild order (biggest visible change first)
1. **First 30 seconds:** menu, PLAY, spawn. One thing at a time, the player as the star.
2. **HUD:** five buttons with 3D toy icons, navy panels, one prompt queue.
3. **Lighting pass** over every gym and the yard, one personality.
4. **Type and colour system** applied to every window, sign, toast and name tag.
5. **Store and every shop:** product renders fill the cards.
6. **Rooms:** focal landmarks and composition, gym by gym.
7. **Fun:** the minute-by-minute loop from first rep to endgame (kid sims, then new goals and moments). This runs alongside 1 to 6, not after.

## Working rules for sessions
- One Studio is shared. Before starting Play, check `studio-play.lock` in the shared notes folder; write your session name and time into it, and delete it when you stop Play.
- Clear every `Test*` attribute you set before leaving Edit mode idle; another session may save.
- Never publish. Save after each finished part, with the pre-save steps.
- No placeholders in a saved version.

## Direction update, 30 Nov night: painted glass
- The target is ChatGPT's paintover of our HUD: `GYM ARC/Art/UIKit/chatgpt_mock_hud_1.png`. Jelly pill buttons, black glass with a lit rim and a corner shine, matte TDS-style icons, lit portraits.
- Finish comes from painted 9-slice overlays (`Art/UIKit/make_kit.py`, `Theme.Overlay`), never from more strokes and gradient bands.
- Top right: our own glass tiles (TOP, XMAS, DAILY, SETTINGS). Our own leaderboard.
- Cutscenes follow the TDS trailer study: feet first, face last, few cuts, a drifting camera, a crash zoom into a white flash.
