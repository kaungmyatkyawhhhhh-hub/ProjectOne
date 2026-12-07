---
date: 2026-12-06
tags: [gymarc, marketing, video, ads, playtest]
---
# GYM ARC: game page video + ads (6 Dec)

All footage is real gameplay from the LIVE game (v2780) in the Roblox Player, recorded 6 Dec 19:33-19:49 local (Myanmar time) on the owner's account. Nothing was uploaded and nothing was spent.

## v4 fast cut (6 Dec, CURRENT; upload this one)
Owner: "the timing of the video feels wrong and the pace too. people would skip the video if it was in youtube shorts. and people will think the game is just lifting and not growing or getting achievements"

| File (folder `2026-12-06 Game page video/v2/`) | What |
|---|---|
| `GYM ARC - game page video v4 fast (game music + sfx, 1920x1080).mp4` | **16.3 s, 11 shots, avg 1.5 s per shot**, -16.5 LUFS, 40.8 MB. Upload this one. |
| `GYM ARC - game page video v4 fast (sfx only, 1920x1080).mp4` | same, SFX only (backup) |
| `../ad creatives/06 Video ad 13s v4 (1920x1080).mp4`, `07 Video ad 6s v4 (1920x1080).mp4` | ads cut from v4 (6 s = growth → Legendary → Gold alter) |
| `make_shots_v3.py` → `shots_v3.json` | the v4 edit (rebuild: `python make_shots_v3.py; python render_v2.py RAW out.mp4 shots_v3.json; python make_audio.py MUSIC outdir shots_v3.json`, then mux as in `build_v2.sh`) |

