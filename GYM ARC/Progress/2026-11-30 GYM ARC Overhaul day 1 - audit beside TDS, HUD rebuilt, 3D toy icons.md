# 2026-11-30 GYM ARC overhaul, day 1: audit beside TDS, HUD rebuilt, 3D toy icons

Saved as place v2317 (not published). Earlier saves: v2246, v2252, v2259, v2262, v2267, v2270, v2285, v2287, v2292, v2297, v2299, v2301, v2304, v2305. Plan and rules: `GYM ARC/Overhaul/00 Overhaul bible - why it looks bad and the one direction.md`. Reviewer answers: `GYM ARC/Overhaul/01 Reviewer critiques 30 Nov ...md`. Images: `GYM ARC/Review/2026-11-30 overhaul audit/`.

## Why
Owner, 30 Nov: the whole game looks bad and is boring, and piece-by-piece polish hasn't changed that. He wants a TDS-style overhaul: "u can change any thing in the game, it just needs to be perfect", "never have placeholders too", cover what he doesn't mention, and 10/10 from both reviewers on everything.

## The finding
Our HUD and store beside real TDS frames, blunt critique with no scores, from ChatGPT and Gemini. Both: **the game looks like separately designed UI parts on a map, not one game.** The earlier 10/10 reviews graded our work against itself. Reviews now always put ours beside a real top-game frame and ask "what looks amateur" before any score.

## HUD scores (ours against TDS's lobby HUD)
| Round | What | ChatGPT | Gemini |
|---|---|---|---|
| r1 | This morning's HUD | 5.8 | no score asked |
| r2 | New tiles, navy, 3D icons | 7.6 | 5.5 |
| r3 | Quieter tiles, one card, height bar | 8.6 | 6.5 |
| r4 | Objective card, height bar v2, 2 x 2 drawer, invite card | 9.1 | 7 |
| r5 | Boost tiles, bigger green button, HEIGHT / NEXT labels | 9.3 | 7.5 |
| r6 | Real boss portraits, phone layout, event as the objective card | 9.7 | 8 |

Not 10/10 from both yet. At r6 ChatGPT says "Freeze the HUD. Do not spend another round inventing cosmetic improvements" and puts the last 0.3 on validation: a real phone, maximum active boosts, and animation and card-switch timing in motion. Its three small visual asks went in after the review (see Round 6 below) and have not been re-scored. Gemini (8, "nothing got worse") still asks for:
- one badge rule on the left rail;
- a more expressive progress track;
- tighter button proportions on the card.

