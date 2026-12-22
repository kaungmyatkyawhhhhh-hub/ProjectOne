---
tags: [log, merged]
created: 2026-12-23
---
# 2026-11 Celestial Incremental - merged log

Short notes from 2026-11 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-11-02 Galaxy Incremental - Prompt - Boards 1to1 pass 3

### Review of boards pass 2 (owner screenshots 2 Nov) + pass 3 prompt
Much closer to Regrowth: stone pair with posts + big titles, BODIES neon frame, spawn view fills the screen. Left to fix:
1. Star system sits over the pair: its orbit rings and the violet beam cut through the Tree/Info boards (top view + spawn view).
2. STAR UPGRADES flame = a big smoky particle cloud far around the board; Regrowth's is a flame strip hugging the frame. Frame is still the chunky TV bezel on legs; the third card is cut off at the right edge.
3. Back of the pair = a big blank lavender slab facing the bridge (first thing visitors see).
4. Tree grid: uneven (1 tile, 3 tiles, 1 tile) with empty dark slots; Regrowth fills rows of 3.

```text
GALAXY INCREMENTAL (P&L Studios XP, never GYM ARC): ISLAND BOARDS PASS 3 (personal islands only). Pass 2 is close, keep it. Fix:
1) Star system above the island: move its centre so no orbit ring, planet or the beam passes through any board (centre over the island middle, raise it if needed); check from spawn and from above.
2) STAR UPGRADES: replace the smoky particle cloud with an animated flame STRIP hugging the frame edge (max ~1 stud outside), gold + violet, like Regrowth's Factory Upgrades. Frame like the BODIES board (thin angular neon tubes, gold) on a ground stand, not the chunky bezel. Cards fit fully: show 2 whole cards, the rest scroll sideways with a visible scrollbar/arrow hint.
3) Back of the Tree/Info pair: decorate it (stone panels with brass trim + the island owner's name plate or a big star emblem), no blank slab.
4) Tree grid: rows of 3, left to right, top to bottom, in tree order; no empty dark slots (only real locked nodes as silhouettes).
Screenshots: spawn view, top view, each board close, back of the pair from the bridge. Progress note.
```

## 2026-11-02 Galaxy Incremental - Prompt - Live boards like Regrowth

> status: todo (Claude Code, Galaxy session)

### Prompt for Claude Code: live island boards like Regrowth

```text
GALAXY INCREMENTAL (P&L Studios XP place only, never touch GYM ARC): REPLACE THE ISLAND TERMINAL WITH LIVE BOARDS LIKE REGROWTH.
Read: Celestial Incremental\2026-11-02 Galaxy Incremental - Boards like Regrowth (live, buttons, edge).md (the law), look at Map\screens\regrowth_boards\ (reference + what is wrong now) and Map\images\board_upgrades_v12.png / board_tree_v12.png (the exact layout, 2x size).

1) REMOVE from every island: Terminal_Upgrades (BoardImagePending, ProximityPrompt "Open", ClickDetectors). Clear MapConfig.Terminal.Images. No prompts, no click detectors on boards.
2) POSITION (MapConfig.Boards): two panels, UPGRADES (left) and CONSTELLATION TREE (right), on the OUTER edge of each island on the far side from the bridge, backs to the void, face tangent to the rim at radius ~26, centred +-14 deg from the far point so they angle in toward the island centre, tilted back 8 deg, bottom 2.5 above the floor, each 16 x 11. Move any lamp that overlaps. Spawn faces the boards.
3) LIVE UI: each panel = SurfaceGui (in PlayerGui, Adornee = the panel, CanvasSize 745x512, LightInfluence 0, AlwaysOnTop false) rebuilt 1:1 from the v12 windows: same fonts, colours, button textures, icons (the low-poly rendered ones), positions (PNG coords / 2). Upgrades: header + SHARDS pill (no X), 5 tab buttons (locked = grey + lock + unlock text), 3 rows per page + page arrows, each row icon/LV/name/desc/now > next/BUY with cost (green / grey + red cost / purple MAX). Tree: clickable diamond nodes (bought green, buyable gold, locked dark ?), bottom bar = selected node + shard BUY. Live values from the same data and remotes as the 2D windows (one source of truth; buying on the board = buying in the window). Hover + press feedback, buy sound, number pop.
4) LOOK: static textures, animated glows only (rotating UIGradient on the frame edge, sparkle on a buyable BUY button), icons never move, no emojis. Brass low-poly frame 0.8 thick, beacon on top only when something is buyable.
5) OWNERSHIP: everyone sees the island owner's numbers; only the owner can buy (server checks owner + within 45 studs); visitors see the buttons grey with "VISIT".
6) TUTORIAL: step 1 arrow points at the Star Furnace BUY button on the board.
7) PROOF: screenshots with the character in front of the boards (like Regrowth pic), one from the bridge, one close-up of each board next to its v12 PNG, phone 667x375 tapping a BUY button, a visitor's view. Save to Map\screens\, progress note in Progress\.
```

## 2026-11-02 Supernova Incremental - What is left to discuss

### Supernova Incremental - what is left to discuss (2 Nov)

Owner: "ok what are left to discuss". From [[2026-11-01 Supernova Incremental - Full game design (economy, tree, forge, layers, tutorial)]] (APPROVED), the UI / map / VFX / SFX / launch-content notes and [[2026-11-01 Regrowth Incremental - play log and how to play]].

#### Big (need a decision)
1. ~~**UI look**~~ DONE 2 Nov: v12 approved (see [[2026-11-02 Supernova Incremental - UI v2 from Regrowth references]]). Was: v1 mock-up rejected ("looks ai"). Plan: owner sends screenshots of UIs he likes + top incrementals + Regrowth shots -> reference board -> redesign ONE button + the Stardust pill first.
2. **Launch date**: the design says "Sat 8 Nov" = a Sunday, and Sat 7 Nov is GYM ARC's GEM update (Claude Code is busy with GYM ARC all week, nothing of the revamp is built). Proposal: launch Sat 28 Nov 15:00 UTC (3 build weeks after the Gem week; avoids 14 / 21 Nov GYM ARC alter updates landing on the same day of work).
3. **Who builds and from what**: the old Celestial place (build day 1 + revamp 1) vs a fresh place. Proposal: fresh place, reuse only working systems (saves, number formatting), Claude Code builds, I review.
4. **Regrowth lessons not in the design yet**: tutorial pays Essence per step with a step counter; a GUIDE BOOK (every feature with a picture); leaderboard "players near you" next to the top list; a new toy at the ~35-minute mark (check our 4-hour map has one there); the star system visibly growing with every buy.

