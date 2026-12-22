---
tags: [log, merged]
created: 2026-12-23
---
# 2026-11 Celestial Incremental Progress - merged log

Short notes from 2026-11 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-11-01 Celestial Incremental build day 1

### Celestial Incremental - Build day 1 (autonomous, owner away)

Owner goal (1 Nov): "the best incremental", 1000+ CCU, 1 week. Place: rongstrix's Place 10312026_1 (user-owned universe 10774086745), icons uploaded to P&L Studios XP.

#### Built today
- **Shared**: Config (every number), Num (fixed: "200K" showed as "2K" - trailing-zero strip only after a decimal point), Econ (all formulas), UI kit module (MOW ARC kit re-coloured for space), Icons (24 PNG icons, kit style, sources in `Celestial Incremental/Icons`).
- **Server** `CelestialServer`: DataStore + session lock + memory fallback in Studio, per-player motes with checked collects (exists, distance = gravity + 9 slack, token bucket 60/s burst 150), 7 upgrades (BUY / MAX), Auto Astronomer, SUPERNOVA, 7 Shard upgrades, STARFALL + 6 constellations, satellites, offline earnings (25%, 4 h; Aquila 50% / 8 h), Meteor Shower every 10 min, daily streak, 6 playtime gifts, 3 daily quests, codes (CELESTIAL, STARGAZER, RELEASE), leaderboard (ordered store, log-encoded), onboarding funnel, admin (Studio / owner: dust, shards, points, shower, reset).
- **Never-seen-before layer (owner asked for "mind blowing")**:
  - **STAR SURGE**: one co-op bar for the whole server (450 motes per player); full = x2 stardust for everyone for 3 min, the rune turns gold.
  - **Shared sky**: every constellation anyone in the server lit is drawn in the sky for everybody (yours gold, others blue) + a toast "X lit Orion for everyone".
  - **Friends boost**: +10% stardust per friend in the server (max 5).
  - **Cinematic Supernova**: camera rises, the star swells and bursts, two shockwaves roll over the island, shards fly out; Starfall rains shooting stars.
- **World**: floating island over a nebula skybox (Spacescape-made skybox "Purple Nebula Space Skybox 2"; note: skybox only renders at ClockTime 14, so night look = lighting colours), observatory, Supernova altar (prompt), Star Map shrine (prompt), leaderboard board, 12 lamps, 12 star trees, 10 crystal clusters, paths, 14 floating isles. ~550 parts, no Glass, no half-transparent parts.
- **Client**: HUD (counter that counts up, real rate, goal bar, shower banner, surge bar, menu with badges, pills), 7 windows (Upgrades, Supernova + Shard upgrades, Constellations, Quests, Gifts, Store, Settings + codes), motes (fall, bob, pull, pitched combo sounds, sparkles, merged "+X"), gravity ring, orbiting satellites, tutorial (7 steps, never goes backwards), music playlist (Roblox licensed tracks).

#### Tested (Studio solo)
First motes, tutorial steps, upgrades window, MAX buys, Supernova window + cinematic, constellations window, gifts, store. No server errors.

#### Owner to-do
- Game Settings > Security: turn on Studio Access to API Services (saves + leaderboard in Studio).
- Make 4 passes + 1 product and put the ids in Config.Passes / Config.Products.
- A 2-player test (Test > Clients and Servers > 2 players) for Star Surge, the shared sky and the friends boost.

## 2026-11-01 Celestial Incremental revamp 1

### Celestial Incremental - Revamp 1 (from the 10-game research)

Owner: "ok lets revamp our entire game then" (after [[2026-11-01 Celestial Incremental - 10 incrementals played]]; owner chose to keep Celestial over a mowing game).