## Round 6 (saved as v2285, then the final save)
- **Boss portraits:** all nine story bosses. Each is a copy of the boss's in-game body, shot in Play on a flat key wall (magenta; green for Ruby and Onyx), cut out onto a navy tile with a navy outline. Script and sources: `GYM ARC/Art/BossPortraits/portraits.py`, `raw/`, `out/`. Ids: `Config/UI.BossPortraits`. The objective card shows the portrait for a boss goal.
- **The event chip is gone.** While the MEGA GIFT LIFT is gathering or on, it is the objective card: gift icon, "Starts in 0:36", one green "GO TO LIFT". `MegaLiftClient` sets the player attribute `MegaLiftCard`; `NextGoalClient` reads it. The boss goal comes back when the event ends.
- **Phone layout checked at 844 x 390** (Studio's `TestPhoneSize`): five tiles at 47 px, the top bar complete, the card and the drawer fit. The height bar switches to one slim row with its HEIGHT / NEXT labels on screens under 460 units tall, so it no longer covers the player.
- **Height bar:** 264 wide, bigger values, a brighter fill, a wider and taller track.
- **Boost tiles:** 16% bigger.
- **Fonts settled:** Montserrat for display (`Display`, `Section`, `Number`), Builder Sans for small words and sentences (`Label`, `Chunky`, `Text`). The bible's Type section says so.
- **Top bar:** the POSING SHOW pill uses its short "SHOW 0:27" label below 1400 px wide, so the settings gear stays on screen.

### How the portraits are shot (for the next boss)
1. In Play, clone the boss model into a folder outside `Workspace.NPCs`, strip scripts and billboards, anchor its root, and move it high above the map.
2. Reset every `AnimationConstraint.Transform`; turn the shoulders out 16 degrees.
3. Force the full-detail look: base limbs, torso and head transparent; every `MuscleMeshes` part visible except the lower-leg joint fills.
4. If the boss's gym is locked for the test account, first park a Scriptable camera 14 studs in front of him until his muscle meshes show. The game's detail check uses the camera position, not the player's.
5. A matte key wall 16 studs behind, one soft point light in front, FOV 24, camera far enough that the game doesn't fade him.
6. `screen_capture` with `camera_position` and `look_at_position`, then `portraits.py`.

## Store rebuild (bible step 5, saved v2292 to v2305)
The product pictures are the owner's own icons, so they stayed. Everything around them was rebuilt in `StarterPlayerScripts.StoreClient`. Images: `compare_store_r1..r5.jpg`, `before_after_store.jpg`, `store_r5_pc.jpg`, `store_r4_phone.jpg`, `store_final_phone_two_products.jpg`.

### Store scores (ours against TDS's store)
| Round | What | ChatGPT (TDS 9.0) | Gemini (TDS 7.5) |
|---|---|---|---|
| start | This morning's store | 5.8 | not asked |
| r1 | Rings off, bigger pictures, white selected edge | 7.2 | 5.5 |
| r2 | Navy cards, one green buy button, price rows, footer links | 8.6 | 7.0 |
| r3 | Centred short row, colour glow, slot badges, pack lines, equal tabs, HUD and toasts step aside | 9.4 | 8.0 |
| r4 | Left-aligned pack lines, picture sizes matched, calmer detail picture | 9.7 | 8.5 |
| r5 | Price back on the picked card, plain close button, full-height single row | 9.8 | 9.0 |

Both rate our store above TDS's. Neither gave 10. After r5 I fixed the one visible item both named (a two-product row looked stretched: now 75% height, centred); that fix is verified in Studio but not re-scored. ChatGPT's last 0.1 is validation it cannot see in a screenshot: a real phone, the purchase flow, owned states. Gemini still calls the picked product "shown twice" (it is the detail of the picked card; ChatGPT froze that design).

### Every detail changed
- **Cards:** one navy card for every product (`#223653`, edge `#3C5474`, a `#0C1424` lip). The product's colour is a soft glow behind its picture, 85% of the card's width. No rings, no coloured card faces, no shade strip.
- **Picked card:** lighter face `#304867`, yellow edge 2.5 px, a 1 px inner top highlight. It keeps its price.
- **Price rows:** Robux icon + number in the Number font. No button on a card. OWNED is green.
- **Picture sizes:** VIP +10%, Aura Pack +9%, 2X Coins +8%, the trainer passes +6%, grown from the top edge so the tops line up.
- **Badges:** `+1 SLOT` on Extra Trainer and `4TH SLOT` on 4th Trainer (they share a picture).
- **Layout:** up to eight cards are placed by hand in two rows, a short row centred (4 + 3 on PASSES, 3 + 2 on BOOSTS). Seven or eight go four across with no scrolling. One row only = cards 75% of the height. More than eight fall back to the scrolling grid with the next row peeking in.
- **Detail panel:** plain navy `#1C2D47`, 226 wide. Picture smaller with air above it; BEST SELLER is a flat yellow pill right above the name. It lays itself out from the window's real height and from the text: a pack gets a smaller picture and more lines.
- **Pack text:** a yellow first line (`FIRST DAY ONLY`, `BACK FOR N DAYS`, `BEST BOOSTS IN THE GAME`) and four short left-aligned lines of what is inside. No countdown and no made-up "was" price, as before.
- **Buy button:** green (`Go` style) with the Robux icon and price. One per window.
- **Footer:** `OTHER SHOPS` label, then COACH DEX (whistle icon) and PUMP SHOP (shaker icon) as flat links with a chevron.
- **Window:** 760 wide; 342 high at its smallest so a phone keeps a margin, growing to 404 where the screen has room (`maxHeight`).

### Kit and system changes that reach every window
- `Kit.Modal`: the title is upright Montserrat ExtraBold with no outline; the window re-measures the screen each time it opens (it had stayed at its smallest height when the first measure ran before layout).
- `Kit.Tabs`: every tab at least 66 wide; inactive tabs are slate `#263C57` with `#C3D3E8` words (`Theme.Gradients.Flat`, `Theme.ButtonText.Flat`).
- `Kit.CloseButton`: one navy face, one border, a white X, 42 units (44 px on a phone).
- `Theme.Alpha.Backdrop` 0.82 -> 0.62: a darker scrim behind every window.
- `UIBus.TopClaim(name, priority, quiet)` and `UIBus.TopBusy(except)`: a toast now holds the top of the screen while it shows, so a card waits for it (quiet = the MENU drawer stays open).
- `Notify`:
  - with a window open, only a toast that answers the player's own tap shows (pushed within 2.5 s of an input, or key `purchase`); the rest wait in order until the window closes;
  - a toast leaves when a window opens over it;
  - a second line gets its own measured width, and wraps onto two lines in a taller card when it is too long. "Beat Benny at arm wrestling to open..." is no longer cut.
- `DailyClient`: the streak card hides under a window or a moment.
- `StarterPackClient`: the DEAL tag hides while a window is open (it poked in from the screen edge).
- `ActiveBoostsClient`: the boost row hides while a window is open.
- `SideMenu`: the toy icons start loading when the module is required (the tiles were blank for the first seconds).
- `StoryClient`: the chapter card waits until no window is open.

### Found while testing, not fixed yet
- The trainer follower still overlaps the player as a see-through yellow figure (seen again at phone size).
- The owner's AUTO REP and VIP pictures are cropped at the bottom to hide their baked words, so the ring looks cut.
- Where the policy check gives no answer in 8 s, the paid random items and the COINS tab are hidden. That is the existing rule, not a bug; the two-product layout covers it.
- The Starter Pack's final, shorter wording was not captured: the policy check hid the pack in the last runs. The layout it uses was checked at phone size with the round 4 wording.
- The plain close button is now in every window; I only looked at it in the Store. No errors in the console at startup.

## Boss shot and story lines (saved v2307)
Two items the revamp session passed on, both in `StarterPlayerScripts.StoryClient`. Images: `benny_shot_wide_after.jpg`, `benny_shot_close_after.jpg`, `story_line_one_at_a_time.jpg`.
- **Benny's intro shot (every boss shot):** in some runs the player's back filled the frame and hid the boss. The wide frame now sits on the side away from where the player stands, and if the player is still within 3.5 studs of the line from the camera to the boss, their own body is hidden for the shot and comes back after. Checked with the player placed where the camera used to be: the wide frame and the close-up are both clear.
- **Story line under the roll card's quote:** a story line now waits while the trainer reveal card is up.
- **Story line over the daily streak card:** a story line holds the top of the screen while it shows (`UIBus.TopClaim("StoryLine", 3, true)`), so the streak card, invites and toasts step aside and come back after.
- **The same words twice:** a spoken line showed in the top caption and again in a bubble over the speaker, where it covered name tags. The caption names the speaker, so the bubble is gone.
- **Studio-only test hook:** `StoryClient.TestStoryShot:Fire(who, text)` plays a boss shot, to check its camera. It exists only in Studio.

Not checked: the other eight bosses' shots (same code), and the shot on a phone-size screen.

Seen in these runs, not fixed:
- The trainer reveal card shows an empty picture for a moment while the trainer's image loads.
- Another gym-goer can stand at the edge of the wide frame.

## Finish pass after "it looks like a placeholder GUI" (saved v2310)
Owner, 30 Nov, on the rebuilt UI: "if u take a look at our new UI, it looks more like a placeholder GUI." He was right: the reviewers' advice was all subtraction and the result was flat navy boxes with hairline borders. The scores above (9.8 / 9.0) are for that flat version and do not count as approval. Image: `before_after_finish_pass.jpg`.

What changed, on PC and phone size:
- **Store cards:** a top-lit face in the product's colour falling to deep navy, an edge in that colour (2 px), a gloss band, an inner highlight ring, a lip in the colour's dark shade, a stronger glow behind the picture.
- **Prices:** in a dark pill with an edge in the product's colour.
- **Picked card:** a 3.5 px yellow edge and a brighter face.
- **Detail panel:** the product's colour again as a dark gradient with a coloured edge.
- **4th Trainer:** orange like Extra Trainer (it had no colour and came out grey).
- **Close button (every window):** the kit's chunky red button with a white X.
- **Footer links:** the kit's chunky quiet buttons, with the toy icons and a chevron.
- **HUD tiles:** each tile wears its own colour again (face tint, edge, lip), as the owner asked on 13 Oct.
- **Height bar:** a clear blue edge.

Kept from the rebuild: the layout, one buy button, price rows, centred rows, slot badges, pack lines, and the rule that toasts and the HUD step aside under a window.

Not re-scored by the reviewers, on purpose: the owner's eye is the test for this. Not touched yet: the inactive tabs (flat slate, the owner's 14 Oct rule), the objective card, the top bar pills, toasts, and every other window's cards (Inventory, Trainers, Stats, Daily, Pump Shop).

