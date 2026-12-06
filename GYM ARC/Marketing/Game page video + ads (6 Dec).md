---
date: 2026-12-06
tags: [gymarc, marketing, video, ads, playtest]
---
# GYM ARC: game page video + ads (6 Dec)

All footage is real gameplay from the LIVE game (v2780) in the Roblox Player, recorded 6 Dec 19:33-19:49 local (Myanmar time) on the owner's account. Nothing was uploaded and nothing was spent.

## Files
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

## Upload steps (the owner, or the main founder session with the owner's go)
Not uploaded: posting to the public game page is the owner's call, and rejections count against the 3-per-month limit.
1. Open https://create.roblox.com → Creations → GYM ARC (placeId 80031260599632) → the start place.
2. Find the place's **Videos** section (Creator Hub → Places → place → Videos).
3. Upload `GYM ARC - game page video (6 Dec, 1920x1080).mp4`. It is free. Wait for moderation (up to ~48 h).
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
