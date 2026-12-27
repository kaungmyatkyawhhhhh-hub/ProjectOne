---
date: 2026-11-07
tags: [lessons, galaxy, shrink, game-feel, sound, vfx, lighting]
---
# Lessons: Galaxy Incremental → +1 SHRINK (game feel)

Owner (7 Nov): "ill spot out unsatisfying things in galaxy incremental so we dont make the same mistake for +1 shrink. the sound vfx, the onscreen-vfx, lighting".

How this note works:
1. The owner spots something that feels bad and sends a screenshot or clip with one line on what feels off.
2. Claude finds the cause, writes the Galaxy fix prompt, and adds a **rule** here.
3. +1 SHRINK is built from these rules from day one. Every SHRINK prompt links to this note.

Format per entry: **What felt bad** / **Cause** / **Galaxy fix** / **Rule for SHRINK**

## Already learned (GYM ARC + Galaxy, Oct-Nov)
- **Black boxes behind particles.** Cause: ChatGPT textures on black, an `_add` texture used without LightEmission 1, and faint background noise left in `_alpha`.
  - Rule: every texture gets a noise-floored `_alpha`; `_add` is only used with LightEmission 1; checked on light AND dark backgrounds before upload.
  - 7 Nov: it happened AGAIN in Galaxy (sparkle particles with dark squares on the light floor). So the rule needs a code check, not just a habit: a script lists every ParticleEmitter/Beam/Trail texture id and fails any that isn't in the approved `_alpha` list, or that is an `_add` texture without LightEmission 1.
- **Auras/VFX "too much".** Cause: no per-tier budget, so everything got every layer.
  - Rule: a tier budget from day one (low = 1-2 layers, top = all). The character is always readable and the face is never covered. Others' effects run at half rate.
- **"Seamless" textures with seams.** Cause: ChatGPT can't really tile.
  - Rule: Claude always quilts and checks 2x2 at full size before shipping.
- **Placeholder sounds** (Black Hole = old sounds pitched down).
  - Rule: every big moment gets its own sound picked from the Creator Store before the feature counts as done.
- **Ugly / empty UI** (plain text boards, "[X]" checkboxes, an empty info panel, tiny phone text).
  - Rule: no UI ships with text-only lists, placeholder glyphs or empty states; phone text is at least 14 px; art slots are planned with the feature, not after.

## BOARDS / IN-WORLD UI
- 7 Nov, Star Forge board (owner screenshot):
  - **What felt bad:** a thick orange box frame around art that already has its own gold frame (two frames), a white/grey strip showing between them, a ledge part cutting into the bottom-right corner of the board, and a sparkle hanging outside the art.
  - **Cause:** the board part was built with a frame first and the framed art was dropped onto a SurfaceGui later. Nobody matched the screen part to the image's ratio, and nobody checked what else sits in front of the face.
  - **Galaxy fix:** prompt "Star Forge board double frame" (7 Nov).
  - **Rule for SHRINK:** the framed art IS the board: one plain, dark, borderless screen part at exactly the art's ratio, with the art filling it edge to edge. The only physical parts are a back plate and a post, and both stay hidden behind the art. Nothing may sit in front of a board's face (MapAudit OVERLAP + a front raycast check).

- 7 Nov, island gold ring (owner screenshot): "the golden ring is colliding with the boards".
  - **What felt bad:** the gold orbit ring around the island cuts straight through the Constellation Tree and INFO boards (and their titles).
  - **Cause:** the ring was sized for the island, and the boards were placed at the edge later (BoardPlacer), at the same height band as the ring. MapAudit's OVERLAP check compares bounding boxes, and a ring's box covers the whole island, so ring-shaped/hollow parts were likely skipped or ignored. Nobody checked them against the boards.
  - **Galaxy fix:** prompt "Galaxy - gold ring through boards" (7 Nov).
  - **Rule for SHRINK:**
    - decorative rings, rails and orbits get their own height or radius band that boards never use (e.g. a ring below the board bottoms or wider than the board ring);
    - MapAudit checks ring/hollow meshes with real geometry (GetPartsInPart / raycasts along the ring), not bounding boxes;
    - every board's face must have a clear view (front raycast grid).

## WINDOWS / INPUT
- 7 Nov, UPGRADES window (owner): "when i select the frame, it keep exiting". Clicking or tapping inside the window closes it.
  - **Likely causes:**
    1. A "click outside to close" check that reads the wrong frame's bounds, or ignores gameProcessedEvent.
    2. A full-screen close backdrop that sits above the window (ZIndex).
    3. The click passes through the UI to the board's ClickDetector / ProximityPrompt behind it, which toggles the window shut.
    4. A distance auto-close that measures from the camera.
  - **Rule for SHRINK:** one WindowManager for every window:
    - closes only via X, Esc/B, or the dim backdrop, which sits BEHIND the window;
    - windows are Active, so they sink input;
    - world clicks are ignored while a window is open;
    - distance auto-close only past 25 studs from the board, measured from the character.

## PHONE LAYOUT (launch day, owner phone screenshot 7 Nov)
- **What felt bad:** on a phone in landscape, everything overlaps:
  - Roblox's own menu buttons cover the LVL chip;
  - the stardust bar sits on top of the island name;
  - the 2x event banner covers the middle of the screen;
  - the pad labels ("UNLOCK / UPGRADE / LOCKED") and the island title are giant and stack on each other;
  - the LUMI panel's parts overlap each other (LUMI / STEP, HIDE / SKIP, +1 / +BONUS);
  - the hotbar cuts into the LUMI panel;
  - the INVITE button is clipped;
  - small text is unreadable.
- **Cause:**
  - The HUD was laid out and checked on PC. Phone checks were single screenshots, not an overlap audit.
  - Fixed pixel offsets inside panels that get scaled down.
  - World BillboardGuis sized in pixels (the same size on screen at any distance).
  - No safe-area insets for Roblox's top-left buttons.
- **Rule for SHRINK:**
  - every ScreenGui uses ScreenInsets = CoreUISafeInsets;
  - layouts are built with UIListLayout / UIPadding / AutomaticSize (no hand-placed offsets inside a panel);
  - a phone layout (short screen) is designed on purpose: fewer, smaller, collapsed elements, not the PC layout shrunk;
  - world labels are sized in studs, with a MaxDistance, and only the nearest few show;
  - the centre of the screen stays free (the character + the world);
  - a UIAudit script fails on any two visible HUD elements overlapping, any text under 14 px, or anything outside the safe area, on 4 device sizes (smallest phone first);
  - phone screenshots are part of every report.

## EVENT POPUPS (GYM ARC posing show, owner 7 Nov: "this annoying posing show thing shows up")
- **What felt bad:** every 5 minutes a big WINNER banner + a RESULTS panel covered the centre of the screen for players who never joined, even when an NPC won.
- **Rule (every game):** big centre-screen UI only for players who TOOK PART. Everyone else gets at most a small corner toast (3 s, nearby or friends only, never for NPC results). Repeating events (every few minutes) must be skippable with zero interruption. Results live in the WORLD (a scoreboard by the stage) rather than on everyone's screen. Every event UI auto-closes and is tap-to-close.

## UI CORNERS
- 7 Nov, Tree + Info windows (owner): "u see the edges, its not round and theres like a layer poking out".
  - **Cause:** stacked layers where only some have a UICorner. ClipsDescendants doesn't clip to rounded corners. Inner layers used the same radius as the outer one.
  - **Rule for SHRINK:**
    - one UiKit.Round helper for every visible layer;
    - inner radius = outer radius - inset;
    - shadows/glows use the same rounded shape;
    - UIStroke only on the outer layer;
    - zoom-check all 4 corners of each window before shipping.