## Snow inside the gyms (saved v2308)
Owner, 30 Nov, with a screenshot: "snow terrain is in the building". The Winter Yard's snow terrain reached 4 studs past the gyms' yard-side walls. Removed 489 snow voxels: everything from 2 studs outside the wall inward, for the Starter and Pro gyms (wall at z -90) and the Powerlifting gym (wall at z -97). Other terrain under the buildings was left alone. Checked: no terrain above the floor inside any of the three gyms, the corner in his screenshot is clear, and from the yard the snow still meets the wall. Image: `snow_removed_starter_gym_corner.jpg`.

## Button recipe from UI designers' videos (saved v2311)
Owner, 30 Nov, after the finish pass: "it still looks placeholder GUI, especially the buttons. why dont u take a look at the reference from Roblox UI Designers in youtube?" I watched his video and four more; the research note is `Roblox Playbook/Research notes/2026-11-30 Roblox UI designers on YouTube - what finished buttons look like/`. Image: `before_after_button_recipe.jpg`.
- **Every kit button:** a hard lighter band across the top of the face, then the face, then the lip (`Theme` `gradientFor`).
- **Green go / buy buttons:** a 3 px dark outline (they had a thin grey one).
- **Quiet buttons (NOT NOW, CLOSE, footer links):** a clear blue button with a 2.5 px dark outline; no hairline frame, no thin gold line.
- **Inactive tabs:** a dark outline.
- **Button words:** a thicker dark stroke on white words.
- **Store prices:** green tags with a lighter band and a dark outline.
- Checked on PC in the Store, the trainer reveal bar, the runway invite and the objective card. Not checked at phone size (no layout changed), nor in the other windows.
- Old Theme: `ServerStorage.Theme_BeforeButtons30Nov`.