#### Small
5. Story: a light arc for the layers (a dying star you rebuild, one chapter per layer) or pure numbers?
6. Group name / join bonus, update tag in the title ("[BLACK HOLE] Supernova Incremental"), milestone codes.
7. Icon + 3 thumbnails (wait for the UI look in item 1).
8. Optional: 2nd Regrowth session to see its 6 chapters.

- 2 Nov: game renamed **Galaxy Incremental** ([[2026-11-02 Game renamed - Galaxy Incremental]]).
- 2 Nov (owner): **FRESH PLACE** ("fresh place"): new place, reuse only working systems from the old Celestial place (saves, number formatting).
- 2 Nov (owner: "what group we using? p&l studios xp?"): **yes, P&L Studios XP** (already decided 1 Nov; the full design's group bonus = +10% for members). Consequences: create the new place under P&L Studios XP; every image / texture / sound / mesh must be uploaded by or imported into P&L Studios XP (GYM ARC lesson: assets not owned by the place's group render grey); dev products and passes are made on that group's game; group shout + join bonus for launch (no cross-promotion from GYM ARC: owner, 2 Nov: "i wont promote it in gym arc because these 2 games dont relate to each other").
- Launch date: owner asked for 8 Nov (a Sunday, the day after GYM ARC's GEM update); advised against (nothing built, Claude Code booked, first-week metrics); options given: 28 Nov full launch / 14 Nov ALPHA / 8 Nov friends-only test. Waiting for the owner's pick.

## 2026-11-03 Galaxy Incremental - Prompt - ALPHA 1 Supernova

> status: todo (Claude Code)

### Galaxy Incremental - next: ALPHA part 1 = the SUPERNOVA (3 Nov)
Why first: friends test build, map, island boards (pass 3) and lighting are done (progress notes 2-3 Nov). The alpha (Sat 14 Nov) needs the first reset; today a player can reach "SUPERNOVA READY" with nothing to press. Everything after it (shards, ring 2, Star tier, rank, Star Surge) hangs on it.
Then: ALPHA 2 = full tutorial 1-7 + guide book (G) + sounds; ALPHA 3 = codes + Boost Potions, players-near-you board, x2 Stardust pass, alpha badge + [ALPHA] title, funnel.

```text
GALAXY INCREMENTAL (P&L Studios XP, never GYM ARC): ALPHA PART 1 - THE SUPERNOVA. Read: Celestial Incremental\2026-11-01 Supernova Incremental - Full game design (sections 1, 2, 5, 7) + VFX plan (SUPERNOVA rows, 5 WOAH moments, anime tricks, limits) + 2026-11-02 Design additions. Numbers from the design; anything not priced -> calc in Calc\ first, PROPOSED in the note.
1) RULES (EconConfig): ready when stardust EARNED this run >= 1M. Shards = floor(10*sqrt(earned/1e6)) (+20% if Supernova Readiness). Resets: stardust, bodies, ring 1 nodes. Keeps: shards, Supernova count, rank, Essence, tutorial, island tier pieces stay but the star system shrinks back to the rock and regrows. Save version bump with a safe migration.
2) BUTTON: when ready, a big gold SUPERNOVA button on the HUD (pulsing glow, not the icon) + the INFO board shows SUPERNOVA with the shard amount + the Core beam turns gold. Tap -> a confirm card in the v12 style: YOU GET n SHARDS / KEEP / RESET, "next Supernova gives more if you wait" with the shards at +x% more earned. Never auto-pops.
3) CINEMATIC (VFX plan): ~5 s first time, ~2 s after (skip button after the first): your system's bodies pull into your star, it swells and pulses, music cuts, 1 white flash (Reduced Motion: none), 2 shockwave rings across all islands (server-wide), hand-drawn "SUPERNOVA!" stamp, shards fly into a new SHARDS counter on the HUD, rank lands over your head (SPARK at 1...), a new nebula patch stays in the sky. Others see the burst over your island. Star Surge +5% (already built).
4) SHARDS: a SHARDS counter on the HUD (next to Stardust). Spend in RING 2 on the Constellation Tree board + window: STELLAR branch for the alpha: Starfire (all x1.5, 5 levels), STAR tier unlock (Supernova 1), Binary Star (Supernova 3), Heavy Elements; price them with the rule "sensible build ~ x(1 + 0.1 * shards earned)" (calc). Other branches show as "?" / locked with their unlock text.
5) STAR body tier unlocks at Supernova 1 (row on BODIES board, planet in the system).
6) Tutorial steps 5-7 from the design (goal bar SUPERNOVA 0% -> 100% on the HUD, step 6 the button, step 7 buy Starfire) + funnel logging.
7) Pace check: real-time test from a fresh save (TestFreshSave) to the first Supernova: target 10-15 min; second run should feel ~2x faster. Report the times.
8) Screenshots: button ready, confirm card, 4 frames of the cinematic, after (rank, shards, empty system), ring 2 on the tree board, phone. Progress note.
```

## 2026-11-04 Galaxy Incremental - What is left (whole game)

### Galaxy Incremental - what is left for the whole game (4 Nov)

Owner: "what is left to do in galaxy incremental ... i mean for the entire game".
Checked against: [[2026-11-01 Supernova Incremental - Full game design (economy, tree, forge, layers, tutorial)]], [[2026-11-01 Supernova Incremental - Launch content map (first 4 hours)]], [[2026-11-02 Galaxy Incremental - Launch plan (test, alpha, full launch)]] and the Progress notes up to [[2026-11-03 Galaxy Incremental - Overnight summary]].

#### Built (Studio, not published)
Stardust layer (bodies, ring 1, comets + 15 s floor), Supernova (rules, cinematic, ranks, shards), ring 2 start (Starfire), Star Surge, tutorial 1-7, guide book, sounds + music, codes, potions, leaderboard wall + players near you, STORE with x2 Stardust, Alpha badge, analytics funnel, phone pass 1, map + island boards + lighting.

#### Not built (design, by layer)
1. STAR FORGE (Supernova 3, ~0:30): Essence, rolling Star Cores, odds, collection book, 3 slots. Plus Essence sources: daily streak, 3 daily quests, playtime gifts (not seen in Progress notes, check).
2. Tree ring 2 complete (18 nodes, 4 branches, capstone pick 1 of 3) + auto-buy (~1:00).
3. CHALLENGES (Supernova 8, ~1:30).
4. BLACK HOLE (~2:00): Dark Matter, reverse cinematic, ring 3 (dark tree + capstone), Pulsar / Quasar tiers, auto-Supernova.
5. RING NEBULA (Black Hole 2, ~3:00): fusion, shiny nebula bodies, collection. Can slip to update 1.
6. BIG BANG gate (4:00) teaser; the Big Bang layer itself = update 1.
7. Coming back: offline earnings screen (check if built), weekly METEOR WEEKEND event.
8. Social: friends +10% / group +10% (check), fastest-Supernova / fastest-Black-Hole boards, achievements, Cosmos Charted %.
9. Nerd layer: stats screen, number format setting.
10. Store: VIP 399, +1 Core Slot 349, Auto Roll 199; products Time Warp 1 h / 6 h, Server Surge, Supernova Starter; private servers 100 R$.
11. Phone-only layout for UPGRADES + tree (before 28 Nov).
12. Launch: icon + thumbnails, maturity questionnaire, AlphaActive=false, title tag, ads.

#### Schedule
- 8 Nov friends test: pass + badge ids, 10 image re-uploads, save.
- 14 Nov ALPHA: friends-test fixes.
- 21 Nov: Forge, ring 2, phone layout (+ Essence sources).
- 28 Nov launch: Black Hole + ring 3, rest of the store, icon/thumbs. Challenges + Ring Nebula if time, else after launch.
- Risk: 21 and 28 Nov each carry a full layer; GYM ARC has priority.

## 2026-11-06 Galaxy Incremental - ChatGPT UI art prompts (9 weak UIs)

### Galaxy Incremental - ChatGPT UI art for the 9 weak UIs (6 Nov)

Owner: "lets do art". Source: Claude Code's list of UIs that don't look good (Phase 2 / 3.1 report).

Style is the same as our windows (galaxy_windows_overview.png) and the phase 2 icons:
- dark screens, a coloured glowing header per window, bold italic white text with a black outline (the text is added in game, never baked in);
- icons are chunky glossy Roblox-simulator icons with a thick dark outline, gold / violet / cyan.

| # | UI | Fix | Art |
|---|---|---|---|
| 1 | Forge reveal card | a card frame per rarity | U1 card frames |
| 2 | TOP SUPERNOVAS wall + PLAYERS NEAR YOU | board plaque, row plates, top-3 medals | U2 leaderboard set |
| 3 | Ignition sign checkboxes | done / not done icons | U3 icons |
| 4 | UPGRADES on phone | layout only | - |
| 5 | DAILY not-ready buttons | progress "3/5" + a small locked/clock icon | U3 icons |
| 6 | TREE info empty | LUMI pointing (we have it) + "Tap a node" | - |
| 7 | STATS window | one icon per stat row | U3 icons |
| 8 | BLACK HOLE keep / lose | keep shield + reset swirl icons | U3 icons |
| 9 | Locked island boards | locked sign plaque with a padlock | U2 + U3 |

Backgrounds:
- frames and boards use flat magenta (#FF00FF), because they have dark insides that a black-background cut would eat;
- icons use black, the same as the phase 2 icons (that worked).
Claude cuts everything, 9-slices the frames and writes the Claude Code prompt.

#### U1 - Forge reveal card frames
```text
Create ONE image, 1536x1024, a flat solid MAGENTA background (#FF00FF, no gradient, no shadow on it). A 4x2 grid of 8 separate vertical game CARD FRAMES, each centred in its own cell with magenta space between them, no overlap, no text, no numbers, no letters anywhere. Each card is a portrait 2:3 frame for a Roblox simulator reveal card: a thick ornate glossy frame with a small empty banner slot at the bottom, and an EMPTY very dark navy-violet starry inner window (the item is placed on top in game). Stylised glossy mobile-game UI (like Pet Simulator / Sol's RNG cards), thick dark outline, clean shapes, NOT a photo, no magenta anywhere in the art.
Card 1 COMMON: grey stone-silver frame. Card 2 UNCOMMON: green emerald frame. Card 3 RARE: blue sapphire frame. Card 4 EPIC: purple amethyst frame with small crystal spikes. Card 5 LEGENDARY: gold frame with sun rays at the top. Card 6 MYTHIC: crimson-pink frame with small flames. Card 7 CELESTIAL: white-gold frame with rainbow-cyan glow and a small star crown. Card 8: the BACK of a card, violet with a gold star-forge anvil emblem in the middle.
```

#### U2 - leaderboard set + locked sign
```text
Create ONE image, 1536x1024, a flat solid MAGENTA background (#FF00FF, no gradient). Separate Roblox game UI pieces, each with magenta space around it, no overlap, no text, no numbers, no letters anywhere. Stylised glossy mobile-game UI, thick dark outline, NOT a photo, no magenta in the art.
TOP: one wide empty LEADERBOARD PLAQUE, landscape 2:1, dark navy-violet screen inside a thick brass-gold frame with a small glowing star crest on top centre and a blank title banner across the top edge.
MIDDLE ROW: three ROW PLATES (long thin horizontal bars, 8:1): a GOLD one, a SILVER one, a BRONZE one, each with an empty round slot on the left end.
BOTTOM ROW, left to right: a gold 1st-place MEDAL with a star (blank centre, no number), a silver 2nd-place medal (blank), a bronze 3rd-place medal (blank), and a LOCKED SIGN: a dark violet plaque crossed by two iron chains with a big shiny gold padlock in the middle.
```

#### U3 - icon sheet (16 icons)
```text
Create ONE square image, 2048x2048, pure black background (#000000), an exact 4x4 grid of 16 separate game ICONS, each centred in its own cell with wide empty black space, no overlap, no text, no numbers, no letters. Chunky glossy Roblox simulator icon style, thick dark outline, bright gold / violet / cyan colours, small sparkles, same style for all 16, NOT a photo.
Row 1: 1. a big green glowing CHECKMARK in a round gold badge (done)  2. an EMPTY round gold badge with a dark inside (not done)  3. a small gold PADLOCK (locked)  4. a gold STOPWATCH (wait / cooldown)
Row 2: 5. a cyan SHIELD with a star (keep)  6. a red-orange circular RESET ARROWS swirl (lose / reset)  7. a glowing violet-black DARK MATTER orb with a ring  8. a purple glowing ESSENCE crystal
Row 3: 9. a bright SUPERNOVA star burst  10. a COMET with a cyan tail  11. a glowing blue STAR SHARD crystal  12. a glowing STAR CORE gem in a small gold setting
Row 4: 13. a gold TROPHY with a star  14. a CLOCK with a small moon (playtime)  15. a PLANET with a ring (bodies)  16. a gold STAR ANVIL (forge rolls)
```

## 2026-11-06 Galaxy Incremental - ChatGPT VFX texture prompts (all)

### Galaxy Incremental - ChatGPT prompts for every VFX texture

Done so far:
- **Sheet A** (sparkle, glow dot, ring, streak, shard, mote) → `Assets\vfx\A\`
- **Smoke flipbook** → `Assets\vfx\C\`

Claude cuts, centres and cleans every sheet, then exports a glow (additive) version and a white tintable (alpha) version.

#### 1. FLIPBOOK - Explosion burst
```text
Create ONE square image, 2048x2048, pure black background (#000000), divided into an exact 4x4 grid of 16 equal square cells (512x512 each). This is a game VFX FLIPBOOK sprite sheet: 16 consecutive animation frames of ONE stylised energy EXPLOSION BURST, read left-to-right, top-to-bottom.
RULES:
- The burst is perfectly CENTRED in every cell, same centre point in all 16 frames, never touching the cell edges (wide black margin).
- Frame 1: a tiny bright white-hot flash point. Frames 2–4: a fast bright flash expanding with sharp spiky rays. Frames 5–10: a round fiery burst with bright core, breaking into chunky stylised flame shapes and sparks flying outward. Frames 11–16: it breaks up into wisps and small embers and fades to nothing; frame 16 almost empty.
- Smooth, small changes between frames, same style and lighting in every frame.
- Colours: white-hot core, then bright yellow, then orange edges, stylised game VFX look (like Genshin / Roblox simulator effects), NOT a photo, no smoke column, no ground.
- No grid lines drawn, no numbers, no text, no other objects.
```

#### 2. FLIPBOOK - Electric arc
```text
Create ONE square image, 2048x2048, pure black background (#000000), divided into an exact 4x4 grid of 16 equal square cells (512x512 each). This is a game VFX FLIPBOOK sprite sheet: 16 consecutive animation frames of ONE crackling ELECTRIC ARC, read left-to-right, top-to-bottom.
RULES:
- In every cell the arc runs horizontally from the left side to the right side of the cell, staying inside the cell with a wide black margin top and bottom; same start and end points in all 16 frames.
- Each frame the jagged lightning path changes shape (zig-zag flicker) like real crackling electricity, with 1–3 thin side branches that appear and disappear; brightness pulses: frames 1, 5, 9, 13 brightest.
- Thin white-hot core line with a cyan-blue glow around it, small spark dots near the bends.
- Stylised game VFX look (like Genshin / Roblox simulator effects), NOT a photo.
- No grid lines drawn, no numbers, no text, no other objects.
```

#### 3. FLIPBOOK - Supernova flash (the hero moment)
```text
Create ONE square image, 2048x2048, pure black background (#000000), divided into an exact 4x4 grid of 16 equal square cells (512x512 each). This is a game VFX FLIPBOOK sprite sheet: 16 consecutive animation frames of ONE STAR GOING SUPERNOVA seen from the front, read left-to-right, top-to-bottom.
RULES:
- Perfectly CENTRED in every cell, same centre point in all frames, never touching the cell edges (wide black margin).
- Frames 1–3: a small bright star pulsing and shrinking slightly (charging). Frame 4: a blinding white flash with long thin 4- and 8-point light rays. Frames 5–9: a huge round shockwave ring of light expanding outward with a bright white-gold core and cyan/violet energy edges. Frames 10–16: the ring thins and fades, leaving soft violet-pink nebula wisps and tiny sparkles that fade out; frame 16 almost empty.
- Smooth changes between frames, same style in every frame.
- Colours: white core, warm gold, then cyan and violet edges (cosmic theme). Stylised game VFX look, NOT a photo.
- No grid lines drawn, no numbers, no text, no other objects.
```

#### 4. SHEET B - Magic and comet textures (single textures, not a flipbook)
```text
Create ONE image, 1536x1024, pure black background (#000000), a 3x2 grid of 6 separate VFX particle textures for a game engine, each centred in its own cell with wide empty black space around it, no overlap, no text, no labels, no grid lines.
STYLE: clean stylised game VFX textures (like Genshin Impact / Roblox simulator particles), bright glowing shapes with soft falloff into pure black, NOT realistic photos, no background objects; edges fade fully to black.
1. RUNE CIRCLE – a flat, perfectly round magic circle seen from straight above, thin gold rings with small star runes between them, glowing gold
2. LIGHT RAYS BURST – 12 thin straight light rays shooting out from a bright centre, uneven lengths, white core with gold glow
3. COMET HEAD – a bright round glowing ball with a short soft tail to the left, white core, cyan glow
4. COMET TAIL STREAK – a long tapered tail streak, wide and bright on the right end, fading to a thin point on the left, cyan to violet
5. GOLD COIN SPARKLE – a small shiny gold star-coin with a sharp 4-point twinkle on its edge
6. NEBULA WISP – a soft cloudy wisp of cosmic gas, pink and violet with a few tiny stars inside, soft edges
```

#### 5. SHEET D - Big moments (single textures)
```text
Create ONE image, 1536x1024, pure black background (#000000), a 3x2 grid of 6 separate VFX textures for a game engine, each centred in its own cell with wide empty black space around it, no overlap, no text, no labels, no grid lines.
STYLE: clean stylised game VFX textures (like Genshin Impact / Roblox simulator effects), glowing shapes with soft falloff into pure black, NOT realistic photos; edges fade fully to black.
1. BLACK HOLE SWIRL – seen from straight above: a perfectly black round centre with a bright swirling accretion disk spiralling into it, white-gold inner edge, violet and deep blue outer swirl arms
2. QUASAR BEAM – one straight vertical beam of light, very bright white core, cyan and violet glow, slightly wavy energy edges, fades out at the top and bottom
3. STAR SURGE WAVE – a wide soft ring-shaped wave of golden light (like a heat ripple), bright thin front edge, soft fading trail inside
4. CORE LIGHT RAYS – a fan of 6 soft wide god-rays spreading upward from a bright point at the bottom centre, warm white-gold
5. DARK PULSE – a round dark-violet energy ring with crackling darker edges and a faint glow, for a "reverse explosion" (suction) effect
6. STARBURST TWINKLE – a big 8-point star flare, long thin main points and short diagonal points, white core, rainbow tint on the points
```

#### 6. SHEET E - Rarity auras (single textures)
```text
Create ONE image, 1536x1024, pure black background (#000000), a 3x2 grid of 6 separate glowing AURA textures for a game engine, all IDENTICAL in shape and size, differing ONLY in colour. Each is a soft round glow ring with a few rising flame-like wisps and 4–6 tiny sparkles around it, centred in its own cell with wide empty black space, no overlap, no text, no labels, no grid lines. Stylised game VFX look (like Pet Simulator / Sol's RNG auras), edges fade fully to black, NOT a photo.
Colours (left to right, top row then bottom row):
1. COMMON – soft grey-white
2. UNCOMMON – green
3. RARE – blue
4. EPIC – purple
5. LEGENDARY – gold
6. MYTHIC – rainbow (red, orange, yellow, green, cyan, violet flowing around the ring)
```

#### Order
1. explosion
2. electric arc
3. Supernova flash
4. sheet B
5. sheet D
6. sheet E

When all are done, Claude writes the Claude Code prompt to replace every stock Roblox effect (#281) and to set up the flipbooks: 4x4 grid, OneShot, lifetime tuned per effect.

## 2026-11-06 Galaxy Incremental - Prompt - LUMI expressions + rank titles art

### Galaxy Incremental - Prompt: LUMI expressions + rank titles art

Art: `Celestial Incremental\Assets\lumi\`, `Assets\titles\`, `Assets\vfx\lumi\`.
- Made with ChatGPT on 6 Nov.
- The owner chose these to replace LUMI's single Blender render (changes #114).

```text
GALAXY INCREMENTAL – LUMI EXPRESSIONS + RANK TITLE ART. Quality over speed. Don't publish.

FILES (vault Celestial Incremental\Assets\):
- lumi\lumi_{happy,talking,excited,pointing,thinking,proud}_512.png (+ _128)
- titles\rank_{new_star,spark,flare,blaze,nova,supergiant}_512.png (+ _128)
- titles\plate_{new_star,spark,flare,blaze,nova,supergiant}_1024.png (empty banners, text goes on top)
- vfx\lumi\vfx_lumi_{halo,sparkle_trail,appear_poof,heart_star,pointer,twinkle}_512_add/_alpha.png
Upload everything to the P&L Studios XP group. Put the IDs in one config module (ArtIds). Nothing hard-coded anywhere else.

1. LUMI (tutorial card, #114):
- Replace the single portrait with the 6 expressions. Each tutorial step gets an expression field:
  - talking = default line;
  - pointing = "go to this board";
  - excited = a new unlock;
  - happy = step done;
  - proud = a big milestone (Supernova, Ignition);
  - thinking = a hint or tip.
  Pick a fitting one for all 20 steps and list them in the Progress note.
- Behind the portrait: lumi_halo, slowly breathing (2.6 s).
- When the card opens: lumi_appear_poof plus a short lumi_sparkle_trail.
- When a step completes: lumi_heart_star pops (0.6 s), then the next expression.
- Pointing steps: lumi_pointer floats toward the target board on screen.
- Reduced Motion: no poof or trail, the portrait just swaps.
- Phone: card x0.8, and the portrait stays at least 72 px.

2. RANK TITLES (#271, #290, #339, #396, #257):
- Over-head title + island name plate: the plate for your rank as the background, the rank emblem on the left slot, rank text on top.
  - Text: Luckiest Guy, white, dark outline. Size it to fit; never stretch the plate (9-slice the plate image with SliceCenter so long titles fit).
- Leaderboard: a small rank emblem before each name.
- Rank-up moment after a Supernova:
  - the new emblem scales in;
  - then the plate slides in;
  - sparkle_star burst;
  - the rising chime (#257 sound if it exists, otherwise flag it).
- Ignition titles and other special titles use the same plate system: pick the plate colour that matches the title's tier.
- Everyone's plates stay readable at 60 studs. Past ~140 studs, emblem only.

3. TEST + REPORT (stop after):
- Screenshots PC + 667x375 phone of: the LUMI card in each expression, each rank's over-head title, the island name plate, the leaderboard, a rank-up strip.
- The step → expression list.
- Checklist rows updated (#114, #257, #271, #339, #396, new rows for the expressions).
```

## 2026-11-06 Galaxy Incremental - Reply to Phase 2-3.1 report (Forge pacing, Black Hole)

### Galaxy Incremental - reply to the Phase 2 / 3.1 report (6 Nov)

Report (bot run 4): Ignition at 26.2 min, 22 Supernovas in 90 min. Nothing-new gap was 4.7 min up to minute 41 (target met). After that, gaps were 6-6.5 min plus one of 12 min (71.4-83.4). Forge rows Common to Epic were all done by 41.6 because about 47 Essence was saved up at Ignition. Black Hole 3.1 is built.

Decisions (Claude):
- **Forge: a + b, not c (yet).** Spreading the new cores out also fills the late gaps, because rows are no longer finished by minute 48. c speeds up the whole economy and the Black Hole timing, so it's only a fallback: x1.6 if a gap after minute 41 is still over 8 min after the rerun.
- b must not take Essence from saves that already have it (rule: never weaken what players own).
- Black Hole cost reset (costs count from the last Black Hole): approved.
- Black Hole sound: a Roblox Creator Store licensed sound (deep whoosh into a sub-bass boom), not pitched-down existing sounds. ChatGPT can't make audio.
- The 9 ugly UIs: Claude makes ChatGPT art prompts (frames, panels, checkmarks, plaques) after 3.2 is planned. Claude Code fixes the layout now: phone text at least 14 px, and empty states that say what to do.
- 3.2 Dark Matter tree: yes, after the on-screen checks below.

```text
GALAXY INCREMENTAL – REPLY TO YOUR PHASE 2 / 3.1 REPORT. Quality over speed. Don't publish.

1. FORGE PACING: do a + b. Not c for now.
- a: "new kind first" only for Common and Uncommon. Rare and up stay random.
- b: Ignition gives 3 Essence instead of 10. Do NOT take away Essence from saves that already have it.
- Rerun the bot to 120 min. Report the same table, plus every nothing-new gap after minute 41.
- If any gap after minute 41 is still over 8 min, apply c at x1.6 (not x1.5), rerun, and report both.
- Targets: Rare row 30-60 min after Ignition; Epic row not before ~90 min; the first Legendary core about when it is now.

2. BLACK HOLE 3.1: your cost fix (costs count from the last Black Hole) is approved.
- Before the reset, the confirm window shows clear KEEP / LOSE columns and the Dark Matter you'll get. Make it big enough on phone.
- Sound: pick a licensed sound from the Roblox Creator Store (deep whoosh pulled inward, then a sub-bass boom on the pulse). Keep the silence before the pulse. Upload to P&L Studios XP, ID in ArtIds.
- Measure the bot to Black Hole 1 (fast-forward is fine). The design target is about 2 hours. Report the real time. If it's over 3 hours, tell me the shard number that would give ~2 hours; don't change it yet.

3. THINGS NOT SEEN ON SCREEN YET: show me screenshots (PC + phone) of:
- the NEW CORE! pop + the NEW tag in the book;
- the JOIN GROUP prompt after a Supernova;
- the greyed FRIENDS chip (0/3);
- the x2 button on the RETURN screen (Offline x2 product 3728719049);
- a Mythic/Celestial roll message in chat;
- a badge being awarded on join.

4. UIs FROM YOUR LIST: fix the layout now, art comes later from me.
- Phone: no text under 14 px. Give UPGRADES and the BLACK HOLE window their own phone layout.
- Empty states say what to do: TREE info = "Tap a node to see what it does"; TOP SUPERNOVAS / PLAYERS NEAR YOU = show what's there plus "Be the first!" instead of empty rows.
- DAILY: not-ready buttons show the progress ("3/5") instead of "•••".
- Ignition sign: real check icons (use the existing ✓ icon style from the HUD if there is one; otherwise a simple drawn tick, not "[X]").
- List the asset slots that need art (frame, panel, plaque, check icon, locked-board sign) with sizes. I'll get the art made.

5. Then start 3.2 (Dark Matter tree). Plan first: list the nodes, costs and what each does before building.

TEST + REPORT (stop after 1-4, then send the 3.2 plan).
```

## 2026-11-07 Galaxy Incremental - Icon + 4 thumbnails (ChatGPT)

### Galaxy Incremental - icon + 4 thumbnails with the bacon hair (7 Nov)

Made by Claude in the owner's ChatGPT, chat "Create Roblox Icon".
- Attached to the first message: `GYM ARC\Assets\thumbs_nov\bacon_real_v1.png` (our real Bacon Hair Blender render) and `galaxy_art\render_system.png` (the game's low-poly planet style).
- Follows [[2026-11-05 PLAYBOOK - Roblox icon, thumbnail and logo recipe]] and the Galaxy shot list in [[2026-11-03 Thumbnail shot list (GYM ARC + Galaxy) from the art study]].

| # | Shot | What's in it |
|---|---|---|
| Icon | Face + supernova | Bacon face about 75%, bright white, supernova burst behind, 3 planets orbiting on a ring |
| T1 | Before → after | Tiny rock with one sparkle → big glowing island + star system, gold arrow, 4x "+1 PLANET" |
| T2 | Huge reward | Arms wide on the island, a giant star system, rainbow "1.2Qa/s" |
| T3 | Action | Diving at the camera, the supernova explodes behind, gold "SUPERNOVA!" |
| T4 | Curiosity | Clinging to the island edge, a black hole sucking in planets, 3x "???" |

All 4 thumbnails have the top-left corner left empty for a logo. **Galaxy has no logo yet** (next job), so upload without one or add it later.

Next:
1. The owner downloads the 5 images.
2. Claude checks them: the icon at 60 px, greyscale/contrast, the thumbnails at 384x216, the face brightness.
3. Claude adds the logo once it exists.
4. Upload: icon + all 4 thumbnails on the Home Page tab (thumbnail personalisation picks the best).

Prompts: see the chat. They are the recipe templates filled with the shot list above (bright white face, one colour scheme, not in the bottom 15%, top-left empty).

## 2026-11-07 Galaxy Incremental - Prompt - STAR DAIS arrow + black-box particles

### Galaxy Incremental: STAR DAIS arrow + black-box particles (owner screenshot, 7 Nov)

The owner's screenshot shows two problems:
- the "STAR DAIS" guide arrow floats to the right of the dais, pointing at empty floor;
- the sparkle particles show a dark square box on the light floor.

Rules: [[Lessons - Galaxy to +1 SHRINK (feel - sound, VFX, screen FX, lighting)]] (black boxes + GUIDE ARROWS).

```text
ADD TO THE LAUNCH-DAY LIST (do it right after the gold ring, before the lighting; both are quick):

A) GUIDE ARROW points at the wrong place. The tutorial's "STAR DAIS" arrow + label float beside the dais (to its right), pointing at empty floor, not at the glowing blue dais.
   - Fix ALL tutorial/guide markers (every step of LUMI's 20 steps, not just this one):
     - each marker is a BillboardGui with Adornee = the target part itself (or a centred attachment on the target model's bounding-box centre);
     - StudsOffsetWorldSpace = (0, targetHalfHeight + 3, 0), so the arrow sits directly ABOVE the target and points down at it;
     - no hard-coded world positions or offsets;
     - AlwaysOnTop on, with a gentle 0.5-stud bob.
   - Test: walk the tutorial steps 1-20 and screenshot each marker from the spawn. Every arrow must point exactly at its target.

B) BLACK-BOX PARTICLES are back. The sparkle ParticleEmitters near the Star Dais show a dark square behind the sparkle on the light floor.
   - Find every ParticleEmitter / Beam / Trail in the game and list its Texture + LightEmission + Transparency.
   - Any texture that's an `_add` (black background) version needs LightEmission = 1. Better: switch it to the matching `_alpha` version (processed, noise-floored) from Assets\vfx\.
   - Any texture with no `_alpha` version: tell me and I'll process it.
   - Add a check script (Tools/VfxTextureAudit) that fails on any emitter using a texture not in the approved `_alpha` list, or an `_add` texture without LightEmission 1. Run it until it's clean.
   - Proof: close-up screenshots of the sparkles over the LIGHT floor and over the dark sky, before and after.
```

## 2026-11-07 Galaxy Incremental - Prompt - gold ring through boards

### Galaxy Incremental: gold ring cuts through the boards (owner screenshot, 7 Nov, launch day)

Owner: "the golden ring is colliding with the boards". In the screenshot, the gold orbit/rim ring around the island passes through the CONSTELLATION TREE and INFO boards (in front of their frames and titles) and the BODIES board.
Rules: [[Map placement rules (every game)]] (5 = no objects inside each other; BOARDS ON ISLANDS), [[Lessons - Galaxy to +1 SHRINK (feel - sound, VFX, screen FX, lighting)]] (BOARDS).

```text
GALAXY INCREMENTAL – GOLD RING GOES THROUGH THE ISLAND BOARDS (launch-day bug, do it FIRST, before lighting/music/pads; it's quick).
Owner screenshot: the gold ring around the island (the brass orbit/rim ring at about board-title height) cuts through the CONSTELLATION TREE, INFO and BODIES boards: it sits in front of their frames and crosses their titles. This happens on every island.

1. Find the ring (its name/model, size, CFrame, and which script builds it per island and per tier: does it grow with the island?).
2. Fix it so it NEVER touches a board, on every island and at every tier/size. Pick the cleanest of:
   a) Lower the ring below the boards' bottom edge (it reads as the island's rim/orbit at the ground);
   b) Make its radius bigger than the board ring, so it passes BEHIND all boards (boards stay at their BoardPlacer spots, don't move them);
   c) If it's an orbit path for bodies, keep the orbit but tilt/raise it above the board tops.
   Do NOT move or shrink the boards: they are placed by BoardPlacer and MapAudit-clean.
   If the ring is just decoration and none of a-c looks good, remove the part of it that crosses the board side.
3. Also check: any other ring, rail, orbit body or beam that moves (bodies orbiting) must never pass in front of a board face. Moving orbit bodies get the same clearance.
4. MapAudit: OVERLAP missed this. Fix it so ring/hollow/mesh parts are checked with real geometry (workspace:GetPartsInPart with the actual part, or raycasts sampled along the ring), not bounding boxes. Add a FACECLEAR check: a 5x5 raycast grid from 6 studs in front of each board face to the face. Any hit = error.
   Re-run it on every island size until it's clean.
5. Proof: screenshots from the island spawn at eye height (like the owner's shot) on a small and a big island; the MapAudit output.
Report in 5 lines. Don't publish.
```

## 2026-11-07 Galaxy Incremental - Prompt - hype music

### Galaxy Incremental: hype music (owner, 7 Nov, launch day)

Owner: "music should have more hype, rn it feels depressing".
Research used: [[Playbook notes - Sound and music]] (sections 2 + 3: licensed partners APM / Monstercat in the Creator Store, the music bus at 0.3-0.5 under SFX, ducking, 1-3 loops per zone, LoopRegion, Play(atTime) on bars, UI sounds in the music's key, music must not restart on respawn) and [[2026-11-01 Supernova Incremental - SFX plan (ultra quality)]] (buses: Music 0.4, SFX 1.0, UI 0.8, Ambience 0.3).
Rule: [[Lessons - Galaxy to +1 SHRINK (feel - sound, VFX, screen FX, lighting)]] (SOUND).

```text
GALAXY INCREMENTAL – HYPE MUSIC. The owner says the music "feels depressing". Do this AFTER the lighting fix (lighting → music → step-on pads). Report by 8:15 AM MMT (01:45 UTC) with whatever is done; don't publish.

1. Find the current music: list every track id, where it plays and its volume. Read Roblox Playbook\Research notes\Playbook notes - Sound and music.md, sections 2 and 3.
2. Replace the main music with UPBEAT tracks. Use only Roblox Creator Store audio from the licensed partners (APM Music / Monstercat), never community uploads.
   - Style: energetic electronic / synth-pop / "space adventure" with a clear beat, 115-140 BPM, a major or bright key, no vocals.
   - Feel: hype and happy, like a simulator or tycoon lobby, not slow ambient pads, sad piano or minor drones.
   - Pick 4 main tracks for a playlist:
     - shuffle them with a 2 s crossfade;
     - never restart on respawn;
     - use LoopRegion to skip long intros.
   - Special moments:
     - 2x Stardust EVENT: a higher-energy track while the event runs.
     - Supernova / rank-up: the music ducks for the stinger, then comes back in on the next bar.
     - Black Hole area: it may be darker, but ONLY while the player is there, then back to the playlist.
3. Mix (keep the existing bus setup or add one):
   - Music 0.4, SFX 1.0, UI 0.8, Ambience 0.3;
   - music ducks 4-8 dB under big stingers (about 80 ms attack, 1 s release);
   - quieter (0.25) while a shop/window is open.
   - Make sure the Music toggle in Settings still works.
4. Check that the UI click/claim/buy sounds don't clash with the new tracks' keys. If they clearly clash, pitch the UI sounds to fit.
5. Listen test: play 5 minutes on PC (headphones) and on a phone speaker. The SFX must be clearly louder than the music, and nothing may clip.
REPORT: the old vs new track ids + names + BPM, where each plays, the bus values, and anything left for after launch.
```

## 2026-11-13 Galaxy Incremental - Icon + thumbnails v2 (split face, dark violet grade)

### Galaxy Incremental: new icon + thumbnails v2 (13 Nov, night autopilot)

Owner (12 Nov, 23:56): "lets fix galaxy incremental thumbnail and icons first, they suck so much rn".
Followed: [[2026-11-05 PLAYBOOK - Roblox icon, thumbnail and logo recipe]] and the skill roblox-icon-thumbnail. ChatGPT chat: **"Create Space Roblox Icon"** (owner's ChatGPT).

#### Why the old set sucked (measured, recipe grade tests)
| Old file | Mean (target 0.25-0.32) | Near-black at small size (target 40-50%) | Main hues (target 2) |
|---|---|---|---|
| galaxy_icon_512 | **0.46** (washed out) | **29%** | **5** |
| thumb1 before/after | 0.39 | 37% | 3 |
| thumb2 reward 1.2Qa/s | 0.41 | 33% | 4 |
| thumb3 supernova | **0.52** | **23%** | 3 |
| thumb4 black hole | 0.34 | 45% | 4 |
- The old icon IS the "left" icon from the 9 Nov test: the one that got ~23x fewer clicks. It shows a bright bacon on a bright rainbow starburst, with no story and no dark.

#### Reference check (live top incrementals, 13 Nov)
- The biggest new games show bacon + a story, in one colour family:
  - Depth (20k) and Cut a Rock (16k): the action plus the reward;
  - +1 Venom (24k): a split-face transformation;
  - Tap REBORN (41k): a big creature.
- Letter icons ("NI" Noob Incremental 5k, "RI" Regrowth 2.5k) belong to older games whose fans know the letters. A new game needs the hook.
- **Owner asked whether we need a "GI" letter logo icon like Regrowth/Noob → no for the main icon. A "GI" icon could be a cheap third A/B option later.**

#### New set (in the owner's Downloads → move to `Celestial Incremental/Assets/thumbs/v2/`)
| File | What | Grade (mean / black / white / corners / hues) | Verdict |
|---|---|---|---|
| galaxy_icon_v2_A_splitface.png | The GYM ARC 23x-winner composition: left = normal bright bacon, right = bacon turned into a living galaxy (black starry skin, violet nebula, blazing white star eye, cyan crack edge). Face brightened in code (face mask +55% toward white) | 0.22 / 64% / 8.2% / 0.017 / violet + cyan | REJECTED by the owner (13 Nov 00:17): "doesnt make sense" (he never turns into a galaxy in the game) |
| **galaxy_icon_v2_C_starsystem.png** | Amazed bacon (white face, lower left) looking up at what he grew: his little rock island with a huge blazing star and 3 planets on rings rising from it. Shows the real loop (tiny rock → star system) | 0.29 / 50% / 7.9% / 0.028 | REJECTED by the owner (13 Nov 00:20): "dont look good, u forgot the research" |
| **galaxy_icon_v2_D_supernova_plus1.png** (raw: galaxy_icon_v2_D_raw.png) | THE RESEARCH SPEC (What the owner clicks + front page icons): extreme close-up, awed/worried bacon face breaking the frame, his little low-poly island's star swelling into Supernova, a huge "+1" top-left, warm gold against dark blue. Graded in code (face kept, gamma 1.25, vignette) | 0.37 / 44.5% / 12.3% / 0.07 | **USE: main icon** (ChatGPT chat "Create Roblox Icon", 13 Nov) |
| galaxy_icon_v2_B_planet.png | Bacon holding a tiny planet about to go supernova | 0.27 / 52% / 6.3% / 0.006 | Backup only: the face came out pink and the story is weaker |
| galaxy_thumb_v2_1_supernova_1-2Qa.png | Bacon dives at the camera, his island + a star going supernova behind him, huge "1.2Qa/s" (the ad creative that scaled best) | 0.30 / 56% / 13.9% / 0.018 / one violet family 81% | **USE: thumbnail 1** (no logo: the number fills the top) |
| galaxy_thumb_v2_2_blackhole.png | Bacon clings to his island's edge while a black hole (cyan ring) sucks in planets, "???" | 0.26 / 61% / 9.5% / 0.05 | **USE: thumbnail 2** (logo top-left optional) |

#### Still to do
1. **Owner:** move the 4 files from Downloads into the vault folder above. Or connect the Downloads folder in the Claude app so Claude can do it.
2. Upload: Creator Dashboard > Galaxy > Places > Thumbnails.
   - Icon = D (supernova +1).
   - Home page: thumbnails 1 + 2, plus keep the old "1.2Qa/s" one 2-3 days as a baseline.
   - Then judge by click rate in the ads / the experience page.
3. Next thumbnails, same chat, "same exact style":
   - #3 your island built up with pads (before → after);
   - #4 the Forge roll.
   (Growth plan order.)
4. Ads: run the new icon A against the old icon for 5,000 impressions each. Judge on cost per PLAY, not click rate.

#### Prompts used (same chat, one try each)
- Icon A: the recipe icon template + "Image 2 is my best-performing icon (GYM ARC icon_chatgpt_v6_pink): copy its composition EXACTLY, only the theme changes to SPACE". Attachments:
  - `GYM ARC/Assets/thumbs_nov/bacon_real_v1.png`;
  - `icon_chatgpt_v6_pink.png`.
- Then icon B, thumb 1 and thumb 2, all as follow-ups with "same exact style, grade and darkness". The full text is in the chat.


#### Note on the thumbnails (13 Nov 00:25)
Thumbnails 1 and 2 use the invented violet scheme, not the research's warm gold + dark blue. The shot list also says search image #1 should be the BEFORE → AFTER island (bare rock vs glowing system). Redo them in the "Create Roblox Icon" chat, matching icon D: #1 before/after, #2 1.2Qa/s, #3 Supernova, #4 the Sector 2 gate "???".