#### Added
- **Guide trail**: 14 glowing chevrons on the ground from you to the target (tutorial step 1: nearest mote; Supernova step: the altar; afterwards the altar whenever a Supernova is ready, until Supernova 3). Client module `Living`.
- **Rank over your head** (server BillboardGui): STARGAZER 0, SPARK 1, STAR 3, GIANT 6, SUPERGIANT 10, NEUTRON STAR 20, PULSAR 40, QUASAR 75 Supernovas (`Config.Ranks`) + "Supernova N · Starfall N"; an **aura** of sparkles in the rank colour from Supernova 1 (rate grows with Supernovas, off in Low graphics).
- **ACTIVE BOOSTS panel** (right): cosmic weather + timer, Lost Stars x/15 + return timer, SERVER +5% per other player (max +50%), FRIENDS +10% each (max 5), GROUP +10% (P&L Studios XP, `IsInGroup`; shows "JOIN P&L STUDIOS XP: +10%" when not in it). Like/favourite counts are not readable from a game server, so they are not used (honest numbers only).
- **Cosmic weather** (`Config.Weather`, every 7 min, Clear between specials): SOLAR WIND x1.5 rain, AURORA x1.5 stardust, ECLIPSE comets x3; toast + sky tint.
- **Lost Stars hunt**: 15 glowing stars on rocks / tree tops / crystal bases / steps around the island; each pays 90 s of income once per cycle; all return every 15 min (`Config.LostStars`).
- **Mote Index** (new purple button top right) with "?" undiscovered entries + the odds of each mote, and **COSMOS CHARTED %** (all capped upgrade levels + shard levels + constellations + motes found = 271 steps; `Econ.Charted`). "NEW IN THE MOTE INDEX" toast on a first find.
- **The sweep**: glowing discs on the ground where you walk, sized to your gravity well, coloured by the weather (the mowing feel).
- **The Ring Nebula**: a second floating island across the void with a neon ring, crystal spires and a gate "THE RING NEBULA - LOCKED - COMING IN AN UPDATE" (a visible goal; honest wording).

#### Bug found and fixed (important)
- `surgeAdd` (and the new `applyRank`) were defined below `payMote` / `supernova`, so every mote collect errored right after counting the mote: STAR SURGE never filled and quests (collect / comet), comet stats and the funnel after the first mote never advanced since the surge update. Fixed with forward declarations at the top of HELPERS. Tested: surge 8/450 after a few motes, Dust found, Supernova -> SPARK title, no errors.
- Studio API access is now ON (owner): DataStore works in Studio (one InternalServerError retry seen, then loaded). Test progress on the owner's save was reset with the admin "reset".

## 2026-11-02 Galaxy Incremental live boards like Regrowth

> status: built and tested in Studio; not published

### Galaxy Incremental - live island boards like Regrowth (2 Nov, Claude Code)

**Sources:**
- Spec: [[2026-11-02 Galaxy Incremental - Boards like Regrowth (live, buttons, edge)]].
- Layouts: `Map\images\board_upgrades_v12.png` and `board_tree_v12.png`.

Place "Galaxy Incremental" (111654682859982, P&L Studios XP). GYM ARC was not touched.