## Frames, and the buttons the kit missed (saved v2313)
Owner, 30 Nov, on the button pass: "this is better but theres still placeholder looking buttons & frames". Image: `before_after_frames_recipe.jpg`, `store_frames_recipe_phone.jpg`.
- **Every kit frame (`Theme.Surfaces`):** windows, HUD cards, cards, wells, pills and chips now have a solid dark outline (2.5 to 3.5 px; it was a thin, partly see-through line) and a lighter inner rim; window and card faces are brighter at the top.
- **Window header:** every window's title and tabs sit on a lit header plate with a dark edge (`Kit.Modal`, `HeaderPlate`).
- **"Chrome" buttons:** the kit's second button path (the starter pack's price button and the dark HUD chrome buttons) now uses the same banded face and a 3 px outline.
- Checked on PC: HUD, MENU drawer, Store, Inventory, Trainers, the trainer reveal, the runway invite. Checked at phone size: Store (the Starter Pack's final wording fits).

Found in this pass, not fixed:
- **Trainers window:** the close button sits on top of the EVOLUTIONS button at the right end of the header row (`trainers_window_close_overlaps_evolutions.jpg`). The row is too tight for its pills.
- The MENU drawer, the boost tiles at the bottom left and the height bar's track are still plain.
- The Daily, Stats, Settings, Crew, Pump Shop and Christmas windows were not opened in this pass; they take the same kit frames and buttons.

## Drawn icons and liquid glass (saved v2317)
Owner, 30 Nov, in order: the HUD icons "look fake" (a bicep built from a ball and a tube is not an arm); he doubted the icons were ever rated 10/10 and asked whether the reviewers had studied what icons should look like; "the blue accent looks weird"; "black + transparent + some vfx art + animations + motion vfx + sfx would go better"; "glass like iphone's liquid glass & tds liquid glass design are good". Images: `icons_study_r1.jpg`, `icons_study_r2.jpg`, `hud_icons_drawn_sheet.jpg`, `before_after_black_glass.jpg`.

### The icon study
The icons had never been reviewed by themselves, only as part of the HUD. Both reviewers studied three reference HUDs first, then judged ours: ChatGPT 7.2/10 for the set (reference B 9.0), Gemini 5.0/10. Both: blue icons on blue tiles merge into one mass; facets read as noise at 48 px; the art looks like props, not interface icons.

### What changed
- **HUD icons:** twelve drawn icons of the real objects (shop bag, whistle, backpack, chart, menu squares, flexed arm, DNA, bodybuilder statue, three people, shaker, tank top, clipboard), generated in Gemini with the owner's own shop icons as the style reference, cut out with a dark outline. Files and scripts: `GYM ARC/Art/HudIcons/drawn/`. Gemini's re-score: 8.0 to 9.0 per icon. ChatGPT's re-score was not read before the direction changed.
- **Whole kit to liquid glass:** every surface is black and see-through with a soft dark edge and light on its top rim (`Theme.Colors`, `Theme.Alpha`, the three sheens, `Theme.Surfaces`); 175 hard-coded navy colours in 39 UI scripts went to black; quiet buttons are graphite; the window header plate is dark glass.
- **HUD tiles:** black glass with a light top rim. The reviewers' per-tile colour table is kept in `Config/HudIcons.TileColorsStudy` for reference but not used.
- **Motion and sound on the tiles:** each icon floats and tilts a little, a light band sweeps across the tile every 6 to 11 s, hover pops the icon with a tick. Still under reduced motion.
- **Top bar (his third screenshot):** the pills ran into each other and the SHOW pill's left end was cut flat, because the words were too long for the screen. On a narrow screen the show pill is now the trophy and the time alone; the pills are separate again.
- **Boss portraits:** recomposited on a black glass tile (`BossPortraits/portraits.py`; the navy version is `portraits_navy.py`).
- Old copies: `ServerStorage.Theme_BeforeBlack30Nov`, `HudIcons_BeforeDrawn30Nov`, `SideMenu_BeforeDrawn30Nov`.

### Not done
- The top bar icons (coin, candy cane, trophy, gift, calendar, gear), the boost icons and every other small icon are still the old block models. They need the same drawn treatment.
- Motion and sound are only on the HUD tiles so far. Windows, cards, the objective card and the top bar are still static.
- The Store and the other windows were not re-checked after the glass change; phone size was not re-checked.
- Seen twice in these runs: after the Benny scene the camera sat inside a brick pillar by the spawn, so half the screen was wall (`hud_liquid_glass_pc_camera_in_wall.jpg`). That is a spawn / camera problem in the world.

## Painted liquid glass, TDS tiles, own leaderboard, new trainer cutscene (saved v2325, then v2330)
Owner, 30 Nov, a run of messages while he watched the Studio: "where is liquid glass here? ... the background gets blurred in tds ... those gradients ... the buttons are good too", "these buttons look placeholder", "the RARE and CLOSE button looks placeholder", "FREE 1000 coins and DEAL looks placeholder. the icons look to realistic. GO TO BENNY and I'M IN and NOT NOW looks placeholder. the last pic have no liquid glass", "dont just let chatgpt rate it, let it make the work better and not just judge", "those icons like benny dont have good lighting", "in tds, they put the settings and stuff with an icon on the top right, i like that. and also the leaderstats in tds is a custom made one", "trainers menu should look like that and shop too", and the cutscene video with "our cutscenes rn are bad ... for voice, we can use fish audio".

Images (Review folder): `hud_liquid_glass_v2325_pc.jpg`, `store_liquid_glass_pc.jpg`, `trainers_liquid_glass_phone.jpg`, `roll_card_jelly_buttons.jpg`, `cutscene_1_floor_hold.jpg`, `cutscene_2_landing.jpg`, `cutscene_4_eyes.jpg`.

**ChatGPT made the target, not a score.** I gave ChatGPT our HUD and the owner's TDS references and asked for a paintover, then its build recipe. Files: `GYM ARC/Art/UIKit/chatgpt_mock_hud_1.png`. Chat: https://chatgpt.com/c/6b0d1cda-9b4c-83ec-801c-9c0fe7a6f436 . What it drew: jelly pill buttons with a real gloss, black glass with light caught on the rim (white on top, a warm corner, a cool corner), a shine wedge in a corner, a lit boss portrait.

**Why every earlier button read as placeholder:** they were code gradients and strokes. Those cannot draw a gloss, a rim light or an inner shade. Fix: painted 9-slice overlays laid over a frame that keeps its own colour.
- `GYM ARC/Art/UIKit/make_kit.py` renders three images (144 x 128, corner 32 px, SliceCenter 48,32,112,96): `gloss` (buttons, tags), `glassrim` (glass with the warm and cool corners), `glassrim_white` (tiles, cards; can be tinted). Ids: gloss 113931377743124, glassrim 130715012877925, glassrim_white 108106125048354.
- The rule that keeps one image right on any size, a full pill included: nothing changes along x between the side slices, and nothing changes along y between the top and bottom slices. The script asserts it. In Roblox `SliceScale = min(corner / 32, width / 80, height / 64)`.
- `Theme.Overlay(gui, kind, parent, z)` adds it. Every button gets `gloss` (`Theme.SetButtonStyle`), every glass surface gets the rim (`Theme.SetPiece`), `GlassClient` uses it on every other dark frame.
- Buttons: one smooth body gradient, a dark edge in the button's own colour, a full pill (`Theme.Corner.Button = UDim.new(0.5, 0)`). Green `#6CF04A -> #0C8E28`, cyan `#5CD6FF -> #0A68D6`.

Each fixed detail:
- **Icons:** the matte, chunky TDS-style set is wired (11 tiles, coin, gift, calendar, gear, trophy, backpack, arm, shaker, cart, crew, quests). The realistic set is in `Art/HudIcons/drawn/realism_v1`.
- **Boss portraits:** the nine drawn busts, relit: warm key from the upper left, cool rim on the right, a lit teal backdrop with a vignette, a soft glow behind the head (`Art/BossPortraits/drawn_portraits.py`, out `drawn_lit/`).
- **Top-right tiles (TDS):** TOP, XMAS, DAILY, SETTINGS are small glass tiles (icon + word), the same tile as the left menu (`SideMenu.MakeTile`, `TopBar.AddPill`). They are ours, not TopbarPlus. The POSING SHOW timer pill moved to the left pills.
- **Own leaderboard:** Roblox's player list is off. The TOP tile (or Tab) opens a glass panel: rank, head, name, Strength, strongest first, your row in gold (`LeaderboardClient`).
- **Height card:** black glass with the painted rim; its track is a dark groove with a lit rim.
- **RARE pill:** a jelly tag in the rarity colour with a white word. The trainer card itself stays solid (a card is not a pane).
- **Store:** cards keep the TDS gradient and notch; price tags are jelly green.
- **Trainers window:** the header fits (the X sat on EVOLUTIONS; the "+1 AT SPURT 4" note is gone from the pill), EVOLUTIONS is cyan, the detail panel is glass, every trainer tile has the white corner notch.
- **MENU drawer:** black glass with the painted rim.
- **ROLL AGAIN glow:** a soft pill ring (it was a red box round a pill).
- **Camera after a story shot:** the spawn is 14 studs inside the door, so at the default zoom the camera stood outside the doorway looking at the front wall. The zoom is pulled in to 8 studs when a shot ends (`StoryClient`).

**Trainer cutscene (RollCinematic), rebuilt from a study of the TDS "Mecha Base" trailer** (note: `Roblox Playbook/Research notes/2026-11-30 Cutscene study - how good Roblox cutscenes are made/`). 4.3 s:
- 0.00 the empty floor, low, the far wall out of focus. 0.35 he lands hard (dust rolling out, chips, a shockwave ring, a scuff, a shake, a bass hit). 0.53 the camera cranes up as he stands. 1.50 a cut to the hero shot from below, tilted and drifting: he hits the front double biceps, an aura burst in the rarity colour, his name on the lower third. 3.00 a cut to his eyes. 3.85 a crash zoom. 4.15 a white flash, and the card comes out of it.
- It now also plays the first time you get a Rare or better (never on Auto Roll), so a new player's first trainer drops in on the first roll. First view locked 1.5 s, then a tap skips. Reduced Motion: no shake, no drift, no zoom blur.
- He wears his own muscles and clothes (the bare template is a plain beige rig).
- Voice: `Config/RollReveal.Cinematic.Voice[trainer id] = { a, b }` plays on the hero shot and on the close-up. The table is empty.
- Studio only: workspace attribute `TestCineHoldAt = "1,3"` freezes 5 s at the landing (1), crane (2), hero (3), eyes (4).

Checked: PC HUD, MENU drawer, leaderboard, Store, Trainers (PC and phone 844 x 390), the roll card, the cutscene's floor, landing and eyes shots.
Not checked: the hero shot after the pose change (the capture missed it), Daily / Stats / Settings / Crew / Pump Shop / Christmas / Inventory windows with the new art, a real phone, the cutscene for Legendary and above.

Not done:
- **Gem Mine** ("this part of the gem mine feels plain and boring"): nothing built yet.
- **Voice lines** with Fish Audio: written in the cutscene note (6 per trainer), not generated.
- The Trainers window keeps its layout; it has the new look only. A TDS layout (sections, a detail column without a box) is a rebuild of `TrainersPanel`.
- Boost icons and the small stat icons are still the old set.
- ChatGPT's five motion and sound touches (button rebound, DEAL arrival pop, progress sheen, card arrival) are noted in its chat, not added.

## Trainers screen toward the TDS Shop / Inventory layout, steps 1 to 3 (saved v2332, then v2334)
Owner, 30 Nov, with the Short https://www.youtube.com/shorts/ftUSs9Gb61M : "look these, check every detail possible". The study, with frames and a build list: `Roblox Playbook/Research notes/2026-11-30 TDS new Shop and Inventory UI - every detail (Short ftUSs9Gb61M)/`.
Images: `trainers_tds_layout_step1_pc.jpg`, `trainers_tds_layout_step1_phone.jpg`.

Done (PC and phone 844 x 390 checked):
- **No window on MY TRAINERS:** the plate, its rim, its header band and its shadow step away (`TrainerClient` `frameless`); the Agency keeps its window. The title, the two counts, EVOLUTIONS and the X float on the blurred gym.
- **The list sits on one smoked panel** (black at 55%, no border) (`TrainersPanel` `ListPlate`).
- **The detail has no box.** The picked trainer stands big and unframed (his full-body picture), a soft glow in his stage's colour behind him, his NAME and "STAGE · LV · EQUIPPED" at the top left, his own line ("Form first, then weight.") in a dark band at his feet. He fades in when you pick him. The old big tile is hidden, not removed: it still drives the evolve moment.

- **Step 3, the slim card (saved v2334, `trainers_tds_layout_step3_slim_cards_pc.jpg`, PC only):** a thin border in the stage colour, no ring outside it, the PICKED card gets a thick yellow border, EQUIPPED is a green tick badge on the top-right corner (`TrainerTile`; backup `ServerStorage.TrainerTile_BeforeTDS30Nov`). The same tile is used by the Agency and the evolutions chart, which were not opened after this change (the Coach Dex tutorial blocked the chart in the test). Last save v2335: disabled buttons are graphite, not the old navy (not looked at in Play).

Not done from the study's build list:
- sections by rarity with a rule line and a scrolling list (still one paged grid);
- the name at the bottom of the card and a red lock badge (the card keeps its name on top and the stage words inside);
- one action button in the band (EQUIP, FEED, the next stage, BEST EQUIP and EVOLVE ALL are all still there);
- the top bar with icon tabs and the X inside it;
- the trainer as a real 3D model in front of the camera;
- the Store in the same shell; the confirm box; the pause and confetti after a buy.

## Bubbly buttons out, solid plates in; dialogue and roll bar see-through (saved v2340)
Owner, 30 Nov: "these buttons are so ugly, this is not a sea life game, this is GYM ARC. and the other buttons like these too, rounded bubbly looking buttons are ugly. also these dialogues should have some transparency", "that bubbly style dont even look like tds's style", "this background frame should have transparency too, like all the other frames", "this play button too".
Images: `solid_plate_buttons_roll_card.jpg`, `solid_plate_buttons_trainers_glass_dialog.jpg`.
- **Every button is a solid plate:** 8 px corners (it was a full pill), a crisp light line on the top edge, a thin rim down the sides, a hard darker lip along the bottom. No dome of gloss, no shine blob. The art is `plate.png` from `GYM ARC/Art/UIKit/make_kit.py` (id 93601710095862); `Theme.Overlays.gloss` points at it, the bubbly one is kept as `jelly`. `Theme.Corner.Button = UDim.new(0, 8)`.
- **RARE tag:** 6 px corners.
- **Menu PLAY button:** corners 18 -> 8 (`Theme.HeroCorner`). Not looked at in Play after the change.
- **Coach dialogue box:** see-through glass (face at 34% clear, the solid slab under it gone).
- **Roll card's bottom bar:** black glass with the painted rim (it was solid with a gold line).
- **GlassClient:** a frame built while its screen was off had no size and was skipped for good; it now waits for its first size. More frames in the game turn to glass because of this; not every window was opened to look.

What went wrong on the way:
- I put a comment in the middle of a one-line table in `Theme`. The module stopped compiling and the game sat on the main menu. Fixed in the same sitting. Every patch is now compiled with `loadstring` in Edit before Play.
- Roblox Studio crashed at 14:29 when I started Play: the PC had about 0.7 GB of free memory (Studio, the Roblox player, Chrome and three Claude sessions at once). Another session's save had kept the edits. Studio was reopened; its MCP id changed.

Passed on, not done here:
- "the frost titan in the loading screen does not have muscles": sent to the Christmas build session (the message was not confirmed as read).
- Trainer voices: Fish Audio is on the Free Tier, which forbids commercial use. The voice session wrote three ways forward in its own note; the paid one needs the owner.

## Side tiles as TDS's, see-through top pills, height card clear of GO TRAIN (saved v2361)
Owner, 30 Nov, three pictures: "in pic 1, they are overlapping. in 2nd pic, they should look exactly like TDS Side buttons, i feel like our one should be more vibrant with the background looking more like TDS's and the icons should look like TDS's too. and the 3rd one, it should have some transparency."
Image: `hud_vivid_tds_tiles_height_card_above_go_train.jpg`.
- **Overlap:** the gold GO TRAIN button (and the tutorial's and guides' GO TO button) sits at the bottom centre, the same spot as the height card. The old solid card hid it; the glass card showed it through. The height card now stands above any such button (`GrowthBarClient`).
- **Side tiles (and the top-right tiles):** each tile's own strong colour at the top falling to dark and see-through at the bottom, a bright edge in the same colour all the way round (it faded out before), no white notch, the icon bigger and breaking out of the top, the word bigger across the bottom edge. New palette in `Config/HudIcons.TileColors` (Shop red, Trainers orange, Items teal, Stats blue, Menu grey, Muscles orange-red, Genetics green-teal, Poses pink, Crew green, Pump Shop blue, Wardrobe purple) and in `TopBar` (Top gold, Xmas red, Daily blue, Settings grey). Backup: `ServerStorage.SideMenu_BeforeVivid30Nov`.
- **Top bar pills:** 48% see-through (they read as solid black).
- Checked on PC in Play, as a new player and as a returning one. Not checked at phone size.

Not done: the tile ICONS are still the 30 Nov matte set; he wants them to look like TDS's own (blocky Roblox renders, no dark outline).

**Evolution cards:** he picked reference E, the TDS skin card ("i choose E in the reference, but our one has evolutions too sooo.."). So: the clean TDS card, with our five stages shown inside that style. Board: `GYM ARC/Review/2026-11-30 evolution card references/`. Not built yet.

**Powerlifters (a rival he played):** "it was so bad". Three screenshots: fat candy-coloured side bars, flat grey inventory cards with words only, clutter in every corner. The look to stay away from.

**Other sessions:** the Gem Mine room is saved (v2358, its own note); trainer voices are in with a free local voice model (v2345, nobody has listened yet).

## Evolution cards in the TDS card style, blocky side icons (saved v2364, then v2365)
- **Evolution cards (owner picked reference E):** ChatGPT painted the five stages in that style (`GYM ARC/Review/2026-11-30 evolution card references/chatgpt_evolution_cards_E_style_1.png`, chat https://chatgpt.com/c/6b0d6b3e-367c-83ec-8f62-98e601f2d264 ). Built in `Shared.UI.TrainerTile` for a trainer's own stages (the Agency's rarity tiles keep their look): a clean gradient in the stage's colour (Base blue, Iron-Born orange, Beast-Mode green, Colossus cyan, Limitless purple to pink to gold), a thin lighter border (thicker from Colossus up), the notch, the trainer filling the card, a row of five stage pips, the stage word in its colour, his name, LV as a small chip. The hex mesh, the stage art pictures and the dark inner ring are off. In game: `ours_five_stages_in_game.jpg` (five stages at 170 px and 96 px, three minis). Backup: `ServerStorage.TrainerTile_BeforeCleanCard30Nov`.
  - Not built from the picture: the stage emblems (anvil, claw marks, lightning veins, infinity sign) and the corner accents on Colossus and Limitless. The old moving stage effects still play on the picked card.
  - The last spacing change (more air between the three lines) was compiled, not looked at in Play. The evolutions chart and the evolve moment were not opened.
- **Side tile icons:** a new set drawn by ChatGPT in TDS's own icon style (objects built from blocky parts, matte, no outline): basket, whistle, backpack, chart, arm, menu cubes. Gemini refused twice. Sheet and cutter: `GYM ARC/Art/HudIcons/drawn/tds_blocky/`, `cut_blocky.py`. Wired into the six visible tiles and the matching kit icons. Seen on a check sheet only, not in Play. The drawer tiles (genetics, poses, crew, pump shop, wardrobe) and the top-right tiles still use the earlier set.
- A save by another session (v2363) had my `TestSpurts = 3` in it; v2364 clears it.

**Silver's Gym, the owner's notes (30 Nov):** glossy plates read premium; any weight can be typed, no cap; a rank beside every name in the player list and a ladder of drawn rank logos with a buff each; big players really look big; small props with real reflections; no frame-rate lag. And about us: "it feels boring during the end game ... it gets repetitive, no competition". Two sessions started for this: the late game and competition, and the frame rate.

## Open (HUD and first 30 seconds)
- A real phone, 667 x 375, and the row with eight boosts running.
- Motion: the drawer pop, the card take-turns timing, the height bar's fill on a rep.
- Onyx's headgear reads as a black bar across his face with a neon arrow on top (seen in his portrait).
- The trainer follower overlaps the player (see-through at some camera angles).
- The settings gear leaves the screen when the POSING SHOW pill is up.
- The spawn point is a dark alcove behind a doorway: the first view of the game should be the gym.
- The new scripts (`GrowthBarClient`, the objective card in `NextGoalClient`) live only in the place; copy them to `GYM ARC/Scripts` when they settle.

## Open (rest of the overhaul, by the bible's order)
- Store: a real phone, the purchase flow and the owned states are not checked yet. The other shops (Pump Shop, Coach Dex, Christmas shop, the Auras tab) still have the old card look.
- Lighting pass, rooms, world texts and the fun loop are with the revamp session.
- Still open from the Christmas list: phone FPS and the 2-player MEGA GIFT LIFT.
