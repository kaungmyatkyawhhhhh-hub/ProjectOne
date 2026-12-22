---
tags: [log, merged]
created: 2026-12-23
---
# 2026-11 MEGA BITE - merged log

Short notes from 2026-11 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-11-09 MEGA BITE - Reef Shark head rebuild (v5-v11)

> status: owner approved v11 head (22:42 "ok our one rn is good now")

### MEGA BITE - Reef Shark head rebuild (v5 to v11)

**Current generator: `MEGA BITE\Art\ReefShark\reef_shark_v11.py`** (reef_shark_v4.py is stale: device writes could not overwrite it). Export: `export_roblox.py` -> `export\ReefShark.fbx` (4,390 tris). Uploaded 9 Nov 22:50 as **MB_ReefShark_v11, asset 93700816266681** (group 33151111, moderation Approved); in Studio at workspace.MB_ImportTest (ScaleTo x16/441.95, +90 deg X, DoubleSided off). Old v4c/v4d/v5 test copies removed.

#### What changed (owner feedback 18:48-22:08)
- Lower teeth no longer poke out under the jaw (inset 0.075, bases barely sunk).
- Brow + eye socket CARVED into the head (bisect along the traced fold/crease/socket lines, brow band pushed out, groove pushed in, groove faces black). No stuck-on slabs.
- Eye = domed glowing lens seated in the groove, turned 40 deg forward, so it reads from side, 3/4 and front.
- Cheek walls are mouth-coloured on both faces (no white slab in the gape); bigger/fewer teeth (10 up, 8 low); chin has real thickness (no razor-thin jaw tip).
- Sheet check: the head sheet's front draws eyes ~6% and mouth ~5% of head height higher than its side; ChatGPT ignored a guide-line template, so the owner chose **split the difference** (face features moved halfway).
- Parameters auto-fitted (~200 versions scored vs the sheet by per-colour overlap + front landmarks): snout shape, lip/jaw heights, eye size, jaw width, teeth size.
- Mouth from the front is a crescent grin (upper lip drops and lower lip rises toward the sides); rounder chin; bigger eyes.

#### Still open
- Front brow V / black sockets weaker than the sheet; white upper-lip band thinner in the middle; mouth slightly low.
- Straight-on front at eye level in Studio: eyes only peek over the snout. Then the earlier list (axis on import, jaw tear at wide gape, animation assets, sounds to group).

#### Tools / method
See [[2026-11-09 Research - Modelling tools for Claude (round 2)]]: local `bpy` render loop, flat z-buffer scorer, coordinate-descent fit, Mitsuba/libigl available.

## 2026-11-09 MEGA BITE - Reef Shark sound IDs (uploaded)

### MEGA BITE - Reef Shark sound IDs (uploaded 9 Nov, 23:50)

Uploaded from `Audio/set_hq` (48 kHz WAV, CC0 sources + code layers; see [[2026-11-09 MEGA BITE - Reef Shark sound set]]) as group 33151111. Moderation was "Reviewing" at upload, but all 18 loaded and played in Studio.
Wired in `StarterPlayerScripts.MB_SharkKeys` (pooled Sounds on an Attachment on the Spine0 bone, 3D, InverseTapered roll-off 12-140 studs, random variant with no back-to-back repeat + PlaybackSpeed jitter). Cue times live in `MB_Anim.BonePlayer` `P.Markers`.

| Sound | Asset IDs | Cue | Volume | Jitter |
|---|---|---|---|---|
| Bite chomp | 121347675900419, 126307535446867, 94028620612427 | Bite 0.28 s (snap, with BiteVFX) | 0.9 | ±6% |
| Gulp | 82636678157760, 112731695712501, 121807764880599 | Bite 0.48 s | 0.7 | ±4% |
| Dart whoosh | 130468009090976, 100887382010977 | Dart 0.033 s | 0.8 | ±5% |
| Swim swish | 96155726626728, 105473447709644, 140423729252757 | Swim 0.02 s + 0.5 s every loop | 0.45 | ±5% |
| Shark Sense ping | 83826495931928 | SharkSense 0.067 s, once per press | 0.75 | none (signature) |
| Hurt bonk | 100628097020359, 88223066690524, 108876705611201 | Hurt 0 s | 0.85 | ±5% |
| Idle bubbles | 132014286992394, 115665640274519, 92766196240262 | every 2-4 s while Idle (roll-off 60) | 0.4 | ±8% |

Later: in the real game, Gulp only when food was actually eaten; Swim swish 2D for the own player only; size = pitch for bigger evolutions.

## 2026-11-09 MEGA BITE - Shop UI (style from reference shop)

> status: first build in Studio (StarterGui.MB_Shop), icons are emoji placeholders

### MEGA BITE - Shop UI (layout/style from the owner's reference shop, 9 Nov 23:10)

Owner sent 7 screenshots of another game's shop and asked for a 1:1 replica of the UI design. Built: same layout and style, MEGA BITE content (their egg/pet art and names are theirs).
Build script: `MEGA BITE\UI\mb_shop_build.lua` (run in Studio command bar / MCP; rebuilds StarterGui.MB_Shop).

#### Style (copied from the reference)
- FredokaOne text, white with dark navy outline; "Shop" title top-left.
- Dark navy capsule tab bar; selected tab = lime-to-green pill with dark green outline + white top shine.
- Currency pill (navy) with gem icon and round green "+"; red rounded-square close X.
- Cards: rounded 22 px, 4 px dark outline, vertical/horizontal gradients (hero blue->purple->pink; promo dark red / purple; pass cards purple, blue, pink, green, yellow, dark purple on a white panel).
- Chunky price buttons: lime->green (Robux), gold (gems), grey (owned/arrows), red (cancel); white shine bar on top.
- Badges: gold pill (FEATURED PASS, BEST VALUE), red tilted sticker (LIMITED!, SALE!, MOST POPULAR).
- Popups: Buy-with (Robux / Gems / Cancel) and Gift (player rows + green Gift buttons).