Screenshots: `Map\screens\2026-11-02-live-boards\` (numbered 1-10).

#### What changed
1. **The island terminal is gone.**
   - No Terminal parts, ProximityPrompts or ClickDetectors are left on the map (checked).
   - `MapConfig.Terminal` is removed.
2. **Every owned island has 2 boards on its far edge,** facing the spawn:
   - UPGRADES on the left, CONSTELLATION TREE on the right;
   - brass frame, 16 x 11 studs, tilted back 8 degrees;
   - a beacon orb on top.
   - Sizes are in `MapConfig.Boards`.
3. **The boards are live UI.**
   - They use the same v12 windows as the 2D Upgrades window, from new shared modules `UpgradesPanel` and `TreePanel`.
   - They show the owner's real numbers and refresh 4 times a second.
   - Real buttons: tabs, page arrows (1/2), BUY.
   - The frame edge has a running light.
   - The beacon shows only while something on that board can be bought.
4. **Visitors** see the owner's numbers, but their buttons are grey "VISIT".
5. **The server checks every board buy:**
   - it must be your island;
   - you must stand within 45 studs of the boards.
   - Tested: other island = refused, from the plaza = refused, at the boards = bought.
6. **Tutorial step 1** ("Buy an asteroid"): the arrow and ring point at the ASTEROID BUY on your board when it's on screen. Otherwise it uses the hotbar flow as before.
7. **The 2D Upgrades window (hotkey U)** now uses the same UpgradesPanel code. The look is unchanged.
8. **Spawn** now faces the boards.
9. **Boards are drawn** only for your own island and islands within 160 studs, which saves FPS.

#### Tested in Play
- A real mouse click on the Tree board's BUY bought Comet Lure: 80.0K stardust spent, the node turned green, "BOUGHT!" showed.
- A tap on the board's asteroid BUY (phone mode) bought an asteroid: 210/s → 216/s. The tutorial step completed.
- Visitor view at Tester 6's island: all buttons show VISIT.
- No errors in the output after the fix.
- 56 FPS after a Play restart. Studio's viewport once froze (3D black, UI fine) and a restart fixed it.

#### Differences from the spec (for the owner)
- **Board angle ±18.5° instead of ±14°.** At ±14° the two 16-wide boards overlap on a 26-radius edge; 18.5° is the smallest angle that fits.
- **Ring-1 tree nodes cost stardust, not shards.** That's what the design note says. The v12 picture shows a shard cost.
- **"Star Furnace" (in the v12 picture) doesn't exist in the game data.** The STARDUST tab shows the real upgrades, and tutorial step 1 points at the ASTEROID BUY.
- **The buy sound is a placeholder** (Roblox's built-in UI click, pitched). A real sound needs an audio upload to the group.

#### Code
- Vault copies:
  - `Code\map\`: MapConfig, Kit, MapBuilder, MapService, MapClient.
  - `Code\friends-test\`: EconService, UIKit, GalaxyHUD, plus the new UpgradesPanel, TreePanel and GalaxyBoards.
- In Studio:
  - `ReplicatedStorage.Galaxy.UpgradesPanel` and `TreePanel` (ModuleScripts);
  - `StarterPlayerScripts.GalaxyBoards` (LocalScript).

#### Owner to-do
- Save/publish the place, then do a 2-player test (a visitor at your boards).
- Optional: upload a buy sound to P&L Studios XP.

## 2026-11-02 Galaxy Incremental map redo to scale

> status: rebuilt to scale in Studio; board image ids missing (owner); not published

### Galaxy Incremental - map REDONE TO SCALE (2 Nov night, Claude Code)

**Sources:**
- Prompt: map redo to scale. Spec: [[2026-11-02 Galaxy Incremental - Map scale spec (redo)]] (its size table is the law).
- Layout: [[2026-11-02 Galaxy Incremental - Map design and quality]] (DECIDED personal islands). Concept v3 was used for the look only.
- Also folded in the earlier prompt: "boards moved to the personal islands" + the STAR SURGE bar.

Place "Galaxy Incremental" (111654682859982, P&L Studios XP). GYM ARC was not touched.

Screenshots: `Map\screens\2026-11-02-redo-to-scale\`:
- a character next to the island terminal, the bridge, a lamp, the Core, the anvil and the Black Hole gate;
- the wide shot, the side-by-side with concept v3, and 2 phone views at 667x375;
- my island at tier 0 (no terminal) and tier 1 (terminal), the Star Surge bar at 35% and while x2 runs;
- a terminal click opening Upgrades.

#### Rebuilt, not patched
- **Every size and place is in `ReplicatedStorage.Galaxy.MapConfig`.**
  - The builder (`ServerStorage.GalaxyMapBuilder`), the islands (`GalaxyMapService`) and the client (`GalaxyMapClient`) read only from it.
  - Config radii = the built sizes.
- **Kit meshes are only scaled uniformly** (new `Kit.Fit`). Where a mesh's own proportions differ from the table, the size the player meets was kept. The differences:

  | Piece | Spec | Built | Why |
  |---|---|---|---|
  | Island slab | 4 thick | 5.4 (60 across) | mesh proportion |
  | Anvil | 8 x 3.5 | 8 x 4.7 | mesh proportion |
  | Banner cloth | 3 x 5 | 5.1 x 5 | mesh proportion |
  | Sector 2 arch | 14 x 12 | 14.2 wide x 18 high | the kit arch's opening is 74% of its width; 12 wide would leave a 9-wide gap for the 10-wide bridge |

  - Bridge decks, the void, the terminals and the frames are plain parts, so they're exact.

**Measured in Studio (studs):**

| Thing | Built | Spec |
|---|---|---|
| Plaza | 140 across | 140 |
| Personal island | 60 across, rock cone 31 deep | 60 / ~30 |
| Bridges | 8 wide, 22.7 long, brass rails 1.2 high, stone thresholds over the rims at both ends | 8 / 20-25 / 1.2 |
| Sector 2 bridge | 10 wide | 10 |
| Lamp posts | 7.4 + 1.6 orb = 9 | 9 |
| Core | star 10, its top 20 up; gyro rings 18 / 20 / 22; altar 14 across x 4.1 | ~26 footprint, ~20 tall |
| Black Hole | ring 22, dais 30 x 5.1 | 22 / 30 |
| Star Forge | platform 26, anvil 8 long, padlock 2.5 on the anvil's FRONT face | 26 / 8 / 2.5 |
| Leaderboard wall | 24 x 12, bottom 3 up | 24 x 12 |
| STAR SURGE bar | 24 x 9, bottom 3 up | - |
| Terminals | screen 15 x 10.31 (= 1490:1024), bottom 3 up, frame 0.6 | 15 x 10.3 |
| Star system | 22 up; star 4 -> 8 by tier; orbits radius 6 -> 14; planets 1.5 -> 3 | same |
| Name plates | ~2.5-stud letters, 10 above the system | 2.5 |

#### Layout
- **Centre plaza:**
  - the Core in the middle;
  - STAR SURGE bar at the FRONT (45 deg);
  - Star Forge RIGHT (315), facing the Core;
  - Black Hole BACK (225), facing the Core;
  - Sector 2 arch + IGNITION BACK-LEFT (180);
  - leaderboard wall LEFT (135), facing the Core, both sides.
  - Every zone sits between two bridge landings, so all 8 walkways to the Core are open.
  - Lamp pairs at every landing; star-chart inlays, benches and rim crystals in the 3 open gaps.
- **8 personal islands** in a ring 128 out, each with its 8-wide railed bridge. A free slot = a dim bare rock + its dim landing. A bridge never ends in space.
- **Sector 2:** island 160 out, 10-wide railed bridge, arch on the plaza with the name on top.

#### Boards 1:1 -> terminals on each island
- **Removed:**
  - the 2 centre boards and their old images (101241710618078 / 119028925930340, the declined UI);
  - nothing in the map uses those images now.
- **UPGRADES terminal:**
  - it's a tier-1 piece on every island: it pops in with the stone floor;
  - its front faces the island's spawn; it's one-sided;
  - the screen part is exactly the image's ratio (15 x 10.31 = 1490:1024), with a SurfaceGui at FixedSize 1490 x 1024: unstretched and uncropped.
  - Click (ClickDetector, 40 studs) or E at the prompt (12 studs) -> `Galaxy.OpenWindow("Upgrades")`.
  - **Only the island's owner can open it.** On everyone else's screen the click range is 0 and the prompt is off, locally.
  - Tested by a real click: my terminal opened Upgrades; the 6 other islands' terminals are switched off for me.
- **The Tree terminal's spot** (`MapConfig.Islands.TreeSpot`) is left free for the alpha.
- **BOARD IMAGES MISSING:**
  - the 2 new ids weren't in the place or the vault, so `MapConfig.Terminal.Images` is empty;
  - the screen part is named **`BoardImagePending`** and shows "UPGRADES" in gold until the id is set (one line in MapConfig).

#### STAR SURGE (design, section 7)
`ServerScriptService.GalaxyStarSurgeService`:
- Every Supernova in the server fills 5%. Full = x2 stardust for everyone for 3 min, at most once per 10 min; a full bar waits for the cooldown.
- It shows who filled it last.
- The state is on `ReplicatedStorage.Galaxy` attributes; `GalaxyEconService` multiplies income while it runs.
- Tested with the Studio switch `TestSurge`: 35% shows on the bar; at 100% income went 4/s -> 8/s, the board showed "x2 stardust for everyone: 2:59" (a real countdown), and the next surge is held 10 min.

#### Fixes asked in the prompt
- Padlock ON the anvil's front face (measured: touching, upper part).
- **Black Hole:**
  - the void is opaque (a solid 0.6-thick disc, no see-through);
  - 3 spiral arms (pink to violet) turning, a glowing inner ring, a disk turning the other way;
  - particles drawn inward to the centre, and a soft violet light.
- **Text:**
  - "STAR FORGE" / "BLACK HOLE" ~3-stud letters (signs 15 x 6, facing the Core, same text on the back);
  - "STAR SURGE" ~2.7; "SECTOR 2: COMET REACH" ~2.7; IGNITION title ~2.3 with rows ~1.2; name plates ~2.5.
- **Kept:** tier growth pieces (rescaled), star systems, Supernova shockwave (scaled to the new ring), comets (scaled), look rules, StreamingEnabled, 3 lights.

#### Found while testing
- **Beam in the spawn view:** the first phone view showed the star system's violet beam right through the middle of the screen (the spawn camera sat on the island's centre line). The spawn moved to (-12, 0, -6) on the island. Both phone views are now clean.
- **Star Surge back:** its back was a blank brass plate seen from the islands; it now carries the name.

#### Numbers
- Static map 804 parts (the bridge rails are most of the increase). In play with 8 islands 1,175 parts, 3 lights, 11 emitters.
- **FPS not measured:** Studio was capped at 15 FPS again, the same cap seen with the whole map removed.
- No script errors (one Roblox CoreGui network message).

#### Owner to do
1. Upload `Downloads\galaxy_boards\board_upgrades_v12.png` + `board_tree_v12.png` to P&L Studios XP and send the 2 ids (or drop the decals in Workspace). I set `MapConfig.Terminal.Images` and the terminals show the board 1:1.
2. Save + publish.
3. A 2-player test (Test > Clients and Servers): check each player's terminal opens only for them.

Code copies: `Celestial Incremental\Code\map\` (MapConfig, Kit, MapBuilder, MapService, MapClient, StarSurgeService, LeaderboardService) + `friends-test\EconService.lua`.

## 2026-11-03 Galaxy Incremental lighting pass

> status: built and tested in Studio; not published

### Galaxy Incremental - lighting pass (3 Nov, Claude Code)

Prompt / look: [[2026-11-02 Galaxy Incremental - Lighting pass]].
Place "Galaxy Incremental" (111654682859982, P&L Studios XP). GYM ARC was not touched.

Screenshots: `Map\screens\lighting_pass\`.
- 1-4: before / after (spawn, wide from the centre, island from the bridge, phone 667x375 on the low-end setting).
- 5-7: the tries that didn't work.

#### One table: `MapConfig.Lighting`
Every lighting value lives there. `GalaxyLighting.Apply()` puts it on the game: the new `GalaxyLightingService` runs it at server start, and the map builder runs it after a rebuild. Change a number in the table and press Play to tune it.

| | Prompt | Final | Why it differs |
|---|---|---|---|
| Sun | from the Core's side, low | ClockTime 16.21, Latitude 3.25 = 25° up, from the Core toward island 1 | There is one sun for the whole map, so it comes from the Core only for island 1 (the first player's island). The Core light and each island's star light carry the "light from the centre" feel everywhere else. |
| Brightness | ~2 | **1.5** | At 2, with the Core light and the star lights, the cream floor burnt out |
| ColorShift_Top | slightly gold | (255,236,208) | The warm grade and the star lights add more gold |
| Shadows | on, softness ~0.3 | on, 0.3 | |
| Ambient / Outdoor | (45,35,70) / (85,70,120) | the same | |
| Env diffuse / specular | 0.6 / 0.8 | the same | |
| Atmosphere | density 0.25, (60,40,90), decay (25,15,45), haze 0.5 | density 0.25, colour **(96,56,140)**, decay **(40,20,70)**, **haze 0** | Haze 0.5 drew a flat dark band over the galaxy sky behind the islands (shot 5). With haze 0 the sky shows down to the horizon and far islands still fade into violet. |
| Bloom | 0.4 / 24 / 1.8 | the same | |
| Grade | contrast 0.15, sat 0.15, warm | the same, tint (255,244,228) | |
| Sun rays / DoF | none | switched off if present | |
| Core light | gold, range 60, brightness 2 | range 60, **brightness 1** | 2 blew the plaza out white (shot 7). The client's pulse adds ±18%, and a Supernova still bursts it to 8. |
| Island star light | range 20 → 32 by tier | the same, the star's colour, brightness 0.7, 14 studs above the island, no shadows | |

- **Lights in a full server:** the Core, the Core's rim spotlight, the black hole gate and 8 island stars = **11**. The boards light themselves with their neon (no lights added).
- **Brass:** #D9A441, reflectance 0.15, SmoothPlastic. Metal was tried in the map pass and showed orange-brown against the dark sky.
  - The 422 brass parts already in the saved map (old #C9902E) and 2 brass UI strokes were recoloured.
  - New pieces (islands, boards) take the new colour from MapConfig.
- **Stone:** warm cream (#E8DCC8) is unchanged.
- **Kit meshes:** checked by material and colour. Brass is SmoothPlastic, stone SmoothPlastic cream, glows Neon. Nothing was wrong.
- **Spawn:** moved to island x 4 (21 studs in front of the pair). Roblox's real starting camera still cut the titles off at x 8.5.

#### Low-end devices (`GalaxyLightingClient`)
- **Who:** phones (touch, no keyboard), Roblox graphics level 1-3, or under 40 FPS over 8 s after loading. Studio switch: Workspace `TestLowEnd`.
- **What turns off:** bloom, shadows and the island star lights.
- **The fix it needed:** without shadows nothing was sun-lit, so the floor went flat grey-pink (shot 6). Low-end now uses a warmer OutdoorAmbient (150,128,120), so the stone stays cream (shot 4).

#### FPS (Studio, 8 islands owned by the test owners + me)
- **Before:** 60 at the wide view, 60 at the spawn (Studio's cap).
- **After:** the first reading was 60. Later readings were **15 for every setting**, including the old lighting put back and every new piece switched off one at a time, while physics stayed at 60.
- So the drop is Studio holding its window back (it renders at 15 when not in front), not the lighting. It needs one check on a real device.
- **Not measured:** 8 real players. Studio here has one player; the other 7 islands were test owners, so all 8 islands, boards and star lights were built.

#### Code
- **New:**
  - `ReplicatedStorage.Galaxy.GalaxyLighting` (ModuleScript)
  - `ServerScriptService.GalaxyLightingService`
  - `StarterPlayerScripts.GalaxyLightingClient`
- **Changed:**
  - MapConfig (Lighting, brass, spawn)
  - GalaxyMapBuilder (uses Lighting)
  - GalaxyMapClient (star lights)
- **Vault copies:** `Code\map\` (GalaxyLighting.lua, LightingService.lua, LightingClient.lua new), checked identical to Studio.

#### Owner to-do
- File > Save / publish.
- In a live server, check FPS on your phone and on PC (F3 / Shift+F5) with friends in.

## 2026-11-07 Galaxy Incremental - Bug fix - clicking inside a window closed it

> status: fixed and tested in Studio (PC + 667x375 phone); NOT published

### Galaxy Incremental - Bug: clicking inside a window closed it (7 Nov, Claude Code)

Owner: in UPGRADES, clicking a tab or an Asteroid / Moon / Planet row made the window close.

Screens + clip: `Progress/screens/2026-11-07-window-bug/` (`upgrades-clicking-inside-stays-open.gif`).

#### The cause: (b), the "tap outside closes" backdrop
- Since 2.7 (#163) the backdrop was ONE full-screen invisible TextButton under the windows (ZIndex 0).
- It was under the window on screen, but Roblox still gave it the clicks that landed on a window's **plain frames** (a row's empty part, the tab column, a panel), because only buttons sat above it there.
- Proof: a click on an empty spot of the first row logged `BACKDROP down`, `BACKDROP click`, then `Upgrades.Visible=false`.
- Setting every frame in the window to `Active = true` did NOT stop it. So any full-screen button anywhere under a window is unsafe.

The other three, checked:
- **(a)** No UserInputService "click outside" test exists.
- **(c)** Real on PHONES: a tap that wasn't caught by the UI went on to GalaxyBoards' world-tap raycast. If it hit the FORGE / BLACK HOLE board, it fired a *toggle* that could close the window. Fixed too (see below).
- **(d)** There was no distance auto-close.

#### The fix: one WindowManager (`ReplicatedStorage.Galaxy.WindowManager`)
- **Every window registers** its root + close function: UPGRADES (U), TREE (T), FORGE (F), BLACK HOLE (B), STORE (E), DAILY (J), STATS (P), SETTINGS (Q), GUIDE (G), CODES (C), SECTORS (S), the return screen (R).
- **A window closes only by:**
  - its X;
  - Esc / gamepad B;
  - a tap on the backdrop;
  - walking more than **25 studs** from the board that opened it (measured from the character).
- **The backdrop** is now four dim strips AROUND the open window (they cover only the outside, under the hotbar). A click inside a window can't reach it.
- **Input:** window roots and their panels are `Active` (not the parts inside buttons, so buttons keep working).
- **While a window is open, the world ignores clicks:** board taps (GalaxyBoards), buttons on 3D boards (IslandBoardsUI `tap`, only buttons in a SurfaceGui, not the TREE window's own panels), ProximityPrompts (MapClient), the pad ClickDetector.
- **Opening what's already open does nothing:** a board or a hotbar key no longer toggles it shut. (So pressing U again doesn't close UPGRADES any more; X / Esc / outside do.)
- Files: WindowManager (new), GalaxyHUD, GalaxyBoards, IslandBoardsUI, MapClient, GalaxyBlackHole, GalaxyCodes, GalaxyDaily, GalaxyForge, GalaxyGuide, GalaxySectors, GalaxySettings, GalaxyStore.

#### Tests (Studio)
| Window | PC: clicks inside, stayed open | Phone: taps inside, stayed open |
|---|---|---|
| UPGRADES | 32 (every tab, rows, buy buttons, empty areas) + drag-scroll of the list | 29 + drag |
| TREE | 34 (nodes, BUY ALL, INFO, empty) | 19 + drag |
| FORGE | 28 (ROLL, BULK, book, odds) | 19 |
| DAILY | 28 (quests, gifts, empty) | 19 |
| STATS | 29 | 19 |
| BLACK HOLE | 21 (not COLLAPSE / AUTO-SUPERNOVA) | 14 (no buttons) |
| STORE | 13 (empty areas only: the buttons open Robux prompts) | 22 (empty areas only) |

- **Closes:** outside click closes (PC and phone); X closes.
- **Esc / gamepad B: NOT tested.** The Studio test tool's key presses don't reach the game (T didn't open the TREE either). Esc calls the same close as the backdrop, which works. **Owner: please try Esc once.**
- **Board can't re-toggle:** BLACK HOLE opened from a board, then the same board fired again: still open. FORGE twice: still open.
- **Walk-away:** a window opened from a board 40 studs away closed within 1.5 s; one from a board 5 studs away stayed open.
- **Drag-scroll by mouse:** works on UPGRADES (its own drag code). STATS on the phone scrolls by touch / wheel only (Roblox's normal ScrollingFrame), which the test tool can't send.

#### Also in this pass (owner's message): the boost chips moved to the middle-bottom LEFT
- FRIENDS (+10% per friend), GROUP +10% and BOOSTS x… are one column at the left now (BOOSTS was on the right).
- The column's bottom is fixed: 80% down the screen on PC, 68% on a phone (above the move thumbstick's corner). BOOSTS sits at the bottom, the social chips and any potions stack upward, and the BOOSTS list opens upward.
- Screens: `pc-boost-chips-bottom-left`, `phone-boost-chips-bottom-left`, `phone-boosts-list-opens-up`.

#### Owner's test save: a Black Hole happened by accident (my fault)
- The save now shows **BlackHoles 1, Dark Matter 24, AUTO-SUPERNOVA on**. Shards went from 574K to ~1.7K and stardust reset (Supernovas 19, run 2).
- No test of mine pressed COLLAPSE on purpose. Most likely, during the earlier phone screenshot pass (9 UI art task), clicks meant for the hotbar / Settings landed on COLLAPSE and AUTO-SUPERNOVA while the BLACK HOLE window was still open (on a phone those buttons are where the hotbar was).
- It's the Studio test save only (no real player). I can't undo it without a backup.
- From now on my click tests skip any point on COLLAPSE / AUTO-SUPERNOVA / Robux buttons. The first blocklist missed COLLAPSE (its label isn't inside the button); caught before clicking.

#### Change (owner, 7 Nov, later): hotbar keys TOGGLE again
- Pressing a window's own hotbar button or keybind while that window is open now CLOSES it; pressing it again opens it.
- Boards and other openers still only open (they never close a window). X, Esc / B and tapping outside still close it.
- **Tested on PC** (hotbar clicks): U open → close → open; T, F and J open → close.
- **Phones:** the hotbar hides while a window is open, so there the window closes with X or a tap outside, as before.

## 2026-11-07 Galaxy Incremental - UI corners fix

> status: fixed and checked in Studio (PC + 667x375 phone); NOT published

### Galaxy Incremental - UI corners: square layers poking out of rounded windows (7 Nov, Claude Code)

Owner's screenshot: the Constellation Tree + Info window showed square corners / a lighter layer behind the rounded frame.

Screens: `Progress/screens/2026-11-07-ui-corners/`:
- `BEFORE-all-pc.png`, `AFTER-all-pc.png`, `AFTER-all-phone.png`: each window's 4 corners, enlarged x4.
- One sheet per window (`before-pc-*`, `after-pc-*`, `after-phone-*`).

#### What was poking out, and the fix
1. **TREE / INFO (the one in the screenshot).**
   - **Cause:** the 2D window reuses the 3D island boards' screen code. It drew a SQUARE stone-coloured layer under the rounded screen. On a 3D board that layer fills the gap to the square stone frame around it; in the 2D window there is no stone frame, so it showed at all 4 corners.
   - **Fix:** it's drawn only on the 3D boards now (IslandBoardsUI `shell`, `ctx.world`).
2. **The 3 windows that scroll on phones** (UPGRADES, STATS, STORE).
   - **Cause:** the scroll frame was exactly the window's width, so Roblox drew the scroll bar over the window's rounded right edge (a square strip at the corner).
   - **Fix:** the scroll frame is now 12 px wider than the window; the bar runs beside it. UPGRADES' phone scale counts that margin.
3. **Every button** (Kit.button): its stripe texture was a fixed 512x128 image, clipped by `ClipsDescendants`. That clips SQUARE, not to the curve. It's now the button's size, tiled, with its own rounding.
4. **Every window header** (Kit.window): the same with its stripes; now its size, tiled, rounded like the header.
5. **Nested radius rule:** the window's outer frame is 10. The body and header are inset 3, so they're now 7 (were 8, bigger than the rule allows). A helper works it out: `Kit.InnerRadius(outer, inset)`.
6. **UIStroke on the outermost layer:** the window's accent line moved from the inner body to the outer frame, Border mode. `Kit.Round` sets Border on any stroke of the layer it rounds.

**The one helper:** `Kit.Round(frame, radius)` (UIKit). One UICorner per layer, reused if there is one. The old `Kit.corner` now calls it, so every window, panel, card and button built with the Kit goes through it.

#### Checks
- **Corner detector (test tool):** at every window's 4 corners, just outside the curve, nothing filled is drawn that isn't rounded at that spot. The title icons and sparkles break out over the corner on purpose; glows are rounded 9-slice images.
- **Every rounded layer's children:** no child draws a square layer in its parent's corners (UPGRADES, TREE, FORGE, BLACK HOLE, DAILY, STORE, SETTINGS, STATS).
- **Screenshots** (PC + phone, 4 corners each):
  - Before: only TREE / INFO had visible square corners.
  - After: all rounded.
  - On the phone, UPGRADES / STATS / STORE were square at the top right until fix 2.

#### Not checked / flags
1. **Phone windows that scroll** (UPGRADES, STATS, STORE, TREE): their bottom corners are the bottom of the scroll area until you scroll to the end. TREE / INFO's bottom was checked scrolled to the end (rounded).
2. **3D island boards:** their square stone layer stays on purpose: it is the board's 3D stone frame. On a LOCKED Star Forge / Black Hole board it hides (the sign art is the only frame, 7 Nov).
3. **Toasts and the small popups** were not shot one by one.
   - Toasts use Kit boxes, so Kit.Round covers them.
   - The CODES and GUIDE windows are Kit windows, so the same fixes apply. Not screenshotted.