## GUIDE ARROWS / TUTORIAL MARKERS
- 7 Nov, "STAR DAIS" arrow (owner screenshot): the arrow + label float beside the dais, pointing at empty floor.
  - **Cause:** the marker sits at a hand-typed world position or offset (or an off-centre model pivot), not on the target itself. When the target moved, the arrow stayed behind.
  - **Rule for SHRINK:** every guide marker is a BillboardGui ADORNED to the target part (or the model's bounding-box centre), placed at the target's top + 3 studs and pointing down at it. There are never hard-coded positions. The tutorial check screenshots each marker from the spawn.

## BUILD ONLY WHAT WAS ASKED (7 Nov)
- The owner asked for "step on the buttons". Claude wrote a prompt for NEW floor pads in front of the BODIES board, but the owner meant the EXISTING tycoon buy pad (STAR DAIS), which was click-only. Result: unwanted pads ("we dont need that buttons") and the real one still not pressable.
- **Rule:** when the owner names a thing ("the buttons", "the board"), first match it to what already exists in the game (the most tycoon-like / most visible one). Fix THAT, and add nothing new unless he asks. If two things could match, name both in the prompt, change the existing one, and never build extras.
- **Placeholder-looking HUD** (left chips + LUMI panel = plain dark boxes with gold borders) is the same "no placeholder UI" rule. Every HUD element gets real art in the style of the best piece the owner likes (the hotbar), planned with the feature.

## SOUND
- 7 Nov (owner): "music should have more hype, rn it feels depressing".
  - **Cause:** slow, minor-key ambient space pads chosen for "mood". Kids' simulators need energy, and the music bed sets the whole game's feel.
  - **Galaxy fix:** prompt "Galaxy - hype music" (7 Nov).
  - **Rule for SHRINK:**
    - the main loop music is upbeat: 115-140 BPM, a major key or bright, with a clear beat (electronic/synth-pop, from the licensed Roblox partners APM / Monstercat in the Creator Store);
    - a playlist of 3-5 tracks with crossfades, no single loop;
    - dark/slow music only for short special moments (the Black Hole), never as the default;
    - the music bus is about 0.4, under SFX, and ducks under stingers;
    - UI sounds stay in the music's key.

## VFX (world)
(owner's notes go here)

## ON-SCREEN VFX (UI pops, flashes, shakes, numbers)
(owner's notes go here)

## LIGHTING
- 7 Nov (owner): "the lighting is still bad, i dont like how its mostly dark".
  - **Cause:** a space theme taken literally: dark sky, low Ambient/OutdoorAmbient, night ClockTime, and no fill light. Islands and boards end up in shadow.
  - **Galaxy fix:** prompt "Galaxy - bright lighting + step-on buttons" (7 Nov).
  - **Rule for SHRINK:**
    - the PLAY SPACE is always well lit, whatever the theme; mood goes in the sky, never on the ground;
    - Ambient/OutdoorAmbient are never darker than about 110;
    - check exposure from the spawn on a phone at minimum graphics;
    - nothing the player uses sits in shadow.

## INTERACTION
- 7 Nov (owner): "players should be able to step on the buttons".
  - **Rule for SHRINK:** every buy/upgrade button is a tycoon-style floor pad the player walks onto (Touched, server-checked, with a debounce). Clicking or tapping stays as a backup. Pads follow the map rules: 6+ studs apart, at path edges, with the price readable from 20 studs.

## LAUNCH GATE (9 Nov: why Galaxy got 5 likes / 8 dislikes)
- **What went wrong:** launch weekend was broken on phones (overlapping HUD, windows off the screen, the jump button on the buy buttons) and some players fell through their island into the void. Then a dead first 30 s (0 stardust, 1/s, no comets) and a ~10-minute wall at minute 3. A boring game makes kids leave; a BROKEN game makes them dislike.
- **Rule for every launch (+1 SHRINK first):** nothing goes public until:
  1. someone other than the owner plays it on a real PHONE on a fresh account for 10 minutes;
  2. a 2-player test (2 devices) with streaming on;
  3. the impatient-kid sim (`Roblox Playbook\Tools\kid_sims\kidsim.py`, adapted to the game) keeps 100% past 60 s;
  4. the first 30 s have something to do every ~3 s;
  5. the like prompt only appears after the first big moment.

## TAPS ON PHONES (9 Nov, owner: "in mobile, the buttons only works when its held, not when pressed")
- **What felt bad:** a normal tap on a BUY button did nothing; only a hold bought.
- **Cause:** a list's "was this a drag?" check fired on a 6-pixel move in the window's own units, which a scaled-down phone window turns into 3-4 real pixels. A finger wobbles that much on every tap. The list's elastic bounce also counted as a drag.
- **Rule for SHRINK:**
  - a press only becomes a drag after **12 real screen pixels on touch** (6 with a mouse), measured on the screen, not in the scaled UI;
  - lists only bounce when they can actually scroll;
  - invisible layers (effect layers, icon holders) never take input;
  - test a quick TAP, not a hold, on the emulator.

## WINDOWS ON PHONES (9 Nov, owner phone screenshots of UPGRADES)
- **What felt bad:** the window ran off the bottom; the jump button sat on a buy button; labels ran out of their buttons.
- **Cause:** windows were the PC window shrunk to the screen's width, with scrolling for the rest.
- **Rule for SHRINK:**
  - one fit rule for every window: scale = min(1, 0.92 x safe width / its width, 0.86 x safe height / its height), centred in the safe area under Roblox's buttons;
  - the main windows get a phone layout drawn at full size;
  - Roblox's jump button and thumbstick hide while a window is open;
  - labels shrink to fit (min 14 px).

## STUDIO TEST SETTINGS (9 Nov, owner: "whys there a 1.5 second delay in studio")
- **What felt bad:** every buy and tap took 3 s in Studio.
- **Cause:** a slow-connection test left Studio's Network > Incoming Replication Lag at 1.5 s. It's a Studio-wide setting, not saved in the place, so it slowed every later test in every game.
- **Rule (every game):** a test that changes a Studio setting puts it back in the same session and says so. If Studio feels laggy, check Incoming Replication Lag first.

## "DEAD" ASSETS THAT AREN'T (9 Nov, the 4 music tracks)
- **What we thought:** 4 tracks were "moderated or gone".
- **Cause:** the music player waited only 10 s, then crossed the track off for the session. On a slow phone, while the map streams in, a 2-3 MB track takes longer.
- **Rule:** a load timeout is not "gone". Wait ~30 s, retry later, and only give up after 3 failed loads. Check the asset (GetProductInfo / a load test) before replacing it.

## SHARED COUNTERS (9 Nov, the Great Star)
- **What went wrong:** the first test counted a save's 35 existing Supernovas as 35 new points.
- **Cause:** it watched the player's Supernovas attribute, which jumps from 0 to the saved total when the save loads.
- **Rule:** count events where they happen (the server function that does the Supernova), never by watching an attribute change. Size shared goals to the real player count (the owner set 25 / 75 / 150 / 300 / 500 for ~25 DAU).

## PHONE CHECK = 3 PHONES + EVERY WINDOW (9 Nov, the 14 Nov launch gate)
- **What went wrong:** windows that passed on one phone failed on another (the 360-px Android shrank UPGRADES to 13.4 px; the notched 14 Pro pushed a HUD icon into the shards counter). Old windows that were never re-checked (DAILY) had 45 texts under 14 px. A new row made DAILY smaller still.
- **Rule for SHRINK:**
  - run UIAudit on SE 667x375, Android 800x360 and 14 Pro 852x393;
  - open EVERY window, not only the HUD (Studio `TestOpenWindow`);
  - when a row is added to a window, re-check it on the smallest phone;
  - a window that's tall on PC fits the width and scrolls on phones;
  - decorations (glows, shine bands) are marked AllowOverlap so the audit only reports real problems.

## POP-UPS AND GROWING COLUMNS (9 Nov, owner: "the boosts labels need to be better" + "the bottom wasn't showing")
- **What went wrong:**
  - the BOOSTS list was a plain black box of text lines: the only placeholder left next to the designed HUD;
  - the launch gate's phone audit never opened it (it opens on a tap, not as a window);
  - on phones the left chip column ran off the bottom of the screen once PARTY and STARTER joined it, so the BOOSTS chip wasn't on screen at all.
- **Rule for SHRINK:**
  - the phone check also opens every pop-up that opens on a tap (lists, tooltips, menus), not only the windows;
  - every pop-up uses the kit's look (dark plate, ink outline, coloured edge, shine line, icon, value pill), never plain text lines;
  - when a chip joins a column, re-check the column's bottom on the smallest phone. If it doesn't fit, move the less-used chips into a panel (on phones FRIENDS / GROUP / PREMIUM now live in the BOOSTS panel, as cards with their own button);
  - a scrolled-out row isn't "covering" anything: UIAudit's TEXTHIT now only counts the parts that show.

## LONG WINDOWS + ONE CHIP STYLE (9 Nov, owner: "shop UIs are supposed to be scrollable" + "the labels on the left are so ugly")
- **What went wrong:**
  - new STORE cards made the window grow to ~1300 tall, and the fit rule shrank all of it to x0.3 instead of scrolling;
  - the left chips (stretched art + coloured pills, each a different colour) didn't match the top HUD the owner likes;
  - LUMI's line bubble was sized in studs, so next to the camera it covered the HUD.
- **Rule for SHRINK:**
  - a window has a FIXED size; content that grows (cards, rows) scrolls inside it, never makes the window taller;
  - the fit rule is only for a fixed-size window on a small screen;
  - all HUD chips use ONE style, copied from the HUD part the owner likes (here the LVL plate);
  - a 3D text bubble near the player is a fixed pixel size (offset), never studs.

## BUTTONS vs ICONS on the HUD (9 Nov, owner: "simple like Pet Sim 99" + "boosts and rewards like buttons, players need to see them")
- **What went wrong:** first every left item became the same small framed tile with a label (too compact: "kids won't bother reading it"); then everything was an icon, so the things to PRESS (rewards, boosts) got lost.
- **Rule for SHRINK:**
  - something a player must PRESS (rewards, boosts, offers, events) is a BUTTON in the hotbar's look, with its name always shown and one small state badge;
  - something that's just INFO (active boosts) is a small plain icon, no frame, a label only for a timer, details on hover / tap;
  - calm: no flashing or bouncing on the side; only a badge changes (impatient kid: one clear thing to tap, nothing nagging);
  - make the size big enough for the longest name at 14 px, and never let labels spill into neighbours.

## QUALITY SCAN TELLS (9 Nov, owner: "scan the entire game ... the unappealing stuff and UIs, and fix them")
- **What we found:** a 1-px bright line at every window's edge (backdrop strips on half pixels); STAR FORGE icons empty the first time it opens; flat and glossy icons mixed; plain-box toasts; a bare coloured banner slab.
- **Rule for SHRINK:**
  - backdrops / strips are placed on whole pixels (or one full-screen frame);
  - preload every UI image at join;
  - one icon style (pick one set; replace the odd ones);
  - every pop-up and toast uses the kit plate, never a plain box;
  - decor parts get a material + an emblem, never a bare coloured block;
  - the left-side buttons are a vertical column; small icons sit on the hotbar-key diamond (owner).

## SIDE BUTTONS = THE MAIN BUTTON'S STYLE (9 Nov, owner: "make the left buttons like the supernova button style but in a different format")
- **What the owner wanted:** the side buttons should look like the game's best button (SUPERNOVA), not a new look (hotbar diamonds with a name under them weren't it).
- **Rule for SHRINK:** side / HUD action buttons reuse the main CTA button's parts (plate, lip, outline, heavy text + a state line) in their own compact shape, coloured by meaning (claim gold, buy green, info blue, event pink). Only the main CTA keeps the moving shine / glow.

## UI FAMILIES THAT DON'T MATCH + COLOURS (9 Nov, owner screenshot of Galaxy's HUD: "the ui's dont match and some are really good, some are really bad"; also "UI, colors that dont match, game physics, and lighting")
- **What the screenshot shows:** 7+ UI styles on one screen:
  - **good:** REWARDS / BOOSTS (chunky glossy gradient buttons with a big icon + a state line), the stardust counter (navy slanted plate, gold edge, big number), the LUMI portrait (gold ring), the in-world BLACK HOLE / STAR FORGE plaques;
  - **bad:** the tiny diamond tiles under BOOSTS (unreadable, a 3rd shape), the plain thin "EMBER BELT · GALAXY LIT 0%" pill, the floating "NEXT: ..." text with no plate, the orange IGNITION bar (a different colour language from the navy plates), the default-looking round chevron / red buttons on the LUMI panel, the tiny STEP 3/20 tag, the giant flat comic lightning arrow (a 4th art style, covers the corner), the hotbar's dark diamonds (another shape again);
  - **colours:** navy, purple, orange, blue, gold, green and pink all at full strength with no shared palette, so nothing reads as one game; the Core's bloom/glare runs behind the top HUD.
- **Cause:** the HUD was built piece by piece over ~10 prompts and art batches (HUD art, 9 weak UIs, side chips, LUMI panel, rank tag...). Each piece got its own look; "one UI kit per game" was a rule but never a FILE: no palette tokens, no fixed set of component shapes, no check. New pieces copied the nearest piece, not the best one.
- **Rule for every game (MEGA BITE first):**
  1. **Design the whole HUD once, before features:** one full-screen mockup on a phone frame (every counter, button, tile, the tutorial panel, a toast) → the owner approves it → only then build. New features add pieces FROM that mockup.
  2. **Palette tokens in code** (`UIKit.Colors`): 8-10 named colours shared by UI AND world (signs, VFX, zone accents). Meaning colours (buy, claim, danger, locked, info) at ONE saturation/brightness. Nothing else allowed.
  3. **Max 3 component families:** COUNTER (plate + icon + big number), BUTTON (the best button's parts: plate, lip, ink outline, big icon, heavy text + a state line), TILE (square icon tile for hotbar / abilities / small HUD items, always with a label or a number). Every new piece is one of the three; no new shapes.
  4. **No floating text and no bare slabs:** every text sits on a kit plate.
  5. **Guide arrows live in the world** (adorned to the target), never a giant flat arrow on the screen.
  6. **A UIAudit script fails** any colour not in the tokens, any 4th shape, any text under 14 px, any plain-text label, any overlap, on 3 phone sizes.

## PHYSICS (9 Nov, owner: "game physics" was one of Galaxy's bad things)
- **What went wrong (known):** players fell through their island into the void on slow connections (teleport before streaming); the default Roblox walk/jump felt like any other game (the space movement prompt came after launch).
- **Rule for every game:** movement is designed and tested like a feature, before content: a movement spec (speeds, acceleration, turn rate, jump/swim feel) in config, a feel pass on a phone in the first build, streaming-safe teleports (RequestStreamAroundAsync + PauseOutsideLoadedArea + a void/out-of-bounds rescue), no clipping through walls or floors, server checks on speed. Ask the owner what felt wrong when a physics complaint isn't specific.

## LIGHTING (9 Nov, 2nd time: owner listed lighting again)
- **Seen in the screenshot:** the floor is near-white and flat, the sky near-black, the Core's bloom/glare blows out the top of the screen behind the HUD, the character is a dark shape: too much contrast, no mid-tones, no shape on the ground.
- **Rule (adds to the 7 Nov rule):** a lighting preset per zone in config, designed with the art style (key light direction, fill, Ambient ≥ ~110, a tinted shadow colour, Bloom threshold high so only real light sources glow); nothing bright sits behind the HUD; the ground has mid-tones (pattern, AO, colour variation), never a flat white slab; check on a phone at minimum AND maximum graphics with the HUD on.

## STUDIO TESTS WRITE THE REAL SAVE (9 Nov, Sat 21 update A, found by Claude)
- **What went wrong:** forced test pulls (a VOID core, a GOLDEN NEBULA WHALE x44 stardust) landed in the owner's real save. Studio Play with API access saves to the live DataStore (`GalaxySave1`). Removed with a cleanup switch and re-saved.
- **Rule (every game):**
  - any test that forces items, currency or rare results runs on a throwaway save (`TestFreshSave` = a new save that never saves);
  - every game has that switch from day one;
  - every counter that is global (serials, community goals) uses a separate `_Studio` store in Studio.

## 3D MODELS WITHOUT A REFERENCE STUDY (9 Nov, owner on the first Reef Shark: "it's really bad ... the one rn is REALLY really bad")
- **What felt bad:** a round blob "toy" shark: a fat body, big round goofy eyes with brows, a smile line, small fins: nothing like the sharks kids know from shark games.
- **Cause:** modelled straight from my own style guide ("chunky toy, big eyes, round fins") with NO reference study; I read "cartoon" as "round and cute" for every shark.
- **Fix:** looked at SharkBite 2 / Be a Shark / Hungry Shark World: rebuilt sleek (cone snout, crescent tail, swept fins, dark fin tips), small beady eyes + brow, a wide toothy grin with a real jaw bone. Owner research request → [[2026-11-09 MEGA BITE - Shark art research (models, animation, assets)]].
- **Rule (every game, every model):** the [[Reference study]] comes BEFORE the first polygon: 4-6 references of the real thing AND of top games that stylise it, written down as "what makes it read". Keep the real silhouette; put the cartoon into the face, teeth, colour and size. Show the owner a render early (v1), never after polishing.

## COMPACT ON PHONES (9 Nov, owner: "the ui are so compact in mobile screen")
- **What felt bad:** on a phone every window was shrunk to fit the screen's HEIGHT (x0.6), so the STAR FORGE drew 7.7 px text. It was readable on PC and tiny on a phone.
- **Cause:** a single fit rule, "the whole window must be visible", picked a scale from the height, and nobody measured the text after scaling.
- **Fix:** the phone layout. Windows are drawn at the screen's WIDTH and scroll up and down; a text floor of 14 px (a text that doesn't fit shrinks, never under 14); short phone versions of long lines; pop-up cards count as windows (the HUD steps back). Checked with UIAudit on SE, Android and 14 Pro: all clean.
- **Rule (every game):**
  - on a phone, never scale a window to its height: fit the width, scroll the rest;
  - no text under 14 px on the smallest phone (SE 667x375 and a 360-px-tall Android), measured after every scale;
  - every pop-up goes through the window manager (HUD steps back, Esc closes it);
  - run UIAudit on all 3 test devices before saying "the phone works".
- **Tool:** never cut a UTF-8 string with `sub()` in a report (a cut through "·" made the Studio tool call hang). TextFits is only right a frame or two after a TextSize change.

## A BUTTON FOR WHAT A HELD KEY CAN DO (9 Nov, owner on the JETPACK button: "they don't need a button, it should just be when the jetpack activates from holding jump")
- **What felt bad:** a big JETPACK button with a fuel ring, on a phone screen that's already full, for a move kids already know (hold jump = fly higher).
- **Cause:** I built "a new feature = a new button" instead of reusing the input kids already press.
- **Fix:** hold jump for 0.3 s = the jetpack (a tap stays a normal jump). The fuel is a thin bar above the hotbar, shown only while it's in use.
- **Rule (every game):** a movement extra (double jump, glide, jetpack, sprint) goes on the input kids already use (hold or double-tap jump, hold run), not a new button. Its meter shows only while it's in use, in the lower middle, and in the kit's bar style.

## SMOKE AND SLIDES ONLY WHEN THEY'RE EARNED (10 Nov, City Legends, owner: "the cars are slipping too much when tcs is off", "tire smoke coming out for no reason when idle", "when doing launch control there is tire smoke")
- **What felt bad:** with traction control off every rear-drive car went sideways like a drift car; tyres smoked standing still; a clean launch-control start smoked.
- **Cause:** the tyre model measured slide from the slip angle, and at a crawl a few cm/s of side creep reads as a huge angle (smoke at idle). "TC off" was tuned as a drift mode for every car. Smoke followed the physics' wheelspin even on a launch the player meant to be clean.
- **Fix:** smoke from the slip angle only once the car really moves; TC off lets the rear go freely only on drift tyres (ordinary tyres: about Sport's slide, stability control stays at Sport); a launch-control start makes no smoke; smoke on the spot is a deliberate burnout (launch control, let go, press the brake again with the throttle down).
- **Rule (every game):** a big effect (smoke, sparks, a slide) must come from something the player chose (a part, a mode, a button combo), never from noise at rest. Check every effect at a standstill and at a crawl. The wildest physics belongs to the part that sells it (drift tyres), not to a settings switch.
## 3D MODELS: fins floating, see-through holes (MEGA BITE, 10 Nov 2026)
- **What felt bad (owner):** "most of the wings aren't attached to the body"; "the side fins ... like levitating"; Hammerhead "has gaps, when I look through them it's like inside the model and it becomes invisible".
- **Cause 1 (floating fins):** fins were built from the side silhouette MINUS the body, so every fin root stopped 1-3 px short of the body; the shark side fins started 70-85 px out to the side at belly height, where the body is only a few px wide, so they hung 40-60 px away from it. The fish side fins touched the body at one point only. Checked by eye from the side view, where it looked fine.
- **Cause 2 (see-through):** Roblox draws one side of each face only. The Hammerhead was built before the per-island normal fix and had 401 inward-facing faces (its bevelled cephalofoil fooled the simple test), and its MeshPart was not DoubleSided.
- **Rule:** before any model ships, run the two automatic checks, not just a side render: (1) every fin island must have vertices INSIDE the body (fincheck.py: inside-count > 0, measured per fin), roots sunk ~15-25 px; side fins start from the body's real width at that height (ray-cast), not a constant; (2) zero open edges and a 6-angle back-face render with no green, and MeshPart.DoubleSided = true. Look from BELOW and from the FRONT, never only the side.

## A HELP BOX ON TOP OF WHAT IT EXPLAINS (GYM ARC, 10 Nov 2026, owner's part 3: "Dialogs never cover what they explain")
- **What felt bad:** Coach Dex's box sat on the streak rewards and on the trainer reveal card; ~20 two-page dialogs in 16 min; a boss fell in ~8 taps with no win moment.
- **Cause:** each helper placed its box "just under the button it points at" (= on the window's content), and every new feature added its own 2-page speech. Bosses were tuned only for "can a new player win", never for "does it feel like a fight".
- **Rule (every game):**
  - a help box goes on the FAR side of the screen from what it points at; over a reveal / reward card: no box at all, only the pointer;
  - one short line per step; a tap anywhere on the box advances; never two help boxes at once;
  - a boss / PvP fight lasts 3-5 s with the bar swinging both ways, and always ends on a result card (title, reward, confetti, sound).
- **Testing (Roblox Studio MCP):** click UI by its instance path (screenshot pixels don't match the real viewport); `require` in execute_luau gives a separate copy of a module, so firing a UI bus from there proves nothing; test server logic through the real RemoteEvents.


## 11 Nov 2026 - 3D models: "its suppose to be 3d and not just pictures on a block" (Stomp Evolution, Stone set)
- **What felt bad:** the first Stone model was rounded boxes with the design sheet projected on as a picture; fists, body, legs and shoulders all looked flat. The next try wrapped thick blocks round the body: "they look fat cuz the bellys pushing outwards and the legs look like sticks when theyre blocky".
- **Cause:** used the sheet as the texture instead of as a reference, and built the armour on a made-up block body.
- **Fix:** rebuilt on the real avatar mesh from Studio (Bacon Hair), with every detail as geometry and the textures painted on the model. Note: [[2026-11-11 Stomp Evolution - Stone set model v3 (real 3D, on the Bacon Hair avatar)]].
- **Rule:** (1) a design sheet is never projected onto simple shapes as the final look: everything the player can see is modelled. (2) Armour and clothes are fitted on the real avatar mesh, thin and close to the body; the waist stays flat, nothing sticks out further than the chest plate. (3) Work in the owner's Blender so he can watch.

- **Added 17:18 (same model):** "the leg look fat now, why cant u just do like the models from roblox catalog". Cause: plates on a box leg, then a wider box. **Rule:** armour sets are built like Roblox catalog bundles: each body part is its own sculpted mesh whose width changes along its length (slim thigh, knee, greave that widens to the boot, a gap between the legs). Never fix a proportion by scaling a box; reshape the part. Look at the catalog references before changing a body shape.

## Stomp Evolution armour sets (12 Nov 2026)
- **Felt bad:** one big signature piece on one shoulder only (boulder, blade fin, chimneys, bolt, crystal cluster): "assymmetrical", "huge". **Cause:** my design kit asked for "one big signature shoulder + one smaller". **Rule:** every armour set is symmetric; both shoulders wear the same modest pauldron; the theme goes on chest, back, forearms, belt, knees and boots. See [[2026-11-12 Stomp Evolution - Stone set v4 in Studio + corrected sheets]].
- **Felt bad:** "9 fingers": finger columns on the front, the outer side and the back of each fist. **Rule:** a fist shows four knuckles on the front only; the sides and back are one plate; thumb on the inner side.

## Hands = Roblox's own bundle hands (12 Nov, Stone v8)
- Don't model hands. Use the ROBLOX Boy hand meshes (bundle 109: left 8650495301, right 8650495280), cloned from CreateHumanoidModelFromDescription of the bundle outfit so attachments and OriginalSize come with them. Colour them with a flat TextureID on a white part (BodyColors repaints plain colours).
- Painted material beats noisy realism: smooth, top-lit, crisp light edge trim, few cracks.
- TextureID on Plastic for every piece; set every BodyColors field to white.
- InsertService:LoadAsset of a model asset returns Model > Model > parts: go one level down.

## Bundle hands + boots (12 Nov, Stone v9)
- A Roblox bundle hand mesh with a classic TextureID shows beige skin blotches. Colour it with a SurfaceAppearance ColorMap instead (TextureID empty).
- Boots like Korblox: a shin greave that tapers into a tall ankle cup, overlapping plates down the instep, a rounded toe, and a thin sole with a stone rim. No bucket cuff and no glowing sole slab.
- Before showing the owner a screenshot, make sure it is OUR model (place it alone or check its texture IDs). The v8 screenshot showed Korblox by mistake.
- A texture that fails its first fetch stays failed for the Studio session: re-upload a fresh copy.

## Textures that don't look plastic (12 Nov, Stone v10)
- Korblox textures are small (about 300 px); the look is painted: cloudy mottling, a fine crack web, dark plate outlines, carved glyph rows on borders, streaked crystals. Avoid smooth fills and bright edge rims.
- Give visible plates the texels: one map per limb and shrink hidden UV islands. Studio shows textures below 1024, so detail must be big enough to survive about 256 px.
- Patterns projected on the dominant axis must stay off curved faces (they turn into scribbles).
- Re-exports change the UVs: always ship the mesh and its maps together.

## Armour that isn't stiff (12 Nov, Stone v11)
- Judge in a walk pose, side by side with a catalog bundle.
- No straight drums with flat horizontal rims: taper limbs and angle the rims (elbow guard up at the back, knee guard peaked at the front, plates sweeping down on the outside).
- Never let the under-suit show at joints; plates overlap the joint.
- Spikes and crystals sweep back and out, never straight up.

## UI references = top Roblox games, watched (12 Nov, GYM ARC Advent calendar)
- What felt bad: references for an advent calendar came from a web image search, which turned up physical calendars, AI-looking "event app" website mockups and a Coin Master grid. Owner: "those designs are old", "they look like ai generated website interfaces", "in roblox, other games cant match top modern roblox ui's", "tap reborn ui's are insane".
- Cause: we judged modern UI from generic web images instead of from the top Roblox games in motion. We also missed that VFX, motion and sound are most of what makes those UIs feel "insane".
- Rule: for any UI, menu, pass, calendar or reveal, the reference is the top Roblox games, watched as video (frames + sound measured), with Tap Simulator REBORN as the current bar. Never use a web image search for UI references. Always study the motion and the sound, not just the static layout. A plain grid with "CLAIMED" text (Fisch 2025) is the dated look to avoid.

## Stomp Evolution v2 pass (12 Nov 2026, evening): new lessons while applying MEGA BITE's
- **Swapping body parts mid-step tips the character over.** Anchor the HumanoidRootPart during `ReplaceBodyPartR15` + `ScaleTo`, then unanchor and `ChangeState(GettingUp)`.
- **An armour swap takes ~2 s while meshes load.** Start the evolve cutscene first and time its flash to the swap finishing (a `FormId` attribute), not to a fixed delay.
- **`workspace.CurrentCamera.ViewportSize` is 1x1 for a moment when a LocalScript starts.** Wait for a real size before picking a phone/PC size class (the PC HUD came up in the small-phone layout).
- **Audio owned by the group is private to group experiences.** A user-owned place needs each sound granted to its universe (asset-permissions API, PATCH `subjectType = Universe`, action `Use`) or it stays silent.
- **Studio's `screen_capture` can lag the client by a second or two:** to check a short timed effect (a cutscene), sample its state from a client script, don't trust a single capture.
- **A welcome patch must be inside reach from the spawn point,** measured (spawn 2 studs too far = the first click did nothing).

## Stomp Evolution feel pass (13 Nov 2026, night)
- **A new module's local name can be shadowed further down the same script.** `local FX = require(StompFX)` near the top, but the client already had `local FX = Folder("ClientFx")` lower down, so every effect call hit the folder ("aura is not a valid member of Folder"). Rule: before adding a require, search the script for the name; give modules a unique name (`SFX`).
- **One bad effect call broke the evolve cutscene** (NumberRange with min > max). Rule: effects inside a cutscene or any flow that hides the HUD / disables controls run in `pcall`. An effect must never block a flow.
- **Music can be "listened to" by measurement** when nobody can hear it: fetch the track in the browser (assetdelivery), decode it with WebAudio, and measure tempo, major/minor, brightness and whether the energy stays up. This filters a store search down to tracks that fit the hype rule. The owner still has the final say by ear.
- **A power-up and an evolve arrive almost together:** a window that waits for "no cutscene" must also wait a moment for the cutscene to START, and the window's ScreenGui hides while the cutscene runs.
## An icon must show what the game IS (13 Nov, Galaxy icon v2)
- What felt bad: the split-face icon (bacon half turned into a living galaxy). Owner: "the first icon doesnt make sense".
- Cause: we copied the GYM ARC winner's transformation layout without checking that the transformation exists in Galaxy. In GYM ARC the player really does grow into a titan; in Galaxy he never becomes a galaxy. The grade passed, the meaning failed.
- Fix: bacon (white, amazed) looking up at what he grew: his little rock island with a huge blazing star system rising from it (`galaxy_icon_v2_C_starsystem`).
- Rule: before borrowing a winning composition, write the game's core loop in one line ("tiny rock → huge star system → supernova"). The icon's story must be THAT loop. A layout from another game is only a template for framing, light and contrast, never for the story.

## Read the game's OWN research before any art (13 Nov, Galaxy icon v2, 2nd correction)
- What felt bad: icon C (an amazed bacon under a violet star system). Owner: "this dont look good, i think u forgot the research".
- Cause: I only skimmed the recipe's template. I never opened the research notes behind it, which already held a written Galaxy icon spec (in "What the owner clicks" and the "Roblox front page icons" note): an awed/worried bacon face lit by a star swelling into Supernova, one huge "+1", a warm star glow on dark blue, the face big and breaking the frame. I invented a violet scheme with no emotion and no number.
- Fix: icon D was made exactly to that spec in one try (new ChatGPT chat "Create Roblox Icon", with the game's low-poly `render_system.png` attached for the style), then graded in code (face protected, gamma 1.25, vignette).
- Rule: before ANY icon or thumbnail, open every research note the recipe links to, plus the game's shot list, and search them for the game's name. Copy any spec written there into the prompt word for word. Never invent a colour scheme when the research already names one.

## Our UI is still below the top games (13 Nov, Stomp Evolution)
- What felt bad: owner, after the "Claude UI method" TikToks: "our ui is worse than the top game uis".
- Cause: our UI research looked at button packs (BuiltByBit) and a few gameplay pictures per game, never at every screen of the real top games side by side with ours. Bing image search for "<game> shop ui" mostly returns fan-made remakes and script ads, not the real game.
- Rule: before judging or redoing a game's UI, get REAL screens (HUD, shop, daily, inventory, popups) of ~20 top games: frames from gameplay videos or the owner's own screenshots, never Bing "shop ui" results. Put each of our screens next to the same screen from 3+ top games, write the gaps as numbers (text size, icon size, empty space, colours), then fix.

## Stretched studs on 9-sliced plates (13 Nov, Stomp Evolution)
- What felt bad: owner: "the stud texture that ur using rn is being stretched out".
- Cause: the button plates were ONE wide ChatGPT picture (studs + glass streaks baked into the middle). 9-slice only protects the corners; the middle stretches. On tall cards (1:1.3) and big windows the studs became tall rectangles.
- Fix: plates are built in code (lip, gradient face, outline, shine, gradient glass stripes), and the studs are ONE small tile image repeated with ScaleType.Tile at a fixed pixel size, centred to whole studs.
- Rule: any texture with a repeating pattern (studs, stripes, dots, bricks) is NEVER inside the stretched part of a 9-slice. Put the pattern in its own tile image (ScaleType.Tile, fixed TileSize) over a plain body. Check every plate at its tallest and widest real use before shipping.
- Also: UI ClipsDescendants does not clip rotated frames. Effects inside tilted stickers must be gradient masks, not clipped children.

## Stacked pop-ups and the phone window too low (13 Nov, Galaxy, overstimulated-kid sim)
- What felt bad: the sim + Play found Ignition 1 firing TUTORIAL COMPLETE, the Ignition cutscene, the path card, LUMI's gift Forge window and 6 big sounds inside 1 s, with the Supernova card left open over the path card; toasts replaced each other in under a second. Owner then: "fix the forge window and supernova card too" (the Forge ran off the bottom of a phone, the SUPERNOVA! pill sat on it, the card's last line was cut).
- Cause 1: every emitter was built alone, each "showing itself"; there was no single queue, so the first chain that fired 4 at once stacked them.
- Cause 2: `GuiService.TopbarInset` is in SCREEN pixels but a ScreenGui's `AbsolutePosition` is below the GUI inset (-58 for IgnoreGuiInset roots), so the top bar counted twice (116 px): every phone window was centred 29 px low with 58 px less room. The device emulator in UIAudit (`Kit.testDevice`) bypasses that code, so the audit never saw it.
- Cause 3: `Kit.phone()` was read ONCE when a script started, before the camera had the phone's size, so "hide on phones" code never ran.
- Fix: one NEWS queue (toasts + NEW cards + banners: one at a time, read time words/1.2 + 0.5 s, merge same kind, wait during cutscenes and kid-paced cards), cutscenes close open cards, cards in a fixed order, one big sound per second; WindowManager.safeArea measures the top bar in screen pixels; Kit.phone() checked every frame.
- Rules for every game:
  - Every message, card and popup goes through ONE queue from day one. Nothing replaces anything; nothing draws during a cutscene.
  - Never mix TopbarInset (screen px) with AbsolutePosition (inset px): convert with GuiService:GetGuiInset() first.
  - Never cache Kit.phone() / screen size at script start; read it when you lay out.
  - Test UI in Play at a real phone size, not only in the audit's fake device.

## "NEW" moments every run (13 Nov, Galaxy)
- What felt bad: owner: "the star thing overstimulates me like NEW GAS GIANT or something and NEW {something}".
- Cause: the NEW moment fired whenever a body went from 0 to 1, and a prestige (Supernova) puts every body back to 0, so the same "NEW" played every run; named tiers (every 10 levels) had the same big moment. "New" meant "new this run", not "new to the player".
- Fix: the big moment only for a body new to the player; re-buys = their chime; tier ups = one small merged toast.
- Rule for every game with a reset / prestige / rebirth: a "NEW" celebration is for things the PLAYER has never had, never for things the reset took away. Repeats get a sound or a small toast, never a card or cutscene.
## A logo left inside an imported car (13 Nov, City Legends, owner's correction)
- What felt bad: the owner had said "remove all logos" for every imported car model, then saw the maker's round "EB" mark on the panel between the Veyron's seats ("why did i see this?").
- Cause 1: the logo checks looked at the outside, the steering hub and the driver's view forward. Nobody looked BACK from the dash, so the rear wall between the seats was never seen.
- Cause 2: that mark is not a badge part or a picture: it is moulded into one big cabin part (`Body_MOTOSO`), so the part-name sweep ("badge", "logo", "emblem") and the picture repaint both missed it.
- Cause 3: the first imports (3 to 8 Nov) were checked under a lower bar than the last 7, and were never checked again when the bar went up.
- Rules for every game with imported models:
  - "No logos" is checked with a FIXED list of views on every model, not by where logos usually are: outside front, rear, both sides, wheels, calipers, engine bay; inside from the driver's eye forward, from the dash looking BACK (rear wall, between the seats, headrests, parcel shelf), both door cards, sills, the hub, the pedals, the centre console from above, the headlining.
  - A logo can be a part, a picture, a normal picture (pressed in) or moulded geometry inside a big part. Check all four.
  - When the bar goes up, every older model is checked again under the new bar the same day. A rule that only the newest work follows is not a rule.
## Yangon's street lamps came out amber (14 Nov, City Legends, owner's correction)
- What felt bad: the owner saw the new Yangon street lamps and said "yangon lights are white, not dimmed lights".
- Cause: the lamps were copied from Monaco's (warm amber, sodium-style) to save time. Nobody checked what street lights in the REAL place look like, though the map is a real city that players from that city will know.
- Fix: white LED heads and light, a little brighter (head 236, 244, 255; SpotLight 232, 240, 255, brightness 7), applied to all 678 lamps and to the lamp kit.
- Rules for every game set in a real place:
  - Light colour is part of the reference study: street lights, shop signs and window light differ by city. Check the real place's photos at night before reusing another map's lights.
  - Copying a piece from another map is fine for its shape; its colours and materials must still match the new place.
## The Yangon map doesn't look like Yangon (14 Nov, City Legends, owner's correction)
- What felt bad: the owner put the game's top view next to Google Maps: "it dont look like the google maps one". The buildings are not accurate (real tall round towers came out as short squares), Inya Lake has no banks or park, and the industrial road is one lane each way where the real one has two.
- Cause: the map was built from road centre lines (OSM) and a generic building generator (plots along every road, made-up walk-ups, shophouses and villas). Nobody looked at the real place from above or in 3D before building, and no real building outlines or heights were used.
- Fix: a reference study first (Google Earth 3D, satellite), then real building outlines and heights, real lane counts, and the lake's banks and park.
- Rules for every map of a real place:
  - Before building, study the real place in Google Earth 3D (every district and landmark) and write down what makes it recognisable: landmark shapes and heights, building rhythm, park and water edges, road widths.
  - Use real data where it exists (building outlines and levels, lane counts) instead of generating stand-ins.
  - Check the result side by side with the satellite view from the same angle before calling a step done.

## In-game Yangon is too clean and empty (14 Nov, City Legends, owner's correction)
- What felt bad: after the batch 0.5 accuracy pass the owner said "the ingame yangon is too clean compared to real life yangon because in real life its compact and in game theres like barely any compared to real life".
- Cause: only the buildings drawn in OpenStreetMap were built (OSM misses most of Yangon's small buildings, sheds, shophouse infill and compound buildings), plots that touched a road were dropped or pushed back, and nothing else was placed: no walls, no clutter, no street life. The 1.6 studs a metre ground scale with car-scale roads also leaves more open grass between buildings than in the real city. "Real data" was treated as complete when it is only a floor.
- Fix: fill every block to the real density (count the real buildings per block on the satellite view and build to that, filling OSM's gaps with buildings of the area's own type), and add the lived-in layer: compound walls and gates, shop signs and awnings, roof water tanks, power poles and wires, parked cars and motorbikes, stalls and umbrellas, bus stops.
- Rules for every map of a real place:
  - Real data is a floor, not the answer: compare the built density with the satellite picture block by block, and fill what the data misses.
  - A real city is never clean: plan the clutter layer (walls, signs, wires, parked vehicles, stalls) as part of every district, not as a later polish.
  - Judge the density from the street, at a player's eye height, as well as from above.
## Yangon's overhead bridges are too low, and Fusan Basketball Court is missing (14 Nov, City Legends, owner's correction)
- What felt bad: "i think the overhead bridges are too low and also wheres the fusan basketball court, u need to add EVERY single detail".
- Cause:
  - The flyover decks were designed for road grades, not for the clearance under them, and nobody measured the gap from the road below to the deck's underside against a real flyover (about 5.5-6 m, which at the game's car scale of 3 studs a metre is about 17-18 studs).
  - Named real places were not treated as places. Fusan Basketball Court is in OSM (a big grey metal-roofed hall on Kabar Aye Pagoda Road); the generator saw only "a building, 3 floors" and made it a plain walk-up block with no name. Sports pitches, courts, pools and the like were not built at all.
- Fix: raise the decks to real clearance; every named OSM building and place gets its real kind (hall, court, pool, pagoda, school, market ...) and its name as plain text; every pitch, court, pool, playground and track is built with its markings, fences and goals.
- Rules for every map of a real place:
  - Measure clearances (bridges, flyovers, footbridges, tunnels) against the real ones, at the game's vehicle scale, and check them from a driver's eye.
  - Every named place in the data is a landmark to someone: list them all, give each its real kind and look, and check the list is empty of "plain boxes" before calling a district done.
  - "Every detail" means every feature type the data has (courts, pitches, pools, walls, gates, pagodas, bus stops, footbridges), not just roads and buildings.
## Generated batch roads, generic buildings and a map that doesn't load (14 Nov, City Legends, owner's correction)
- What felt bad (owner):
  - Roads from batch 1 on: "so bad and its like broken where some parts are not there, road turns aggressively, road is invisible, road is floating, road intersecting each other, overhead and normal road mixing, road markings wrong, road different color with the batch 0.5 road colors, roads inaccurate to real life ... basically every detail of roads". Batch 0.5's roads (built with the hand-designed part road tool) are alright.
  - "the map system is broken, sometimes some part of the map doesnt load, the new batch maps are not there".
  - Buildings: "nothing like the ones in real life ... myanmar plaza and all the other buildings look different in real life. in game its just some blocks with windows ... the sport centers are missing and places are missing ... placeholder buildings ... all the buildings need to be reworked. we can use blender".
- Cause:
  - The batch roads came from a new generator that turned raw OSM lines straight into meshes (no smoothing, no designed junctions, raw bridge tags, its own widths and colours) and was judged only by its own numeric checks, not by driving it and looking. The batch 0.5 road tool's look and rules were not reused.
  - Every 256-stud cell of buildings and roads became its own unique mesh asset: 15,537 unique meshes in the place. Roblox throttles that many downloads (HTTP 429 / 503 / 504 in Play), so parts of the map never load.
  - "Real outlines extruded with a facade picture" is not a real building: real Yangon buildings have their own shapes, roofs, colours and details; landmarks need hand-made models from photos.
  - Speed over quality: three batches were pushed through before one batch was accepted by the owner.
- Fix: park the batches out of the Workspace; rebuild with (1) a building KIT made in Blender from photos (a few hundred real Yangon building models, each uploaded once and reused, so few unique assets), (2) hand-made models from photos for every named / known place (malls, towers, hotels, markets, sports centres, pagodas), (3) roads built like batch 0.5's (designed centre lines, the same widths, colours, kerbs and markings), (4) one batch at a time, accepted by the owner before the next.
- Rules for every map:
  - Count unique mesh assets: reuse meshes (a kit), never one unique mesh per map cell.
  - A new system must match the look the owner already accepted (same colours, widths, markings) and be judged by driving it in Play and looking, not by its own numbers.
  - One district at a time to the owner's bar; never bulk-build the next before the first is accepted.
  - Known places are modelled from photos, not generated.
- (Same day, terrain) Owner: "the terrains and everything is wrong too, in real life theres hills and stuff, i think u need to try to find yangon terrain map or something". Cause: the ground came from SRTM 30 m run through a 3x3 minimum filter and a wide Gaussian blur (to take out roofs and trees), which flattened Yangon's real ridges (the Shwedagon - Bahan - Kaba Aye ridge, the slopes down to the Hlaing River and Pazundaung), and nobody compared it with a topographic map. Rule: the ground of a real place is checked against a topographic map (contours, hill shading) and photos of its slopes before roads go on it; use the best open elevation model (Copernicus GLO-30 or better) with the lightest filtering that removes buildings, and keep every hill a local would know.
- (14 Nov 2026, City Legends Yangon, Myanmar Centre pilot) Owner: "make myanmar plaza 3d, not with textures and decals, make interior of myanmar plaza too and also sedona". What felt bad: the first landmark version was a box massing with its windows, bands and names painted on one picture atlas: it looked right in a still picture but flat up close, and the inside was empty. Cause: the atlas route was carried over from the generated buildings for speed. Fix: real geometry (bands that stand out of a recessed glass skin, real mullion fins, 3D letters, canopies on struts) with Roblox materials per part, and the public interior a player can walk into (from photos of it: atrium, galleries, escalators, shops). Rules: a named landmark is built in real geometry, not a painted facade; pictures only where the real thing is a screen or a billboard; a building people go into in real life (a mall, a station, a hotel lobby) gets its inside too; buildings without an inside get opaque lobby glass, never see-through glass onto nothing. Also: in this map Roblox's Granite, Marble and ClayRoofTiles materials render near-black and full-white Neon blooms; check every material in a Studio screenshot before calling it done.


### 2026-11-16 - City Legends: a real place must be at real scale, under a measured light (owner correction)
- **What felt bad:**
  - "the materials, textures, looks, colors, designs, lighting is not same as the real life myanmar plaza"
  - then "the scaling measurements must be 1:1 accurate too"
- **Cause:**
  - The Yangon map's ground plan was at 1.6 studs per metre while cars and players are at 3, and floors were player height. Buildings came out too tall and thin, and players and cars twice too big.
  - The day light was Monaco's, so every white rendered pale blue.
  - Colours were picked by eye, and textured materials render much darker than their colour.
- **Fix:**
  - Owner chose "Everything at player scale": the whole Yangon map is rebuilt at about 3 studs per metre.
  - Yangon's daylight was warmed.
  - Colours were measured from photos and calibrated to the game's light.
- **Rule:** for any real place, lock one scale for map, buildings, cars and players first; measure the game's light; then set colours from photo measurements. Method: [[Brain/Methods/Real-world look match]].


### 2026-11-16 - City Legends: white read as cream twice (owner correction: "why are u wrong at this, learn from ur mistakes")
- **What felt bad:**
  - "myanmar plaza walls are white and not yellow"
  - then the towers' bands: "i think these are white too, and not yellow"
- **Cause:**
  - I set the colours from late-afternoon and dusk photos. Low sun turns white panels and white stone beige or cream.
  - I trusted those numbers over the midday photos, which showed the same panels near-white.
  - A slightly warm white-balance check (a kerb) did not catch it.
- **Fix:** tower A, tower B and the crown went white, then the podium bands and the mall's insides.
- **Rule:**
  1. Take a surface's colour from the most neutral-light photo you have: midday or overcast, never sunset or dusk.
  2. When photos disagree (beige at dusk, white at noon), it is white. Paint and cladding are almost always lighter and more neutral than evening photos show.
  3. Before building, list the main colours as words ("white panels, dark glass") and check them against what people would say about the building.
  4. If the owner names a colour, theirs wins.

## 2026-11-17 MM Outfit Catalog: owner corrections
- **"There are still 3 of them looking."**
  - What felt bad: only the nearest mannequin turned, but the other two kept their rest pose, which faces straight out at the player, so all three still seemed to stare.
  - Cause: Claude checked the turn ANGLES (0° vs 17°), not what it LOOKS like from the player's camera.
  - Fix: the non-watchers turn 40° away.
  - Rule: **judge "looks at you" effects by a screenshot from the player's view, not by numbers.**
- **"The outfit loader overstimulates me."**
  - Cause: Claude guessed "outfit UI" meant the Outfit ID box and removed that; the owner meant the full-screen viewer.
  - Rule: **when a UI name is ambiguous, screenshot the candidates** (or open the one the player sees most) before changing anything.
  - Calm rules that fixed it: one green per screen, no glow rings or shine, normal-weight title instead of a shouting condensed one, sentence case, one-time hints.
- **"I can't see the rain from inside."**
  - Cause: Roblox **Glass material doesn't draw particles behind it**.
  - Rule: windows that must show rain, snow or VFX outside use SmoothPlastic with Transparency 0.85+ and Reflectance 0.1–0.15.

## City Legends 1:1 Yangon: "the old map vibe was better, this feels dirty" (16 Nov 2026)
- **What felt bad:** the owner said "this vibe feels dirty and the trees are so ugly and unattractive. the grass patches look bad too, the first version grass looked better", and also "still no inya lake border walls (i thought u researched them....???".
- **Cause:**
  - We chased photo-real grime: dirt, earth and gravel patches, and stained textures. We put the new low-poly trees in place without comparing them to the old kit.
  - The researched lake edge (the Pyay Road bund wall and railing) was never put in any agent's brief, so nobody built it.
- **Fix:** go back to the clean grass of the first version; use trees that look at least as good as the old map's kit; build the Inya bund.
- **Rule:**
  1. Real-world accuracy means real shapes, sizes and places, but the look stays clean and attractive. Never add grime or dirt that makes the game look dirty.
  2. Before replacing any look (trees, grass, materials) everywhere, show a side by side with the current one and keep the better one.
  3. Every researched feature must appear in a build brief, with a check that it got built.

## City Legends 1:1 Yangon: "why are the buildings just blocks, even the old one was BETTER" (16 Nov 2026)
- **What felt bad:** after the light-buildings pass, far views and Studio's Edit view showed plain boxes; the facade detail only came within 1,000 studs in Play.
- **Cause:** we judged the light pass by part counts and Play close-ups. Nobody looked at it the way the owner does: from far away and in Studio Edit.
- **Fix:** the shells wear a window-grid material (looks like a building from any distance), and a local Studio plugin builds the real detail round the Studio camera.
- **Rule:**
  1. A performance trick (LOD, streaming, stand-ins) must still look like the game from far away AND in Studio Edit. Check both views before reporting.
  2. Never let a stand-in be a plain coloured box: give it at least the right texture (windows, floors) for what it stands for.

## City Legends 1:1 Yangon: "so many more mistakes on the roads" (17 Nov 2026)
- **What felt bad:** the owner found broken roads everywhere:
  - median spikes
  - flyover ramps built as earth banks with jagged walls, and decks ending in mid-air
  - streets ending in grass with a line painted on beyond the end
  - kerb shards in junctions
  - grey concrete blobs on the grass
- **Cause:** the agents checked a few hand-picked spots in Edit screenshots and declared the roads done. Nothing scanned every junction, road end and deck.
- **Rule:** generated road networks get an automated QA pass over **every** junction, road end, median end and deck before anything is shown to the owner:
  - lines outside asphalt, kerbs inside a carriageway, decks with gaps, overlaps with buildings
  - plus a contact sheet of the worst spots
  - "Looks right in 3 screenshots" is not done.

## City Legends 1:1 Yangon: grey "concrete blobs" on the grass (17 Nov 2026, owner's screenshots)
- **What felt bad:** irregular grey patches all over the grass (yards, beside streets, open lots), like spills.
- **Cause:** `green_1to1.py` painted terrain Concrete on OSM paved / commercial areas and on noise-edged "forecourts"; smooth terrain blends any painted patch into a soft blob.
- **Fix:** every non-grass land voxel in P1-P3 repainted to plain Grass (`YangonGreen1to1.unblob`; road beds, water / mud edges and P3's quay and piers kept); the tool paints no terrain concrete any more. Note: [[City Legends/2026-11-17 Concrete blobs on the grass removed (P1-P3)]].
- **Rule:** never show a paved surface by painting terrain. Paved ground is a part or mesh slab with straight edges at the right height; terrain stays one clean material.

## City Legends 1:1 roads: "in google maps its entirely different" (17 Nov 2026)
- **Cause:** the 1:1 rebuild skipped a step from the owner's 13 Nov plan: a street plan picture (our roads over the real map and satellite) that the owner approves **before** building.
- **Rule:** every district's road network gets an overlay picture plus an automatic mismatch check against OSM and satellite, approved by the owner before it is built.

## 2026-11-17 City Legends: a QA check that only counts what you kept hides what you dropped
- **What happened:** the road plan overlay said "0 missing OSM roads", but the owner compared one junction with openstreetmap.org and found every slip road (`*_link`) missing. roads05 drops links on purpose, and the check only counted the roads roads05 keeps.
- **Rule:** a "missing" check must compare against the full source (every drivable OSM way), never against your own filtered list. Show close-up crops of big junctions next to the source map before asking for approval.

## 2026-11-17 City Legends: a QA check must copy the builder's own rule, not approximate it
- **What happened:** the roads05 junction QA said 25 "mouth_edge" failures; a Python copy of YangonRoads' real mouth edge walk found 1,621 joins the Studio builder would fail. The QA tested "does the edge touch the bigger road's polygon", but the builder walks only ONE road's edge, so every junction where the bigger road itself ends at the node (L corners, T junctions on a road split in two pieces) failed in Studio and passed in QA.
- **Rule:** before trusting a pre-Studio check, port the exact rule the builder runs (same inputs, same edge, same limits) and confirm it against one Studio build. Fix the data so that check is 0 (chain pieces meeting end to end into one road), not the check.

## 2026-11-17 City Legends: a slow script is usually one global operation inside a loop
- **What happened:** roads05_paint ran over 30 min on 12 districts and was killed. Each dashed lane line was cut by a union of every junction box in the city, rebuilt for each dash. An STRtree of the box pieces (cut each line only by the pieces it touches) brought it to 73 s.
- **Rule:** when a job gets slow as the map grows, look for a whole-map geometry (union, difference, scan of all samples) inside a per-item loop; index it once and query locally.

## 2026-11-17 City Legends: "first to last" spans hide gaps; and a test must not write into the real place
- **What happened (1):** roads05 made a flyover deck from a road's FIRST raised sample to its LAST. Lay Daungkan Road has two real bridges 12 km apart, so one 12 km deck covered every ground junction between them, and the slip roads at Waizayandar ended on nothing (the 15-20 stud gaps of the J5 Studio test). Kabar Aye's two flyovers were merged the same way.
- **What happened (2):** YangonRoads stored each round corner's angle on the ring using the CURRENT roundabout's centre. With several roundabouts in the data that was often another ring, so the ring's kerb ran on under the corner (the loose kerbs on Sule roundabout).
- **What happened (3):** the earlier junction tests wrote grass terrain (verge, cut ends) at ground level into the main place, outside the built map (76,583 voxels found and removed at Pyay x University Ave and the slip triangle).
- **Rule:** split any "from first to last" run where the gap is long (one deck per raised run); set the shared state (current ring, current road) right before every calculation that reads it; a Studio test on the real place runs a copy of the builder whose terrain writes go nowhere (`workspace.Terrain:Fill...` swapped for a no-op), and leaves nothing behind.

### City Legends roads05 J8 (17 Nov 2026): roads that pass a roundabout, and continuations
- **What happened (1):** Lane #4701 (a slip road by Roundabout 1) runs 2-3 m off the ring in OSM without joining it. Its inner kerb lay inside the ring's own kerb / pavement band, so the builder cut it piece by piece where the band's circle crossed it: a sawtooth kerb.
- **What happened (2):** Lower Pazundaung Road carries on from Upper Pazundaung Road #3's end but was 18 studs narrower and 14 off-centre, so part of the host's end line had no road on the far side: grass in the Y.
- **Fix:** `roads05_fix.ring_clear` pushes a passing road out (tapered) until its inner kerb clears the ring's pavement; `butt_match` starts a single continuation on its host's full end cross-section and tapers back over 40 studs.
- **Rule:** any road that runs beside another surface's kerb / pavement band without joining it needs the full band between them (or it must join); a road that carries on from another's end must start on that end's exact width and centre.

### City Legends roads05 J9 (18 Nov 2026): roundabout points, islands, ring heights
- **What happened:** the "kerb points" at every Hanthawaddy arm came from ONE bad stretch of ring: two one-way arms overlapped at the ring, so one stretch's end angle was before its start, and the code added a full turn: the ring's kerb ran 352 degrees over every arm. The scrub step deleted most of it, leaving only the points. Three passes looked at the corner radius instead.
- **Rule:** before tuning a shape, list the actual parts at the fault (folder = which builder made it). Here the parts at the point belonged to the ring, not the corner, and that pointed straight at the ring's stretch list.
- **What happened (2):** Sule's arms reached the flat ring up to 5 studs higher or lower (the height data round the pagoda). Steps showed only as dark slivers from above. Rule: compare the arm heights with the ring's height for every roundabout (a 10-line check) before any visual test.
- **What happened (3):** traffic islands were left as bare ground because nothing builds "the inside of a hole". The fix paves exactly what the kerb bands and corners leave open. It doesn't draw a slab under them, so nothing overlaps.

### City Legends roads05 J10 (18 Nov 2026): one global constant ate a street's pavement
- **What happened:** a 9-stud pavement gap on a slip road at Pyay x University Ave, and a small hole at an island tip, came from two zone tests that were too big, not from the band builder. The corner zone reached 26.7 studs from its centre across a narrow street onto its far kerb, and the "past the corner, this road owns its band" test used the main roads' 7.5-stud pavement for a 4-stud street, so it deleted 3.5 studs of the other road's band that the street never replaced.
- **Rule:** when a piece is missing, ask each zone test at that point (`sideZone`, `inCorner`, `ownedBy`) which one said "not yours" before touching the builder. A zone must stop at the kerb line it rounds, and any width in a zone test must be that road's own width, never the global default.
- **What happened (2):** an island vertex lying between a corner's tangent point and its corner point was treated as a straight vertex, so the fill's outline folded back over the corner pavement (a square hole). A vertex closer to P than the tangent length belongs to the corner.

### City Legends roads05 J11 (18 Nov 2026): "the wider half" and overlapping helpers
- **What happened:** four different marks (a missing kerb at Sule, a sawtooth pavement break at the slip triangle, a 72-stud blind spot at Bahan, a corner kerb deleted as "scrap") came from one habit: every width test used `halfAt` = the WIDER half of the road. Roads in the 1:1 data are often lopsided (Maha Bandula #2 is 39.6 studs on one side and 21 on the other, Bahan Road 76 on one side after absorbing its second carriageway).
- **Rule:** any "is this spot on that road" test uses the half on the spot's own side (s[7] left / s[8] right), and any distance cut-off must grow with the road's own width.
- **What happened (2):** two round corners of one short slip lane (one at each end) both claimed the same stretch of kerb, so two kerbs ran side by side; and "past the corner this road owns its band" reached 60 studs on into the lane's other junction. **Rule:** a helper zone made for one junction must stop at the road's next junction (its other mouth span) and at any bigger road's carriageway; when two helpers of one road side overlap, shorten the looser one rather than dropping it (dropping the merge corner left pavement teeth).
- **What happened (3):** island marks came from each road's pavement band paving its own strip of the island at its own height. **Rule:** a small enclosed area gets ONE surface owner (the island fill), and every band is told to stay out of it.
- **What happened (4):** a "hole" in the Bahan test was the test box: the slip's mouth belonged to a sample just outside the 520-stud box, so nobody laid it. Before fixing a missing piece at a test's edge, check which cell owns it.

### City Legends roads05 J12 (18 Nov 2026): chords vs true width, and "shorter" is not "safer"
- **What happened:** the Bahan kerb notch had two causes, and the first guess made it worse. Capping a shallow merge corner's radius (r 101 -> 30) opened a 30-stud kerb gap: in a shallow merge both straight kerbs are cut out round P anyway, and only the long arc covered that stretch. The real fault was the scrub: the big road's built edge runs in straight chords between samples, but the scrub measured "on the carriageway" with the road's true width (Kan Yeiktha is 68 studs wide and bends), so the arc's last kerb pieces, sitting exactly on the built edge, counted as "1 stud on the road" and were deleted. Its pavement also took its height from cut samples next to the ring (4 studs low).
- **Rule:** when two tests disagree about where an edge is (the built chord vs the ideal curve), the pieces placed against the BUILT edge must be judged by the built edge (a corner's own pieces are exempt from the scrub against its own big road). Never take a height from a cut sample: use the nearest built one plus the data's change of height.
- **Rule:** before shrinking or dropping a helper piece (a corner, a fill), check what covers that area without it. Test the change in the shot first, then keep it.
- **What happened (2):** Sule's "seam" was a crease: a cross street 30 studs off the ring kept its old height, the builder's junction height held Maha Bandula 0.7 above the ring until 4 studs from its edge. **Rule:** level a roundabout's surroundings flat out past the nearest junction (ring_level's RING_FLAT 40), not only the arms' own samples.
- **What happened (3):** a "fix" that ran street ends on to an OSM-joined road (34 ends) lowered no QA count (the ends met the road side-on, so no mouth formed) and added 2 rows: reverted. **Rule:** check a data fix's effect on the QA counts before keeping it; an OSM join beside the road (shallow merge) needs a merge taper, not a run-on.

### City Legends roads05 J13 (18 Nov 2026): read a QA row before fixing it, and keep height edits position-only
- **What happened:** 49 "OSM join" mouth rows looked like 49 open joins. About half were the QA's own blind spots: a 6-sample stub whose OTHER end is its mouth on a road was flagged "runs past" that road; a T on a smaller road's sharp bend looked like a 7.9-stud gap because the bend's quads fold; a far kerb counted as "on" a street whose data runs past the kerb, though the builder stops that street at the near edge (its mouth). The rest were real: ends 1-12 studs beside a road (a bend onto its centre line fixed them) and run-past ends (cut back to the crossing).
- **Rule:** for every QA row, first ask "what does the BUILDER lay here?" A QA test drawn on the data (quads, centre lines) must skip what the builder never builds (a mouth's run-on, a road's own mouth end), or it sends you fixing ghosts.
- **Rule:** classify against OSM with only the ways we build (`roads05.keep_way`): an end joined in OSM only to a driveway / private way is a dead end on our map.
- **What happened (2):** easing roads to a roundabout's height by scaling each sample's gap made a road that climbs away from the ring 6.5-10% steep at the ramp's end. A per-road "fade the step" fixed the grade but broke junctions: two roads meeting at one sample got different heights. **Rule:** any height edit near a junction must be a function of position (or must pin shared samples), so roads that share a sample still share its height; spread the change evenly between pinned samples along each road for the least extra grade.
- **What happened (3):** a deck regrade capped at 7.8% lowered some flyovers under 5 m over the road they cross, and short decks whose feet differ by 50 studs cannot be under 8% at all. **Rule:** regrade only where it is no worse than before and keeps the old clearance (or 4.5 m); a deck that still needs more is a deck-length problem (roads05.py), list it, do not force it.

### City Legends roads05 J14 (18 Nov 2026): a QA rule must test what the owner sees, not the data's shortcut
- **What happened:** the first `carriageway_too_narrow` count (570) was mostly false: a chained road holds one-way AND two-way OSM pieces under one record, so the road-level `oneway` flag called every one-way piece "two-way, too narrow". The first `paint_off_centre` (100) measured a curved line's centroid, which lies off the line. **Rule:** a rule reads each sample / each item on its own terms (a sample is one-way when its lanes fill its width; a line's position is a point ON it), and the taper between two pieces is left out.
- **What happened (2):** smoothing a deck's profile with its end samples pinned undid `deck_regrade` (deck_grade 7 -> 26, all at the pinned ends). **Rule:** one step owns each quantity (the profile belongs to deck_regrade); a later smoothing pass touches only what it owns (the plan line).
- **What happened (3):** a deck rule (keep a deck only over a road / railway / water) first tested only the run where the profile is 6+ studs up: real bridges at Yangon Central and Hledan were dropped because the railway lies under the ramp, not the run. **Rule:** test a structure's whole reach (run + ramps), and when the owner says "never drop X", make the drop test conservative and LIST what it drops for him.
- **Rule (owner, 18 Nov):** a simple bridge (the whole road over a railway / river, no ground lanes beside it) carries its road's own width, lanes and median; a flyover (deck + ground side lanes) keeps its real deck width and is never widened to the ground road.

### City Legends roads05 J15 (18 Nov 2026): order steps by what they read, and check a smoothing's end padding
- **What happened:** deck_grade went 7 -> 24 in J14 although no profile changed: `deck_regrade` ran BEFORE the plan smoothing, and the smoothing padded each end by repeating the end point, which pulled the samples next to it together (shorter spacing, same heights = steeper). **Rule:** a step that measures along a line (grade = rise / run) runs AFTER every step that moves the line; pad a moving average by point reflection (2 x end - neighbours), which keeps the end exact and the spacing even. A short ease back to the original near the ends is itself a kink (deck_wobble rose).
- **What happened (2):** Shwedagon Pagoda Road was 22.5 / 43.5 studs a side: OSM tags one carriageway `lanes=4` (the whole road's count) and the other `lanes=2`; and absorb chose the "bigger" road by "ends on" rank, so the primary went INTO a service lane. **Rule:** a dual carriageway's sides take the smaller count when one is twice the other or more; when two roads are merged, the bigger is decided by OSM class first, rank only between equals.
- **Rule:** a deck too short for 8% at its clearance grows along its own road (longer ramps) only where no other road joins or crosses; otherwise it is listed, never forced through a junction.

### City Legends roads05 J16 (18 Nov 2026): one bridge in named pieces is still one bridge
- **What happened:** Thaketa Bridge, Lanmadaw Rd and Sule Pagoda Rd came out 10-18 studs too low: OSM cuts one structure into named ways (Thaketa Bridge -> Set Yone St, Lanmadaw Rd -> Myoma Kyaung St, Sule Pagoda Rd -> Gyophyu / Alan Pya Pagoda Rd), each became its own deck, and every deck's two ends were pinned to the GROUND as feet: the bridge dipped to the road at each joint, right beside the railway it crosses. The QA's deck_foot even demanded it. **Rule:** deck ends that meet are a joint, not a foot: regrade the chain as one deck (feet only at its outer ends, a fork's branch held at the chain's joint height, chainage with no sideways jump across a fork), and say so in the QA (deck_foot skips joints).
- **Rule:** clearance is a hard need, not a "keep the old top" wish: 4.5 m over any OSM railway=rail, 3 m over water, tested by its own QA rule (deck_clear) against the ground under the deck; a deck too short for it grows its free feet along its road (longer ramps), and only when a junction blocks that does it get steeper (then the least grade that clears, never the old top's grade).
- **Rule:** a fix that only closes the gap to the QA threshold (fair a deck until its wobble is under 0.15) is fine when the move is small and measured (here <= ~3 studs plan); check it did not undo another rule (deck_clear, deck_grade) in the same run.
- **What happened (2):** absorb took the two ends of Bogyoke Aung San Road's second carriageway (on the road) but kept its middle (0-1 stud beside it), and the widening's ease ran onto that middle: QA overlap. **Rule:** a stretch just beside the road between two absorbed stretches goes too. Tried and dropped: absorbing any lane with a quarter of its area on a road (kerb_cross 17 -> 23: the cut pieces ended alongside the road). **Rule:** run the full QA after a rule that cuts roads into pieces; a cut that leaves ends alongside a road is worse than the overlap it removed.

### City Legends roads05 J16 Studio test (18 Nov 2026): a test tool must pin its data and paint only on what it built
- **What happened:** the first paint pass hung lines in the air: paint polygons that cross the test box edge (the builder stops at the box), deck paint whose deck was not built (`buildDecks` builds a deck only in the cell that holds its middle sample), and deck paint named after the DECK (not its road), so its height came from nothing. Meanwhile the geometry and paint agents wrote new roads.json / paint.json mid-test (476 vs 479 roads in the subset).
- **Rule:** clip test paint to the box, look heights up by road OR deck OR ring name, ray each vertex onto the surface nearest its data height and leave out any triangle with a vertex more than 6 studs off (count it: that count is a QA signal). Copy the network being tested into the test's own folder before the first upload, so parallel agents cannot change it under you; name the commit in the note.
- **Rule:** a spot's box must reach the middle of every deck you want to see (or the deck is silently missing and its ground cut shows as an empty square). Driver cameras go on the middle of the right-hand carriageway (past the median), never on the data centre line.
- **Rule:** MCP calls that start a build come back "Target is not reachable" while Studio is busy; start the build in one call (task.spawn), poll in short calls, never repeat the start.

### City Legends roads05 J17 paint (17 Nov 2026): check your own "every approach" rule against photos, and measure a curve by its true ends
- **What happened (1):** J15 put stop lines and turn arrows on every main-road approach "for a marked look". Photos of Yangon from 2018-2021 (Commons) show them only at signalled junctions; unsignalled corners have the yellow zebra and nothing else. 912 approaches were painted, 494 are real.
- **Rule:** a "paint it everywhere" choice is a guess until 2+ dated photos back it. Key a marking to the data that decides it in real life (here OSM traffic signals near the box: roads.json `junctions`), and write the check into the research note.
- **What happened (2):** dash_jog flagged 76 rows, most on bends: the QA took a dash's ends from its minimum rectangle, which on a curved dash sits a sagitta off the line. Taking each end from the dash's flat cap (end point = cap middle, tangent = square to the cap) cut it to 24 with no paint change.
- **Rule:** before "fixing" a QA row, look at it top-down; if the paint looks right, fix the measurement and say so (a QA that cries wolf hides the real rows).
- **What happened (3):** solid yellow blobs on Kabar Aye Pagoda Road: a kerb line that crossed itself buffered into a ring, and the paint list keeps only a polygon's outside, so the hole was painted solid. Also a ramp 70 studs over U Htaung Bo Road counted as a "mouth" and wiped its kerb line.
- **Rule:** remove self-crossings before buffering a line, drop any "line" polygon fatter than 1.6x its width, and never treat two roads as joined where they are more than a storey apart in height.

### 2026-11-18 City Legends roads05 J17 geometry: clean-up from the built surface, not from the data
- **What happened:** kerb stubs and buried kerb lines in junction boxes (Kun Chan x Gyophyu) survived every data rule (kerbsim, scrub's "on another road's carriageway"): they lay on their OWN road, on cut samples or under a mouth slab, which the data tests skip. A raycast check of the built parts (asphalt all round a piece, 8 probes, looking through kerbs and pavers) found and removed 892 pieces at that spot and nothing legit.
- **Rule:** for "stray piece" bugs, the last clean-up pass should test what was actually built (raycasts on the built parts), not re-derive it from the data that made the mistake.
- **What happened (2):** the owner's "jagged corner pavement" steps were 4-stud terrain voxels of the corner's grass, laid right at the pavement's back edge at centre-line heights (higher than the built edge). A no-terrain Studio test cannot show it.
- **Rule:** grass beside a part surface starts under the part (4 studs in) at the part's own heights; check terrain-edge bugs in the real build, not in a no-terrain test.

### 2026-11-18 City Legends roads05 J18 geometry: a new data field must be checked where the builder READS it
- **What happened:** the new `cornerR` field was in roads.json, but the Studio corners did not change: `YangonRoads.load` builds each road object from a fixed list of named fields, so any new field is silently dropped. Found only because the Studio log prints each corner's radius.
- **Rule:** when adding a data field for the builder, grep the loader for how records are copied, and prove it in Studio with a printed value (log line), not by "the data has it".
- **What happened (2):** Bahan Road #2 merged into Bahan Road edge to edge (no overlap area), so the doubled-road absorb never paired it; the merge pass also lost its curved end (cos 0.89 < 0.9) and left #2's ring end as a gap until the merge rule took a looser angle.
- **Rule:** a "merge" (a one-way converging onto the road it ends on) is its own case: pair by "my end lies on you", absorb the gore under 2 kerbs + 2, and run a second pass for slips that ended on the absorbed road.
- **What happened (3):** the Sule Shangri-La corners the owner drew are where two roads CROSS; the builder rounds corners only where a road ENDS on another (mouths). A bigger radius setting cannot reach them.
- **Rule:** before tuning a builder number for an owner ref, check which builder path draws that spot.

### 2026-11-18 City Legends roads05 J19 (geometry: width_wobble, crossing corners, seams, pavements)
- **What happened:** two J18 passes (drop fold-back samples, cut a road's flare to the deck at a deck joint) each changed widths after the width-taper pass, so QA width_wobble went 0 -> 14.
- **Rule:** any pass that edits widths or deletes samples runs BEFORE the taper pass, or the taper runs again after it; a cut at one sample is a taper walked outward, never a one-sample step.
- **What happened (2):** the "seam lines" across the Kun Chan box were not cracks: both crossing roads laid full carriageway through the box at heights 0.05 apart (crossing lines, z-fight). A raycast grid with a second-difference test told steps, slopes and cracks apart; a plain neighbour difference counted slopes as steps.
- **Rule:** at a crossing only the bigger road lays the box; the smaller road's arms are built as mouths cut on the bigger road's kerb line. Measure a seam in Studio (grid of rays, jump beyond the local slope) before changing builder code.
- **What happened (3, owner "pavements not smoothly connected"):** a per-record setting (downtown pavement width) made a road change pavement width in one step wherever OSM splits the road into two records (Kun Chan Road 28.7 next to 7.5).
- **Rule:** any per-record width must match across continuation joints (take the narrower so no pavement runs under a building); QA `pave_width_jump` / `pave_step` watch it.

### 2026-11-18 City Legends roads05 J20 (geometry: forks, crossing kerbs, corner arcs in the road, flyover crest)
- **What happened:** Lane #3414 lay on Kun Chan Road #3 for ~40 studs: both "carried on" from Kun Chan Road's widened end, 25-31 studs off its end sample, so the fork test (joint within 3 studs) never saw them, and the alignment tie went to the record listed first.
- **Rule:** a fork is every record joining one host end within that end's half width + 3; the widest record carries on, a record lying inside it is trimmed back and starts as a mouth on it. Break ties toward the wider road.
- **What happened (2):** QA kerb_cross counted 10 kerbs at crossings that the builder already removes (J19 made crossing arms mouths), so the count looked stuck at 12.
- **Rule:** when the builder learns a new junction type, teach the QA's builder simulation the same day, or the QA reports work that is already done.
- **What happened (3, owner "random pavements in the middle" by Yangon Central):** a crossing corner's arc landed on another road's asphalt and was built as a floating quarter-ring of kerb and pavement; the stray clean-up probed from a WedgePart's box centre, which lies on the triangle's long side, so curved pieces escaped it.
- **Rule:** before building any corner, test its whole kerb arc and pavement against every carriageway and gore, and drop it if any point is on asphalt (QA corner_in_road). Clean-up probes start at a triangle's centroid, never at a wedge's box centre.
- **What happened (4):** the Pinlon Road Flyover's water clearance was asked at every deck sample inside the OSM river area, which runs up to the east foot, so no ramp could give it and the deck kept OSM's profile (peak 200 studs before the creek).
- **Rule:** a water or rail AREA asks for its clearance at the middle of the deck's run over it (the channel), and the crest goes there; the feet stand on the banks.

### 2026-11-18 City Legends roads05 J21 (geometry: QA artefacts, dropped corners, faired ramps)
- **Mistake:** J20 named "thin pavement wedges 0.29-0.41 under their neighbours" a builder fault. Probing the parts showed every such wedge's top is flat at the right height: the QA ray had run down a WedgePart's vertical slanted face and hit it part way down. **Rule:** before fixing a fault a ray grid reports, look at the hit itself (part, normal, all three corners). A hit whose normal is not up is a graze, cast again a hair off. With that, Kun Chan pave_step 64 -> 17, road_step 50 -> 13.
- **Mistake:** a ray-grid QA over a test cell counted the cell's own clipped edges and the subset's cut deck ends as kerb gaps (most of 50-200 per spot). **Rule:** a built-surface QA skips a margin at the test box (20 studs) and a deck's open end; count only what a player could meet.
- **Rule:** dropping a corner whose arc lies on another road leaves two square kerb ends: try the same corner tighter first (shorter tangent) and drop it only if no tight arc clears (Kun Chan box: 15 tightened, 6 still dropped network-wide in the pack).
- **Rule:** any step that moves a deck's plan after its regrade (fairing, unfold, joint tapers) changes the spacing and so the grade (7.8% became 8.1%): re-check the grade after the LAST plan change, not after the regrade.
- **Rule:** a fork record trimmed back so it now ENDS inside its sibling must be re-ranked, or it outranks the road it ends on and no mouth is built (Lane #679 on Bo Min Gaung Street).

### 2026-11-18 City Legends roads05 J22 (geometry: roundabout kerb gaps, island fills, mouth steps)
- **Mistake:** Roundabout 4's 48 "box holes" were nearly all QA rays on whole-stud grid points running exactly down the shared edge of two touching wedges (a jitter of 0.002 hit). **Rule:** a ray-grid QA casts a miss again a few thousandths off before calling it a hole; then look at what is left with a 0.5-stud character map of the parts (folder letter, `#` kerb, lower case pavement): it shows which road owns each side of a gap at once.
- **Mistake:** a test "is this spot in that road's band" used the road's WIDER half (`halfAt` = max of left / right). On a divided road with an absorbed slip (Sule Pagoda Road 64 / 33 at Roundabout 4) a lane 30 studs off its narrow side was "owned" by it and lost 40 studs of kerb and pavement. **Rule:** every inside / beside test uses the half on the spot's own side (`sideHalf`), never the max.
- **Mistake:** an island fill triangulated from a few outline corners interpolated heights across 100-stud sides between roads at different heights and stood up to 1 stud over the kerbs (buried them: kerb_gap). **Rule:** cut fill outlines into short pieces (4 studs) with each point on the built edge's height (interpolated along the edge segments, not snapped to the nearest sample).
- **Mistake:** downtown pavements were widened to the OSM building line straight across another road (Lane #7793 walk 24.6 over 32nd Street): scrub then cut the band to teeth. **Rule:** another ground carriageway on the way to the building line is a building line too (1 stud before it).
- **Rule:** a road whose end lies on a bigger road takes the host's height there, with the step faded along it (3%, 20-120 studs): a merge 1 stud higher than the host's edge made a 40% crease in the mouth slab (deck feet).

### 2026-11-18 City Legends roads05 J23 (geometry: QA side faces, cut / lone samples, round caps, island kerbs)
- **Mistake:** J22's "retry a missed ray a hair off" took whatever it hit, often the 4.7-stud vertical side face at a pavement's outer edge: deck spots' pave_step went 5 -> 35 and looked like "pavements 4.7 lower". **Rule:** a QA retry keeps only a hit whose normal points up; a cell that only finds side faces is an edge, no fault either way (univ_kabaraye pave_step 35 -> 1, road_step 28 -> 17).
- **Mistake:** a distance-to-road helper fell back to "distance to sample i" when every segment round i was cut, so a deck's cut ground samples (and one lone uncut sample between two deck cuts, 45 wide) still counted as road: side lanes under the flyover lost their inner kerb, a junction box lost a kerb in a 45-stud circle. **Rule:** a cut sample, or an uncut sample with cut segments on both sides, is no road: the builder lays segments, not samples.
- **Mistake:** the same helper gave every road end a round cap of its half. Roads are BUILT square at their first / last sample; the cap took the kerbs of the road a fork splits from (Bahan, Kan Yeiktha). **Rule:** every geometric test must use the shape the builder lays (square ends), in the builder and in its Python twin (kerbsim) alike.
- **Rule:** a "smaller road crosses my band" test that clips the smaller road at my centre line needs a margin: a T ending 0.1 past my centre took my FAR kerb in a circle of its half.
- **Rule:** an island outline side with no band kerb next to it (a split's gore along a road END line) gets its own kerb, and the fill moves in off it. Islands are computed AFTER the last plan change (taper, unfold, deck joints, mouth_level, kiss_clear), never before.
- **Rule:** a mouth_level-style height fix must skip continuation joints (moving one side of a joint made seam_step / pave_step 3) and must keep a record's far end at its height (shorten the fade to the record).
- **Mistake (18 Nov, MEGA BITE Livyatan T6):** the glowing runes on the armour were flat decals hugging the skin; the owner: "these details should be modelled instead of just slapping on a texture". Cause: the 3D skill allowed decals for markings. **Rule:** runes, glyphs and glow markings on 3D models are modelled raised solid inlays (closed, outward, gated like any part); only truly flat paint may be a decal. Written into **roblox-3d-model-from-sheet**.

### 2026-11-18 City Legends roads05 J24 (geometry: tracing a "regression" to its real cause)
- **Mistake:** the J23 note called deck_run pave_step 0 -> 23 a builder regression. Reverting each J23 builder change in Studio (square ends, the T clip, cut samples) left it at 23 every time: the step was always there, and J23's QA change (side faces = edge) made it countable. **Rule:** before hunting a "regression", revert the suspects one at a time in a test copy (patch the module source in Studio, `require` a clone) and re-measure; a count that does not move points at the QA.
- **Rule:** find which code made a bad part by wrapping `Roads.triangle` in the test copy and logging `debug.traceback` for triangles whose centre falls in the fault box. Here it was the corner "chip" (`buildCorners`), not the road's own pavement band I had patched first.
- **Mistake:** snapping pavement vertices to a neighbour's height by raycast (any reach) moved the step instead of removing it (23 -> 24 / 26 / 32): a fix that touches only some vertices of a piece set makes new steps against the pieces it did not touch. **Rule:** a corner on a sloping street needs ONE height rule for every pavement piece there (straight bands, arc pavement, chip, taper), not a patch on one of them.
- **Mistake (18 Nov, MEGA BITE Livyatan T6):** the eye area was a soft dark smudge with a white blown-out lens; the owner: "eye area is inaccurate". Cause: socket and brow made by smoothly pushing vertices in an ellipse, eye glow 7 with bright lights, and no close-up check of the eye against the card. **Rule:** cut the socket/brow lines into the mesh before pushing, keep glow saturated, and always compare an eye close-up with the reference crops. In **roblox-3d-model-from-sheet**.

### 2026-11-18 City Legends roads05 J25 (geometry: matching an owner picture to the data)
- **Mistake:** I looked for the owner's "dead end" in the data's dead-end list and the main place's old bake first; it was the Studio TEST box (sule_shangrila, half 220) cutting Sule Pagoda Road where its full-width flyover ramp starts 13 studs inside the box edge. **Rule:** when an owner picture shows our yellow zebras and red-white kerbs on a crop, compare it with our own latest test shots (the vault `... test - <spot> - overview.jpg`) BEFORE searching the network; a road "ending in grass" at a test box edge is the box, and the fix is a spot that covers the continuation, not a data change.
- **Rule:** a dead-end QA must test the end's whole cross-section (left kerb .. right kerb) against other carriageways, decks and rings, and treat ends outside / within 12 studs of the districts' outline as the map edge: the centre-point test flagged 9 "dual dead ends" that were splits, merges and map edges (true count 0).
- **Rule:** lane lines follow the lane count, not the road's class: a street with 2+ lanes a direction gets lane dividers and its centre line (paint QA `lanes_unmarked` = 0); only yellow kerb lines, boxes, zebras and stops stay main-road only.

### 2026-11-18 City Legends roads05 J26 (geometry: heights where pieces from different roads meet)
- **Rule:** where pieces of two roads meet, every shared vertex must get its height from ONE function of (x, z) (here: each road's kept edge height at the point's foot, blended by the corner's arc share), never from the piece's own end heights. Then neighbours agree whatever order they are built in. J24's per-piece snaps failed because only some pieces used them.
- **Mistake:** ending a crossing arm at the last uncut sample before a deck made the mouth fail ("an edge never meets"), because that cross-section still lay on the other road. **Rule:** stop the arm at the first cut sample (the deck foot), and always re-run the spot and read the log for MOUTH FAILED before counting faults.
- **Rule:** a road that "owns" the strip past its corner may take another road's kerb only where its own carriageway or kerb is. Elsewhere the other kerb stays and the owner's pavement stops at it (no overlap).
- **Rule (speed):** to try builder changes in Studio, apply small text patches to the stored module Source and re-require it, instead of re-packing and re-uploading (about 5 s, not 2 min).

### 2026-11-18 City Legends roads05 J27 (geometry: "is this point on that road?")
- **Rule:** a road's "is it on me" test must use its width AT that sample and on that side, not its nominal half: junction flares make a side 2-3x the half (Hledan 44 vs 21, Bahan 78 vs 22.5), and a mouth's edge there was never pinned (0.5-1.1 steps).
- **Mistake:** widening the reach without widening the nearest-sample search: the search found nothing within 2 cells, the default "sample 1" won, and a lane took a height 1 stud off. **Rule:** any reach change must change every search that depends on it; a default index must never stand in for "not found".
- **Rule:** when several bigger roads qualify, take the one the point lies deepest in (distance past its edge), not the nearest centre line.
- **Rule (measuring):** the same build gives 1-3 different counts per spot from run to run; judge a change by its traced clusters, not by +1s.

### 2026-11-18 City Legends roads05 J28 (geometry: one surface per spot, repeatable counts)
- **Mistake:** a road's cross-section was one straight line from edge to edge even where its middle lay on a different road than its edges (Insein Road's start over three roads): a 0.2-0.4 step along the whole join. **Rule:** where a cross-section lies on bigger roads, its inner points take those roads' heights too, not only its two edges.
- **Mistake:** pinning those inner points EXACTLY to the bigger road's height put two faces in one plane (flicker) and changed what smaller roads pinned to. **Rule:** a hidden piece sits a fixed hair (0.06) under the face that owns the spot, and the height other roads read is the face that shows, not the hidden one.
- **Mistake:** smoothing a flyover deck's plan line but leaving its road's cut stretch on the old line: everything built from the road's edge by the ramp foot (a crossing mouth) stood 1-1.5 studs off the ramp wall (slit, no kerb). **Rule:** when one object is moved, every object that shares its line moves with it in the same pass.
- **Rule (measuring, owner "0 everywhere"):** a check that picks "the first hit" among faces in one plane gives a different count each run. Make the check deterministic (all faces within 0.01 of the top, a fixed priority), then a count that changes means the build changed.

### 2026-11-18 City Legends roads05 J29 (builder: deck feet, island kerbs)
- **Mistake:** 45 "deck foot" kerb gaps at one test spot were the test's own fault: the spot built a flyover only when the deck's MIDDLE lay in the box, so the ground roads at its foot met nothing. **Rule:** before fixing a cluster of faults, check that the thing next to it is really built in the test; a test cell builds every piece that touches it.
- **Mistake:** side lanes at a flyover's foot were placed with their edge exactly on the deck's edge, forgetting their own deck-side walk and kerb: kerbs buried under the deck slab. **Rule:** when two pieces butt, count every band each one brings (carriageway, kerb, walk) at the ends as well as in the middle.
- **Mistake:** one ray at the middle of a 4-stud island side decided "this side has a kerb", so a kerb that covered only the middle left the nose bare. **Rule:** test an edge along its whole length at the check's own spacing (0.5) and fill only the open runs.
- **Tried + dropped:** leaving out a smaller road's strips "under a bigger road" using a reach test on the data made holes where the bigger road ENDS (the data reach runs past its end line). **Rule:** "is it covered?" must ask the built faces (or respect end lines), not a distance to a centre line.

### 2026-11-18 City Legends roads05 J30 (builder: pavement slots, state leak)
- **Mistake:** a zone that tells one road "stop your pavement here" was drawn from the OTHER road's centre line plus a nominal width (and the wider side's walk), or 0.3 inside a corner's pavement "to be safe". The other road's real pavement edge is its built quads, so a 0.3-0.5 stud slot ran between the two pavements (pave_gap). **Rule:** where two pieces must butt, both must use the SAME edge: the built edge (the same edge points and offsets the builder lays, the same chords for an arc), never a distance with a safety margin.
- **Mistake:** a "fresh state per build" check only looked at the tool's own tables; the leak (a test spot's build depended on the spot built before it) was in the road module the tool requires. **Rule:** to find a state leak, bisect by reloading one module at a time before the build (fresh tool + data, then fresh road module only) and compare part hashes; reset at the level the experiment proves.
- **Trap (Studio):** a ModuleScript's Source over 200,000 characters cannot be set from a script ("max length 200000"). YangonRoads was at 199,8xx: old diagnostic code (qaBuilt, replaced by the runner's T.qa) was removed to make room. Check the length before every patch.

### 2026-11-18 City Legends roads05 J31 (builder: kerb rules at merges and corners)
- **Mistake:** two kerb rules were written from the fault table alone ("kerb_gap at junction corners") and run on all spots: one (my kerb stays in a bigger road's kerb band where that road's kerb is not built) moved pyay_univ 1 box_hole + 1 kerb_gap to 0 but added 1 kerb_gap + 1 pave_step at univ_kabaraye's three-pavement island; the other (the same for a corner owner) changed nothing at the spots it was aimed at. **Rule:** before writing a builder rule for a fault group, look at one close-up of it first (a 1-minute top-down capture of the built spot): the double_junction "corner" faults turned out to be pavement wedges past a gore NOSE where two links merge, not a missing corner kerb, so neither rule could reach them.
- **Trap (test kit):** `_G.BF = T.faults` keeps a REFERENCE, not a copy: the next run overwrote the baseline fault lists. Copy the lists (or dump them to disk) before re-running.
- **Trap (patching Studio from the repo):** the repo file is CRLF, Studio's Source is LF; checksums and find/replace hunks must strip CR first, and a Python-written Luau patch must be written with newline="\n".

### 2026-11-18 City Legends roads05 J32 (builder: gore pavements are corner tapers and chips)
- **Mistake (J31's hypothesis, kept for one more pass):** the double_junction gore faults were blamed on the straight pavement "running past the kerb nose". A ray map of the built spot (one character per 0.5 stud: road / kerb / pavement, upper case for the other road) plus the triangle corners of the piece under a fault cell showed the pavement was NOT the straight strip at all: the straight strip's zone there was already "drop". The pieces were the round corner's extras: the J20 taper (a short arc keeps the wider 7.5 walk and tapers the straight back to 4 over 20 studs, laid with no zone) and the J17 chip (the tip pavement of a corner whose radius is under the walk). In a narrow gore both reach over the next road's carriageway. **Rule:** before fixing a fault cell, find which builder laid the part under it (test the straight strip's own zone at that spot: if the zone says "drop" and a piece is there, it came from another builder). Every piece a builder lays outside `Roads.build`'s zone (tapers, chips, fills) must be cut by the same "other road's carriageway + kerb" test.
- **Rule (corner geometry):** a sharp corner (theta under 60 degrees) is a gore nose, not a street corner: the back edges of the two pavements overlap inside the wedge, so there is no L-notch to fill, and the chip only spills. slip_triangle kerb_gap 25 -> 15 from that alone.
- **Trap (test kit):** `Roads.debugEdges` only holds the last roads built (the decks), so it cannot be read after a cell; probe zones with `Y.sideZone(name, pos, what)` right after the cell's build, before the next one starts.

### 2026-11-18 City Legends roads05 J33 (data must use the builder's own geometry)
- **Mistake (data vs builder):** `roads05_fix.islands` made each traffic-island hole from `roads05_qa.quads()`, which drops a quad that folds into a bow-tie on a sharp bend. `Roads.build` never lays that bow-tie: on a bend tighter than the half width the inner edge point WAITS at its last point. So the island hole ran under real asphalt (bahan_ring, Kan Yeiktha Road s1-s2): the builder scrubbed the island triangles on the road and left a 2-4 stud spike and an unkerbed side. **Rule:** any data step that predicts what the builder covers must copy the builder's own edge rules (here the edge wait), not a simplified quad. `built_quads()` in roads05_fix does that now.
- **Rule (outlines):** two islands either side of a road end can touch at one corner; the union's hole then comes out as ONE outline pinched to a 0-width neck. Open each hole by 0.5 (mitre) and keep each side as its own island.
- **Mistake (mouth host):** a mouth's bigger-road edge (B) stopped at the bigger road's END, even where another road carries on from that end (a Y: Lower Pazundaung starts on Upper Pazundaung's end). The mouth's far edge then snapped across and left a 4-8 stud gore with nothing built. **Rule:** B goes on along the continuation's edge on the same side (`contsOf` in YangonRoads.buildMouth; the continuation's edges must be kept for it).
- **Trap (distance in samples):** `butt_match` skipped a joint when "a median within s[:8]": 8 samples is 65 studs, the median started 57 studs on, past the 40-stud morph. Write such windows in studs.

### 2026-11-18 City Legends roads05 J34 (a corner's zone must stop at its own road's centre line)
- **Mistake (ring corners):** `YangonRoads.inCorner` skipped the corner-polygon test for ring corners and kept only the wedge (0 .. rout from O, between O->TA and O->TB). On a narrow arm (Lane #3357, 10.5 wide, r 5.7, rout 21.7) the north corner's wedge reached across the lane to the SOUTH kerb, so that 13-stud straight kerb and its pavement were dropped with nothing in their place. Found by probing `Y.sideZone` / `Y.inCorner` along the missing kerb, then removing one corner at a time from `Y.cornerGrid` until `inCorner` said false. **Rule:** every zone a corner claims must stay on its own side of its road's centre line (`armNear`: the point's distance from O along O->TA is at most |O TA| + the arm's half). roundabout4 kerb_gap 38 -> 25, pave_gap 21 -> 14 (Lane #3357 and Lane #115), nothing else moved.
- **Mistake (one QA pass is not enough):** `osm_joins` ran once, early; later steps (chain, mouths) left two OSM joins short again. A second pass after `fork_trim` did not catch them (it only cut back two overshooting ends elsewhere, Lane #35 and Tha Yat Taw 4 Street): Lane #544's real cause is the chain joining Dhobi Street 3 #2 through a ~140 degree U-turn node (the J8 trap again), so its link to Lane #544 never exists. **Rule:** when a QA row survives a fix step that "should" catch it, run that step's test on the FINAL data first: if it fires there, something later moved the geometry; find what, don't add another pass.
- **Rule (mouth run-on):** test the end's CENTRE too, not only its two edge points: on a concave bend of the bigger road both edges can lie on it while the centre is 1-2 studs off (Lane #5161 on Lane #5162).
- **Rule (map edge):** a road end 1-3 studs off the districts' outline is a map-edge end (Insein Road 1.36): flag it, or QA counts it as a short mouth.

### 2026-11-18 City Legends roads05 J35 (find the exact drop step before fixing; a road that ends under another deck)
- **Mistake (guessed drop step):** J34 wrote that the Pazundaung Y corner was "not noCorner". Logging every `continue` in `findCorners` (a Studio copy with a logger before each `continue`, filtered to that one road) showed it WAS noCorner: the big road's kerb window stopped at its sample 1 and the kerb ran on along its continuation. **Rule:** when a piece goes missing, instrument every exit of the function for that one road before believing a count-based guess.
- **Mistake (fix that lowers one count but raises another):** building that corner from the continuation's kerb added 26 kerb gaps (some 200 studs away). Kept the rule "keep only fixes that lower the totals" and reverted. **Rule:** measure the whole spot, not just the target cell.
- **Rule (bridge end under another deck):** an OSM bridge that starts at ground UNDER another flyover is not a ground road there: cut it back to that deck's footprint edge and let the real ground road (OSM, layer 0) own the carriageway. When cutting samples off a road's start, shift EVERY index list of that road (cut, its own deck from/to), not just one.
- **Rule (chain U-turns):** do not chain two ends through a turn sharper than ~100 deg when another road's end sits within ~15 studs of that node: that node is a real junction, and chaining hides OSM's short link (Lane #544).
- **Rule (Studio 200k Source limit):** split a self-contained section (the checks) into a helper ModuleScript that receives `M` plus the file locals it uses; prove it with a byte-identical build (parts hash) on 3 spots before any other change.

### 2026-11-18 City Legends roads05 J36 (a kerb must stand over every asphalt next to it; fix-ups must not climb)
- **Rule (kerb over every asphalt):** after all surfaces are built, probe round every kerb piece: any asphalt (its own road's, or a ramp foot's) within ~0.33 under the kerb top makes the kerb look flush, so raise that kerb piece to stand clear. Probe from the asphalt patches too: at a nose, tiny kerb slivers hide the patch from the kerb's own probes.
- **Mistake (patch that climbs):** a repair patch took the MIDDLE height of the surfaces round it, and those included patches laid a moment before, so one patch went 1.7 studs UP (a spike). **Rule:** a repair piece that replaces something may only move down, never up.
- **Rule (check the checker on a curve):** a paint check that projects dashes on the stop line's normal splits one lane line into two on a curving approach. Before changing the paint, prove whether the check or the paint is wrong, and revert a check change that raises other counts.

### 2026-11-18 City Legends roads05 J37 (one closing pass beats many per-builder fixes for edge faults)
- **Rule (seal the last edge, by the built faces):** kerb gaps came from five different builders (corners, island noses, mouths, island outlines, side zones). One pass after everything is built (`YangonRoads.kerbSeal`) read the real top triangle of every pavement / kerb part, walked each edge and probed just outside it: lower asphalt there gets a kerb, an open slot (nothing, then asphalt within 2) gets filled. kerb_gap 161 -> about half in one change. Fix the class where it is visible, not each builder that can make it.
- **Rule (a new kerb has two floors):** 0.1 over its pavement is not enough where the pavement sits low: the kerb must also be at least CURB_UP + 0.1 over the asphalt it stands on, or the check calls it buried (pyay_univ / univ_kabaraye +1 each until the floor went in).
- **Rule (re-probe before each new piece):** collect the runs first, then probe again right before laying each one and stop its width at whatever starts first, so new pieces never lie on each other (coplanar tops flicker).

### 2026-11-18 City Legends road rebuild P1 + P2 (J37 roads05 into the game, one district at a time)
- **Rule (getting big data out of Studio):** an MCP result is cut at 100,000 characters, one page per call. Squeeze it first: `EncodingService:CompressBuffer(buffer, Enum.CompressionAlgorithm.Zstd, 19)` + `Base64Encode` halved the call count (P1: 9 cells, ~260 pages -> ~130 calls); Python reads it with `zstandard` (`tools/yangon/city/roads05_grab.py`). Pad the last slice with dense text (a copy of the data after the end mark): a short or `#`-padded result comes back inline / as a preview and eats context.
- **Mistake (old files in the session folder):** the tool-results folder of a reused session already held 280 OLD page files from a 16 Nov rebuild with the same names. **Rule:** only read result files written after this run's first page (mtime filter), never "every page in the folder".
- **Rule (swap whole cells, never half of one):** district edges do not fall on the 1536-stud mesh cells. Rebuild every 3072 build cell that covers the district's mesh cells, build from a data subset that includes the neighbouring district, and replace the old cells whole (`R05_ONLY` = the cells being swapped). The cells' neighbour strip is rebuilt with them.
- **Rule (lanes only where the game has roads):** a roads subset keeps whole roads within 600 studs of its districts; lanes on that data run onto grass past the district edge. Cut each road to its run inside the districts first (`roads05_lanesubset.py`), then `roads05_lanes.py --install`.
- **Rule (what stood on the old road):** a road that moved leaves trees standing on the new carriageway (147 far-tree / bank-tree parts in P1). After a swap, ray down from every green part to the new `RoadBox` "R" boxes and take the ones on asphalt out. The client kit data (street props, kit trees) was made from the old road layout too: rebuild it from the new roads.
- **Trap:** `CollisionFidelity = Box` on the placed road MeshParts did not stick from a script, in ServerStorage or in Workspace (892 road meshes, old ones too, stay Default). They are CanCollide / CanQuery off, so it costs memory only.
- **Trap:** Studio's `ClaudeTools.YangonRoadMeshes.LOOK` lacked `LZ` (ochre zebras, J14): the zebra meshes would have been skipped. Check the placer's LOOK against the bake's kinds before placing.
- **Trap:** Open Cloud calls go through Studio: while a long build runs, `open_cloud_invoke` answers "Target is not reachable". Do the uploads between builds.
- **Trap (18 Nov, P3):** Studio's `HttpService` refuses 127.0.0.1 and localhost from `execute_luau` ("not in the Assistant HTTP allowlist"), so a local POST server can't take the pages: MCP results (99k each) stay the only way out. Budget the context: a dense downtown cell is 15-21 calls; P3 was ~200 calls.
- **Rule (props after a road move):** decode the client kit data in Studio and ray-test each record against the new collision boxes (RoadBox "R"); drop hits. Count first, apply after. Compound-wall records carry invisible WCOL collision: 563 of them stood on the new P1 / P2 carriageways (an invisible wall in the road for players).
- **Rule (a drive meeting a raised plate):** build the ramp on the drive's side from triangles (pairs of wedges), low end 0.06 over the road, high end on the plate edge where each drive edge crosses it. A single wedge can't meet an edge the drive hits at an angle.
- **Finding (lane gaps):** NPC cars are moved kinematically along lane heights, so a lane point with no collision box under it can't make an NPC drop; only player cars can feel it.

### 2026-11-18 City Legends road rebuild P3 (downtown swapped; agent 3)
- **Rule (page export, cheaper):** keep each MCP result one slice of 99k (two slices in one result were cut at 100k and lost the second). Hand a long run of slice calls to a helper subagent: its results land in the same session tool-results folder, and only its short report comes back. 64 slices cost the main context one report instead of 64 notices.
- **Trap (a short last slice):** a result under the size limit comes back inline instead of to a file: pad the last slice with `#` to about 98k so it lands in a file too.
- **Trap (driving tests):** the player's car is simulated by the client's own physics; a server or client `PivotTo` is overwritten the next frame. Move it with the Studio hook `TestTeleport` (a CFrame: set nil first, then the CFrame), let it stream in from a spot high over the target, then ray down for the road and teleport again. The engine needs `TestEngine` true (or F) before `TestThrottle` moves anything.
- **Trap (a crash at Play start):** under memory load the server's `Chauffeur.init` hit "Script timeout" in `ChauffeurRoute.graph` (`Config.laneWidth`) and the server Main stopped: no car spawned. Read the Output after every Play start; stop and start again (the second start was clean).
- **Rule (a ramp from thin triangles):** triangles 1 stud thick beside a raised plate show their underside as a dark band hanging beside the plate wall. Give each triangle a body down to the ground (here 5 studs, grown downward, top face unchanged), so the ramp side reads as a solid wall.
- **Trap (Edit shots):** a camera inside a building's shell shows its window-frame kit floating in the sky (shells are one-sided from inside). Move the camera out before judging a shot. The Edit preview plugin's folder is destroyed when it is unparented: never take it out of the camera to clean a shot.
- **Rule (repo copies of client data):** after any in-place edit of `YgnKit.Data_*`, hash every tile in Studio and in the repo rbxmx (`h = (h*31 + byte) % 2147483647`) and write the changed tiles back. The repo copies of Data_P1, Data_P2 and Data_P2G were already stale before the prop filter (nearly every tile differed), so the whole folders were written back from the place.
- **Rule (checking a verge pass):** test the result, not the counts. Ray down 0.5 inside every pavement box edge and use that edge's own top: the box centre's top gives false hits on sloped boxes (695 hits fell to 199). Most of what was left was the builder's road-bed terrain (asphalt / rock) coming up through junction meshes, not grass: carve it over the R and P boxes, not over the verge.

### 2026-11-19 City Legends traffic: owner's own cars as light traffic copies + rare racers
- **Rule (traffic from the game's own cars):** when the owner says "use the cars I made", make a light copy of each car once in Studio: exterior parts only, no cabin, seats, plates or scripts, glass opaque and dark, plain colours by role. Never use the full player model in traffic. 22-61 parts a car instead of 5 doubled the traffic part count (362 -> 675-743 for 28 cars), while mesh memory stayed the same (meshes are shared with the player cars).
- **Trap (pivots):** a template whose `WorldPivot` carries a half turn drives backwards once code does `PivotTo(CFrame.new())`. Give every template a plain pivot at its box middle.
- **Trap (kit cars):** the look of a Roblox-built car is often a `SpecialMesh` child of a plain Part. Clearing a part's children leaves red boxes. RenderFidelity `Performance` crumples their shells even close up: use `Automatic`.
- **Trap (badges):** Roblox-built cars carry badges as flat textured parts (drop them by shape: thin, small, textured) and also baked into big chrome meshes (they need `MarkPatch` covers). Converted cars rely on CarSkin's runtime BrandMarks covers, which a traffic copy made outside CarSkin doesn't get. Check every traffic copy close up, front and rear.
- **Rule (fast NPCs):** an NPC going 3-4x traffic speed needs its braking planned over several lane pieces ahead (bends from the curve radius, lights, turns), a lookahead in seconds rather than studs, and a lane-change gate on room to brake in the target lane, not just "clear beside me". The first version rear-ended slow cars right after cutting in.
- **Trap (short lane pieces):** "near the end of my piece" is always true on lanes cut into short pieces. Test the distance to the next real junction (a turn piece or a light) instead.

### 2026-11-19 City Legends traffic: racer crashes and badges on traffic copies
- **Rule (fast NPCs never move into a car):** give the fast NPC a last check every frame on the step it is about to take: its box (plus a hair) at the new spot against every car near it, using each car's latest position. If the step touches a car it wasn't touching, or digs deeper into one, undo the step (snapshot lane piece, distance, plan and side offset first) and take that car's speed. Check a sideways slide all round, a straight step only against cars ahead (the car behind keeps its own gap). Measure with a per-frame overlap counter in Play (oriented boxes, a few minutes, many racers forced): City Legends went from 68 racer overlaps in 200 s to about 10-14, with average racer speed up from 56 to 90 mph because the jams went away.
- **Trap (two NPCs that each give way):** every "yield" rule between two equal NPCs needs a tie-break, or both wait for good. "The car ahead" between two cars side by side at a merge must be measured along their MEAN heading (exactly one of them is then ahead). Three deadlocks came from this in one test: both saw the other ahead, both saw the other beside them, and a "slow to 0.9x speed while waiting to merge" rule that reached 0 and never rose again (give it a creep floor).
- **Trap (the hold counter lies):** a frozen traffic jam can look like the new guard holding cars. Count how many cars moved in 4 s and read each stuck car's reason (attribute) before changing code: the guard had 0 holds on the head car; the real cause was the merge wait at speed 0.
- **Rule (badges on light copies):** a traffic copy built outside the game's car-skin code misses its runtime badge covers. Bake the same covers in when the copy is made (read the client's badge table in Studio Edit with `require(module:Clone())`), a fifth bigger than measured (the LC300's boot emblem peeked round). Name covers that sit on paint `MarkPatch_Paint`, so the customs repaint and the traffic livery both treat them as paint.
- **Trap (badges as separate parts):** many Roblox-built cars carry the boot emblem, model name and trim badge as ONE small separate mesh (the Camry: emblem + CAMRY + XSE) or the grille emblem as its own part ("i was lazy to put 3d logo ok" on the LC200). Hide-test the small parts near each end first: deleting one part beats three patches. Name plates showing the model name ("SWIFT") count as lettering too.
- **Trap (MCP Play stuck):** after a `start_stop_play` timeout, every later call answered "Start play hasn't finished yet" for 10+ minutes while Studio was in Edit and responding. Release the shared lock and the test store first, and plan the long test early. Way round it: `game:GetService("StudioTestService"):ExecutePlayModeAsync({})` inside a `task.spawn` from `execute_luau` (Edit) starts Play; the MCP's Client and Server targets then work and `start_stop_play false` stops it.

## 2026-11-19 City Legends: camera spots need a check in code (loading scenes inside buildings)
- **What felt bad (owner):** "in loading screen, the scenes are inside of the buildings".
- **Cause:** the camera spots were written by hand on 17 Nov, before the 1:1 Myanmar Centre / Sedona meshes went in. The landmark and kit meshes are `CanQuery = false`, so no ray ever noticed the camera inside them.
- **Fix:** `src/shared/MenuShots.lua`. The server checks every shot at start on the whole map (ray + hand box test of the non-query meshes + sphere + "nothing above") and publishes only the good shots. There is a high fallback, and a shot is only cut to once its spot has streamed.
- **Rule (camera spots):** never hard-code a camera spot without a check in code that runs when the game starts. A map change must drop a bad shot with a warning, not show the inside of a wall.
- **Trap (rays miss visual meshes):** a raycast or overlap test misses every part with `CanQuery = false`. To check "is the camera clear", also test those parts' boxes by hand (a 256-stud grid of them is fast enough at server start: 0.2 s for 144k parts).
- **Trap (streaming):** `Player:RequestStreamAroundAsync` (client or server) only streams a `StreamingMinRadius` bubble (64 studs here), and Opportunistic streaming drops it again. A shot far from the spawn shows a lone landmark on bare ground. Lead with shots by the spawn, and only cut to a far one when enough parts round it have streamed.

## 2026-11-26 City Legends: a home interior from a walk-through clip got the rooms wrong (Myittar Nyunt flat)
- **What felt bad (owner):** "the layout is wrong" — he drew the real plan over a top-down shot of the block: living room at the front door, the gaming room beside it, two rooms, dining, kitchen and bathroom behind a hall wall, a shrine table in a corner.
- **Cause:** the flat was laid out from a phone walk-through (IMG_0928). A clip shows rooms one after another, never how they connect or which wall is shared; I guessed a plan (entrance, corridor, long back room, bedroom) and built furniture into it.
- **Fix:** rebuilt the flat to the owner's sketch (`tools/yangon/MyittarNyuntBlock.luau`), kept the clips' furniture and materials, checked it with a top-down cutaway next to the sketch.
- **Rule (interiors someone knows):** when the owner (or anyone) knows the real place, get or confirm the room layout first: a quick top-down sketch over the building's roof in the game, rooms named, doors and walls marked. Use the clips for looks, sizes and furniture, not for the floor plan. Show the plan as a top-down cutaway before furnishing.
- **Trap (doors in small rooms):** a door leaf opened "out" into a room can close the only way to the next one (the bathroom door shut the kitchen off the dining room); walk every room in Play with MoveTo waypoints and count misses.

## 2026-11-26 City Legends: furniture placed by guess, blocky and cramped (Myittar Nyunt flat, round 2)
- **What felt bad (owner):** "the furniture looks like placeholder blocks"; he marked where the bed, PC desk, wardrobe, shelves, piano, couch, TV, fridge and folding screen really stand; "the rooms & furnitures are not that tight in real life, its spacious".
- **Cause:** furniture was placed from short clip glimpses and built as one or two boxes each; the outline (OSM + satellite) was trusted over the owner, who lives there, so the rooms came out at the outline's size.
- **Fix:** every piece rebuilt from its real parts (legs, frames, doors with seams, handles, cushions, spoked wheels), placed by the owner's mark-ups; the flat's plan stretched x1.3 (furniture keeps true size and moves as whole pieces); real glass windows that frost on a tap.
- **Rule (furniture in a place someone knows):** before furnishing, get the owner's room-by-room placement (a top-down shot per room, marked by colour) and confirm it back; when someone has been inside, their sense of size beats the map outline. Build each piece from its parts, never one block per piece.

## 2026-11-26 City Legends: owner hand-placed furniture in Studio, a rebuild would have wiped it (Myittar Nyunt flat, round 3)
- **What happened (owner):** "i fixed the living room & bath room furniture positioning" — he moved the pieces by hand in Studio. The builder script rebuilds the whole flat from code, so the next rebuild would have put every piece back where the script had it.
- **Fix:** his 109 parts were read back from Studio into a data module (`tools/yangon/MyittarNyuntOwnerEdits.luau`: name, size, local CFrame, colour, material). On every build, the builder now deletes its own pieces in those rooms and puts his back. After each rebuild, a check compares Studio against the data (109 of 109 matched to 0.01 studs). His tiny overlaps are left as he set them.
- **Rule:** when the owner hand-edits furniture in Studio, read the positions back into the builder before any rebuild. Before rebuilding, compare Studio against the saved copy; if anything changed since, read it again first. Never "fix" his placements without asking.
- **Also (feel):** every interactable gets its own open and close sound, timed to the motion: one at the start and a second as it settles, such as a latch, a knock or a clang. They play 3D on the moving part, short range, at calm volume. One shared script holds the sound-per-type table.

## 2026-11-27 City Legends: realistic street people scare kids (Roblox game = Roblox characters)
- **What felt bad (owner):** "make it just roblox character, like the tiktok video car game, not some realistic looking people because thats terrifying and kids gonna get scared because the game is in roblox and they expect roblox character".
- **Cause:** the walkers were pushed toward "real people" (low-poly human meshes, decal faces with thanaka) because the cars and city aim at realism. Half-real humans land in the uncanny valley; kids on Roblox expect the blocky avatar they play as.
- **Fix:** classic R6 Roblox avatars (block body, Roblox head and faces, Roblox's own catalog hairs), Yangon shown only through Roblox-style clothes (longyi checks, htamein, robe, school uniform) on two shared atlases; vault `City Legends/2026-11-27 People - Roblox characters.md`.
- **Rule:** NPC people in our Roblox games are Roblox characters (blocky avatar, Roblox faces, cute), never realistic humans, even when the world is realistic. Local flavour goes into the clothes and props, not the faces or bodies.
- **Also (cost):** a Humanoid's Shirt / Pants composite cost ~1.4 MB of character texture per NPC in Studio (58 MB for 40). For many NPCs, put the clothes on as Textures cropped from one shared atlas (StudsPerTile = the whole atlas, offset to the slot) and skip the Humanoid.

## 2026-11-27 City Legends: a real landmark built from old photos and at its real size ran onto the game's wider road (Myanmar Plaza corner)
- **What felt bad (owner):** "the myanmar plaza thing is on the road. also that thing is from the 2019 myanmar plaza. the new myanmar plaza is different".
- **Cause:** the corner sign was built from 2018-2019 photos (the newest close-ups found), and nobody checked current satellite. It was placed at true size round its true centre, and only clipped to a site outline that runs along the kerb. The game's roads and pavements are wider than real, so the wall end and the lawn ring sat on the pavement and carriageway.
- **Fix:** the current design was read from two 2026 satellite sources (Google Airbus/Maxar, Esri): a low semicircle with lawn sectors, an inner wall and a pool. It was rebuilt at 1:1 inside the site minus every road AND pavement collision box (1 stud margin), moved 2 m to stay whole. Old parts were kept in ServerStorage; vault `City Legends/2026-11-27 Myanmar Plaza front - current design, off the road.md`.
- **Rule:** before building a real landmark, (1) check the newest overhead image (Google / Esri satellite) against the photos: if the layout differs, the photos are old; (2) clip every piece to the lot minus the game's road and pavement boxes, never only the site outline; (3) if the real piece doesn't fit, move it the least distance that keeps it whole, and say so.

## 2026-11-27 City Legends: grass on a paved site and bent lane lines (Myanmar Plaza front, round 2)
- **What felt bad (owner):** "im pretty sure the big markings are straight irl in frotn of plaza", "there is no grass on myanmar plaza area".
- **Cause:** (1) parts of the lot had no paving mesh, so the terrain's default Grass showed through; the lawn sectors were also guessed from the satellite's green. (2) The paint script centred lane lines on the carriageway width, so where the road widened for a turn lane every line jogged sideways although the real road is straight.
- **Fix:** paved the whole lot (forecourt + hidden fill sheets + terrain Grass/Ground to Pavement), no lawns; `paint_straight.py` pins the lines to fixed offsets from the road's straight centreline on that stretch, called from `roads05_paint.py`.
- **Rule:** (1) after placing any landmark, look at its lot from the owner's usual view for terrain showing through, and convert the terrain under a paved site to Pavement; (2) never add lawns from a satellite's green alone (it is often trees or roofs); (3) lane lines follow the road's centreline at fixed offsets; a widening adds a lane at the edge, it never moves the existing lines.

### Floodlit landmarks are not Neon (City Legends, Dala Bridge, 27 Nov 2026)
- **What felt bad:** the owner said "why are the things neon in dala bridge? irl its not neon, the lighting is just really good and nice and bright irl". Whole pylons turned Neon at night and read as one flat glowing shape with bloom.
- **Cause:** using Neon (`LandmarkGlow`) to make a big structure look lit. Real SpotLights were tried next: Roblox drew them as spotty ovals up close and did not draw them at all from ~1.5 km.
- **Fix:** at night each face shows a lit concrete picture through a SurfaceGui with LightInfluence 0. That gives full brightness, keeps the grain, has no bloom and reads from far. Coloured LED washes are a second picture on the right faces. Real PointLights plus the glow sprite are used only for the lamps.
- **Rule:** never Neon a big lit surface. Use a LightInfluence-0 picture for floodlit landmarks, real lights for the lamps that light the road, and Neon only on small light sources (lamp heads, windows).

### Street lamps: hang the light low so the pools spread (City Legends, Yangon night, 27 Nov 2026)
- **What felt bad:** the owner said "the lighting angle is too low i think, and that makes it not spread out like the ones in real life" and "irl, night lights are white, not dim". Each lamp lit one small spot, and the road between lamps was dark.
- **Cause:** the SpotLight sat in the lamp head, 25-30 studs up. Roblox caps light range at 60, so a high light reaches only a small circle with a weak edge, whatever the angle. Main-road lamps were also on every second pole only.
- **Fix:** a white PointLight on an Attachment 10-14 studs under the head, brightness 3, range 60. It lights road, pavement, walls, cars and tree canopies, and the pools meet. A lamp goes on every pole (30-40 m apart, as in the clips), and every head gets a soft glow sprite (BillboardGui, LightInfluence 0). Low-end mode turns the real lights off and keeps the heads and glows. Vault `City Legends/2026-11-27 Night streetlights - realistic.md`.
- **Rule:** in Roblox, a street lamp's light goes on an Attachment well under the head, never inside a high head. Space the lamps so the 60-stud pools overlap, and give each head a glow sprite. Street lamps are white unless the owner says otherwise.

## 2026-11-27 City Legends: NPCs walked into bins and walked like mannequins (motion)
- **What felt bad (owner):** "the characters are walking into trash bins ... ANIMATION MUST LOOK LIKE AN ACTUAL HUMAN GOING AROUND, NOT JUST ROTATING CHARACTER", "the npc characters walking animation is unnatural too".
- **Cause:** walkers snapped their yaw to each path point and only had a rigid arm / leg swing; the furniture wasn't in the avoidance grid (kit tiles were tagged before they entered the Workspace, so the tag signal skipped them).
- **Fix:** a procedural gait from biomechanics (stride matched to speed, knees, ankles, pelvis bob / sway / turn, chest counter-turn, overlap), eased rate-limited steering that curves round things early with the head leading, keyed actions with anticipation / contact / follow-through; a periodic re-scan of tagged parts.
- **Rule:** NPC motion is judged in motion: film it (frame strips) before reporting. Never snap a rotation; turn heads first, then chest, then hips. Match stride to speed so feet don't slide. Anything spawned into the world after start must be picked up by a re-scan, not only by a tag-added signal.


## 2026-11-27 City Legends: car paint still not glossy after the 0.08 roughness change
- **What felt bad (owner):** "im sure the car paint need to be more glossy and same for traffic cars too."
- **Cause:** we only lowered roughness (0.2 to 0.08) on a metalness-0 MaterialVariant. In Roblox only the sky is reflected, and a dielectric clear coat only shines at grazing edges, so panels facing the camera still look like plastic. Traffic paint was plain SmoothPlastic + Reflectance 0.08.
- **Fix:** `CL_PaintGloss` roughness 0.03 + metalness 0.7. Traffic paint uses the same variant, set once per template. Vault `City Legends/2026-11-27 Glossy car paint.md`.
- **Rule:** for glossy car paint in Roblox, lower roughness is not enough. Add metalness (0.5-0.7) so the sky reflection and the sun highlight cover the panel. Compare in Play with the game's own lighting, at noon and at night, in one frame (swap the variant on one car). Edit-mode lighting hides the difference.

## 2026-11-28 City Legends: street lamps looked fake, loaded late, left Kabar Aye dark, small roads too white
- **What felt bad (owner):** "streetlights dont look like real life ones too"; "when u go fast, the streetlights & its lighting take time to load"; "on kabaraye road, the streetlamps are so far away from each other and it becomes dark on some spots"; "in the small roads u should make the streetlight dimmed yellow".
- **Cause:** the lamps were coded boxes (a straight stick arm and a Neon slab that glowed even by day); every loader worked round the camera's present spot and built 2 chunks a second; Kabar Aye / Pyay were left to median lamps (`NO_LAMPS`) but most of their length has no median wide enough, so 3 km had no lamp at all; one white rule for every street.
- **Fix:** real kit meshes from an exploded-view sheet copied from the clip photos (tapered octagonal pole on a plinth, swan-neck arm, slim head with only a small flat lens that glows, at night only); loaders build and light round where the camera will be in 2.5 s, nearest-ahead first, more per beat at speed, shadows only on the 8 nearest lamps ahead; a lamp at any pole spot of a `NO_LAMPS` road with no lamp within 50 studs; side-street lamps dim warm yellow. Vault `City Legends/2026-11-27 Streetlight models.md`.
- **Rule:** street furniture is modelled from a reference sheet of the real thing, never as boxes. A glow part is Neon at night only. Anything that streams in near the camera uses a look-ahead point (camera + velocity x 2-3 s), tested with a top-speed night drive. "Leave it to another system" rules (lamps from the median) need a gap check along the whole road: scan it and list the gaps.

## 2026-11-29 City Legends: the new Novotel was boxes with flat colours ("they dont look good")
- **What felt bad (owner):** "they dont look good, make them look a million times better with textures and stuffs and for some stuffs u can insert the stufffs from toolbox but only some."
- **Cause:** the layout came from real photos but the look did not. Every wall was a plain Part with dark strips for windows, every chair, desk, lounger, umbrella and hoop was a few coded boxes, the car park and forecourt were empty. I checked position and numbers, then showed it. The 26 Nov ("blocky furniture") and 28 Nov ("never as boxes") rules already said this; I applied them to street furniture only, not to a whole building.
- **Fix:** facade tiles drawn from the photos and tiled in whole bays (`tools/yangon/city/novotel_textures.py`: tower windows, stone panels, glass wall, podium shopfronts, mesh fence); 13 generated mesh props kept in `ServerStorage.NovotelKit` (tub chairs, sofa, desk pod, marble table, chandelier, palm, lounger, parasol, cabana, side table, stool, hoop); the map's own traffic cars parked in the car park and on the forecourt; the map's toddy palms, fan palms and shrubs; 4 more generated ground materials; lobby lights turned down by eye. Vault `City Legends/2026-11-28 Novotel Yangon Max - real layout.md`.
- **Rule:** a landmark is not done when its layout is right. Before showing: (1) no wall is a flat colour: it carries a tile with real windows or panels, in whole bays; (2) no prop is boxes: generated mesh, the map's kits, or a few Toolbox pieces, judged on a staging pad first; (3) every space has life: cars where cars stand, plants where plants stand; (4) a real / before / after sheet per space. Parts are for slabs, lines and signs only. The "never as boxes" rule covers buildings and interiors, not just street furniture.
- **Traps found:** generated meshes come with a turned pivot: place them by their bounding box, and note each one's front (`FRONT` table). A MeshPart's Color does not tint its texture: add a SurfaceAppearance (ColorMap = the TextureID) and tint that. Smooth dark parts indoors mirror the blue sky: use a wood or fabric material. Light levels cannot be carried over between builds: set them by eye after every change (3.6 burnt the lobby white; 0.55 is right). Some traffic templates are stored at 1 stud = 1 m: scale by 3.75. Columns go on bay lines, never inside a bay.

## 2026-11-29 City Legends: the Novotel entrance looked good but not like the real one
- **What felt bad (owner):** "it looks good but it doesnt look like the actual real life Novotel Yangon Max"; then, with a photo: "use a reference of this photos but also find more photos to make it as close as possible to the real life novotel yangon max. Main point is make every venues look like real life 1:1".
- **Cause:** I had the hotel's own photos but built the entrance from a general idea of a hotel front (a round white canopy on four columns, a flat glass wall behind). The real entrance is a glass box of the upper floors coming forward over the drop-off, on two tall sculpted bronze columns, with lit vertical fins, three fountain basins and a flag row. I compared colours and props, never the SHAPE of the thing against the photo.
- **Fix:** entrance rebuilt from the owner's photo and the hotel's day photo (`tools/yangon/Novotel.luau`: `EntranceBox`, bronze column mesh, dark granite court, three basins with jets, 10 flags, toddy palms by the road, the small lit NOVOTEL by the doors); a night look that only shows at night (lit-rooms picture on the glass, gold wash on the fins, lit mullions and jets).
- **Rule:** every venue is built 1:1 from photos of that exact place. Before building any part, write down from the photo: its outline shape, what holds it up, how many of each thing, and how tall it is against the thing next to it. After building, take the picture from the photo's own angle and check those same points one by one. "Looks good" is not the test; "is this the same building" is. If I have no photo of a part, I say so and do not invent it.
- **Traps found:** a Neon pane for lit windows reads as flat orange paint: use a SurfaceGui picture of lit rooms with LightInfluence 0, tagged `LampHalo` (WorldFx enables those at night); day-visible glow parts are tagged `LampGlow` (SmoothPlastic by day, Neon at night) and their lights `DayOff`. In Edit, switch them on by hand for a night picture and off again before saving. A kit tree's far stand-in (`Green.Far.Cell_*`) can sit in front of a landmark's best view: move it to storage and add a small KeepOut for the near tree.

## 2026-11-29 City Legends: the Novotel gate and the other entrances (second correction the same day)
- **What felt bad (owner):** "Make the novotel entrance gate better and next continue and do the same for sedona and melia", "and also the central".
- **Cause:** my first redo used one photo (the owner's) and stopped at the building. The road side (gate, totems, boom, flags, hedge, palms) and the smaller pieces (second door, ceiling, column shape) were still my guess, and the other venues' entrances had never been compared with a photo at all.
- **Fix:** for each venue a photo hunt for the entrance and gate first (dated where possible, each file listed with its date in SOURCE.txt), a written list of what the photos show (shape, what holds it up, counts, colours), then the build, then a picture from the photo's angle. Novotel gate and entrance, Sedona pavilion and fountain, Melia overhang, The Central canopy. Vault `City Legends/2026-11-29 Venue entrances redone from photos.md`.
- **Rule:** an entrance is three things: the road gate, the forecourt, and the doors. Each needs its own photo before it is built; one photo of the building is not enough. Say in the report which of the three has no dated photo.

## 2026-11-30 City Legends: the bank inside the UFC looked plain
- **What felt bad (owner):** "DO EVERYTHING EXACTLY LIKE REAL LIFE ALSO THE ENVIROMENTS", "at least make them look good. Make it look identical to real life", "insert basic items from tool box to make it looks better", "for example benches", "not just for the banks".
- **Cause:** my first pass put the robbery hall across the whole UFC front with coded rectangles (a long wooden counter, numbered windows, plain blue seats) from a general idea of a bank. The photos (researched in parallel) show CB Bank in the east wing behind its own glass front: a cream stone floor, downlights, a curved bulkhead with a warm cove and a blue LED strip, low curved white desks with glass dividers and orange chairs, TV screens, a lift, and an ATM lobby with 6 blue ATMs. The street side was a sunken lawn 2.5 studs under the pavement.
- **Fix:** the hall moved to the east wing and was rebuilt from those photos (`Bank.buildInside`), with Creator Store furniture (waiting seats, ATMs, desks, queue ropes, plants in `ServerStorage.VenueKit`). A glass shop front with the CURRENCY EXCHANGE / ATM LOBBY band, a paved forecourt level with the pavement, steps and planter boxes. Benches, bins and planters along the street fronts of the malls (`tools/yangon/VenueDress.luau`).
- **Rule:** finish the photo research BEFORE building a venue's inside or street side, never in parallel. Then build the street side too (forecourt level with the pavement, steps, planters), not only the building. Use cleaned Toolbox furniture for ordinary objects (benches, bins, plants, desks, ATMs) instead of coded boxes.
- **Trap:** every free Toolbox model inserted that day, even ones that say "No scripts", carried a hidden `Script` "Runtime" plus a `LocalScript` "ScreenBuilder" and a fake pop-up `ScreenGui`. Keep only parts, meshes, decals, welds and lights.


## 2026-11-30 GYM ARC: the Gem Mine's rock was "a layer of texture slapped on"
- **What felt bad (owner):** "it look like u just slap on a layer of texture on it, it looks so bad" (he was watching Studio live). Before that: "this part of the gem mine feels plain and boring and the player will feel too grindy".
- **Cause:** my first step in the room was a tiling map of purple triangles on the cave's Terrain (floor, walls and ceiling, one hue, one facet size). It was saved and visible before a single prop stood in the room, so what he saw was the same empty box with a pattern on it. A faked-facet map on a flat plane reads as wallpaper, and one saturated hue everywhere reads as a skin.
- **Fix:** neutral grey stone maps with faint, large facets (1.3x lightest to darkest at most), and the rock's form from real meshes: ribs, buttresses, outcrops, hanging masses, a pillar, domes cut into the ceiling, tunnel mouths. Purple and cyan only from crystals, warm only from lanterns.
- **Rule:** a boring room is fixed with things IN it (landmark, forms that break the box, light pools, motion, paths), never with a new surface. Build the landmark and the forms first and the surface last. A texture may support modelled form but must never be the thing you notice. In a shared Studio the owner watches live: do not leave a half-step visible; stage risky look changes so each visible state is better than the last.


## 2026-11-30 GYM ARC: the Gem Mine's lighting was cozy, and cozy makes players sleepy
- **What felt bad (owner):** "the lighting in the gem mine has to not be cozy or chill because thats what makes players feel sleepy or bored".
- **Cause:** I followed two reviewers toward a moody cave: a darker room fill, warm amber lantern pools, slow flicker, dim non-glowing machine pads. That is a lounge or a campfire. The reviewers scored it up (8.6 and 7.4) while it moved away from what a grind room needs.
- **Fix:** a "crystal-powered sports arena": bright neutral-white key light on the machines and the players, ice-white lanterns, saturated cyan / magenta / violet from the crystals, glowing pads, the geode as the strongest colour, +0.16 exposure, more contrast and saturation, and a light wave that runs down the room every 2.4 s.
- **Rule:** a room where players grind must feel AWAKE: bright, crisp, cool-white on the action, saturated accent colour, light that moves. Never warm-dim, never amber pools, never slow candle flicker in a training area. "Atmospheric" and "cozy" are for a lobby or a story beat, and a reviewer's taste for mood does not outrank what keeps kids lifting. Ask of every lighting pass: does this make me want to move?
## 2026-12-03 GYM ARC: tutorial looped, lines repeated, cards overlapped, marks too small
- **What felt bad (owner):** "ARM FULL, GO TRAIN BACK and i train back 1 time and it instantly says BACK FULL GO TRAIN ARM and it keep looping"; "dialogues like tutorial are intersecting with each other ... introducing a thing 2 times"; "the top right menu and leaderboards are overlapping"; "it keep saying beach gym ... when i already at beach gym"; "the ui in the middle is annoying"; "- and + and x are so small, almost invisible".
- **Cause:** the fill step always picked the furthest-behind group, so two close groups swapped after one rep; two guides (tutorial line, Coach Dex box, GO TRAIN, result card) each said the same thing; the band line hid behind other boxes and came back as a new message each time; scene scripts "restored" a stale READY card; the Beach Gym check looked for beach machine ids that don't exist (copies use starter ids); the middle height bar stayed up all the time; icons were 47% of their buttons.
- **Fix:** sticky target group until it's full; one voice per moment (coach lines that repeat the picker / button / win card removed, the same band line max once a minute, rank / Plus / title popups and hints wait out the tutorial and story scenes); READY card only on through showReady; Beach counts as visited after the tutorial; the right column folds while the leaderboard is open; the height bar peeks 5 s on news only; icons 75% / 66% of their button.
- **Rule:** an auto-guide that picks "the furthest behind" must stick to its pick until done (hysteresis). Each moment has ONE voice: before adding a line, list every other system that already says it. Anything a scene hides and restores must check it's still valid. Log every message a new player sees (time, screen, text) and read it for repeats before reporting. Icon marks fill at least 2/3 of their button.

## 2026-12-03 GYM ARC: every leaderboard broke when a script was reused for a new feature
- **What felt bad (owner):** "every leaderboard is broken" (all 32 wall boards empty; most names "Lifter 400646473").
- **Cause:** on 30 Nov the new TOP player list was written INTO `LeaderboardClient`, the script that drew the wall boards; nothing read the published scores any more. Names: a failed name lookup was cached as "Lifter <id>" for good.
- **Fix:** a new `WorldBoardsClient` draws the boards; names come from one `UserService:GetUserInfosByUserIdsAsync` batch and failures are retried.
- **Rule:** before rewriting or renaming a script, grep what it produced/consumed (its data, its remotes, its instances) and keep that job alive somewhere. Never cache a failed lookup as a value. A whitelist (like `RightColumn.Allowed`) silently drops new cards: add the new name when you add a card.

## 2026-12-04 GYM ARC: a "glow" made of outlines, AI-looking flat icons, bubbly pills
- **What felt bad (owner):** on PLAY: "glow is better than just a transparent outline around the button", then after I stacked 7 fading strokes: "now theres multiple layers of transparent outlines. what i meant is the glow in roblox ui's". The ITEMS / STATS / MENU icons "look ai generated". The round top-bar pills ("bubbly circle background") look AI-made; the weight panel's squarer glass card doesn't.
- **Cause:** UIStroke can only draw hard lines: a ring is an outline, and a stack of rings is a stack of outlines, never a glow. The 3 Dec icons were ChatGPT flat-vector art with a thick ink line and bright flat colours (the generic "AI sticker" look), while the icons the owner likes (SHOP bag, TRAINERS whistle) are soft matte 3D clay toys. The pills were full-round (corner 999) with a bright glass rim.
- **Fix:** one blurred glow IMAGE (a 9-slice: white gaussian falloff outside a rounded-rect hole, tinted, slow breathing; `GYM ARC/Art/UIKit/glow_4dec/make_glow.py`, asset 81131895241307) on hero buttons. Icons are being redrawn in the SHOP / TRAINERS clay style (Gemini first). Pills and chips are 10 px-corner plates with the panel sheen (Theme.Surfaces + TopBar IconCorners).
- **Rule:** a glow in Roblox UI is always a soft image (blurred texture, ImageColor3 tint), never strokes. Match new icons to the icons the owner has ACCEPTED (ask: which existing icon does he like?), not to the newest set. Round full-pill shapes read as bubbly/AI; GYM ARC plates are small-cornered (8-12 px).

## 2026-12-04 GYM ARC (later): glow too strong, pills must match Roblox's own, icons too outlined and not gym, too much over the head
- **What felt bad (owner):** "this glows too much now or its the color of the glow"; the top-bar pills "should have same corners with the roblox menu ones"; "the outline of the new icons are so much and it dont look like gym game icons"; "remove titles because theres too much on ur head ... make another concept for overhead texts".
- **Cause:** the glow was bright top-red at 10-35% transparency; I squared the pills from one comment ("bubbly") without looking at the Roblox menu pill sitting right next to them; the icon halo was copied thick, and backpack / clipboard / coloured tiles are generic app icons; five overhead tags (crew, PEAK + stars + title, ALTER, rank, name) had piled up one feature at a time.
- **Fix:** glow 58-72% transparent in the deeper body red; pills fully round like Roblox's; icons re-cut with a ~3 px outline and ITEMS / STATS / MENU redrawn as a gym duffel bag, a flexed bicep with a tape, a gym locker; one two-line nameplate (name + stars, then rank · alter · crew), titles off the head.
- **Rule:** a glow should be barely noticed: start at ~65% transparent in the darker shade. Anything next to Roblox's own top bar copies Roblox's shape. Every icon in a themed game shows a thing from that world (a gym: bag, locker, plates, chalk, bicep), not a generic app symbol. Overhead: at most two lines; a new feature adds a word to line 2, never a new tag.

## 2026-12-04 GYM ARC (night): icons "too realistic", then "no lighting"; drawer buttons swapping and sticking out
- **What felt bad (owner):** v2 icons (duffel bag, real bicep, metal locker) "look too realistic and not like a roblox game's"; then the key: "the tds icons actually look good and not like an imagined icon in 3d with no lighting". "the invite button sometimes turns into another one, like admin, and more"; "the invite button sticks out of the frame".
- **Cause:** Gemini clay renders are evenly lit (no light direction, no shadow side), so they read as floating stock 3D, and the realistic redraw moved further from Roblox. TDS icons read as in-game Roblox models under one strong light: lit side, dark side, rim, contact shadows, blocky R6 shapes, thin dark outline. The drawer: INVITE / FREE / PLUS took turns in one slot every 10 s, and RollChipClient switched order 6 (ROLL / CODES / ADMIN) to rotating too. INVITE (and CODES, FREE, PLUS, ADMIN) had `Theme.SetChrome`, whose outer ring is wider than the drawer.
- **Fix:** v3 icons briefed with explicit lighting (top-left key, shadow side, rim, contact shadows, "rendered like an in-game Roblox model, like TDS's menu") and blocky Roblox content; drawer rows never rotate (`SideMenu.AddFooter` rotate = false) and use the plain kit button.
- **Rule:** an icon prompt always names the light (direction, shadow side, rim) and the world's shapes (Roblox blocky), and is judged next to the reference game's real icons. A menu row never changes into a different button by itself. Anything inside a frame is checked for rings / strokes that reach past the frame.

## 2026-12-04 GYM ARC (night): one HUD row restyled on its own, four times
- **What felt bad (owner):** the item bar went per-item colours -> "it still dont" -> black-blue -> "more transparent" -> "white is better" -> the boost row "look outdated because it dont match the new style" -> "u think these look same?" (white item bar beside the dark NEXT GOAL card).
- **Cause:** I restyled one row each time instead of asking what every other HUD piece already wears; each new colour made it the odd one out.
- **Fix:** the item bar and the boost row now use the exact piece the NEXT GOAL card uses (`Theme.SetPiece(gui, "hud_box")`).
- **Rule:** a HUD piece never gets its own look. Build it from the same Theme piece as the existing cards, then check it in ONE screenshot beside the NEXT GOAL card, top bar and side menu before reporting. If the owner wants a new colour, change the shared piece so everything moves together.

## 2026-12-04 GYM ARC (late): "the old one" meant a different state than I guessed, twice
- **What felt bad (owner):** "i like the old one more" -> I removed the glass rim; "yes like the old one, the one that wasnt black" -> I made white glass; "its not the same like the one before" -> I rebuilt the white item bar; then he sent a screenshot: "i meant this one by earlier" = the original glass card with its rim.
- **Cause:** I guessed which earlier look "the old one" meant instead of pinning it to a screenshot; each guess was a full restyle.
- **Rule:** when the owner refers to an earlier look ("the old one", "like before"), show him the 2-3 candidate screenshots from this session (they are saved by screen_capture) and match the one he means, or restore the exact recipe from Decisions.md. Never rebuild from memory. Keep every tried recipe in Decisions.md so any state can be restored exactly.

## 2026-12-04 GYM ARC: "alter skin" was still on screen
- **What felt bad (owner):** "why is there still alter skin? its suppose to be SKIN not alter skin".
- **Cause:** a rename done in some screens only; old words stayed in the coin-spending summary, the profile ("ALTER SKINS"), the Pump Shop tint line and a toast ("Inventory > Alters"). I also wrote "alter" into new Advent names.
- **Fix:** every player-facing string says SKIN(S); internal ids unchanged.
- **Rule:** when the owner renames a thing, search ALL string literals (and strings built with ..) for the old word in every script, change every player-facing one in the same pass, and never reuse the old word in new text. Keep a short glossary of the game's official words in Decisions.md.

### Lesson (owner, 4 Dec 2026, GYM ARC): shiny metal reflections make a game look premium
- **What the owner said:** "the metal-looking reflection makes the game look premium okay? its like those rtx shaders".
- **What we had:** GYM ARC's bars, frames and racks were Roblox `Metal` with `Reflectance` 0 and `Lighting.EnvironmentSpecularScale` 0.35. Metal read as flat grey plastic. Raising only the specular scale barely changed the indoor look (tested 4 Dec).
- **Rule for every game:**
  - Metal you hold or look at closely (bars, sleeves, collars, chrome frames, rails, gold trims) gets a polished PBR look: a MaterialVariant with metalness 1, low roughness (about 0.1-0.25) and a soft normal map, like GYM ARC's `GymArc_PolishedGold`. Painted steel stays matte, so the chrome stands out.
  - Set `EnvironmentSpecularScale` near 1 so metal picks up the sky / room.
  - Check it with a before/after screenshot from the player's camera.
  - Watch phone FPS: MaterialVariants are cheap; Reflectance on thousands of parts and extra lights are not.

## 2026-12-05 GYM ARC: plates "very ugly" again (third time), fixed by copying real proportions
- **What felt bad:** owner: "our plate rn look very ugly". 13 plates a side, each 0.075 studs thick on a 2.5-stud face, 12-sided for FPS: a roll of coins with faceted edges. The rack also said "45 x4" while the bar showed bronze discs.
- **Cause:** earlier passes fixed the paint (textures, stripes, faces) and kept the shape; the FPS budget was spent on plate COUNT instead of plate QUALITY.
- **Fix:** play the top rival first (Power Lifters: 2-4 thick bumpers, real colours, stamped number, steel hub). v6 = the smooth mesh for every plate, 2.4x thicker, max 8 a side, real bumper colours, a chrome hub; full detail only within 32 studs to pay for it.
- **Rule for every game:** gym props (plates, dumbbells, bars) copy REAL proportions first (thickness / diameter, count on the bar), then colour, then paint. Spend the triangle budget on fewer, smoother pieces near the camera, not many low-poly ones. What the player loads in the UI must be what they see on the bar.

## 2026-12-05 GYM ARC: plates named after metals ("BRONZE 100") instead of their weight
- **What felt bad:** owner: "make it weight based names and not like silver bronze or anything. play untitled gym game".
- **Cause:** the plate tiers were designed like loot rarities (Bronze ... Diamond); in a gym game a plate IS its weight.
- **Fix:** names = the weight (100 LB ... 200 LB, like UGG's 50kg / 100kg / 1t shop); colour still tells the tiers apart.
- **Rule for every game:** name real-world objects by what they are in real life (a plate by its weight, a car by its model), never by a rarity word. Rarity can be the colour, not the name. Never let two different items share one name.

### GYM ARC, 5 Dec: the plate rack swapped the player's plates; the pass button was hidden
- **What felt bad (owner):** "they can just freely put on plates ... when i decrease from 3 45 lbs to 2, it become 1 120 lb and 1 45 lb"; "where is the auto train button that shows that it exists to show people that the gamepass exists?"
- **Cause:** the rack stored only a weight and re-split it into "best" plates on every refresh, so the player's own choice was overwritten. The locked pass button was hidden by a "calm offers" rule until Growth Spurt 3, so most players never saw the pass.
- **Fix:** the rack keeps the exact plates tapped (in order), REMOVE takes the last one, the bar draws that list, and the card shows its real total. The locked pass button shows from the start (not in the tutorial).
- **Rule:** when the player builds something by hand (plates, a loadout, an outfit), store the player's own list, never a value recomputed from it. Test with "add 3, remove 1": the result must be the same 2. A locked pass button is an ad for the pass, so keep it visible outside the tutorial unless the owner says otherwise.

### GYM ARC, 5 Dec: phone HUD card pushed into the middle of the screen
- **What felt bad (owner):** "things are taking up the middle of the screen, ruining player experience" (the weight card, MAX OUT and AUTO REP beside REP on a phone).
- **Cause:** REP still kept room above the jump button, which we had already hidden on machines, so the right column was too short and the layout fell back to "beside REP", toward the middle.
- **Rule:** the middle of a phone screen belongs to the game. When a HUD column runs short, reclaim room on the edge first (hidden buttons' spots, smaller gaps) before letting anything move inward. When you hide a Roblox control, re-check every layout that measured around it.

## 2026-12-05 GYM ARC: plates "ai sloppy", overlapping; tutorial pointing into a closed MENU
- **What went wrong:**
  - Plate numbers used a generic font instead of the game's own display font.
  - A plate's hub and number face were not counted in its thickness, so it cut into the next plate.
  - A locked tap teleported the player away.
  - A bare "-" meant nothing to a kid.
  - A home-made "x1" chip looked like a placeholder.
  - A tip said "tap GENETICS" after that tile had moved into the MENU drawer.
  - The world plate trees still used the old plates.
- **Rule:**
  - Every number on game art uses the game's display font.
  - Space stacked parts by their widest piece.
  - A locked item explains itself where you are (toast) and never moves you.
  - Icon-only buttons get a word.
  - Badges come from the kit.
  - When a button moves into a drawer, every tutorial or tip that points at it must open or pin it first. Grep for the tile id.
  - When a model's look changes, re-dress every static copy in the world, re-stack it from its pegs and run an overlap check.

## 2026-12-05 GYM ARC: a new system switched off in the tutorial; stopping after a side question
- **Felt bad:** owner on the tutorial's Flat Bench: "where the new system at?" (still - / +). Then "why u stop? we are autopiloting".
- **Cause:** the new plate rack had `not tutorial` guards, so the first machine every new player sees still showed the old picker. And after fixing the side question I ended the turn while the big playtest was still open.
- **Rules:**
  - A replaced system is replaced EVERYWHERE, the tutorial first (it is what every player sees). Grep the new module for `tutorial` guards when shipping it.
  - A side question mid-task is answered inside the running work; the main task keeps going until done.

## 2026-12-05 GYM ARC: a top-player playtest found pile-ups and an invisible window
- **What went wrong:**
  - Each pop-in had its own "am I allowed?" check, and none of them counted an open window or Dex talking. So the starter card, the daily claim and the Runway invite stacked up, and the Agency card opened under Dex's line.
  - A prewarm restored a UIScale only when `Scale == 0.01`. A UIScale is a 32-bit float, so that never matched, and a window later opened as a dot behind the blur.
  - A per-muscle wall board kept an old score formula after EXP replaced levels (#1 showed "0 exp").
- **Rules:**
  - One shared "moment" check decides what may show. Add every big thing (a window, a talking coach, a cutscene) to it, not to each pop-in.
  - Never compare float properties with `==` to a decimal; use `<` or `>` with a margin.
  - When a stat's unit changes, grep every board and score formula that packs it.
  - A guide or tour box that talks inside windows must not be hidden by "window open" rules. Make the popups wait instead.

## 2026-12-05 GYM ARC: second top-player pass (owner: "u are basically replacing me")
- **What went wrong:** I ended the first pass with "not tested" items I could test myself. The second pass found the worst bugs of the night in exactly those items: STAR TRACK unreachable, a news window over a live arm-wrestling match, the top player's Hall card hidden behind a countdown card.
- **Rules:**
  - "Not tested" is not a report line for anything Studio can reach. Test it, then report.
  - The moment list must hold every full-screen thing that is NOT a Kit window (own ScreenGuis: alter question, ceremonies, story scenes, mini-games). Grep for the other scripts' private BUSY / COVERS lists and merge them into the shared one.
  - A gap between two windows (one closes, the next opens) is a hole every "wait for no window" check falls into: also wait a short settle time after any window change.
  - Mini-games with a follow camera: check them with the biggest body the game allows; hide the player's own overhead tag in them.
  - A UITextSizeConstraint counts screen pixels; a label's TextSize counts design pixels before UIScale. Multiply.
  - A tinted image only darkens: gold art x cyan = green. Recolour a white shape or a glyph instead.

## 2026-12-05 GYM ARC: founder shift 3, a test wrote into the owner's real save
- **What went wrong:** I played with `TestExisting` but without `FreshPlayer`. That loads the REAL save, so admin test commands (alter 0, Growth Spurts 3, EXP 60K) were saved into the owner's account. Restored from the DataStore version history (ListVersionsAsync / GetVersionAsync work from the Play server, not from Edit).
- **Rules:**
  - Before any admin command in Studio: check the console says "temporary data" for that session. No line = a real save: stop.
  - A restore only sticks when no session holds the save: run Play as FreshPlayer, then write the old version (a live session's exit save overwrites it).
  - `execute_luau` runs its own copy of client modules: reading module state (UIBus, PowerRing) from it shows defaults, not the game's state. Read instances and attributes instead.
  - Luau patterns have no `|`: `script_grep` with "a|b" silently finds nothing. One pattern per search.
  - Client-only models (story tables) are invisible to the server: a server-picked spot can land a body on top of them. Guard on the client.

## 2026-12-05 GYM ARC founder shift 4: the test tool moves the camera
- **Mistake:** judged lift views from camera values read with execute_luau in the Client. The tool switches the camera type and back ("The execute_luau changed camera type"), so the camera it reports and the next screenshot are not the player's view. A "faded=0, head on screen" result meant nothing.
- **Rule:** reach a view by real input (instance-path clicks, keys), screenshot it FIRST, then measure; trust geometry tests (box tests along the lens-to-head line) over a single reported camera.
- **Also:** a "follow behind the lifter" rule puts the follower straight behind you whenever the lift camera faces your front. Score a follower's spot in screen space (beside you on screen), not in the lifter's own frame.

## 6 Dec 2026, GYM ARC (owner asleep, founder polish): "why do i still have to say these things? i told u to become ME strictly"
- **What felt bad:** the owner had to point at the machine HUD's plate button (a plain white dot on a blue square) and the STOP button (a thin "×" glyph and a flat face) himself, during a shift whose whole job was "polish the entire game".
- **Cause:** my polish pass played the flow (what shows when, overlaps) but never looked at each control up close. Icons were checked only as "is there an icon", not "does it look drawn and finished".
- **Fix:** zoom into every button, icon and pill on every screen the player meets (the machine HUD first), at phone size, and compare with the best-looking screen of the same game.
- **Rule:** a polish pass = a close-up pass. For every control ask: is the icon a real drawn object (not a circle, a thin glyph or a letter)? Does the button use the kit's finished face (gradient, lip, outline, shine)? Would the owner call it a placeholder? If yes, it's a bug, fix it before reporting, without being told.

- **6 Dec 2026, GYM ARC plates (owner: "study about weight plates and bar first because u dont know what to do rn ... ALWAYS STUDY ABOUT IT BEFORE DOING IT").** I rendered new plate icons straight away and made round-edged, all-the-same-size discs that looked like car rims. Real plates (and UTG's) have flat faces, square edges, a thin steel hub, printed weights, and sizes that differ by weight. Rule: before modelling or drawing ANY real object, study the real thing (dimensions, parts, finish) and the best Roblox game that shows it, write the findings into the vault, then build to them.

## 2026-12-05 GYM ARC scheduled founder shift: two "hide" systems hid the trainer for good
- **What went wrong:** a new cutscene fade (StoryClient `clearShot`) saved each part's LocalTransparencyModifier as "its own value" and set it to 1. Another system was already hiding the same trainer during the scene and saved 1 as *its* own value. After the shot each put back the other's "hidden": the player's trainer stayed invisible at the Beach. Caught in the re-test by counting parts at LTM 1 (610, the trainer 58/58).
- **Rule:** any code that hides parts by LocalTransparencyModifier (or Enabled) skips parts that are already hidden, and on restore only puts back parts that still hold the value it set. After any new hide/fade, re-test by counting hidden parts once the moment is over.

## 2026-12-06 GYM ARC plates + HUD: owner corrections in one day
- **Weight label missing / rounded edges / not reflective (owner: "where is the weight label? ... they dont need rounded edges").** The print had GYM-ARC but no weight, and the mesh kept a chamfer + lip. **Rule:** a real object's must-read info (a plate's weight) is checked first in every close-up; copy the reference's layout (Rogue/Torque: brand round the top, stacked weight left and right of the hole).
- **Blurry textures (owner: "these look blurry. it has to look like a 4k quality texture").** The prints were drawn at 512 px. **Rule:** Roblox stores any texture at max 1024 px, so print/label maps are drawn at 4096 and shrunk to 1024 with Lanczos (supersampled = crisp edges and text). The old "textures <= 512" rule is for tiling surface maps only, never for maps that carry text or a logo.
- **"Animations" misread.** The owner meant exercise animations (idle on the machine, lift, rep, critical) + Blender VFX, not the avatar's walk/idle/run. **Rule:** for "animations" in a training game, ask what the player DOES (the exercise), and never override the avatar's own movement animations.
- **The plate menu moved and resized when the camera moved, and ran under the GROWTH SPURT card.** It measured its size from the REP button (whose UIScale grows on hover and pops on a tap) and its top from a HUD group that slides in. **Rule:** lay out a HUD piece only from still things (UIScale chain, a root that never moves, the other buttons' set Position/Size), never from AbsoluteSize/AbsolutePosition of something that animates, and only re-place when the inputs really change.
- **Free plate loading (owner: "IT IS SUPPOSED TO BE FREELY CUSTOMIZEABLE WEIGHTS").** Taking off a 180 LB plate re-split the bar into 45s. **Rule:** a loadout the player builds is the truth; never re-derive it from a total.
- **SurfaceAppearance maps don't refresh in Studio** after a property change: destroy and re-clone the SurfaceAppearance.
- **Every Blender build uses the roblox-3d-model-from-sheet skill, VFX included (owner: "KEEP IT STRICTLY, ALWAYS USE THAT SKILL FOR BLENDER").**
- **Bench idle looked like mini reps; legs lay on the bench (owner: "why is the bench idle doing mini reps and also the legs are on the bench. i think it should be on the ground like irl").** The idle loop dipped the bar for breathing and grip re-sets, and the lying pose left the legs along the pad. **Rule:** an idle on a machine never moves the weight (breathe in the chest, glance with the head); any lying lift plants the feet on the floor outside the pad, knees out, and a short avatar on a tall bench goes up on its toes (Real-world look match: check feet + hands against a photo of the real lift, not just the bar).
- **Trainer animations "still suck" (owner, 6 Dec) and "taking references from other game animations and real life animations would be alot good".** The trainers ran Roblox's 2017 stock walk / idle / emotes with frozen arm stances and sine-wave claps; nothing reacted to the lift; the Trainers screen showed a still picture. **Rule:** before animating any character, collect references first (the best game's version + real people doing it, frames with timings in a Research note), then build in layers: own-rate breath, weight shift through the legs, a personal fidget every few seconds, gestures with anticipation -> fast action -> overshoot -> settle, and a link to what the player is doing (the spotter sinks with your rep). Never ship stock emotes as a character's personality. Play test (same day) found 3 bugs the Edit run missed: a function used before its `local` require (nil only when that code path fires in game), a rest pose that sits at full depth for contract lifts, and two layers (spot, gesture) both writing the legs on alternate frames. **Rule:** a reaction layer must know who owns each joint; and Play-test every trigger (rep, record, set done), not only the idle.
- **Foot slide after an animation-pack swap (GYM ARC trainers, 6 Dec).** Walk / run speed scaled by a "pace" constant tuned for one clip slides the feet when the clip changes: the Bold pack covers half the stock clip's ground per cycle. **Rule:** whenever you change a locomotion clip, measure its stride in Edit (play it on a rig with `Animator:StepAnimations`, take the foot's range against the root; ground per cycle ≈ 2 × stride ÷ length) and set the pace from that. Judge the slide in Play against the player's own feet as the baseline.

## 2026-12-06 GYM ARC scheduled founder shift: "fixed" on a different path than the bug
- **Mistake:** the coach floated over the Pull-Up Bar in the fresh tutorial. I guessed the cause (a short floor ray), patched it, and checked it on a GS2 save that walked to the bar by its prompt. There he stood on the floor, so I logged it fixed and saved (v2713). In the next tutorial run he floated again. The real cause: his spot fell on the bar frame's post, and the floor ray hit the post's top.
- **Rule:** re-test a fix on the exact path where the bug was seen (same save type, same way of arriving), and measure the cause before patching (here: list the parts under his feet). A pass on another path proves nothing.
- **Also:** a "floor" from a ray can be equipment. Check it against the lifter's own floor before standing someone on it.

## 2026-12-06 GYM ARC: "these are overlapping" (storage plates inside posts and the floor)
- **What felt bad:** the owner's screenshot of the starter Flat Bench: the 45/25/10 storage plates cut through the upright, the spotter step and the floor. 241 of 380 static plates in the map clashed the same way, unseen since the plates went in.
- **Cause:** props were placed by numbers (plate centred on the post line, hub at a fixed 0.7) and never checked against what's around them. My first checks missed it too: I looked only at the plates loaded on bars, and the plates are CanQuery off, so `GetPartBoundsInBox` never reported a plate. My first restack also slid plates inside the frame (cheapest move), floating with no peg.
- **Rule:** after any prop or mesh swap, run a full overlap check with hand-made math for CanQuery-off parts (disc vs box, disc vs disc). A fix must leave each object supported (a peg through the hub or a surface under it), not just clear. Moves only go away from the machine, never into it. Look at the result from the owner's own camera before calling it done.
## 2026-12-06 GYM ARC: "make the exercise animations look realistic" + "some trainers pictures are not rendered"
- **Lift animation:**
  - **Felt bad:** lifts looked fake. The squat knees shot 62° forward with the hips over the heels, the feet sank, and deadlift and row bars hung 1.2-1.65 studs in front of the feet.
  - **Cause:** each pose blended joint angles from top to bottom, with nothing tying the bar or the feet to the world.
  - **Fix:** solve each lift from the bar path. The bar goes over the mid-foot (bench: a J to the lower chest), the feet are planted with IK, the hips balance the bar, and the hands follow it. Add a brace before the rep and the sticking point just out of the bottom.
  - **Rule:** every lift animation starts from a real-form study, with bar path, joint angles and tempo in numbers. Then measure ours on a rig (bar offset from the mid-foot, foot slide, the angles) before and after.
- **Trainer pictures:**
  - **Felt bad:** trainer tiles were blank.
  - **Cause:** I swapped the big tiles to a live 3D rig in a ViewportFrame, which breaks the owner's no-ViewportFrame rule.
  - **Fix:** the picture, kept alive with image motion (breath scale, bob, tilt).
  - **Rule:** never show a character through a ViewportFrame. Use pictures plus UI tweens, and the fallback is another picture, never a 3D rig.
- **Plates through the rack (GYM ARC, 7 Dec):**
  - **Felt bad:** at the bottom of a kid's squat the big outer plate cut into the rack's grey storage horn, on every squat rack in the game.
  - **Cause:** clearance was checked with the bar on the rack and with grown-up avatars; the rack horns are inside a mesh with CanQuery off, so overlap queries never saw them.
  - **Fix:** a ray scan of the whole rep path (smallest avatar, biggest plates, meshes switched to CanQuery for the scan) found 21 racks; the squat stance moved 0.35 forward and two floating storage pegs went back on their posts.
  - **Rule:** check any moving prop along its whole path with the smallest and biggest body and the biggest load. And a Studio test switch set in Edit leaks into every later Play, including another session's: set it on the Server during your own Play, or clear it the moment you stop.
- **Phone top bar (GYM ARC, 6 Dec):**
  - **Felt bad:** on the owner's phone every top-right button vanished (live v2743), then the XMAS button and the candy cane count were gone; the squat panel covered the stamina bar; a "<" tab sat there for nothing.
  - **Cause:** I tested the HUD only at desktop size. My "step aside" code counted every left top-bar child (even hidden and huge ones), so on a phone it hid all the tiles.
  - **Fix:** count only real, visible pills on screen; squeeze the tiles first (down to 68%), hide at most the leftmost one or two; the posing timer became a SHOW tile; the cane count lives on the XMAS tile; the stamina bar slides out from under the machine card.
  - **Rule:** every HUD change is played on iPhone 7 (666x374), Galaxy A06 and iPhone 13 before publishing, with `GYM ARC/Tools/hud_overlap_audit.lua` run on each. Never hide a seasonal button to make room: shrink first.

## 2026-12-07 GYM ARC: bench legs "too twisted like a 90 degree angle ... it should have some bend"
- **Felt bad:** on the bench the legs made a stiff right-angle box (thigh flat, shin straight down).
- **Cause:** I placed the feet at one fixed spot (leg length x 0.1 past the hips) without checking the bench height. Roblox legs are short for our benches (the hips sit at 0.9x leg length above the floor on the Pro bench), so the knee angle came out of the bench, not out of a real setup. The ankle stayed at 0, so a leaning shin would have tipped the foot.
- **Fix:** solve the feet from the hip height. Feet go a little behind the knees, the thighs slope down, the ankle undoes the shin lean and the knee spread, so the soles stay flat. On a low bench the feet walk forward. A short lifter who can't reach the floor hangs with a relaxed bend, on the toes.
- **Rule:** for any seated or lying pose, measure in Play on the smallest (4'0") and the biggest avatar: knee angle, thigh slope, foot behind or ahead of the knee, sole flat (toes and side tilt 0), lowest corner on the floor, slide 0. One avatar size proves nothing.

## 2026-12-06 GYM ARC: plates sinking into the deadlift platform (founder shift, found by Claude)
- **Felt bad:** with the biggest (forged) plate the deadlift's plates went 0.27 studs into the platform at rest and at the bottom of every pull; on the Powerlifting platforms even the plain 45s went 0.10 in.
- **Cause:** every floor bar's rest height was set once for a 2.3-stud plate, while plates now run to 3.06 studs. Earlier checks used the plates on screen, not the biggest a player can load.
- **Fix:** the bar's rest follows the biggest loaded plate (PlateClient `PlateLift` -> MachineClient barRest), only for bars that rest on the floor.
- **Rule:** any check of a thing that changes size (plates, stones, avatars) runs at the SMALLEST and the BIGGEST size, found by looping over the real config, never the one on screen.

## 2026-12-06 GYM ARC: "a gap at the bottom" on the owner's Studio screen (my leaked test switch)
- **Felt bad:** the owner saw the whole HUD squeezed into a box with a gap at the bottom.
- **Cause:** my founder shift set TestPhoneSize (844x390) + TestHallOfFame on Workspace in Edit; my Play was stopped by the main session before I could clear them, and they were saved into the place.
- **Fix:** the main session cleared both before publishing v2769.
- **Rule:** set Studio test switches only just before start_stop_play and clear every `Test*` attribute the moment Play stops (one loop over workspace:GetAttributes()), before ANY other step; if another session takes Studio first, tell it the exact names to clear.


## 2026-12-06 GYM ARC: plates flashed the old split, couldn't add plates, record lift too strong
- **Felt bad:** fast plate taps flashed a mix of 45/35/25/10/5 for a moment; past 130% the plate tap did nothing (only a Denied sound); the record lift let anyone claim huge weights.
- **Cause:** (1) the bar fell back to the weight's auto split whenever the local loadout and the server's weight step disagreed for a moment (every tap), and rebuilt 3 times a tap; (2) the "why" message went to a label the new strip layout hides; (3) MAX OUT capacity walked the ladder past its top and stacked every bonus with no cap.
- **Fix:** see [[GYM ARC/Decisions]] 6 Dec ~19:30.
- **Rule:** when a player's own choice and a server-confirmed value can disagree for a moment, draw the player's choice and key the redraw on it alone; never fall back to a computed default in between. A refused tap must say why in something the player can SEE (a toast), never in a label that may be hidden. Any "pick any number" challenge gets a hard cap tied to the player's real progress.

- **6 Dec 2026 (GYM ARC): a live test can land on an OLD server.** After a publish, old servers keep the old code until they empty. A worker "failed" TOO HEAVY and the record lift cap on live, but it was on v2779 (its buttons said "RECORD +25%"; v2780 says "MAX +25%"). Before judging a live test, check the version through a wording or UI that changed in the update, or look for a fresh server. Also: a Studio lock that is only written locally isn't a lock. Commit and push it before touching Studio, or a scheduled shift takes Studio.

## 6 Dec 2026: GYM ARC page video used outside music
- **What felt bad:** v2 of the game-page video used a CC0 Freesound rock track; owner: "get music from roblox catalog, dont make ur own music".
- **Cause:** Studio was locked by another session, so I didn't look for a way to get the game's own catalog tracks and grabbed an outside one.
- **Fix:** pulled the game's own "110 Percent E" (APM, Roblox 9046270168) from the Roblox Player cache, re-timed the cut to its 133 BPM.
- **Rule:** every game video uses the game's own Roblox-catalog music (Player cache: `%LOCALAPPDATA%/Roblox/rbx-storage`, strip the RBXH header). No outside or code-made music. SFX made in code are fine.

## 6 Dec 2026, GYM ARC: the Christmas event felt like a side-side quest
- **What felt bad (owner):** "the christmas event feels boring and feels like a SIDE-SIDE quest rather than a great event. WE NEED THE GREAT EVENT! remember, always study before doing it."
- **Cause:** we built pieces one at a time (an Advent calendar, a Gift Lift, decor, a code) without first studying how the top Roblox games run a seasonal event. The pieces never added up to one big moment that takes over the game.
- **Fix:** study the best Roblox Christmas/winter events first (structure, hype, rewards, pacing), write the study note, then redesign GYM ARC's as ONE great event.
- **Rule (every game):** an event takes over the whole game. It has a world change, its own currency or meter, a main goal with a big exclusive reward, a daily reason to come back, a server-wide moment and a countdown. Always study top games' events before designing one.

## 6 Dec 2026: GYM ARC page video colour "wrong, too plain and basic"
- **Cause:** v2 had no grade at all (v1's tiny contrast/saturation bump was dropped); the raw Roblox capture is orange-cast, flat and blown out.
- **Fix:** cool the white balance, S-curve with highlight roll-off, vibrance, vignette, sharpen; chosen from side-by-side tests; rendered in RGB (the yuv path crushed blacks and went neon).
- **Rule:** every game video gets a real grade that fixes the capture's cast first, then adds pop. Test looks side by side on key frames, judge at full size.

## 6 Dec 2026: GYM ARC page video "timing and pace wrong, looks like just lifting"
- **What felt bad:** 3-4 s shots, slow for Shorts; every shot was lifting, so the game read as "just lifting", with no growing and no achievements.
- **Cause:** I edited only the footage I had (one live session) instead of recording the game's payoff moments first.
- **Fix:** record the payoffs (Studio RecordingMode: Growth Spurt, Legendary roll, Gold alter, Strongman PR, Hall of Fame), hook on the growth transformation, 0.5-1.5 s cuts, grind speed-ramped.
- **Rule:** a game video shows core action → growth → achievements, hook = the biggest transformation, Shorts pace. Missing payoff footage = go record it, don't cut around it.

### 7 Dec 2026, GYM ARC: "stop opening ur own roblox studio"
- **What felt bad:** sessions (the main one too) opened their own Roblox Studio windows next to the owner's GYM ARC Studio.
- **Cause:** computer-use `open_application "Roblox Studio"` used to bring Studio to the front for screenshots; it can start a new instance (a stray window appeared and the studio id changed).
- **Fix:** rule in `GYM ARC/CLAUDE.md`, sent to every active worker; screenshots via MCP `screen_capture` only.
- **Rule:** never launch or open a Studio yourself. Use only the already-open game Studio via MCP (`list_roblox_studios`, pick by name); if it isn't there, stop and report.

### 7 Dec 2026, GYM ARC: progress bars had "another bar that is transparent white on top"
- **What felt bad:** the red "40 / 40" SANTA HAT bar in the Christmas window: a milky see-through white slab over the top of the fill.
- **Cause:** the kit's `Kit.Bar` laid a white frame at 60% transparency over the top 30% of every fill, on a fill gradient that already went 55% toward white. A "gloss" hack, never studied against real games.
- **Fix:** progress bar study (`GYM ARC/2026-12-07 GYM ARC - Progress bar study.md`), then `Kit.Bar` rebuilt once (dark inset track, two-tone fill in its own colour, pill ends with a min width, tween + one-shot shine on gain), hand-built bars routed through `Kit.PaintFill` / `Kit.PaintTrack`.
- **Rule:** progress bars: no see-through white top slab, ever. Highlights are in the fill's own hue (a lighter top band with a crisp edge) or a thin painted line inset from the ends. Study first (Owner eye + Reference study), and fix the kit component, never one bar.

### 7 Dec 2026, GYM ARC: "glad i tested on phone ... theres lots of bugs"
- **What felt bad:** on the owner's real phone (2000x920, a wide 2.17:1 landscape) the HUD collided: the XMAS tile's "79/40" spilled out with an empty bar pill under it, the BLIZZARD SOON chip was huge over the nameplate, HALL OF FAME text cut off, the BOOSTS tray floated over the character with tiles saying just "PASS", the item bar ran under SPRINTING and SKATE. The progress mirror window let the HUD, the Blizzard chip, the boosts and its own "Look" prompt show through, and its frames didn't sit round the bodies.
- **Cause:** every check was done at PC size or at 844x390 only, and only on the bare HUD. Nobody opened every window on a wide phone. The mirror was an old non-kit ScreenGui, so the kit's "window open" rules (HUD aside, prompts hidden) never ran for it.
- **Fix:** phone pass (worker phone-pass): HUD layout measured from the real obstacles (jump, SKATE, side menu), compact Blizzard strip on short screens, words that fit, the mirror rebuilt as a Kit.Modal. Checked at 896x414, 844x390 and PC.
- **Rule:** before calling any UI done: (1) check a WIDE phone (2.17:1, e.g. 896x414) as well as 844x390 and PC; (2) open EVERY window over the HUD, not only the bare HUD; (3) world ProximityPrompts hide while any window is open (use Kit.Modal, which does it), and no window is a hand-made ScreenGui.

### 7 Dec 2026, GYM ARC: "these new thumbnails look like no one would click on it"
- **What felt bad:** 3 new thumbnails set in our real in-game Christmas gym / dusk town (Gemini from in-game screenshots). The owner said nobody would click them; the 5 Dec "7'0"" (bright blue burst, tiny kid vs giant) is the best and looks like the popular games.
- **Cause:** I read "make it look like our game" as "use our map as the background". Real scene backgrounds are muddy and busy at phone size and read as a screenshot, not an edited thumbnail. I also changed the art direction instead of building on the proven winner, and uploaded before the owner saw them.
- **Fix:** new thumbnails remade as variants of the 7'0" template (ChatGPT, winner attached, change one thing); in-game backgrounds pulled.
- **Rule:** thumbnails = flat bright saturated colour + light rays + one glowing hero + a tiny-vs-giant story + one sticker number. New ones are variants of the current winner. Our game's look = our avatar and items, never our map as the background. Show new art next to the winner before uploading.

### 7 Dec 2026, GYM ARC: "why those buttons are not middle like the play button isnt"
- **What felt bad:** on the owner's 2000x920 Android phone the loading screen's PLAY sat left of centre, and the progress mirror's dark backdrop missed ~10% at the right and bottom. The owner suspected "lots of ui that are bugged on phone rn and different resolutions in pc".
- **Cause:** on a phone with a cutout, `Camera.ViewportSize` can be the SAFE area (there about 1920x880), while a ScreenGui with `ScreenInsets.None` covers the whole display. Anything sized in pixels from the camera came out ~4% small, pinned top-left: the middle moved left, and a backdrop built from it left a strip uncovered. Studio's emulator does not show this, because there camera and gui are the same size.
- **Fix:** the loading screen is sized from its own gui (`gui.AbsoluteSize`), with the notch padding measured per side (the larger one used on both sides, so the middle stays the middle). Full-screen backdrops are `UDim2.fromScale(1, 1)` inside a `ScreenInsets.None` gui (`Kit.Modal` already does this; the mirror is now a `Kit.Modal`). ButtonFeedback's "full-screen button" test uses the button's own gui.
- **Rule:** never size or place UI in pixels from `Camera.ViewportSize`. Use the gui's own `AbsoluteSize` (or scale), and measure safe areas per side. Keep the camera only for 3D work (world-to-screen, px per stud) and loose thresholds. Test every resolution: wide phone 2.17:1, iPhone notch, 896x414, 844x390, tablet 4:3, 1920x1080, 1366x768, a small window and ultrawide.
- **Done (v2951):** one helper `Layout.Screen()` (a hidden full-screen gui named TopbarScreenProbe) replaced every UI use of the camera size in 19 scripts; 3D uses kept. Gotcha: never force a probe gui back on when a hide-every-screen script turns it off (it ping-pongs every frame); exempt it by name instead and fall back to the camera while it is hidden.

### 7 Dec 2026, GYM ARC: "it still dont look tempting. starter pack is even worse now. u need to study about those details"
- **What felt bad:** the reworked Store PASSES tab still read as a wall of loud colour blocks (every card fully saturated, names printed over the art, small icons, a cut benefit line "Reps for you,...", a tilted orange "1ST BUY" sticker and a "MOST BOUGHT" tag over the art, a hero panel with a small icon and a plain text list). The new glass STARTER PACK card was worse than the old ornate one: a grey glass box, a tiny art cluster in the corner, a red STARTER word cut off, a mixed-case title "4 FREE trainer rolls", cryptic chips (+60K, x3, 2x 30m), "R$ 27" as raw text, one flat green bar.
- **Cause:** the calm glass style the owner liked for an INFO card (NEXT BOSS) was copied onto a SALES card. An info card wants calm; an offer needs a PRODUCT HERO (big art, lit from behind) and VISIBLE VALUE (contents as icons with big numbers and words). We also built from our own guesses instead of studying how top games draw offers, detail by detail.
- **Fix:** study first (`GYM ARC/2026-12-07 GYM ARC - Offer and store design study.md`), a paintover target per screen, then rebuild both screens to the target.
- **Rule:** an offer / store card is not an info card. It needs: (1) the product art as the biggest thing on the card (about half or more of it), with a themed light behind it; (2) the contents shown as icon + big number + word, never codes like "x3" or "2x 30m" alone; (3) the price on the kit's buy button with the Robux icon, never "R$ 27" text; (4) names never over the art; (5) one hero, the rest calm. Badges sit on the frame edge, never over the art.

### 7 Dec 2026, GYM ARC founder shift: a "free spot" check that can't see plates
- **What went wrong:** a new side spot for the follower trainer first landed inside Benny (an NPC), then with a Hack Squat bar sleeve through his chest. Caught in Play, before saving.
- **Cause:** `GetPartBoundsInBox` / raycasts only see parts with CanQuery on. Plates, sleeves and end caps have CanQuery off (on purpose, for camera rays), and NPC bodies are not CanCollide, so a "CanCollide parts in the box" test calls those spots free.
- **Rule:** any code that places a character or prop at a computed spot checks three things: walls (CanCollide query), bodies (any Humanoid model nearby), and CanQuery-off visuals (the machine / prop model's bounding box). Then look at the result from the player camera before calling it done.

## 7 Dec 2026, GYM ARC: North Star said "look only" (owner: "NOO, players wont buy if its look only")
- **What felt bad:** the 799 R$ limited's card, Config text and Creator Hub description all said "Look only: no stat boost". The old rule was "limiteds are prestige, never power". Nobody pays 799 for a look they can't explain.
- **Cause:** a kid-safety rule (no pay-to-win) was applied as "no value at all". It was never checked against what makes a kid press BUY.
- **Fix:**
  - North Star gives +100% EXP, 2X Coins and Starlight (+10% EXP for everyone near you). It ADDS, so late-game boards stay fair.
  - The card leads with those numbers, then "At most 500 will ever exist".
  - The Creator Hub description was rewritten too.
- **Rule:**
  - A paid item's text leads with what it DOES (numbers + its unique perk), then the scarcity line. Never "look only" or "cosmetic" on a paid card.
  - Keep power fair by how it stacks (additive), not by making it worthless.
  - When the text changes, change it everywhere it lives: Config, Store card, Creator Hub product description, toasts.

## 7 Dec 2026, GYM ARC: auras made of flat sticker discs (owner: "this looks so bad", "same with the snowflakes one too", "blood moon too, and every thing that look like those")
- **What felt bad:** the Candy Cane aura was a straight row of flat red-white peppermint discs floating behind the shoulders, all the same size, all facing the camera, overlapping. Blizzard (snowflakes) and Blood Moon (crescents) had the same problem. It read as candy decals, not an aura.
- **Cause:**
  - I judged the aura only from the frozen portrait render, never from the back or side at the player camera in Play.
  - The shared aura builder emits one kind of billboard from the box's top surface, so every set gives a flat band at shoulder height. A new texture can't fix a layout problem.
  - I matched the "art set" slot instead of studying what a good aura is.
- **Fix:** rebuild the shared aura builder as energy ON the body: wisps / ribbons spiralling up round the whole body, a soft body glow in the aura's colour, small sparkles at different depths. Optional small 3D objects orbit at varied heights. Each aura keeps its theme; paid ones are clearly richer.
- **Rule:**
  - An aura is judged moving, in Play, from the front, back and 3/4 at the player camera, next to an approved aura. Never from one still render.
  - No flat images in a row, no same-size camera-facing discs. Vary depth, size and height, and keep motion.
  - When a look is wrong, fix the shared builder for every aura, not only the one item.
- **Same day, the "SATURDAY DROP · SAT 12 DEC" pill (owner: "these look very bad"):** a flat dark pill with a hairline gold border and thin text is a placeholder. Chips use the kit's finished badge: lit top, inner rim, dark lip, bold white stroked text, the event colour, an icon, and a real countdown with a shine. Fix every chip built the same way in the same pass.

## 7 Dec 2026, GYM ARC: muscle skin textures (owner: "always ugly", then smooth = "even worse")
- **What felt bad:** first the painted skin maps (crack webs, flecks, drawn striations: Frost Titan's legs). Then a plain smooth blue body (seen while the maps were still loading): "smooth blue look even worse, no vascularity or anything or gradients or texture-materials".
- **Cause:** the painted maps were wallpaper. The pattern was the same size everywhere and ran across the muscles, with high-frequency noise. My first fix went to the other extreme (clean flat colour, no normal map), which is the "smooth" look the owner hates even more.
- **Fix:** a rich PBR recipe. Veins are smooth tapered tubes in the NORMAL map, laid along the limb (the body UVs run image-Y along the limb). A colour depth gradient goes from deep in the hollows to light on the highs, with a faint subsurface tint along the veins. Roughness splits wet gloss on the highs and veins from matte frost in the hollows. Frost Titan comes first, shown as old | smooth | rich before rolling out.
- **Rule:** never answer "this texture is ugly" with "no texture". Premium = relief + gradient + material that follow the body; cheap = drawn lines, noise, or flat paint. Also, never judge or report a skin frame before its maps have loaded (preload the maps).

## 2026-12-08 City Legends: car headlights looked bad (glow on the car)
- **What felt bad:** at night a lit headlight was the whole lamp cover drawn as one flat white Neon slab, 62% solid: like a sticker, with its jagged cut edge showing.
- **Cause:** the glow was put on the big surface (the cover) instead of reading as a small bright source with bloom. On many models the inner lamp part is nearly as big as the cover, so a clear cover alone still left a flat slab.
- **Fix:**
  - Cover nearly clear (0.9); the inner lamp a little soft (0.3 low beam, 0.15 high).
  - A soft bloom picture on a small plate just in front of each lamp, facing forward (SurfaceGui, LightInfluence 0). Taillights get the same in red: faint with the lights on, strong when braking.
  - Tried side by side at night in Edit (3 settings x 3 cars) before choosing.
- **Rule:** a light source reads real as "small bright core + soft bloom", never as a large flat emissive surface. Compare settings side by side at night before picking one.


### GYM ARC plates: plain rims under a patterned face (8 Dec 2026)
- **What felt bad:** owner: real flecked/camo bumper plates have the pattern on the side and are thick; ours had a plain solid band on the rim.
- **Cause:** the plate mesh pointed every rim face at one texel of the print, so only the faces carried the design.
- **Fix:** the rim UVs sample the print's plain pattern ring on the boss, twice round (true scale, no seam); every plate x1.05 thick (PlateLook.Thick 2.52, meshes rebuilt).
- **Rule:** a patterned object is patterned on every visible surface. Close-up check the edges against a real photo before calling a model done.


### GYM ARC lift HUD: "move it to the right" became "shrink it to fit" (9 Dec 2026)
- **What felt bad:** owner, next to today's big DEADLIFT 455 LB card and my right-column mock: "i dont like that design. so many things became compact and it look so bad".
- **Cause:** I met "all machine UI on the right side" by squeezing every piece into one narrow column (plates, bars and text all scaled down), not by choosing what to keep.
- **Fix:** nothing shrinks. Pieces move whole, at today's size. What doesn't fit leaves the lift screen or goes behind one tap. The mock shows today's crops next to the new pieces at the same zoom.
- **Rule:** a re-layout keeps every approved piece at its current size and look. Make room by cutting or hiding pieces (by importance), never by scaling down. Prove it with a same-zoom old|new strip in the mock.

## 9 Dec 2026, GYM ARC: floating display body covered the price; the Store preview looked bad
- **What felt bad:** the NORTH STAR PACK stand's floating mannequin had his head over the header's stock and price. The Store preview showed the player's own 4'0" avatar as a stiff statue that snapped into a flex every 4 s, with gauntlets like buckets on thin arms, the serpent off-frame and a washed grey podium.
- **Cause:** the float (1.9 studs up) was tuned for the pose alone, never measured against the header text. The preview cloned the player avatar (rookies look weak), had no idle between flexes, and the camera fit only the bare body.
- **Fix:** float 1.2 and the header plate 1 stud higher (BillboardGui StudsOffset; the owner's anchor stays). The mannequin gets DragonCeilY so the serpent's surge rounds off under the price. The preview uses the stand's showcase body, a grounded power stance (breathing, sway, fist clench) with an eased double-biceps beat + serpent surge every 5.5 s, framing for body + float + serpent + aura, and a darker podium.
- **Rule:** measure every moving display body against the text above it at the top and bottom of its motion, at 3 distances, and include its FX. A product preview shows the item's showcase body, is never still, and keeps the face clear (no raised fist in front of it).

### GYM ARC lift HUD v3365 rejected: "this is so bad. we should put stop button at left side and check other game designs" (9 Dec 2026)
- **What went wrong:** I took "all on the right" literally. I stacked every piece there at full size and docked a tall rack column beside it. The result was a glass wall in the middle-right of the view and a dense right third. Pieces touched the right edge at the owner's window size, and STOP sat next to REP, where a thumb can hit it by mistake. My overlap check only tested pieces against each other, never against the screen edge, and never at the owner's real window size.
- **Rule:**
  - A leave/stop button never sits next to the main tap button. Put it far away (top-left / left).
  - Every HUD piece keeps >= 16 px from every screen edge (plus the safe area). Test at the owner's real window size, not just presets.
  - Never put a tall panel in the middle of the view; plates go in a compact row or strip near the weight card.
  - A layout change starts from a comparison sheet of real on-machine screens from top games, then a mock, and only then a build.

- **2026-12-09 GYM ARC: tiny reps at small sizes.** Anything fixed in studs (plate radius, bar clearance, camera zoom) takes a bigger share of a small avatar. A 4'0" deadlift moved 9% of body height because 7'0" plates held the bar above the kid's hands. Measure ROM as % of height at the smallest and biggest size, and scale props (kid-size barbell) and camera to the body.

- **2026-12-09 GYM ARC: a `--` comment before `end` broke the whole server script again.** I added `-- (9 Dec: TempoScale)` mid-line before `end` in MachineService; the script failed to load ("Expected 'end'"). Rule: comments inside a line use `--[[ ]]`; after every Source patch, `loadstring`-check (Edit) or `pcall(require)` the script before Play.
- **2026-12-09 GYM ARC: judge camera framing at the real FOV.** A phone shot looked fine/zoomed because the camera FOV was stuck at 38 (a cutscene value). Rule: before measuring how big a body reads, log `camera.FieldOfView` and compare with the default 70.

## (17 Dec, GYM ARC) Re-skinning a ProximityPrompt broke its hold
- **What felt bad:** owner, at Noodle Ned: "i press f and i even click that button, it dont work". It blocked the first-session tutorial.
- **Cause:**
  - NPC prompts moved from Roblox's default prompt (which draws a hold ring) to our custom kit prompt (no ring). Ned's prompt kept HoldDuration 0.4, so a normal key tap never fired.
  - The custom key's tap called InputHoldBegin and InputHoldEnd one frame apart, which cancels any hold.
- **Fix:** NPC prompts are HoldDuration 0, and the custom tap holds for the prompt's own HoldDuration before letting go.
- **Rule:** when you change a prompt's look, key or style, list every affected prompt's HoldDuration, Enabled and handler. A custom prompt UI must either show hold progress or use HoldDuration 0. A tap button must hold for HoldDuration + 0.05 s.

## 24 Dec 2026, Myanmar City: bright pack windows in a realistic game ("the colorful gui's dont fit a realistic game")
- **What felt bad:** every menu wore one strong colour per window (orange shop, blue cars, green houses, purple market), after the bought simulator pack. Owner: "the colorful gui's dont fit a realistic game".
- **Cause:** I picked the look because the pack is good and works in another game, not by what this game promises (the most realistic Myanmar game). Then all screens were dressed before he had seen one.
- **Fix:** dark smoked glass after the two dark packs we already had (MERCHANT GUI, CRATES GUI).
- **Rule:** the game's promise picks the pack. Realistic game = dark, quiet, real materials. Bright everywhere = simulators only.
- **Check:** put ONE screen in the new look over a real game picture and show it to the owner. The other screens wait for his yes.

## 24 Dec 2026, Myanmar City: strong colours everywhere ("its just that its colorful everywhere")
- **What felt bad:** owner: "Ngl the studgui pack colors are good, its just that its colorful everywhere and it has the stud texture when we dont use studs in our game".
- **Cause:** the colours were never the fault, the amount was. When everything is bright, the button to press is lost. And a pack's own texture came along that has nothing to do with our game.
- **Fix:** the pack's green, red and gold came back, only on buttons and marks. All the rest went dark, white or grey.
- **Rule:** strong colour only on what you press or must notice: green = the ONE button to press and money, red = X / no / sale, gold = featured or legendary, a rarity's colour only where there is a rarity. Dark everywhere else. "Too colourful" does not mean "make the buttons dull too".
- **Check:** point at every strong colour on the screen and say what it is for. No answer = make it dark. The button to press must be found in one look.

## 24 Dec 2026, Myanmar City: the texture was missing, twice ("On these too, theres no textures")
- **What felt bad:** owner, on the dark windows: "for our windows, we dont have any textures". The windows and cards got a carbon weave. Then, on the menu buttons: "On these too, theres no textures".
- **Cause:** flat dark panels look unfinished. The first fix went only on the pieces he had named, so he had to say the same thing again for the next piece.
- **Fix:** the kit itself lays the weave on every window, card, button and title bar, so the driving buttons have it too and no screen can forget it.
- **Rule:** an effect chosen for the look goes on EVERY piece the same day: windows, cards, buttons, bars, driving screen. Flat dark panels need a real material that fits the game (ours: carbon weave, from cars). Put it in the kit, never in one screen.
- **Check:** write the list of pieces first, then zoom into each one in the picture and tick it off before showing.

## 24 Dec 2026, Myanmar City: car pictures looked like toys ("these cars pictures could look way better")
- **What felt bad:** owner: "these cars pictures could look way better like the one in the studgui pack".
- **Cause:** plain renders with even light, and small live 3D views in the lists. Without something bright and something dark to reflect, car paint looks like plastic.
- **Fix:** a car studio in Blender (`Games/CityLegends/tools/ui_pack/studio_car.py`, `car_photos.py`; parts: `part_photos.py`).
- **Rule:** a product picture needs studio light: big soft boxes, a dark room, rim lights from behind, a shadow where it touches the ground. Never a small live 3D view as the product picture.
- **Check:** put it on the real card at the real size, next to the best pack picture. Then look at it at full size, nose, wheels, tyres and tail, for any maker's name or badge.

## 24 Dec 2026, Myanmar City: the first screen was the flat one ("the main menu should have 3d effect too")
- **What felt bad:** all windows stood in 3D and turned, but the main menu, the first thing a player sees, was flat. Owner: "the main menu should have 3d effect too".
- **Cause:** the effect was built for windows. The main menu has no window round it, so it stayed flat.
- **Fix:** the menu's front page stands on the same turning glass, a little turned all the time.
- **Rule:** an effect chosen for the look goes on the first screen most of all. If a screen can't have it, say so at once.
- **Check:** open the game like a new player and go through the screens in the order they come: loading, main menu, driving, first window. The effect must be on the first one it can be on.

## 24 Dec 2026, Myanmar City: dark but plain ("it looks super plain and looks nothing compared to the very great stud gui")
- **What felt bad:** owner: "the 3rd pic is the studgui pack, their textures and effects looks good but in our gui, it looks super plain and looks nothing compared to the very great stud gui".
- **Cause:** I thought a dark colour plus a woven texture was enough. The pack has five or six layers on every piece; ours had two. I never laid the two pictures side by side.
- **Fix:** light spots in the glass, dotted rays on the cards, a black and a white edge with a gloss on every button, a glowing line at the foot, a light behind the product, a shadow under the letters.
- **Rule:** a texture alone isn't richness. No card with only a gradient.
- **Check:** put our screen beside the pack's picture and count the layers. Fewer = not done.

## 24 Dec 2026, Myanmar City: the shop (own checks, before the owner saw it)
- **What was wrong:** the biggest card sold the cheapest thing. Owned things stood first and still wore a sale tag. After a buy the screen under the offer kept its red line and its grey button.
- **Cause:** the shop was judged as a drawing, never by using it: buy, close, look again.
- **Rules:**
  - The biggest card never sells the cheapest thing. What is owned goes behind everything that can still be bought, without a tag.
  - After a buy look at the screen UNDER the offer: the money and the button must have changed, and what the pack promises must open by itself.
  - A price or pay is judged from the running numbers, not from the raw table.
  - Shown odds must be true as printed. A card shows a count, never a long list.
  - Before selling cash, close every way to get it for nothing.
  - A sale counts when the receipt is saved, and a funnel starts when the player arrives.
- **Check:** buy each thing once in a test and take a picture before, during and after.

## 24 Dec 2026, Myanmar City: big moments (crate opening, rewards)
- **What was wrong:** the first opening of a visit showed the car before the box; on weak phones the name came 3 s before the car; the open doors were flat plates; one effect showed nothing at all.
- **Cause:** only the second opening on a PC was tested.
- **Rules:**
  - Test the FIRST run of a big moment, and test it in low-end mode.
  - A big moment needs a real 3D stage in the world. The prize is lit for its own paint: several lamps on a white car blow it out.
  - Words that say what you got wait for the thing itself. A window goes away when the thing it announces arrives.
  - A door that opens is modelled on both sides.
  - A motion that moves an anchor must survive being started twice.
  - A Roblox emitter with TimeScale under 1 shows nothing of a short `Emit()`.

## 24 Dec 2026, Myanmar City: screens and messages (owner: "simple is better than complex btw.")
- **Rules:**
  - Simple wins: no two tabs that sell the same thing, no two maps.
  - One number reads the same on every screen (speed unit, price, time).
  - The thing being changed stands in full view beside its window.
  - A message never covers what the player is doing. Timers and arrows never lie over an open window.
  - Phone messages name phone buttons, never keys. Every "stopped" state needs a way back with phone buttons (empty tank, car off).
  - Words over the street need a strong dark line. Measure a text before "correcting" its size, then look at the message again.
  - The first screen of a new player must show the cars.
  - The loading screen holds until the player's own car is whole. Old fallback code can still run first: search for it.

## 24 Dec 2026, Myanmar City: rooms, cars and map pieces
- **Rules:**
  - A car's picture has the colour of the car you get. Paint is judged in the game's own sun beside that picture.
  - Look at every car close up for a real maker's name.
  - Leaf-card trees, palms and cars need RenderFidelity Precise.
  - After an upload measure the mesh's foot: the import can turn it half round.
  - Cut ground pieces to the edge of the real mesh, not to its collision boxes. Look closely at the first view at the spawn, and at the menu's view.
  - A surface must look right BEFORE its pictures load.
  - Indoor rooms are judged in Play light by day AND by night. Matte ceilings and floors, nothing floating, no two faces in one plane, nothing between a showroom camera and the car.
  - Ads look printed, and never stand over a road.

## 24 Dec 2026, Myanmar City: testing
- **A missing message after pressing Escape in a test was Roblox's own menu taking the next key, not a bug: log the presses before blaming the screen.**
- A test picture that is a still copy proves nothing about a change. Take a new one.
- Never press the key after a "not found".
- Check a tool's picture against what players see: a plain screenshot left the turned windows out.
- After changing shared code run every test that stubs it again. When behaviour changes on purpose, update the test that holds the old rule.
- Save the place before a long Play test. Never save with test switches on. Read the errors before saving any change.
- Before a release run "does every picture in the world load?" in Play.
- The server's saves need a limit for each player, or one player can stop everybody's.

## 24 Dec 2026, shared folder: many helpers at once
- **What went wrong:** a plain `git merge` failed halfway and put old copies over 12 files that helpers had open (nothing was lost). Two pictures drawn from a pack reached the public vault for a short while.
- **Rules:**
  - Never merge, pull or stash in a folder others are editing. Push with a tool that never touches open files (`Games/CityLegends/tools/safe_push.sh`).
  - Before taking a helper's files compare checksums. Compare scripts by checksum, not by length.
  - Pictures made from a pack are ignored by git BEFORE they are written.
  - A public vault never says how an open cheat is done.

## 25 Dec 2026, Myanmar City: icon and thumbnails, second set
- **What felt bad (owner, on the 24 Dec set):** cars look exactly like a real Lamborghini and Toyota; the logo covers almost half the icon; mud at 60 pixels; the pagoda looks like yellow plastic; stretched faces, hair through the face, empty boxes for clothes; streets like any city.
- **Cause:** 34 AI judges said which picture they would tap, and that was taken as "good". None of them was asked what is copied, cheap or in the way.
- **Fix:** an own car (front AND proportions), the real Shwedagon model, real Roblox characters, one dark colour and one glow, the logo off the car.
- **My mistake on the way:** I called the car fault fixed after giving it new lights and a new bumper. A fresh checker still said "Lamborghini, 80%". I only asked at the very end, after all pictures were rendered, so everything had to be rendered again.
- **Rules:**
  - Before any judge: look at car, logo, landmark, people and place one by one, at full size and at 60 pixels.
  - "Is it a copy?" is a test, not an opinion: fresh judges name the car from a picture of the car alone, before any scene is rendered. The body shape names the maker, not only the lights.
  - Old and new go on the same test page, places swapped, from round 1 on. On separate pages the crate looked like the winner; side by side it lost 0 to 6.
  - Something must happen in the picture. A car that stands still loses, however clean it is.
  - A new picture that is prettier is not proof. The clean new icon only came out level with the old one (2 to 4).

## 25-26 Dec 2026, Myanmar City: the first minute
- **What felt bad (owner):** "boring instructions", things that are "confusing, overwhelming or unnecessarily complicated" for new players.
- **Cause:** we explained the game in words. 25 things were on the screen, the arrow pointed backwards, and the close pass (the main mechanic) was never shown.
- **Fix:** a staged first drive. One lit button at a time (GAS, STEER, BRAKE), the first pass after 3 s, the big moment after 7 s in slow motion, paid after 16 s, the next job by itself.
- **Rules:**
  1. Teach by doing. The word on the button is the whole instruction.
  2. A staged big moment must work for every player: hands off, wild steering, a slow phone, a player who obeys at once. Test each of the four.
  3. Count what is PAID against what HAPPENED. One pair of cars paid three times, and only a log of both showed it.
  4. A guided start needs a follow-up: run the 5-minute sim next to the old live version.
  5. Let somebody who didn't write it read the exits (SKIP, disconnect, overshoot, two players at once): eight real faults came from that.
- **Blocked assets (same days):** look every id up in the place before calling it "just a number", and check free models' pictures, not only their scripts ([[2026-12-25 Blocked assets removed]]).

## 26 Dec 2026, Myanmar City: words that jump at you, windows that swing
- **What felt bad (owner):** "the text pop ups like CUT UP and CLOSE! are annoying and ruins the player experience"; "the 3d effect is too intense ... when i move my mouse abit, it tilts alot".
- **Cause:** both effects were judged alone, once. In a real drive a pass comes every few seconds, so the same words came back dozens of times over the road. The tilt was tuned to be seen in a test, with 8 degrees, not to be lived with for an hour.
- **Fix:** no words for a pass. It keeps its sound, a small shake and a small gold "x3" in the cash row. The windows tilt 2.5 degrees instead of 8 and follow more slowly.
- **Rules:**
  1. An effect that repeats is judged after 20 repeats, not after one.
  2. Praise while driving goes to the ear and to a fixed place on the screen, never over the road.
  3. Depth is felt, not watched: if you notice the window moving, it is too much.

## 26 Dec 2026, Myanmar City: a robbery is something you do with your hands
- **What felt bad (owner):** "Not fun" (car jobs: tap three times on a bar), and on the robberies: "its not just holding the proximityprompt and instead its super fun".
- **Cause:** one small game (a bar with a green part) was put on everything: cars, ATMs, vault, carts, gems. It says nothing about the place, and after the third time you know it. Holding a button is worse: nothing to be good at.
- **Fix:** five different hand games, each the thing you would really do there: snatch flying notes, turn a heavy wheel, grab and stop when the camera looks, cut round a stone, keep the car in a lane of light. The camera goes close to the real thing; the rest of the screen goes away.
- **Rules:**
  1. The movement of the hand is the place. If the same game fits two places, one of them has the wrong game.
  2. Every hit answers at once in three ways: a sound that climbs with the row, a movement, a tick in the hand. A mistake answers louder.
  3. The danger is inside the game (a red pack, a camera that turns, a line that gets narrower), not only a clock beside it.
  4. The player's own screen answers at once, the server judges with the same file afterwards. Never wait for the net to show a hit.
  5. **On the real thing, in the world, not a flat picture on the screen** (owner on the first version: "i dont think all robberies should be in 2d"). The lamp sits on the door, the money comes out of the machine's own slot, your own arms reach in. Keep the rules on a flat sheet in the world and only the drawing in 3D: nothing in the rules or the server changes.
  6. Look at every place once with the real door open, at night and with a mistake: that is where parts stand in the picture.

## 27 Dec 2026 - Myanmar City: "they would rather play Driving Empire" (owner played the live version for an hour)
- **Felt bad:** *"the jail looks so small"*, *"i dont even need to rob stuff anymore"* (a stolen sports car every two minutes), *"levitates with a straight angle"* on slopes, *"it turns alot ... it turns so slow"*, *"gtr r34 dont have tyres"*, *"the launch control doesnt even launch"*, *"are u even doing these"*.
- **Causes:** (1) Every part was built and judged alone; nobody played the whole hour and asked "what is this game about?". The main thing (breaking out, robbing, chasing) was a side road behind the driving. (2) A test Play drove on flat road, straight, in one car: slopes, crests, small taps on the keys and the other 58 cars were never looked at. (3) A second way to get rich (stealing) was added without asking what it does to the first. (4) Three days of work sat in saves that players never saw, and the owner was not told.
- **Rules:**
  1. **The first minute shows what the game is about.** If the game is cops and robbers, the first screen asks which side, and the first place is the prison.
  2. **A car is only finished after the ugly drive:** up a ramp, over a crest, down into a garage, small taps at 20 and 120 mph, launch, brake, with the camera beside the car. `tools/perf/test_steering.py` checks slopes, taps and launch.
  3. **Look at every wheel from the side:** straight axle, a tyre you can see (rim at most 0.82 of the wheel), sharp from 30 studs. One bad wheel means look at all cars.
  4. **Before a new way to earn:** how much an hour does the best old way pay, and does the new one beat it? If yes, a limit goes in with it.
  5. **Things on the road answer the car:** what a kid drives into falls, rings or splashes.
  6. **Tell the owner without being asked what is live and what is only saved.** What he plays is the live version, not the one in Studio.

## 27 Dec 2026, EVERY GAME: check every picture before it goes to Roblox
- What happened: a number plate texture held a tiny made-up QR code, copied from the look of real plates. It said nothing, but Roblox's checker reads any QR code as an off-site link and takes the picture down, which can stop all uploads for a while.
- Rules:
  1. **Look at every picture at full size before it goes up, and run the check** (`Games/CityLegends/tools/upload_check.py`). No QR, bar or dot codes, web addresses, handles, phone numbers, social names, real makers' logos, however small. Copying the real object stops there.
  2. **When Roblox stops uploads: wait, no way round it.** Offline work goes on.
  3. **Copy Studio's recovery file to another drive at once** and check that it is complete: unsaved work lives only there.

## 27 Dec 2026, Myanmar City: "it must look identical ... they think its real life" (cars, outside and inside)
- Owner: "u have to study them, i dont always have to send a picture", "Do for interiors too, not just exteriors", "no need to make the hands realistic", "all the things that are able to move in real life should move in game too".
- Rules:
  1. **Real photos first, same angle, ranked differences, repair the biggest, then judges who see real photos and ours mixed.** Four rounds failed so far; the car's shape is the strongest part, the surroundings give it away first.
  2. **Film every car from the same six places** (front, side, rear, both wheels, driver's seat) and look at the sheets. Twelve tails in one picture, by day with the lamps off, after every lamp change.
  3. **Whatever moves on the real car moves in the game:** dials, screens, mirrors, lamps, wings, wipers. Living screens are measured from the steering wheel: move the wheel, move them.
  4. **Far from the map's middle small shapes wobble** (steps of 1/256 stud at x 34,000): small letters and curves belong in pictures, not in mesh outlines.
  5. **A part with a colour picture but no roughness picture mirrors the sky.** A part with no picture at all shows import grey or white. List both after every import.
  6. **Glass can be there and never drawn:** corner-colour alpha 0. Check every import.
  7. **Paint mirrors only what the sky picture holds:** paint a street under its horizon.
  8. **Close-up pieces need RenderFidelity Precise,** set after the part is in the place.
  9. **Pictures on a car sit inside its Skin folder,** or the game switches them off. Never name our own part badge, logo or emblem: the game removes it.
  10. **An inside photo needs sun from the side, a camera's exposure and glass with a little daylight on it.** The driver's eye sits 0.8 to 1.0 stud over the wheel's middle: sit in every car once.
  11. **Japanese home cars are right-hand drive.**
  12. **Never a stranger's number plate in the public vault.**
  13. **A cutting tool finishes each mesh before it touches the car,** and long jobs in Edit start and return at once.
  14. **Compare every script of a system with Studio:** the Subaru's dash stayed empty because one drawing file was never sent.
- Note: the list of all car faults is in `City Legends/Cars against the real ones/`.
