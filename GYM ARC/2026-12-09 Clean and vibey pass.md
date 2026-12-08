---
date: 2026-12-09
tags: [gymarc, lighting, map, ui, study]
---
# Clean and vibey pass (9 Dec)
Owner: "our game need to be clean and vibey too. their lighting is great too. but their shop looks very awful." / "i feel like our map is one of the reasons too". Reference: [[2026-12-09 Competitor - Winter Arc (Hypertrophy Studios)]] (Owner's view). Methods: Owner eye, Reference study, Quality-nerd kid sim. Worker: clean-vibey.

## Step 1: study (ours | theirs)
Sheet (same 4 views, ours left, Winter Arc right): ![[Screenshots/2026-12-09 clean and vibey/00_study_ours_vs_winterarc.jpg]]
Ours = 8-9 Dec Studio Play shots (same build as live v3291 for the map); theirs = owner shots + my playtest.

### Measured (one script, every shot scaled to 320x180)
"Vivid" = pixels with saturation > 0.55 and brightness > 0.45. "Colour families" = 30° hue bands with > 0.4% vivid pixels.
| view | vivid pixels, ours | vivid, theirs | colour families, ours | theirs |
|---|---|---|---|---|
| spawn | 27% | 16% | 6 (red, orange, yellow, lime, cyan, blue) | 4 |
| machine zone | 24% | 14% | 4 | 2 (warm only) |
| shop counter | 31% | 13% | 8 | 2 |
| HUD + room | 23% | 6% | 5 | 2 |
**Ours has about 2x the strong colour and 2-4x the colour families in every view.** That is the "busy" feeling in one number.

### What makes Winter Arc's look work
1. **Two tones + one accent.** Warm beige/cream walls, a dark charcoal tiled floor with thin light grout lines, black machines. The only strong colour is a thin yellow/white line (floor frames, pillar strips) and the plate colours.
2. **Flat ceiling light panels.** Big rectangles of soft cream light on a dark ceiling, in a regular grid. They are the brightest thing on screen and they light the floor in soft pools. No bulbs, no pipes, no garlands.
3. **Neon strips on pillars and edges:** thin cyan or yellow lines up the pillars and along the glass; never a big glowing block.
4. **Glowing floor frames** (white or yellow) round each machine zone: you see at once where each station is; the floor between is calm.
5. **A dark glass room** (the gym seen through windows): depth and a "premium" look from reflections, not from more props.
6. **HUD small, flat and dark:** dark see-through cards with thin outlines, one gold-outlined goal card, white text, a small music player top left (track name, back/pause/next, a thin volume bar). Five right buttons are all the same dark card. 
7. Lighting: warm key, darker floor, soft bloom only on the panels and neon, moderate contrast; nothing blown out except the panels.
8. **Don't copy:** their shop (plain rows, code-drawn tags, tiny text, grey bottle renders). Our kit Store stays.

### What makes ours look busy or cheap (worst first)
1. **Too many colours at once** (table above). Sources at spawn: the red CHRISTMAS STRONGMAN banner, red/yellow/white bulbs on the string lights, red/green garlands and baubles, the bright blue GROWTH SPURT card, the lime turf, multi-colour gifts, red brick.
2. **The ceiling is the noisiest third of the screen:** diamond-plate slabs, orange pipes, track spots, pendants, string lights and coloured bulbs, all at once. Winter Arc's ceiling is one dark plane with clean light panels.
3. **Red brick on every wall:** a saturated, busy texture behind everything, so nothing in front reads as "the important thing".
4. **No zone definition on the floor:** the machines stand loose in one tile field; the eye can't tell where a station starts. (The yellow tutorial arrows are the only floor graphic.)
5. **Flat, even light:** a cool fill everywhere plus warm bulbs; no light pools, so the room has no depth. Small blown spots near the bulbs.
6. **HUD has 4+ colour families:** blue card, gold GO button, red/yellow/blue 3D toy icons on the left column, gold coach card; all at full saturation.
7. **Random props** at the counter and spawn (boxes, gifts, a peppermint stack, kettlebells in a row) with no purpose for the player.
8. **Shop counter (Coach Dex)** is bright red + orange + gold sign + garland: loud next to Winter Arc's calm counter (their counter itself is dark wood + one light strip).

### Plan (owner rules: kit UI only, owner hand layout never moved, Christmas event stays)
1. Lighting: Starter Gym (spawn), Pro Gym, Powerlifting Gym moods in GymMoodClient (the script that owns per-gym light): a touch warmer, less saturation, a little more contrast; bloom only on lights. Backup of the script first.
2. Ceiling light panels in the Starter Gym: flat cream glowing panels in a grid under the ceiling (soft SurfaceLights, no shadows), so the top third reads clean and the floor gets light pools.
3. Floor frames: thin dim-cream Neon strips round every machine zone (Starter Gym + back hall).
4. Clutter: recolour string-light bulbs to one warm white (fewer colour families without removing the event), and hide only non-owner props that have no use; owner pieces listed, not touched.
5. Music player: a top-bar pill (same look as the coin/EXP pills) with the track name; tap = BACK / PAUSE / NEXT / station (PHONK or AREA). Phonk/trap from Roblox's licensed DistroKid library, low default volume, mute saved.
6. HUD calm-down: a plan + mock only, for owner OK.

### Owner direction (9 Dec, later): principles, not their look
"their one is clean but also i dont want our game to look like a copycat of a copycat of our game but their style is just clean but has placeholders especially the shop". So I take only the principles: one style, fixed colour jobs, darker exposure with bright accents, ordered real-world dressing, nothing random on the floor, one hint at a time, calm music. Their flat dark-glass pieces count as placeholders; our bar is finished kit art. For each change, why it's ours:
| change | ours, not theirs, because |
|---|---|
| Lighting moods | tuned in our own per-gym mood script, each gym keeps its theme (Pro cool-white, Powerlifting raw, Starter warm brick); only the principle (lower base, brighter accents) is borrowed |
| Floor zones | a matte brushed **gold metal inlay** (our brand gold, real premium-gym floor trim) that does not glow; theirs are glowing white/yellow neon frames |
| Ceiling light | long slim LED slots in rows over the aisles (real strength-gym ceiling); theirs are wide flat rectangles |
| Bulbs one colour | our own Christmas string lights kept, only their mixed bulbs set to one warm white |
| Music player | lives inside our top-bar pill family (the same pill as coins/EXP) with our chunky drawn glyphs and a PHONK/AREA station; theirs is a separate flat dark card with a disc and a thin slider |
| JOIN GROUP | our kit's green buy slab with the drawn gift icon and a gold slant FREE tag; theirs is a dark-glass pill with a thin green outline |

## Step 2: build log
### Hold 1 (9 Dec): lighting moods + LED ceiling slots + one-colour bulbs. Saved v3308, not published
- **Backup:** `ServerStorage.LightingBackups.GymMoodClient_preCleanVibey_20261209` (disabled clone of the old script).
- **GymMoodClient MOODS** (old → new):
  - Starter + back hall: tint #FBFCFF → #FFF6EC, contrast 0.06 → 0.12, saturation 0.06 → -0.08, brightness 0.03 → 0.01, exposure 0.55 → 0.45, ambient (149,157,179) → (140,143,158).
  - Pro: contrast -0.02 → 0.06, saturation -0.02 → -0.08, exposure 0.65 → 0.58.
  - Powerlifting: contrast 0.08 → 0.12.
  - Why ours: same per-gym script, each gym keeps its own theme; only darker exposure with less saturation, the way a real gym at night feels.
- **Bulbs:** 380 Neon `LightString_*` in `StarterGym.Xmas.Makeover.CeilingLights` → one warm (214,164,98). Each keeps its old colour in the attribute `PreCleanVibeyColor`, so it can be undone.
  - Why ours: our own Christmas lights kept, only one colour instead of four.
- **LED ceiling slots:** 34 slim slots (14×0.2×1.1, Neon cream) in `StarterGym.CleanVibey.CeilingPanels`; 17 have a SurfaceLight (255,236,204) at 0.7, range 18. They avoid the Members roof, the VIP mullion and the Pro header. All are tagged `Floating` + By="clean-vibey worker".
  - Why ours: rows of real gym LED slots, not their neon strips.
- **FPS (Studio, same run style):** PC 49.5 before → 46.5 after (within noise); phone sim a06 52.8 after. Real phone not checked.
- **Copycat self-check:** no. Brick, Christmas dressing, chunky kit HUD are all still ours; nothing black-glass or neon-strip.
- **Not touched (owner/event pieces, listed for the clutter cut):** red CHRISTMAS STRONGMAN banner, big baubles, diamond plates, pipes and track rails on the ceiling, turf, gifts at the counter.
- **Shots** (`Screenshots/2026-12-09 clean and vibey/`): `sheet_hold1_pc.jpg`, `sheet_hold1_phone.jpg` (before | after | Winter Arc), plus `before_/after_{spawn,machines,counter}_{pc,phone}.jpg` and `*_hall_pc.jpg`. The Studio viewport is 1354×801 (not 1920×1080); phone = a06 sim 705×338.

### Holds 2+3 (9 Dec): gold floor inlays, music player, JOIN GROUP. Saved v3316, not published
- **Gold floor inlays:** 75 strips (0.2 wide, 0.06 tall, matte Metal (184,145,63), no Neon, no collide/query/touch/shadow) round 19 machine zones in `StarterGym.CleanVibey.FloorOutlines`, from `Scripts/clean-vibey/floor_outlines.luau`.
  - Left out: the dumbbell rack frame (the PlateTree feet were in the way), and one pull-up bar frame (only one side fit, so the whole frame was removed).
  - Overhead press and squat rack frames were 1 stud apart and read as a double line, so they now share one edge.
  - **MapAudit:** FloorOutlines 75 objects CLEAN; CeilingPanels 34 objects CLEAN.
  - Why ours: a premium gym's brushed-metal floor trim in our brand gold. It catches the light and doesn't glow (theirs are glowing neon frames).
- **Music player** (`StarterPlayerScripts.MusicPlayerClient`):
  - A TopbarPlus pill right after coins and EXP, in the same pill family: speaker glyph + track name.
  - A tap slides out prev / pause-play / next / station (PHONK or AREA) in the same row.
  - New drawn glyphs are in `Config.UI.Glyphs` as `music_*`. They're prefixed because glyph names win over icon names in Pieces.Icon.
  - `Config.Sounds.Radio` holds 10 licensed DistroKid phonk/trap tracks at volume 0.22.
  - `Shared.Audio` got the station, Skip, NowPlaying, TrackChanged and VolumesChanged.
  - `SettingsClient` sets the saved station before the music starts. Pause saves the same `music` setting as Settings and brings back the player's own level.
  - Tested by real clicks in Play:
    - the station switches and the area list comes back;
    - Next works;
    - Pause shows MUSIC OFF + mute glyph;
    - all the ids load.
  - Loudness: the phonk masters measured PlaybackLoudness 150–245 vs the area music's 85 at the same setting, so Radio.volume went 0.5 → 0.22.
  - Labels are capped at 14 characters, because TopbarPlus caps pill width (DRIFT NIGHT PHONK was cut, so it's renamed NIGHT DRIFT). Glyph scale is 0.75.
  - **Phone:** hidden. Even the glyph alone pushed the CHRISTMAS ADVENT tile out of the right tile row (TopBar makeRoom). The music volume stays in Settings. **Owner question:** where should music live on phone?
  - Why ours: inside our own top-bar pill family with our chunky drawn glyphs and a PHONK/AREA station (not their player layout).
- **JOIN GROUP** (`StarterPlayerScripts.JoinGroupClient`): a Kit.Slab Green + drawn gift icon + gold Kit.SlantTag FREE, top centre under the top bar, inside Kit.Root (one UIScale), so it keeps its shape on phone and PC.
  - **Hidden only:** for members (GroupMember), during the tutorial, while a window is open, during a moment, and while a toast, the hint band or a top card sits in its lane. It comes back right after. Logged: toast at 7.8 s → hidden → back at 10.2 s.
  - **Never** a popup, never a timer, and it never goes after "Not now".
  - **Tap:** PromptJoinAsync → MembersService Recheck. ONE toast: a first join gets the gift's own "WELCOME, CREW MEMBER!" (TrainerClient); a returning member gets "WELCOME BACK TO THE GROUP!".
  - **Tested:** member view (hidden), non-member view (shown, PC + phone), and a tap. This account is already in the group, so Roblox showed no prompt and Recheck returned member. **Not tested:** the real prompt on a non-member account.
  - Why ours: our chunky green buy-slab + gold FREE slant tag (theirs is a small black-glass pill).
- **FPS:** phone sim a06 57.3 (machines view); PC Studio unchanged.
- **Copycat check:** no. The inlays are thin matte gold, not glowing neon. The music sits in our pill family. JOIN GROUP is our kit slab.
- **Known side effects:**
  - On PC the music menu, when open, can push the leftmost top tiles aside for a moment (existing makeRoom rule).
  - Studio's MCP camera (Scriptable) counts as a "moment", so JOIN GROUP hides in locked-camera captures (correct for cutscenes).
- **Shots:** `sheet_holds2-3.jpg` and `h2_*.jpg` in `Screenshots/2026-12-09 clean and vibey/`. The phone inlays shot was taken before the phone music pill was hidden.

### Founder decisions (9 Dec, after holds 2+3)
- **Phone music:** a "Music" row in SETTINGS (station PHONK/AREA, prev/next, mute), in the Settings window's own kit style. No HUD icon on phone; the PC pill stays as it is.
- **HUD calm-down mock:**
  - KEEP: the GROWTH SPURT card goes dark with a gold edge instead of loud blue.
  - REJECT: desaturated side buttons. Faded icons read as disabled, and our drawn icons are our identity.
  - Calm comes from fewer things (the cut-list worker), never from greying our art.
- **Next:** a short slot after dup-systems (slot 11) for both.

### Slot 11 (9 Dec): phone music in Settings + GROWTH SPURT card. Saved v3330, not published
- **Settings** (`SettingsClient`), right under Music ON/OFF (all devices; phone has no music pill):
  - "Music Station": a PHONK/AREA toggle, saved as `musicStation`.
  - "Now Playing": the track name plus prev/next Kit.Button "Quiet" with our drawn `music_prev`/`music_next` glyphs.
  - Tested by clicks: Next changes the track, the station switches to AREA (area music plays, the PC pill follows) and back.
  - Shots: `s11_settings_music_pc.jpg`, `s11_settings_music_phone.jpg`.
- **GROWTH SPURT card** (`ProgressClient`, the in-progress and TAP TO GROW states): `styleTile("Quiet")` → `styleTile("Flat")`, keeping the gold `cardOutline`.
  - Why: "Quiet" draws loud blue in the kit now, and every dark style name (Dark/Blue/Gray...) maps to it; "Flat" is the kit's graphite.
  - Tested on a FreshPlayer save. Shots: `s11_spurt_card_dark_pc.jpg`, `s11_spurt_card_dark_phone.jpg`.
- **Not done (founder):** the side buttons stay at full colour.
- **JOIN GROUP non-member prompt:** not testable here.
  - A Team Test needs a second real Roblox account signed in, and Claude can't sign into accounts.
  - Studio's local multi-player test uses fake players, which can't receive a real group prompt.
  - The owner should test on an alt that isn't in the group: the join prompt shows → the gift message → the button disappears.
- **Bug seen (not ours, after the PASS tile, v3326):** on phone the top-right tiles TOP / PASS / 50 draw UNDER the EXP pill.
  - TopBar makeRoom steps aside at most two tiles; with PASS added there are too many. Shot: `s11_BUG_tiles_under_exp_phone.jpg`.