#### Changes for our rules
- Their paid Crimson Egg (paid random) -> "Abyss Skins" showcase: pick the skin you want, no luck.
- No Giveaway tickets (paid random prizes), no "Creator Code" (Star Codes ended Oct 2025).
- All prices <= 449 R$; nothing bought helps PvP (x2 EXP / x2 Shells / Radar need the owner's PvP check).

#### Next
- ChatGPT icon sheet (black bg): gem, Robux-style coin (original), tab icons, pass icons, skin portraits, gift box; diamond pattern tile + confetti/star background tile.
- Wire: tabs scroll to sections, MarketplaceService prompts, gems spending, gifting.

## 2026-11-10 MEGA BITE - Prompts - fish sheets + ability VFX sheet (ChatGPT)

### MEGA BITE: ChatGPT prompts used on the night shift (fish sheets + ability VFX sheet)

All sheets: 1536x1024, magenta background, orthographic side (top row), top + front (bottom row), low-poly flat-shaded "same style as a chunky low-poly cartoon great white shark model". One try each; all usable.

- **Minnow** (sunny yellow #FFC93C, cream belly #FFF1C2, orange fin tips #FF8A3D, 2 darker stripes; round, big head, big glossy black eye, small closed smile, paddle pectorals) -> `Art/Minnow/Minnow_sheet_chatgpt.png`
- **Piranha** (orange-red #FF5A36, red-orange belly + lower jaw #FF8A3D, silver-grey forehead/back stripe #8D99A6, dark red fin edges #C4302B; deep body, BIG UNDERBITE, 4 big lower + 2 upper teeth, angry brow) -> `Art/Piranha/Piranha_sheet_chatgpt.png`
- **Barracuda** (silver-blue back #5C7FA3, silver-white belly #E8EEF4, 5 slanted dark stripes #2F4A66; 5.5x long, jutting lower jaw, small teeth + 2 fangs, narrow yellow eye, two small dorsals far back, forked tail) -> `Art/Barracuda/Barracuda_sheet_chatgpt.png`
- **Ability VFX sheet 1** (2048x2048, exact 4x4 grid on pure black, glowing hand-painted game VFX): thin cyan ring, thick white-blue ring, gold 4-point star, gold orb / white radial speed lines, blue-white speed streak, white-aqua splash crown, cartoon bubbles / orange impact star, orange-red slash crescent, white foam puff, teal swirl / cyan light beam, gold sparkle trail, aqua 3-ring ripple, white-cyan flare -> `Art/VFX/abilities/vfx_sheet1_chatgpt.png` (keyed: alpha = clip((max(rgb)-14)/200)^0.85, colour un-premultiplied; 512 px each).

Full prompt text: the same skeleton as [[2026-11-09 MEGA BITE - Prompt - Reef Shark concept turnaround (ChatGPT)]] with the fish description swapped in.

## 2026-11-11 MEGA BITE - Batch 20.15 (trench 3x, props, Megalodon size, UI motion, new evolve and roar sounds)

> status: built in Studio. Not published. Owner tests.

### MEGA BITE: batch 20:15–21:10 (11 Nov)

Owner 20:15–20:32: "the trench should be 3x bigger", "the ui still dont feel like it has motion", "the transformation and the megalodon roar needs new audio", "3d vfx like the tap reborn reference", "trench needs more props", "megalodon rn is so small", then "u dont need fish audio, fish audio is bad, ur audio that u made before without fish audio is better".

#### Built
- **Red Trench 3x:** a ring from r 440 to the map edge (RingIn 480, RingOut 1120), terrain regenerated (slope 400→535 down to about −40, floor, a cliff at 1130–1250 up to +78). Map edge BorderSoft 1150 / BorderHard 1190.
- **Trench props:** 74 rocks + 1666 flora pieces (`RedTrench.TrenchProps`), 33+ vents.
- **Megalodon size:** bodyScale 1.107 → 2.1.
- **MB_UIMotion (new):** 3D gold Star3D meshes (Tap Reborn style) burst out of the shark and fly into the EXP counter on every gain (`Bus.UIBurst`); every button gets a press squash, a Back release, hover, idle breathing and a shine sweep; respects Reduce Motion.
- **Sounds, our own synthesis (no Fish Audio, owner rule):** script `MEGA BITE/Audio/synth.py` (in the outputs; numpy + scipy + pedalboard + pyloudnorm).
  | Sound | Asset | Recipe | Wiring |
  |---|---|---|---|
  | Evolve v2 (3.2 s) | 94568801046813 | underwater swell + rising major-chord riser that curves up, impact at 1.1 s (= the cutscene's white flash): sub drop + body thump + crack + bell chord + whoosh, then a glint arpeggio + bubble fizz. −16 LUFS | `MB_Sounds.Evolve` (plays at cutscene start, so the hit lands on FlashAt) |
  | Megalodon Tidal Roar v2 (2.6 s) | 79495281571725 | 0.32 s inhale (bubble suck), then a growl (detuned saws 48–74 Hz with vibrato and 31 Hz rattle through "aw" formants) + falling sub + downward shockwave + bubble eruption. Kid-safe (no scream). −14.5 LUFS | `MB_Sounds.TidalRoar`; new BonePlayer marker `RoarIn = 0.01` cues the sound so its blast lands on the `Roar` marker (0.32 s) with the VFX |
  Old IDs kept in comments (evolve v1 119058482281680, roar v1 134275126436471).
- **Deep research:** [[2026-11-11 Research - Shark game world and polish bible (deep research report)]] (in `Research notes/MEGA BITE/Bible/`); key rules added to K06 in the Brain.

#### Not yet checked in Play
The 3x trench from the swim view, the new props, the Megalodon at 2.1 and the roar sound in a real F-key roar.

#### Next
HSE-style models for the other sharks; a world "life" pass (schools, gentle giants, swaying kelp); more UI motion (toasts, quest card, progress bar shine).

## 2026-11-11 MEGA BITE - Quality pass 2 (good TikTok refs, living reef, guide arrows, hero-light cutscene)

> status: built in Studio and checked in Play. Not published.

### MEGA BITE: quality pass 2 (11 Nov, 18:24–19:05)

Owner at 18:24: "the tiktok references uis and animations and game quality are way better than this." Then at 18:29: "not the shark video in tiktok reference, that one is one of the worst one."
Direction note: [[2026-11-11 Research - Modern UI direction (owner feedback + all TikTok UIs)]]. The Shark Shop TikTok is banned as a reference for everything.

#### Gap audit (our new-player view vs the references)
1. **World:** one flat pale blue with low contrast, an empty sand floor, no focal point, little life.
   - The diving-game reference has dense colourful coral, god rays and depth haze.
   - The modern-UI reference has strong contrast and a landmark at spawn.
2. **HUD:** on PC our HUD inflated 1.3x (the tablet path), about 1.5x the reference's size.
3. **Motion:** no guiding arrows in the first seconds. The evolve cutscene darkened the screen flatly, so the shark went dark too.

#### Built
- **Living reef (from the diving game):**
  - The 30 flat-top "Mesa" pillars with pink table-coral tops (the Shark Shop look) were swapped for the plain Spire and Boulder rock meshes.
  - 673 coral pieces form `MB_Map.CoralOutcrops`: 57 outcrops of 10–26 pieces around every rock in the reef and down the slope (thinner past r 440), plus a 90-piece `SpawnReef` around the spawn. They hug the terrain normal and have CanCollide and CanQuery off, so sharks never snag.
  - Coral is recoloured from the cyan textures to a reef palette: BranchCoral pink, violet, orange, yellow or teal; BubbleCoral yellow, orange, pink or violet; BrainCoral lime, orange, violet or rose; SeaFan magenta, violet, red or orange; Kelp greens. The original texture is kept in the `OrigTexture` attribute.
- **Water:**
  - Atmosphere: Density 0.40, Offset 0.18 (clear up close), Colour 46,150,196, Decay 10,38,98 (deep blue far away), Glare 0.15, Haze 1.9.
  - Colour correction: Contrast 0.26, Saturation 0.38. Exposure -0.1. Sun rays 0.13.
  - The 14 light-shaft beams are brighter (1.6) and more opaque.
  - Backups are in `ServerStorage.MB_Backup_TrenchRing_11Nov`: `Lighting_preDiving` and `Border/Landmarks/Reef_preDiving`.
- **HUD size:** `UIKit.AttachScale` now uses the 1.3 boost only on TOUCH tablets. On PC the HUD stays at 1.0, the reference's size; phones are unchanged.
- **Guide arrows (`MB_GuideArrows`, from the modern-UI reference's ground chevrons):**
  - What they look like: 8 white chevrons with a navy outline, laid on the sea floor by raycast. They flow from your shark toward the nearest fish you can eat, at 10 studs/s.
  - When they show: only for Evo 1, before your first Fossilize, and only when the nearest edible fish is 20–260 studs away. They fade in and out at both ends.
- **Evolve cutscene, hero light (from the RNG Battlegrounds and bbstudios references):**
  - The flat dark overlay is gone; it now sits at 0.92.
  - The world grade drops to Brightness -0.24, Saturation -0.45, Contrast 0.25. The Atmosphere closes in (Density 0.6, dark Colour and Decay) and is restored afterwards.
  - The shark gets a Highlight (the hero colour at fill 0.9, a white outline at 0.2), a PointLight in the hero colour (brightness 6), and rising glowing motes. It fades out with the rest and is cleaned up.
  - Result: dark water, the shark glowing in one colour, the name card on the dark.

#### Files
`MEGA BITE/Art/../map/`: reef_before_after_diving.jpg, evolve_cutscene_hero_light.jpg, guide_arrows_first.jpg (the outputs folder).

#### Next (my order)
1. The quest card, the toasts, and EXP "+N" pops with fly-to-counter to match the modern-UI reference's juice.
2. A focal landmark at spawn (a wreck with a glowing chest, or a giant coral arch) and a gentle giant passing near spawn.
3. A Red Trench boss/threat intro card (Wisp and Blade).
4. Bring back the caustic light on the terrain.

## 2026-11-12 Relay to the shark chat - 3D hero card screen + model switch

### Relay to the "Shark game design ideas" chat (12 Nov 2026, 00:44)

From the owner, passed on by the video-editing chat. Two things.

#### 1. Owner's note
The owner says this chat "has been switched to fable 5.2 high".

#### 2. How the 3D pet screen works (for a shark screen in MEGA BITE)
The owner recorded a pet simulator and asked how its Pets window works. Full study: [[2026-11-12 Watch study - 3D pet card and egg hatch screen (owner recording 11 Nov)]] (Roblox Playbook, Research notes). Worked out from the frames; the game's code was not seen.

**What it is:** a flat inventory panel on the left, and on the right ONE hero card that is a real 3D object in front of the camera. It sits in perspective, tilts a few degrees toward the mouse, spins around when another pet is clicked, and the pet on it is the real 3D model. The world behind is blurred; the card and pet stay sharp.

**Probable build:**
1. Depth of field focused close to the camera (far = blurred), plus a dark tint, switched on when the window opens. A plain BlurEffect would blur the card too.
2. The card = a thin Part held in front of the camera every frame (camera CFrame x an offset to the right), SurfaceGui on the front (name, stars, rarity, stats, buttons) and one on the back.
3. Tilt = a few degrees from the mouse position, smoothed with a spring.
4. Spin = tween 180 degrees on a click, swap the content while it is edge-on.
5. The model = the real model welded slightly in front of the card with an idle animation; it may stick out past the card's edges.
6. Glow = a soft glow picture in the rarity colour on a slightly larger plate behind the card.
7. Egg hatch uses the same trick: the egg, then the pet, held in front of the camera; ring, sparkles, rays, flash and confetti are 2D images over it.

**For MEGA BITE:** use it for the ONE selected shark in the shark/evolution window, never for the list. On phones: depth of field is a full-screen pass, so test on the cheapest phone and fall back to a plain dark tint; no mouse there, so use a slow idle sway; text on the card at least 14 px as seen on screen; respect Reduce Motion (no tilt, fade for the spin). A SurfaceGui close to the camera needs a high pixels-per-stud value or its text goes soft.

Nothing here is a decision: the owner asked how it works, not to build it yet.

## 2026-11-13 MEGA BITE - Dunkleosteus sounds

### MEGA BITE - Dunkleosteus sounds (13 Nov 2026, 14:20-14:45)

Owner 14:19: "put sfx for the new ones". The new one in the game is the Dunkleosteus (evolution 8); it used the Hammerhead's ram sound and the shared bite.
Status: **in Studio, tested in Play, not published.**

#### The sounds (our own synth, code in `Audio\dunkleosteus\dunk_sfx.py` + `sfxlib.py` = the helpers of `Audio\abil3\abil3.py`)
Family: bone and stone (armour plates, bone blades) with a lime-green glow shimmer, so it never sounds like the Hammerhead.

| Name | What it is | Length | LUFS / true peak | Asset id (Approved) |
|---|---|---|---|---|
| BoneBite (3 takes) | two bone blades snapping shut (a hollow wood-block TOK, not teeth) + the heavy jaw + a crunch + bubbles | 0.55 s | -14.1 / -1.5 to -2.2 dB | 70831803825527, 134012567956136, 135764103492917 |
| BoneRam | the ability BONE RAM on the HammerRam clip's timeline: armour plates locking + deep growl, charge whoosh, the skull TOK at 0.42 s (the clip's Ram marker), rubble, lime shimmer, bubbles | 1.70 s | -13.1 / -1.7 dB | 115950574660984 |
| EvolveAncient | evolving INTO the Dunkleosteus: horn + plates rising, the hit on the cutscene's white flash at 1.1 s, G-major bells + glow + bone chips | 3.30 s | -13.6 / -1.1 dB | 119956363824077 |

Listening file: `Audio\dunkleosteus\MEGA BITE - Dunkleosteus sounds (bite x3, Bone Ram, evolve).mp3`.

#### Wiring
- `MB_Sounds`: new `remap`: a shark model can carry its own version of a sound with the attribute `MB_SoundMap` (`"Bite=BoneBite,HammerRam=BoneRam"` on `Sharks.Dunkleosteus`). Sounds placed on that shark are swapped. 2D sounds use the local player's own shark, but only for `Bite` and `Gulp` (the Kraken's slam also plays `HammerRam` in 2D and stays the Kraken's).
- `GameConfig`: `C.SoundPitch[8] = 0.72` (the shared body sounds — swish, gulp, dart, hurt — play deeper for the biggest shark); evolution row 8 `evolveSound = "EvolveAncient"`.
- `MB_HUD` evolve cutscene: plays the new evolution's `evolveSound` when it has one, else the usual `Evolve`.
- Backups: `MB_Sounds_preDunkSfx_13Nov`, `GameConfig_preDunkSfx_13Nov`, `MB_HUD_preDunkSfx_13Nov`.

#### Tested (Play)
- Eating (2D bite) and a bite on the shark -> BoneBite; the ability on the shark (pressed F) -> BoneRam playing; the Kraken slam (2D HammerRam) -> still the Hammer sound; swish at speed 0.70.
- Evolving Megalodon -> Dunkleosteus: the cutscene plays EvolveAncient ("DUNKLEOSTEUS! ... NEW ABILITY: BONE RAM!").
- 0 script errors.

#### Note
- The test account was at FOSSIL IV with 274K EXP when this Play session started (it was FOSSIL III, 1.4M EXP earlier): a Fossilize happened between sessions, not from these tests (only the Fossilize button sets FossilTier). EXP was put back to what it was at the start of the session.
- Mosasaurus and Leviathan get their own sound sets when they are built (same MB_SoundMap way).

## 2026-11-13 MEGA BITE - Hunters, lighthouse lamp, kill feed, biome sounds, tier rooms (start)

### 2026-11-13 MEGA BITE - Hunters, lighthouse lamp, kill feed, biome sounds, tier rooms (start)

Owner 10:24: "start kill feed with portraits, tier rooms in the Shop/Index, landmark uses (lighthouse lamp), biome sounds, hunters for big sharks."
Research used: [[2026-11-13 Video watch - HSE all sharks + Astaroth (NextGen Gaming)]] ("For MEGA BITE", items 1, 3, 4, 6; mechanics and layout only).
Nothing is published. Studio only. Tested in Studio Play with one player on PC unless it says otherwise.

#### 1. Hunters for big sharks (built, tested once)
- From the Great White up, red hunters come ONLY for you in the Open Sea: first after 75 s as a big shark there, then about every 3.5 min.
  Great White: 1 Red Hunter (the Great White model x1.5, red). Megalodon: 2 Red Titans (the Megalodon model x1.5, red).
- They hunt only their mark (never smaller sharks), follow it anywhere in the Open Sea, leave after 55 s or when the mark reaches the reef.
- You can beat one in about 10 bites: EXP on every bite, about 2,500 (Red Hunter) / 7,200 (Red Titan) in all before boosts.
- Damage 300 / 450 a hit (never more than 45% of your HP). The first test used 420 / 620: a Great White that stood still was
  chomped in about 10 s (other predators helped), so it was lowered. The lower numbers are NOT re-tested.
- Where: `GameConfig.Predators.Hunt`, types `RedHunter` / `RedTitan`; `MB_PredatorServer` (pool + "THE HUNT" loop);
  `MB_PredatorClient` (tpl + toast); templates `MegaBite.Creatures.RedHunter / RedTitan` (red SurfaceAppearance).
  Backups `*_preHunters_13Nov`. Test hook: `ServerStorage.MB_PredDev:Invoke("hunt")`.
- Not done: a model of their own (the research's kid-friendly idea was a harpoon submarine; that needs a design sheet first).

#### 2. Kelp Lighthouse lamp (built, tested)
- Swim inside the tower (door or the broken hole): the lamp lights for 60 s, you get EXP (3% of your evolution's span),
  a golden fish appears 140-230 studs away and the lamp's gold beam points at it for everyone. The lamp goes out when the fish is
  eaten or leaves, then rests 4 min. When it is ready the lamp breathes and gold stars drift out of the door.
- Where: `GameConfig.LandmarkUses.Lighthouse`; server `MB_LandmarkUses` (attributes LampUntil / LampReadyAt / LampTarget on
  the Lighthouse model); client `MB_LandmarkUses`; `MB_FishServer` got `_G.MB_GoldenAt(x, z, y)`.
- Tested: lit on entering, +106 EXP (x2 boost), golden fish spawned, beam on. The beam was faint from 150 studs, so it was made
  wider and less see-through; that change is not re-checked by eye.
- The other four landmarks have no use yet.

#### 3. Kill feed with portraits (built, layout tested with sample rows)
- `StarterPlayerScripts.MB_KillFeed`: a row per Red Trench kill, top-left under Roblox's own buttons: [portrait] NAME ATE NAME
  [portrait]. Gold = you ate, coral = you were eaten. Up to 4 rows, 6 s each. Player portraits = their Roblox headshot; a sea
  creature of the Trench (no account) = its first letter on a coloured round tile. Hidden while a window is open.
- `MB_PvPServer` now sends the eaters' user ids with "PvPEaten" (backup `MB_PvPServer_preKillFeed_13Nov`).
- Not tested with a real Trench kill (needs 2 players or a Trench fight); the first headshot can take a second to load.
- Not done: the big gold words for the eater (the PvP reward pop already exists).

#### 4. Biome sounds (done: all four Approved and switched on, 13 Nov about 11:05)
- Four seamless 12 s loops, our own synth (`MEGA BITE\Audio\biomes\biome_sfx.py`): AmbKelp 82819656154882 (N),
  AmbRuins 85305714102375 (E), AmbBones 113734425326839 (S), AmbGlow 108497907949793 (W). About -24 LUFS, energy in 250-4000 Hz.
- `StarterPlayerScripts.MB_BiomeSound` fades them in outside the reef and cross-fades at biome borders. All four are in
  `MB_Sounds.List` (vol 0.22, loop). Checked in Studio Play in the Glow Gardens: AmbGlow playing at 0.22, the other three
  silent, all four loaded (12.0 s), no script errors. Nobody has LISTENED to them yet (measured, not heard): the owner should
  judge the mix against the reef ambience and the effects.
- WhaleSong 118006360788733 and KrakenRise 118505351629475 are Approved and in `MB_Sounds.List` now.

#### 5. Tier rooms in the Shop/Index (checked, not built)
- Live check: the Index is a FISH Index only (12 tiles by rarity + a hero card). There is no shark page, so there is nothing
  to recolour yet.
- Plan: a SHARKS tab in the Index. All 7 evolutions on one page in three tier rows (REEF: Minnow, Clownfish, Barracuda /
  OPEN SEA: Reef Shark, Hammerhead / APEX: Great White, Megalodon); owned = full colour, next = its EXP need, later ones =
  silhouettes with the need; the window colour follows the chosen shark's tier (teal / blue / gold, always bright); the hero
  card shows the shark. Needs `MB_Index` (tabs) and `HeroCard` (a shark view).

#### 6. Fish Index tiles (owner 10:48: "make these colors better and the pictures brighter and look better and more vfx") - done
- `StarterPlayerScripts.MB_Index` (backup `ServerStorage.MB_Index_preTileFx_13Nov`).
- Colours: three-stop glossy gradients, light at the top. Common = sky blue, Rare = deep royal blue (they looked the same
  before), Uncommon green, Epic purple, Legendary gold.
- Pictures: brighter viewport light (ambient 170 -> about 235), every fish fills its tile (camera distance per fish instead of
  one distance for all), a soft white light behind the fish (the kit's own glow image), a gentle bob.
- VFX (only while the Index is open): 3 bubbles rise in every found tile; twinkles blink at new spots, more for rarer fish
  (Uncommon 1, Rare 2, Epic 3, Legendary 5); the old foil sheen stays. No rays.
- Seen in Studio Play at 1220 x 730. Not checked on a phone. The fish pictures take a few seconds to appear the first time.

##### Fish Index tiles, pass 2 (owner 10:52: "it still look unattractive, it should be better")
- Pass 1 was too pale (white tops + a big white glow washed the tiles out). Pass 2 was rebuilt from the backup as a
  collectible-sticker tile: rich rarity colours (Rare is indigo now), a bright spot in the middle, a darker floor, a white
  bevelled inner rim, a top shine; every fish has a dark ink outline + drop shadow (a second all-dark picture of it behind,
  7.5% bigger and 2 px lower, same camera), is bigger and tilted 6 degrees. Bubbles and twinkles as in pass 1.
- Two pictures per tile now, redrawn 20 times a second instead of every frame. Not measured on a phone.
- Lesson for UI tiles: keep the background saturated to the edge and put the light only behind the subject; an outline on
  the subject does more than any glow.

## 2026-11-13 MEGA BITE - Kraken is the late-game boss (Titan Sea)

### MEGA BITE - The Kraken is the late-game boss (Titan Sea)

Owner 13 Nov 15:08: "it is suppose to be a late game boss" (after [[2026-11-13 MEGA BITE - Kraken x2.75]]).
Based on: [[2026-11-13 MEGA BITE - Bigger sea, landmarks and giant creatures (plan)]] (the Kraken was planned as a world event for
everyone in the Glow Gardens, small sharks on the tentacle tips) and [[2026-11-13 MEGA BITE - The Titan Sea (bigger map)]]
(the Titan Sea is the "even further" place for the Megalodon, but had no giant of its own yet). Decided without asking (owner rule).

#### Decisions
- **Where:** its pit moved from the Glow Gardens (-790, 180) to the TITAN SEA, west side, (-2120, 180) (r 2128; the Titan's
  Gate is on the east side). The shelf there is about -54, the same depth as before, so the size and rise are unchanged
  (660 studs, mantle through the surface). Bright gold sand, giant props around it: it stays in the "never dark" rule.
- **Who:** `Kraken.MinEvo = 7` (Megalodon and bigger). Smaller sharks can't hurt it: their bites are ignored on the server,
  and the client shows "Too small to hurt the Kraken! Evolve to MEGALODON" and the bar hint "TOO SMALL! ONLY MEGALODONS AND
  BIGGER CAN HURT IT". Slams still knock them back (never a kill).
- **When:** it only rises while a MinEvo+ player is in the server (otherwise it checks again in 20 s). First 6 min, then every
  10 min (Saturday x2) as before.
- **Who hears about it:** the rise toast, the horn and the red minimap dot are for Megalodon+ players. Smaller players get a
  quiet goal toast instead: "The Kraken is rising in the Titan Sea... only MEGALODONS can fight it!" (something to grow
  towards, without pulling small sharks across the PvP trench). "Beaten / sank" toasts: big players, or anyone near.
- The spawn-reef KRAKEN SATURDAY sign now says "in the TITAN SEA".

#### Built (Studio)
- GameConfig: `Kraken.Site = (-2120, -54, 180)`, `UpY -80`, `SunkY -402`, `MinEvo = 7`; `World.Arenas[1].pos = (-2120, 0, 180)`.
- MB_GiantsServer: rise only with a big shark in the server; bites from Evo < MinEvo ignored.
- MB_Giants (client): `big()` gate for toasts, horn, map dot, bites; the bar hint follows your size live.
- Terrain: old pit refilled with `MB_WorldGen.write(-1024, -640, {0, 384})` (natural seabed back); new pit dug (FillCylinder
  r 112, rim bevel r 126). Lair rocks and glow mushrooms moved with it (same height above the floor).
- MB_TitanDress: now keeps `World.Arenas` clear; re-run (2,205 props, 0 in the arena). MB_WorldDress re-run (3,305 props;
  the old pit area is dressed again). MB_WorldBake re-run (14.2 s).
- World map v3: pit drawn at the new place, props re-exported from the live map (`UI\map_art\v3\`, `worldmap_render_v3.py`,
  `clusters_v3.json`). Tiles (Approved): 00 129354522969190, 01 76181550324926, 10 84279543656804, 11 73694853529357.

#### Play test
- Clownfish alone: the Kraken does not rise. Clownfish during a fight: 0 damage to it, the "too small" toast shows.
- Megalodon: bites work (HP 0.85 -> 0.70 in 6 s), slams, sink. 0 server and 0 client errors. Test account EXP restored.

#### Backups (ServerStorage)
GameConfig_, MB_Giants_, MB_GiantsServer_, MB_TitanDress_, MB_UpdateSign_, MB_WorldMap_, MB_KrakenPit_ (all `_preLateKraken_13Nov`),
terrain `MB_TerrainBackup_OldKrakenSite_13Nov`, `MB_TerrainBackup_NewKrakenSite_13Nov`.

![[kraken_titan_sea.jpg]]
![[kraken_too_small.jpg]]

## 2026-11-13 MEGA BITE - Long work order (owner away, no questions)

### 2026-11-13 MEGA BITE - Long work order (owner away, no questions)

**Owner, 13 Nov 03:40 (verbatim):** "do all the models, dont ask me any questions because i am gonna go for a long time now. and quality > quantity so do everything as you like, take as long as you want. i wanna see a real QUALITY game that can compete the Triple A games while still having mobile players not lag. also remember that on phone, theres joystick and jump button. also make the map interactable also make the minimap bigger. also on leaderstats put which evolution ur at and also exp. also make like a health system where the sharks damage you and not die instantly and also a health system for npcs too where u can damage them and not eat instantly if theyre tanky but if its tanky or deal high damage or glass cannon, the exp must be equal to the effort they put in into beating the enemy. also they get exp on every hit and not just when they finish eating so that people cant like steal on the final hit. do everything that u need to do like modelling, everything that u havent done because im going for a long long time. strictly dont ask any questions. also make the map landscape like realistic terrain because rn the spawn area is high and the other areas are sunk in and also the npc pathwalking need to be better because some are stuck in ground, noclips into props, stays in one place. also make the map generally better like an open world that people can explore but it gets harder the further they get. also put treasure chests at the landmarks / monuments that reward greatly to its chance of finding landmarks / monuments. further it gets, the creatures will be harder creature. also when u become great white / megalodon, the game becomes easy because theres not much to eat afterwards. no questions **STRICTLY**, only ask questions after doing all the tasks that u havent done because i will be giving u a infinite time."

Rules that still hold: never publish, spend, post, delete or message without a clear yes; no passwords; models with the sheet skill, about 7K triangles per landmark; HIGH QUALITY only; all research in the vault; code-made sounds; a new asset id only after Approved. The owner approves models after the fact now (he said: do all of them, no questions).

#### Task list (status is kept here; update after every finished item)
| # | Task | Status (13 Nov, after the model pass) |
|---|---|---|
| 1 | Ocean King statue (model + texture + Studio) | DONE, placed with its chest |
| 2 | Leaderstats: evolution + EXP | DONE |
| 3 | Minimap bigger | DONE (real sea picture, pin + arrow) |
| 4 | Phone: joystick + jump button never under HUD parts | DONE (Roblox's own stick and JUMP are off; our stick + buttons only) |
| 5 | Health system: predators damage you (no instant death) | DONE (Combat v1) |
| 6 | NPC health: tanky prey takes several bites, EXP per hit, EXP = effort, no kill steal | DONE (Combat v1) |
| 7 | Late game: more to eat / fight as Great White and Megalodon | DONE v1: four giant prey fish, feat words, big multiplier ([[2026-11-13 MEGA BITE - Late game v1 (giant prey fish)]]); the giant creatures follow after upload |
| 8 | Terrain: natural seabed | DONE (World v2) |
| 9 | NPC movement: no ground clipping, no prop clipping, no standing still | DONE (audit clean) |
| 10 | Bigger open world, harder the further out | DONE (World v2: rings) |
| 11 | Landmarks placed + treasure chests | Lighthouse and Ocean King placed with chests; whale skeleton, crystal arch and galleon are built and WAIT FOR UPLOAD |
| 12 | Map interactable | chests, world map with pins; landmark uses (lighthouse lamp etc.) still to do |
| 13 | Remaining models | ALL BUILT, waiting for upload: galleon, whale skeleton, crystal arch, 8 Open Sea props, turtle, blue whale, colossal eel, Kraken |
| 14 | Giants in the game: friendly turtle + whale, eel ambush, Kraken event | todo (needs the models in Studio) |
| 15 | Video ideas: pun pop-ups, big multiplier, kill feed, tier rooms | feat words + big multiplier DONE; kill feed and tier rooms todo |
| 16 | Phone performance check + both kid sims again | DONE: under 1M triangles; sims: [[2026-11-13 MEGA BITE - Kid simulations on World v2 (round 6)]] |

Live status and the upload list: [[2026-11-13 MEGA BITE - Long work order status (13 Nov)]].

Order: 1, then the systems (2-7) because they change how the game plays, then the world (8-12), then the remaining models and creatures (13-14), then polish (15-16).

## 2026-11-13 MEGA BITE - Mosasaurus and Leviathan (evolutions 9 and 10)

### MEGA BITE - Mosasaurus and Leviathan (evolutions 9 and 10), 13 Nov (owner AFK)

From the approved sheets of [[2026-11-13 MEGA BITE - New evolutions after the Megalodon (plan and sheets)]] (owner 13:22 "good").
Built like the Dunkleosteus ([[2026-11-13 MEGA BITE - Dunkleosteus (evolution 8)]]) and with the 3D relief from the start
([[2026-11-13 MEGA BITE - 3D relief on all player sharks + Minnow front]]). Nothing published.

#### Models (FishKit v3 + relief, roblox-3d-model-from-sheet)
| | Mosasaurus | Leviathan |
|---|---|---|
| Look | sea lizard: croc snout, closed toothy mouth, glowing orange eye, orange glow line, 4 flippers (front pair from the top view) | black-scaled sea dragon: red spine sail along the whole back, 2 horns, red belly + jaw, gold seams, yellow eye, 2 fangs, red wing-fins (top view) |
| Kit | length 6.4, NR 34 / NA 26, fins 14/18, mouth closed (7 upper + 4 lower teeth), front_w 0 | length 7.0, sail bridged in 4 segments with explicit rows, fins 11/14 (the sail's spine tips stay clean) |
| Triangles | ~19K | 21,380 |
| Model / texture | 71393940885623 / 120051110846419 | 100371859605757 / 130380591380883 |
| Skins Coral / Lantern / Ghost / Ember | 102579733958161 / 126015898368307 / 106002905765557 / 70788949060801 | 106587597934245 / 115613181406831 / 135506855270507 / 75412480268915 |
Vault: `Art\Mosasaurus_hse\`, `Art\Leviathan_hse\` (cfg.py, rig.json, sheet, fbx, tex, skins, views).

#### In the game
- `GameConfig.Evolutions[9]` Mosasaurus: ability **SEA LUNGE**, exp 520,000, size 38, cruise 25 / top 52 / turn 84, bodyScale 3.13 (~165 studs).
- `GameConfig.Evolutions[10]` Leviathan: ability **INFERNO ROAR**, exp 1,500,000, size 48, cruise 26 / top 54 / turn 80, bodyScale 3.66 (~210 studs), evolveSound EvolveLeviathan.
  (EXP lines are a first guess: Megalodon 40K -> Dunkleosteus 160K -> 520K -> 1.5M; the kid sim tunes them next.)
- Clips: Mosasaurus = new `MB_Anim.MosasaurusClips` (the Megalodon's set + the Great White's Breach re-scaled; SEA LUNGE leaps
  out of the sea, mosasaurs really did). Leviathan = `MegalodonClips` (its TidalRoar).
- INFERNO ROAR's rings are fire-orange: `AbilityVFX FX.Roar` reads the model attribute `MB_RoarColour` (Megalodon stays cyan).
- Models were made from a copy of the Megalodon + `ServerStorage.MB_Reinstall`; `JawPivot` = the kit's mouth corner in the
  Jaw bone's space, `JawHinge` = the mesh's side axis. AbilityColor / UIKit.AbilityIcon / SoundPitch (0.68, 0.64) / SkinTex added.
- The Shark Index (SHARKS tab) shows both in the ANCIENT row by itself.

#### Sounds (our own synth: `Audio\evo910\new_sfx.py`, all Approved)
| Name | Ids | What |
|---|---|---|
| MosaBite | 96660021378573, 87158990921191, 100894783225476 | long jaws clap shut (two clacks along the snout) + slap + reptile huff |
| MosaLunge | 84029946864604 | SEA LUNGE on the Breach timeline: rasp, BURST 0.50 s, jaws CLACK 0.62 s, back in |
| LeviBite | 97714820424019, 127090724558520, 123474020525359 | dragon chomp + ember crackle + scale clink |
| InfernoRoar | 75632557173706 | INFERNO ROAR on the TidalRoar timeline: inhale, roar at 0.32 s + fire-water jet + 3 waves |
| EvolveLeviathan | 92353601718185 | riser + embers, hit on the 1.1 s flash, G minor -> G major bells |
Wired with `MB_SoundMap`: Mosasaurus "Bite=MosaBite,Breach=MosaLunge", Leviathan "Bite=LeviBite,TidalRoar=InfernoRoar".
The Mosasaurus evolves with EvolveAncient (the ancient family).

#### Play test (Studio, one player)
Both spawn with their model and texture, abilities play their clip + own sound (pooled Sound ids checked), the Leviathan
evolve cutscene reads "LEVIATHAN! ALL 10 SHARKS!", 0 errors. The test account (911K EXP) is now a Mosasaurus by the rules.

#### Backups
`GameConfig_preEvo910_13Nov`, `UIKit_preEvo910_13Nov`, `MB_Sounds_preEvo910_13Nov`, `AbilityVFX_preEvo910_13Nov`.

![[mosasaurus_ingame.jpg]]
![[leviathan_roar.jpg]]
![[leviathan_evolve.jpg]]

## 2026-11-13 MEGA BITE - Own abilities for evolutions 8-10 (icons, BONE RAM)

### MEGA BITE - Own abilities for evolutions 8-10 (13 Nov evening, owner AFK)

Owner 18:01: "do 3,4,5 and then 1,2 and then 6" - item 2 = the Dunkleosteus' own ability. Its BONE RAM borrowed the
Hammerhead's clip, gold VFX and button icon. The Mosasaurus and Leviathan also borrowed the Breach and Roar icons.

#### What changed
- **Icons (ChatGPT sheet, one try; magenta keyed, cut, 256 px):** BONE RAM = armoured fish charging with a lime impact;
  SEA LUNGE = the Mosasaurus leaping out of a splash; INFERNO ROAR = the Leviathan's head roaring orange waves.
  Ids (Approved): BoneRam 124212372546700, SeaLunge 77737022872563, InfernoRoar 133682228634259.
  `UIKit.Icons` BoneRam / SeaLunge / InfernoRoar, `UIKit.AbilityIcon` points the three abilities at them.
  Files: `UI\icons_evo810\` (the ChatGPT sheet, the three icons, a dark/light preview).
- **Colour:** new `UIKit.Colors.Lime` (9BEA45); `AbilityColor["BONE RAM"] = "Lime"` (button bubble). The ram VFX reads the
  model's `MB_RamColour` (lime) and `MB_RamColour2`, so the Hammerhead keeps its gold.
- **The move:** `MB_Anim.DunkleosteusClips` - at the skull hit (0.36-0.62 s) the bone jaws snap open wide (up to 0.63 rad)
  and shut again, so BONE RAM is a ram AND a guillotine bite (real Dunkleosteus opened its jaws in a flash). The sound
  (BoneRam, hit at 0.42 s) already lines up.
- Sounds were already its own (BoneBite, BoneRam, EvolveAncient).

#### Checked in Play
Dunkleosteus: lime button with the new icon, lime ram flash and crescents; Leviathan: INFERNO ROAR button with its icon.
0 errors. Test account EXP restored.

#### Backups
`UIKit_preAbilityIcons_13Nov`, `GameConfig_preAbilityIcons_13Nov`, `DunkleosteusClips_preJawSnap_13Nov`.

![[boneram_lime.jpg]]
![[leviathan_button.jpg]]

## 2026-11-13 MEGA BITE - Polish pass + leftovers (Shark Index, quest fit, preload)

### MEGA BITE - Polish pass + leftovers (13 Nov, owner AFK)

Owner 15:35: "do 3,4,5 and then 1,2 and then 6 at last. no questions" (3 = 3D on six sharks, 4 = polish, 5 = leftovers).
The friends never said WHAT to polish, so I played through every screen (HUD, Shop, Index, Settings, spawn view, every
evolution) as a picky kid and fixed what a kid would notice. Earlier the same day: [[2026-11-13 MEGA BITE - 3D relief on all player sharks + Minnow front]].

#### Polish (found in my play-through, all fixed in Studio)
| What a kid saw | Fix | Where |
|---|---|---|
| The quest "EAT 5 FISH IN A FEEDING FRENZY" ran past the edge of the NEXT UP card | the line scales down to fit (max 18, min 9) | `MB_HUD` qLine |
| A newly evolved shark was pitch black for a second (its texture was still loading) | every shark's mesh + texture preloads 4 s after joining | new `StarterPlayerScripts.MB_Preload` |
| The KRAKEN SATURDAY sign sat in the middle of the first view, over the shark | moved ahead and up (spawn + (0, 38, -60)), a bit bigger so its second line reads | `MB_UpdateSign` |
| A Great White saw MEGALODON twice in the right column (next shark + the locked Fossilize tile) | the locked tile is labelled FOSSILIZE (tap: "unlocks at MEGALODON") | `MB_HUD` itFossil |
| "Eat 27 fish in the OPEN SEA" for a Megalodon in the Titan Sea (it counts every fish past the reef) | loop quest text "Eat %d fish out in the SEA" | `GameConfig` quest loop |

Skin preloading was tried and taken out: brand-new image ids only print "no content representation" warnings until the
CDN has them (they load fine on first use).

#### Leftovers
- **Minnow's dark line on the back:** gone with the rebuilt Minnow (checked in the top view).
- **Quest text for Titan Sea fish:** done (above).
- **Tier rooms in the Index = the SHARKS tab (built):** FISH / SHARKS tabs (`K.Tabs`) on top of the Index window. The Shark
  Index shows every evolution in tier bands: REEF (teal: Minnow, Clownfish, Barracuda), OPEN SEA (blue: Reef Shark,
  Hammerhead), APEX (gold: Great White, Megalodon), ANCIENT (purple: Dunkleosteus and the next ones). Grown = full colour +
  tick, you = gold edge, next = dark shape "NEXT · 160K EXP", later = dark shape + padlock. A bar "7/8 GROWN", a hint line
  "Next: DUNKLEOSTEUS at 160K EXP". Tapping a shark shows it on the 3D hero card (ability, grows at, lives in). It reads
  `C.Evolutions`, so the Mosasaurus and Leviathan appear by themselves. Tested in Play, 0 errors.
- Backups: `MB_HUD_prePolish_13Nov`, `MB_UpdateSign_prePolish_13Nov`, `MB_Index_preSharkTab_13Nov`, `GameConfig_preQuestText_13Nov`.

## 2026-11-13 MEGA BITE - Round 7 build (Titan Levels, crews, Titan's Gate, Kraken Saturday, tall props)

### MEGA BITE - Round 7 build (13 Nov 2026, afternoon)

Owner: "ok do all that" = the five items from [[2026-11-13 MEGA BITE - Kid simulations round 7 (debate, quality nerd, impatient)]].
Everything is in Studio, **not published**. `MB_FreshPlayer` is `false`.

#### What was built

| # | Item | Where | State |
|---|---|---|---|
| 1 | **Titan Levels**: a gold bar above FOSSILIZE for the Megalodon | `C.Titan`, `C.TitanNeed`, `C.TitanLevel`; server + client `MB_TitanLevels` | Tested in Play |
| 2 | **Crews**: Roblox friends in the same server, max 4, EXP bonus near each other, no biting crewmates, crew bonus at the Kraken | `C.Crew`; `MB_CrewServer`, `MB_Crew` (chip top-left, invite button) | Built; **needs 2+ players to test** |
| 3 | **Tall props mixed** | `MB_WorldDress` `put()`; in-place swaps in Border / RedTrench | Measured (below) |
| 4 | **The Titan's Gate**: landmark 6 at (2180, 340) with a chest (share 0.25); red hunters also hunt in the Titan Sea | `MB_Map.Landmarks.TitanGate`, `MB_Map.Chests.TitanGate`; `MB_PredatorServer` | Tested in Play |
| 5 | **Update sign at spawn** + **Kraken Saturday** (twice as many Krakens, bonus x1.5, live countdown in UTC) | `MB_UpdateSign`; `C.Giants.Kraken.SatEvery / SatBonus` | Sign tested; the event itself only runs on a real Saturday |

#### Titan Levels: changed after the first test

First version: one level per 20,000 EXP, a Gold Rush with every level. In the test account (Fossil III + x2 pass = EXP x6) the shark went from level 11 to level 51 in about 12 minutes, so the Gold Rush never stopped. Fixed the same afternoon:

- Each level is 8% bigger than the last: `need(L) = 20000 x (L + 0.04 x L x (L - 1))`. Level 1 = 20K, level 10 = 272K, level 25 = 980K, level 50 = 2.96M EXP past the Megalodon.
- A level gives a Gold Rush at most every 45 s (`RushGap`), and never shortens a longer rush (the Kraken's).
- Checked: level 28 -> 29 gave a rush, 29 -> 30 right after did not renew it.

#### Checks (Play, Megalodon)

- 0 script errors or warnings on the client in three sessions.
- Chest at the Titan's Gate opens (`ChestAt` set, refill 15 min). Base reward for a Megalodon = 7,500 EXP x the player's multipliers.
- World map: 6 landmark rows fit, "6/6 FOUND".
- A hunt started in the Titan Sea (2 Red Titans).
- Zone toast in the Titan Sea: changed to gold, "TITAN SEA · x3 EXP · no PvP" (it used the red danger style). Edited and parse-checked, **not yet seen in Play**.
- Movement audit, 16 spots (Open Sea, Trench, Titan Sea), 58,679 fish samples and 11,424 predator samples: 0 fish in the ground, 0 in solid props, 0 predators in solid props.
- **Found and fixed:** predator #24 (Big Chomper) had its home inside the Kraken's pit (the bake marks the pit as shut) and hung still at the surface. `MB_PredatorServer` now refuses homes and patrol points in a shut cell or inside an arena (`clearAt`). After the fix: 0 predator homes in an arena.

#### Quality-nerd measure after the build

Live map, `nerd_live_v3.lua`, 10 seeds per zone ("same prop again" per minute):

| Zone | Noon | Now | Forecast was |
|---|---|---|---|
| Reef (not touched) | 2.5 | 3.05 | 2.5 |
| Open Sea inner (r 300-720) | 3.2 | 2.4 | 2.0 |
| Open Sea outer (r 720-1150) | 3.87 | 3.23 | 2.2 |
| Red Trench | 6.4 | 3.0 | 3.0 |
| Titan Sea | 2.2 | 2.3 | 2.2 |

Model (`nerd_v4.py`): **38 -> 32 tells per 10 minutes** (the forecast said 25.7). Honest reading:

- The Trench hit its forecast. The Open Sea improved less than forecast.
- The first spire swap made the round boulder the new "same prop" (14-18% of what the kid sees). Second pass: 45% of spires are a moss rock or sea stack, 4 in 10 round boulders are a moss rock or flat rock; in the Trench a third of the branch corals and a quarter of the fans and kelp became anemones, barrel sponges, whip corals, tube sponges.
- The reef was not touched and moved 2.5 -> 3.05, so about ±0.5 per minute is noise.
- The measure counts one very tall spire again in every view it stays visible. Part of the remaining "Spire" tells are the same few spires, not copies.
- Titan Sea: the top repeat is the ruin column (82 in the sea + 9 at the gate).

#### Not tested / still open

- Crews with 2+ real players (bonus, no friendly bites, Kraken crew bonus).
- Phone test (owner's device): crew chip at top-left, Titan bar above FOSSILIZE, the sign at spawn.
- Kraken Saturday on a real Saturday.
- The Titan's Gate uses the generic chest icon on the map; it has no own drawn icon yet.
- From earlier today, still not re-tested: red hunter damage 300/450, lighthouse beam, slipstream cap, kill feed with a real kill.
- Tier rooms in the Shop/Index: not built.

#### Owner's friends (12:37)

"The game needs some polishing and also more evolutions cuz they got to megalodon and game got boring." Titan Levels is a bar, not a new shark. Next job: new evolutions after the Megalodon (sheet -> Blender -> upload, one at a time).

#### Backups in ServerStorage

`GameConfig_preRound7_13Nov`, `GameConfig_preTitanGrow_13Nov`, `MB_TitanLevelsServer_preGrow_13Nov`, `MB_TitanLevelsClient_preGrow_13Nov`, `MB_PredatorServer_preArenaHome_13Nov`, `MB_WorldDress_preRockMix_13Nov`.

Calc: `nerd_v4.py`, `nerd_v4_out.json`, `nerd_live_v3.lua`.

## 2026-11-13 MEGA BITE - World map v2 (whole world painted, zoom and pan)

### MEGA BITE - World map v2: the whole world painted, zoom and pan (13 Nov 2026, 12:45-13:05)

Owner 12:43: "also the titan area is not showing in map". Owner 12:44: "also make it so that u can zoom in map".
Status: built and tested in Play in Studio, **not published**.

#### What was wrong
The map picture (v1) stopped at the old wall, r 1780. The Titan Sea (r 1800-2480) was only a plain gold ring around it.

#### What the player gets now
- **The Titan Sea is on the map**: gold sand, turquoise meadows, rocks, columns and gardens where they really are (drawn from the live terrain and props). The Red Trench band now reaches r 1800. The Kraken's pit shows as a dark hole in the west.
- **Zoom**: mouse wheel, pinch, or the **+** and **-** buttons in the corners under the map. Up to 5x.
- **Pan**: drag the map while zoomed in.
- The first press of **+** zooms to where you are. A zoomed map re-opens on you.
- A press that does not move still drops the pin; a drag never does.
- The minimap uses the same new picture (it shows the Titan Sea under you).
- The landmark list now has room for 6 rows plus REMOVE PIN on its own line (rows 35 apart, was 40).

#### How it is built
- Picture v2: 2040 x 2040 px for r 0..2480, cut into **four 1024 px tiles** that overlap by 8 px (one 1024 picture would be blurry when zoomed).
- `MB_WorldMap`: `MAP_TILES`, `seaTiles(parent, z)`; the open map's picture is a frame of 4 tiles; `zoom`, `viewC` (view centre in world x, z), `toDisc(p)` places everything; `relayout()`, `setZoom(z, around)`, `screenToWorld(sp)`.
- `GameConfig.World.MapImgR` 1780 -> 2480.
- Backups: `ServerStorage.MB_WorldMap_preZoom_13Nov`, `GameConfig_preMapV2_13Nov`.

#### Asset ids (all Approved before use)
| Tile | Id |
|---|---|
| top-left (00) | 72299681106987 |
| top-right (01) | 79071428136074 |
| bottom-left (10) | 100164755844413 |
| bottom-right (11) | 96950682784089 |

#### Files: `MEGA BITE/UI/map_art/v2/`
- `worldmap_render_v2.py` (the painter), `decode_ring.py`, `ring.b64` (terrain height + material of r 1690-2530 on a 36-stud grid, exported from Studio), `clusters_v2.json` (what stands where: 1,050 prop clusters from the live map, 731 drawn), the 4 tiles, `preview_v2.png`, `zoom_titan.png`.
- It also needs `h150.npy` from the v1 folder (inner sea heights).
- **Redraw and re-upload when the map changes.** The Studio exports are two short scripts (heights by raycast on the terrain; props binned in 150-stud cells by kind); their text came back through the tool output.

#### Tested (Play, Megalodon)
- Open map: whole world shown, Titan Sea painted, 6 rows fit.
- + twice, drag, wheel twice: zoomed and panned, names and landmark icons move with the map, no pin dropped by the buttons or the drag.
- Click on the zoomed map: the pin lands under the cursor, REMOVE PIN shows under the rows.
- Minimap in the reef and in the Titan Sea (2040, 30, near a tile seam): picture correct, no seam seen.
- Titan Sea zone message seen in gold: "TITAN SEA · x3 EXP · no PvP".
- 0 script errors or warnings.

#### Not tested
- Pinch zoom on a real phone (code path only).
- The map window at phone size with the new + and - buttons.

## 2026-11-14 MEGA BITE - Depth titles (Develuper UI lesson)

### MEGA BITE: depth on every title (Develuper UI lesson)

This applies the lesson from [[2026-11-14 Watch study - Develuper tutorials (UI, lighting, VFX, animation) + Dodge or Die story]]: every element needs **identity and depth**.

#### What was already there (no change needed)
The v6 kit already did most of the video's recipe:
- `Btn3D`: a tall darker lip, a glossy top, a **thin light rim just inside the outline** (the "edge highlight"), and a **drop-shadow copy under the words**.
- `SquareBtn` (HUD buttons) and `Slab` (windows): inner light rims.

#### What changed
`ReplicatedStorage.MegaBite.UIKit` → `K.TitleText` now gives every title **depth text**. A darker copy of the words sits a few pixels under the white-to-ice title, the same depth our 3D buttons have. Before, titles had only the outline and gradient.
- **Depth size:** about text size × 0.08 (22 → 2 px, 40 → 3, 50 → 4, the 84 px MEGA BITE logo → 7). `props.Depth = 0` turns it off for a title.
- **Colour:** the title's ice blue mixed 62% toward the kit's navy.
- **How it works:** a child always draws over its parent, so the label itself is the darker copy and a child `Face` draws the real title. Callers didn't change. `Text`, `TextSize`, `TextTransparency`, `Font` and so on, set on the label, are forwarded to the face, and `TextFits` still works (HeroCard's shrink-to-fit loop).
- **Where it shows:** the Shop title, its section heads, the featured banner title and skin names; the Fish Index, Settings, World Map and Fossilize window titles; the reveal name; the x2 EXP offer; the HeroCard title and the MEGA BITE logo.
- **Backup:** `ServerStorage.UIKit_preTitleDepth_14Nov`.

#### Checked (14 Nov, Play on a simulated iPhone 17 Pro)
- All 19 titles were built with depth, with 0 problems: the face was present, in sync with the label, and the text fit.
- Changing a title's text, size or transparency updates the face one frame later (the game uses deferred signals).
- No script errors. Screenshots of the Shop and Fish Index show the depth on every title.
- **Not checked:** the open animations through the real buttons (I turned the windows on directly because clicks don't land on the simulated phone). Not tested on a real device.
- **The place is not saved or published.** The owner saves.

#### Still open (from the roblox-ui-pro audit, 14 Nov)
**Update: fixed the same day.** See [[2026-11-14 MEGA BITE - HUD tap floor (phone audit fixes)]].
- The `MB_Crew` chip is 30 px tall, too small to tap (the minimum is 44).
- The RightCol labels (CLOWNFISH / FOSSILIZE / PVP) are 13.6 px; the minimum is 14.
- On phones, the Trench (PVP) button sits where the jump button is, and Settings sits in the thumbstick area.
- The HUD uses 12 different corner sizes.

## 2026-11-14 MEGA BITE - Sprint trail, evolve loop fix, Minnow from above

### MEGA BITE - sprint trail + sound, the evolve loop, the Minnow from above (14 Nov)
Saved in Studio, not published.

#### Sprint VFX + SFX (owner: "when sprinting, leave like a vfx trail of water ... and also some sfx")
- New `StarterPlayerScripts.MB_SprintFx`: foam Trail from the tail tip (rides the last spine bone, so it snakes with the swim),
  two thin wake Trails off the flanks, a bubble ParticleEmitter (the game's own bubble 125800378157946) + a push-off burst.
  All sizes scale with the shark's Length. Sounds from our own set: DartWhoosh (x0.78 pitch) on the start, Swish each stroke,
  Bubbles every ~1 s.
- Other players see it: MB_Swim sends "Sprint" on/off -> MB_SwimServer sets the model attribute `Sprinting`.
- Backups: MB_SwimServer_preSprintFx_14Nov, MB_Swim_preSprintFx_14Nov. Checked in Play (Megalodon): trail + bubbles, no errors.

#### "I fall in a loop, get teleported back up, can't move" (Great White evolve card on screen)
- Cause: Studio saves the owner's REAL data. The Studio-only `[` key (DevEvo -1) lowered the evolution but kept ~3M EXP, so
  every fish eaten evolved ONE step with a full cutscene (controls locked, respawn 3 studs up), over and over.
- Fix 1 (all players, MB_FishServer.evolveCheck): straight to the HIGHEST evolution the EXP has earned, one cutscene.
  Test: fresh player given 50,000 EXP -> one jump to evolution 7, one respawn.
- Fix 2 (Studio): `[` / `]` set `DevHold` on the player for the session: no auto re-evolve, EXP untouched.
- Backup: MB_FishServer_preEvoJump_14Nov.
- The owner's real save still has a lower evolution with ~3M EXP: on the next real join the first fish takes it to the
  Leviathan in ONE evolve.

#### Minnow from above (owner screenshot: "so ugly from the top, it looks abnormal")
- Was a spearhead from above: widest at the eye bulges, straight taper to a thin tail.
- Edit of the nose version: body widened from the head back (x1.18 -> x1.42 at mid-body -> x1.0 at the tail fin), eye domes
  pressed further (0.10, wider falloff so no crater ring). Nose, tip smoothing, texture, bones unchanged.
- `Art\Minnow_hse\nose_14Nov\Minnow_hse_nose_v4_topfix.fbx` -> model 122404387336994 (Approved), mesh 93435944642225, texture
  95082541061776. Backup `MB_Minnow_preTopFix_backup_14Nov`.

#### Minnow: smooth outline from above (owner, with a real fish photo: "its suppose to be like this ... all bumpy. keep our width")
- The body's half-width was measured every 0.05 units along its length and replaced by ONE smooth hump (widest at x -1.25,
  never widening again toward the nose or tail, same max width). The surface bumps (old relief) were smoothed (10 passes), and the
  side-view height per slice kept. All of this fades out toward the nose (x -0.45 -> -0.05), so the round C nose stays.
- The dark outline shell follows its body point; the fins slide with the body side they touch (nothing detaches).
- `Art\Minnow_hse\nose_14Nov\Minnow_hse_v5_smooth.fbx` -> model 94647907639448 (Approved), mesh 108043282655363, same texture
  and skins. Backup `MB_Minnow_preSmooth_backup_14Nov`. Checked in Studio from above and 3/4.

#### Faces repainted (owner: Clownfish "mouth texture weird" + "differences in texture based on the face direction"; Minnow "texture needs redesigning after the model change", "eyes not at the eye bump", "now its blurry", "eye should face a bit forward, ~10 deg")
Method (Blender, numpy): every texel of the body is rasterised to its 3D point + normal, then painted in 3D:
- the front of the head blends (by how much it faces forward, no hard edge) into a top-to-bottom colour gradient sampled from the
  SIDE skin near the head; eyes protected (Clownfish) or repainted (Minnow); ONE centred smile; island edges padded (no black bleed).
- Gotchas: Blender image rows run bottom-up (row = v*H); half the mesh is the inverted outline SHELL (render with backface culling
  ON or it hides the body); new Open Cloud "Image" uploads can take 5+ min to serve and Studio caches an early failed load for the
  session -> wait ~5 min before the first request; check by putting the texture on a preview model (PreloadAsync lies).
##### Clownfish (Piranha key)
- Body: smooth outline from above (same width). Model 122196184207784. Texture 116819693430896.
  Skins: Coral 121644393185718, Lantern 80301870440702, Ghost 108005810031726, Ember 108714310651768.
  Backups: MB_Piranha_preFaceFix_backup_14Nov, GameConfig_preClownFace_14Nov / _preFaces2_14Nov.
##### Minnow
- Body: smooth from above, ORIGINAL nose (owner: "keep the nose flat like before"), eyes smoothed round the bumps.
- The front of the head got its OWN texture area (UV re-map): side paint squeezed into the left 62.5% (640 px), front faces
  (normal.x > 0.5) projected from the front into a 370x370 px area -> ~5x sharper face. Eyes centred on the eye bumps
  (-0.421, +-0.536, 0.124), turned ~10 deg more forward, R 0.30. Old skins do NOT fit this layout.
- Model 96937410372696 (mesh 105120204506808), texture 127487180193418. Skins: Coral 76198960170888, Lantern 113431312755378,
  Ghost 101365112110899, Ember 90992075977855. Backup MB_Minnow_preFaceUV_backup_14Nov.
- Files: Art\Minnow_hse\face_14Nov\, Art\Relief_13Nov\Piranha\face_fix_14Nov\.

## 2026-11-14 MEGA BITE - Sprint, Q dart, snake Leviathan, Leviathan camera

### MEGA BITE - sprint + stamina, Q dart, snake Leviathan, Leviathan camera (14 Nov)

Owner: "leviathan is all the way at the back now, the camera is too far to the front" / "the leviathan movement should be like
snakes, the head turns and then the body follows it" / "hold shift to sprint, mobile compatible. Q to dart, mobile too" /
"make sprint with a stamina system". Built, tested in Play, place saved (not published).
Backups in ServerStorage: GameConfig_preLeviCam_14Nov, GameConfig_preSprint_14Nov, MB_Swim_preSprint_14Nov, MB_HUD_preSprint_14Nov,
BonePlayer_preSnake_14Nov.

| Change | Where | Checked |
|---|---|---|
| Leviathan camera: camAim 0.75 -> 0.42 (0.75 x 210 studs aimed past the head), camDist 0.5 -> 0.62 | GameConfig Evolutions[10] | Play: Leviathan centred, seen from behind |
| SPRINT: hold Shift / gamepad L2 / the SPRINT button (phones, above the ability, left of PVP). x1.45 top speed; stamina 4 s, refills in 3 s after 0.6 s; needs 25% to restart. Stamina bar on the button (green, gold while sprinting, red when low); FOV 77 | GameConfig.Swim Sprint*, Camera.SprintFov; MB_Swim; MB_HUD | Play: Leviathan 66 -> 95 studs/s, bar drains |
| DART: Q or Space (Shift is sprint now); the DART button was already there for phones; key chips "Q" / "SHIFT" on the buttons for keyboard players only | MB_Swim, MB_HUD | Play |
| SNAKE Leviathan: the head's path (from the swim root, not the rocking Spine0) is recorded; each spine bone turns so its piece of body lies on that path (BonePlayer `snake` per-bone turns, on top of the clip). Caps: 0.22 rad per bone, 1.6 rad whole body (else the 210-stud body folds into a U on its ~45-stud turning circle); eased; one-frame snaps carry the path along | GameConfig `snake = true`; MB_Swim snakeAngles; BonePlayer | Play: turning, the bend grows head -> tail (tail out ~67 studs), straightens down the body after |

Not checked: on a real phone (holding SPRINT with the right thumb), with a gamepad.

#### Check pass (owner: "check them for me")
| Test | Result |
|---|---|
| Q dart / Space dart | OK |
| SPRINT button held (mouse in Studio) | OK: sprints while held, stops on release (also when released off the button) |
| Shift until empty, refill | OK: 0 -> stops, ~3 s refill |
| Gamepad L2 | FAILED first (handler only read L2 as gamepad input) -> fixed: L2 read from any input type. Retest OK |
| Holding after the bar empties | restarted in short bursts at 25% -> fixed: an emptied bar needs a fresh press (`c.tired`). Retest OK |
| Phone layout 844x390 (scale 0.9; ~0.77 with the top bar) | FOUND (older layout): the 3-tile right column (next ability / FOSSILIZE / PVP) ran ~58 px into DART. Fixed: on short screens the tiles go in a ROW under the minimap (`layoutRC`, RightCol attribute RowLayout). The stamina bar moved INSIDE the SPRINT button and the button is 66 tall, so the row's labels clear it (~9 px) |
Studio-only test readout: player attributes DbgStamina / DbgSprint (MB_Swim, IsStudio only).
Still not possible here: a real phone thumb test and a real gamepad.

## 2026-11-23 MEGA BITE - Underwater look pass (caustics, god rays, seam seaweed, rocky slopes)

### 2026-11-23 MEGA BITE - Underwater look pass (caustics, god rays, seam seaweed, rocky slopes)

At 23:18 the owner said "do them rn": the four gaps from [[2026-11-23 Research - Underwater environment videos (DatBoiEle Roblox + Lunar9 UE5)]].
- Method: skill [[Skills/underwater-environment-build/SKILL|underwater-environment-build]].
- Built in Studio. Play-tested (0 script errors) and **saved as place version 397**. **Not published**; the owner tests and publishes.

#### What was there before
- **Caustics were off.** `MB_Caustics` returns early because the `SandFloor` part was removed on 11 Nov, when the reef became terrain.
- **God rays only over the spawn reef:** 14 beams on `MB_Map.FX.ShaftAnchor`.
- **No small scatter** between cluster pieces.
- **Rock only on faces steeper than about 46°** (`MB_WorldGen`, slope > 1.05).

#### 1. Seabed caustics + dapple (`StarterPlayerScripts.MB_SeabedLight`, new)
- **Our own seamless textures** (generated in Python; vault `MEGA BITE/Art/Light/`), uploaded to group 33151111, all Approved:
  - caustic web **132177715793201**
  - dapple shade **109396474578040**
  - god-ray strip **93060609067860** (spare)
- **Why tiles:** V1 lays big plates over a flat build, but our seabed is hilly. So a grid of small flat tiles follows a point a little ahead of the camera, and each tile is raycast onto the terrain and tilted to the slope.
  - 17×17 tiles (13 on medium quality, 11 on low).
  - Tile size 10, 16 or 26 studs, depending on the camera's height above the floor (big sharks see further).
- **Three textures per tile:**
  - Caustic at 26 studs per tile.
  - Caustic at 41 studs, drifting the other way (the shimmer).
  - Very soft dapple at 70 studs (never dark).
  - Offsets are world-aligned, so the pattern runs on across tiles with no seams.
- **Fades:**
  - Round fade at the edge of the grid.
  - Less with depth (FULL_DEPTH 260 below the ceiling at 170).
  - Off on slopes steeper than about 50°.
  - Off when the camera is far above the floor, or during a cutscene grade.
  - Animated at 24 Hz.
- Tuned from an edit-time preview at the spawn reef: caustic 0.85 and 0.5 of full strength (0.62 read too faint on the pale sand).

#### 2. God rays everywhere (`StarterPlayerScripts.MB_GodRays`, new)
- A pool of 12 shafts (7 on low quality) in the **reef shafts' exact style** (cloned beam: texture, colours, widths, LightEmission).
  - Each lives 14–26 s and fades in and out over 3 s.
  - They spawn 70–320 studs out, mostly in front of the camera, drift slowly, and tilt the same way as the reef's sun.
- Sun weight:
  - 0 on the reef (it keeps its own 14).
  - ×0.35 in the Red Trench.
  - ×1.15 in the Titan Sea.
  - 0 during a cutscene grade.
- **Two lessons, found in the edit-time preview:**
  1. A beam with **Segments = 1 only uses the two END values** of its Transparency curve. A curve that fades at both ends (1 → 0.44 → 1) made the beams invisible. The pool uses **Segments 16**.
  2. Beam parts more transparent than about 0.55 hardly show. The reef curve (0.45 top → 1 bottom) only reads near the top, which showed as **hard square tops** with the rays ending in mid-water.
  - The pool's curve is 1 → 0.44 (at 24%) → 0.46 (62%) → 0.7 (90%) → 1, with the top at y 290. The tops are soft and the rays reach the floor (V1's look).
- Bloom left as it is (Intensity 0.75, Size 28, Threshold 1.05, owner-tuned). The shafts already glow through it.

#### 3. Seaweed in the cluster seams (`ServerStorage.MB_SeamScatter`, new module, re-runnable, seeded)
- V1's Brushtool "Short seaweed" (random rotation, scale ×1–2, painted into the gaps) plus V2's "procedural only for small clutter, never caves".
- **Where:** every Open Sea and Titan Sea cluster folder with 4+ pieces (337 clusters) gets a child folder `Seams`.
  - Pieces sit just outside a host piece's footprint, never inside another piece.
  - Flat ground only (normal.Y > 0.8), at least 3.2 studs apart.
  - Sunk 8–15% into the ground, with a slight random lean.
- **What:** the game's own approved reef meshes:
  - Kelp as tufts of 2–3 blades (50%)
  - TubeSponge (18%)
  - Starfish (17%)
  - Anemone (15%)
  - Each at ×0.4–0.95 size, ×2.4 in the Titan Sea.
- **How many:**
  - 3–6 spots per cluster, **2,036 pieces** in total.
  - The first runs gave 2,834 and 3,605, which was too many, so the count was cut.
  - Cheap flags: no collision, query, touch or shadow. They sit inside MB_Map, so MB_Cull fades them by distance and pixel size.
- Run: `require(game.ServerStorage.MB_SeamScatter:Clone())()`. Remove: `...("remove")`.

#### 4. Rock on the slopes (`ServerStorage.MB_SlopePaint`, new module)
- **What it does:** V2's rock layer painted on the hill sides with soft blended edges. Between slope 0.47 (about 25°) and 1.05, rock creeps in, dithered and more of it the steeper it gets. Each biome keeps its own palette:
  - N meadows → Slate
  - E sandstone → Rock
  - S limestone/salt → Slate
  - W slate → Rock
  - Titan Sea gold sand and meadow → Rock
- **Safety:** it changes **materials only**. Occupancy is written back unchanged, so the Kraken pit, eel burrow and every hand-dug spot are untouched.
  - It skips the reef plate (r < 384), the arenas, and the trench's Basalt/Ground/CrackedLava.
  - 1,584 chunks, **190,398 voxels changed**, about 30 s.
- **Undo:** `task.spawn(require(game.ServerStorage.MB_SlopePaint:Clone()).run, true)`.
- **Colours lifted (never-dark rule):**
  - Rock 70,46,66 → **106,80,102**
  - Slate 72,64,122 → **96,90,152**
  - Also written into `MB_WorldGen.G.colours()`, with a note there: re-run MB_SlopePaint after any `G.write`.
- No re-bake needed: heights didn't change.

#### Checks
- Play (Studio, Leviathan test account at the reef):
  - 0 errors from game scripts (only core-UI and plugin noise).
  - Seabed tiles active (221 lit).
  - 12 shafts at 16 segments.
- Frame rate: about 40 fps with the new layers vs about 42 without (Studio, Heartbeat count over 4 s).
- Edit-time screenshots are in `MEGA BITE/Art/Light/`.

#### Not done / not checked
- **Phones:** not tested.
- **Shark-height look in Play:** god rays and caustics were judged in edit-time previews, because the test shark can't be moved by script (the swim controller pins it back), so the in-Play view wasn't checked at shark height in the Open Sea.
- **Quality-nerd kid sim:** not re-run.
- **Old script:** `MB_Caustics` is now dead code (it returns at once) and was left in place.