**Story (growth and achievements, not just lifting):** GROW hook (Growth Spurt 5'8" → 7'0", caption LIFT TO GROW) → fast bench reps → NEW RECORD 455 LB bench → HEAVIER plates → AND HEAVIER unlock → STRONGMAN atlas stone record 540 LB → LEGENDARY Volta roll → BODY ALTERS (Alter 15: Gold) → 455 deadlift TOO HEAVY fail + ragdoll → HALL OF FAME (your statue) → loops back to the growth.
**Pace:** cuts every 2-6 beats at 133 BPM (0.9-2.7 s), grind sped up 1.3-1.8x, payoffs at real speed, hook = the transformation in second 0.

**New footage:** Studio RecordingMode (prompt 89) filmed 6 Dec 17:15-17:20 UTC, game sessions Founder lock held by "page-video worker" (nothing saved, RecordingMode attribute removed after). Raw: `D:/Medal/Clips/Roblox Studio/GYMARC_2026-12-06_RecordingMode_payoffs.mkv` (4:52, screen capture; game view = crop 1352x760 at x287 y230). Payoffs in it: Growth Spurt 115.2 s, Volta cinematic 148.4-150.8 s, Gold alter flash 176.4 s, atlas stone PR 220.6 s, Hall of Fame camera 252-260 s, Pro bench 455 PR 280.2 s. Studio shots get a lighter grade (no orange cast to fix).
**Known flaws:** the Studio mouse arrow and its red tap ring show over the lifter for ~0.5 s on the bench and atlas-stone records (input was sent by tool clicks); the Studio game view is 1352 wide, so those shots are upscaled (still sharp at full size). Next time: hide the cursor before filming.

## v2 edit (6 Dec, after the owner said the video needs editing: captions, music, SFX)
Folder: `GYM ARC/Marketing/2026-12-06 Game page video/v2/`

| File | What |
|---|---|
| `GYM ARC - game page video v3 graded (game music + sfx, 1920x1080).mp4` | 23.0 s, 47.6 MB, -16.1 LUFS. Superseded by v4 fast (above). |
| `GYM ARC - game page video v2 (sfx only, page-safe, 1920x1080).mp4` | same picture, SFX only, -18.1 LUFS. Backup. |
| `../ad creatives/06 Video ad 15s v2 (1920x1080).mp4` / `07 Video ad 6s v2 (1920x1080).mp4` | 15.4 s / 6.8 s recut from v2, same music + SFX |
| `make_shots.py` → `shots_v2.json`, `render_v2.py`, `make_audio.py`, `build_v2.sh`, `credits.json` | the edit as code; `build_v2.sh` rebuilds everything |

What changed from v1:
- **Cut on the beat:** 8 shots, 51 beats at 133 BPM (the music's tempo). Every big moment (LIFTED, plate load, unlocks, card reveal, FAILED) lands on a beat.
- **Camera:** a slow push-in on every shot (zoomed 1.2-1.55x onto the action, which also hides most HUD edges), a punch zoom on hits, shake on LIFTED and FAILED, a short white flash (red on the fail), and a whip blur into each cut.
- **Captions** (Segoe UI Black Italic, black outline, pop-in), in order: NEW RECORD! (yellow), LOAD YOUR PLATES, UNLOCK HEAVIER WEIGHTS (green), 405 LB SQUAT, ROLL TRAINERS, TAP THE RINGS, 455 LB?!, TOO HEAVY! (red). Gameplay words only, no promo or claims.
- **Story order:** NEW RECORD hook → load plates → unlock → 405 squat → trainer roll → record lift rings → 455 fail → ragdoll on the floor → loops back to the record success.
- **Sound:** code-made SFX: impact, metal plate clank, unlock chime, card-reveal shimmer, ring ticks, fail "bwomp", floor thud, a whoosh into every cut and a riser into the fail. Music is **"110 Percent E"** (APM / Sonoton, album FIGHT TO VICTORY), the game's own Strongman Yard track from Roblox's licensed catalog (asset 9046270168), 54-77 s of it, ducked to 25% under the 3 big hits. Owner, 6 Dec: "get music from roblox catalog, dont make ur own music" (the first v2 used an outside CC0 track; replaced).
- The washed-out barbell-row shot was dropped.
- **Colour grade (owner 6 Dec: "the coloring in the video looks wrong and too plain and basic"):** the raw capture has a muddy orange cast, flat contrast and blown highlights. Grade (in `render_v2.py`, `GRADE`, gameplay only, before the captions): cooler white balance (colortemperature 8200 K, mix 0.85) → S-curve with a highlight roll-off → vibrance 0.55 (lifts dull colours more than loud ones) + saturation 1.1, contrast 1.08 → soft vignette → light sharpen. Picked from 7 test looks on 6 key frames; plain "more saturation" (TikTok grade) only made the orange louder. Trap: run it after `format=rgb24`, or the same filters on the yuv/gbrp path crush blacks and go neon.
- Page-rule note: the page asks for "minor colour changes"; this is a clean-up grade (white balance + contrast), not effects, but it is stronger than v1.

**Music rule:** the page allows only Roblox-catalog music, so v2 uses the game's own catalog track. How it was got without Studio: the Roblox Player keeps every played sound in `%LOCALAPPDATA%/Roblox/rbx-storage/`; APM files carry ID3 tags with the title, and stripping the 37-byte `RBXH` header gives the plain mp3. Other game tracks there for later videos: Phonk ("No Lights", "It Goes Down", "Emotional Damage", "Catch My Drift"), "Defender Of Men", "Winter Holidays" (Christmas).

Known small issue: about 0.3 s at the fail shows the lingering FAILED ring while the camera jumps (the live bug in finding 3 below).

## v1 files
Folder: `GYM ARC/Marketing/2026-12-06 Game page video/`

| File | Length / size | What it shows |
|---|---|---|
| `GYM ARC - game page video (6 Dec, 1920x1080).mp4` | 26.5 s, 17.5 MB, 1920x1080 30 fps, silent stereo track | 8 shots, see below. Loops: it ends on the record-lift ring starting and opens on the ring closing → LIFTED! |
| `shots/01..08 *.mp4` + `shots.txt` + `build.sh` | | the edit: one file per shot, the source times, the rebuild script |
| `ad creatives/01 LIFTED 285 deadlift record (1920x1080).png` | still | deadlift lifter with "LIFTED! DEADLIFT 285 LB" in the world |
| `ad creatives/02 FAILED 455 too heavy (1920x1080).png` | still | red "FAILED!" + the record ring "5" + "DEADLIFT · 455 LB" |
| `ad creatives/03 Trainer reveal Coach Nia (1920x1080).png` | still | the trainer roll card (Uncommon Coach Nia, +8% coins, +12% stamina regen) |
| `ad creatives/04 Squat 405 new weight unlocked (1920x1080).png` | still | squat rack at 405 LB with the "NEW WEIGHT UNLOCKED: 365 LB" toast |
| `ad creatives/05 Christmas gym (1920x1080).png` | still | the avatar in the Christmas gym (lights, wreaths, squat rack) |
| `ad creatives/06 Video ad 15s (1920x1080).mp4` | 15.0 s | LIFTED → FAILED 455 → trainer roll → heavy deadlift + unlock → squat 405 + unlock |
| `ad creatives/07 Video ad 6s (1920x1080).mp4` | 5.7 s | LIFTED → FAILED 455 |

Raw recording (not in git, 678 MB): `D:\Medal\Clips\Roblox\GYMARC_2026-12-06_live_rec_for_page_video.mkv` (the first 15:35 is readable; the end was cut when the recorder was stopped).

### Page video shot list (source = seconds into the raw file)
| # | Shot | Source | Length |
|---|---|---|---|
| 1 | HOOK: record-lift ring 5 closes → LIFTED! 285 LB deadlift | 798.9 | 3.0 |
| 2 | heavy deadlift rep → NEW WEIGHT UNLOCKED: 255 LB | 739.3 | 3.3 |
| 3 | tap-loading plates 225 → 275 LB, zone turns red | 720.0 | 2.8 |
| 4 | 455 LB record try → red FAILED! flash | 860.3 | 2.7 |
| 5 | trainer roll: names cycle (VOLTA flashes by) → Coach Nia card | 589.8 | 4.0 at 1.25x |
| 6 | squat 405 LB heavy reps → NEW WEIGHT UNLOCKED: 365 LB | 429.5 | 5.0 at 1.25x |
| 7 | barbell row reps with the rep aura | 163.5 | 3.5 |
| 8 | RECORD LIFT window → LIFT! → rings 1-2 (loops into shot 1) | 792.6 | 4.0 |

Checks done (skill rules for the Roblox page): real gameplay only, 16:9 1920x1080, ≤30 s, under 100 MB, no promo text / codes / claims added (only the game's own HUD), minor colour only (contrast 1.05, saturation 1.08), no outside music. A toast reading "BENCH LIFT-OFF OVER: Nobody lifted" was cut out of shot 7.

Not in the video (and why):
- **TOO HEAVY shake:** could not be triggered live (see the test below), so shot 4 uses the record-lift FAILED instead.
- **Growth Spurt:** the save was at 26%, too far for this session; the Studio recording mode can't be used while another session holds Studio.
- **Sound:** this PC has no system-audio capture device, so the video is silent. The page allows that. For game sound, re-record with Medal (it captures game audio) and swap the audio in `build.sh`.

## UPLOADED (7 Dec 2026, owner's go: "ok upload for me" / "Yes, replace it")
- The old approved page video (asset 121480471755925) was removed first: the page allows only one video.
- Uploaded `v2/GYM ARC - game page video v4 fast UPLOAD (under 10 MB).mp4`: the same v4 cut re-encoded to 8.98 MB, 1920x1080, 16.3 s. The browser upload tool takes at most 10 MB.
- New asset **112700578509025**, status **"Video under review"** (up to 48 h; Roblox says reviews are slow right now). Uploads left: 2 of 3 until 6 Jan 2027.
- If it's rejected: re-upload the sfx-only v4 (it counts against the quota).

## Upload steps (for the next time)
Rejections count against the 3-per-month limit.
1. Open https://create.roblox.com → Creations → GYM ARC (placeId 80031260599632) → the start place.
2. Find the place's **Videos** section (Creator Hub → Places → place → Videos).
3. Upload `v2/GYM ARC - game page video v4 fast (game music + sfx, 1920x1080).mp4` (backup: its sfx-only file). It is free. Wait for moderation (up to ~48 h).
4. After it's approved, run ads (gated: the owner's money; plan says $200 on 19-23 Dec): Ads Manager → the GYM ARC campaign → add creatives 01-05 as images and 06/07 as video creatives if the campaign type takes video. Keep the 5 Nov neon winners and the 25 Nov art creatives running beside them, and compare CTR after 3-5 days.

Honest note on the stills: they're raw gameplay frames, weaker than the art creatives that won before (4.8-5.9% CTR). Use them as a "real gameplay" test group, not as replacements.

## Live tap test (v2780, Roblox Player, 1 player)
Screenshots: `GYM ARC/Screenshots/2026-12-06 TOO HEAVY live test/` (01-16).

| Check | Result | Proof |
|---|---|---|
| Load plates past your max | **FAIL (can't)**: the rack only loads the plates this save owns for that machine. Caps seen: Row 155 on a 135 max (115%), Squat 435 on a 365 max (119%), Squat 405 on a 315 max (129%, the closest), Deadlift 275 on a 225 max (122%). Owned plates grow with each unlock, and every rep raises the max, so the 130% line is never reached. | 04, 05, 06, 08, 13 |
| TOO HEAVY shake + toast + no stamina | **NOT REACHABLE live** (follows from the row above). Below 130% the reps go through (405 on 315: reps counted, -11 stamina for 8 taps). The card's red "TOO HEAVY?" zone word shows from ~122%. | 06, 07 |
| Refused plate tap tells you why | **FAIL**: tapping a plate you don't own does nothing: no toast, no sound seen (Decision 2 says a kit toast). | 03, 08, 13 |
| Heavy rep costs more stamina than a light one | **PASS (single reps)**: deadlift 275 LB (122%) one rep = -5; 45 LB one rep = -0 at the same moment. Bursts of 8 taps were noisy (the REP x1-x5 combo and regen change the count). | 14, 15, 09-11 |
| Quick add/remove shows no other plates | **PASS**: 12 frames taken right after fast taps (row and squat): every frame is one clean plate set, no 45/25/10 split flash. | 12 |

### Other findings on the live game (for the Founder queue)
1. **Record lift costs no stamina:** stamina stayed 100/100 through a 285 LB success and a 455 LB fail (video frames). Decision 5 says each try costs 5 reps x (weight / recommended)^3.
2. **Record lift isn't capped at +25% of the machine max:** the window opened at 385 LB on a 255 max, and RECORD +25% picked 455 (= 365 old record x 1.25). The 455 try ran (and failed). The +5/10/25% buttons use the old record, not the max.
3. **The FAILED ring stays on screen** after the fail drops you off the machine (ring "5" + DEADLIFT · 455 LB still showing).
4. **The roll reveal shows the Agency's "E Roll trainers" prompt** over the trainer name.
5. **Zoomed-out camera goes through the ceiling string lights**: big yellow blobs fill the view (raw 4:20-4:30).
6. **The lifter washes out white** on the Barbell Row (strong glow on the avatar while repping).
7. A first-time "add GYM ARC to favorites" Roblox prompt opened over the TRAINERS window.
