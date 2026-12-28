---
name: "roblox-game-sounds"
description: "Use when a Roblox game needs sound effects for actions, animations, abilities, UI or ambience: generate our own in Fish Audio (owner's Chrome), process them in Python, upload them to Roblox, and wire them in."
---

# Roblox game sounds

Read first (vault): `Brain\Knowledge\K06 Art, UI, VFX, sound and lighting.md`, `Roblox Playbook\Research notes\Playbook notes - Sound and music.md`, `Roblox Playbook\Lessons - Galaxy to +1 SHRINK (feel - sound, VFX, screen FX, lighting).md` (SOUND), and the game's art style guide (its sound lines, e.g. MEGA BITE: chunky bites, a funny gulp, a "ding" for every bank, no gore).

**Read this first (owner, 24 and 27 Dec, stronger than anything older below):** sound is as important as the look, so it is part of every feature's "done", not a later pass. Real recordings only (Roblox's Pro Sound Effects and APM libraries, see the last correction): never sounds or music made by code or AI. Whole workflow: `Roblox Playbook/2026-12-27 Best workflow, sound included.md`. Quick check of a game's list: `Roblox Playbook/Tools/SoundCheck.luau`.

Older owner rules: we make and upload OUR OWN sounds; the AI sound tool is **Fish Audio, never ElevenLabs** (owner 9 Nov). No placeholder or pitched-down stock sounds; every big moment has its OWN sound; kids' game = bright and fun, never scary outside special zones; never spend money (credits, plans, paid assets) or enter passwords/keys; the owner does that.

## 1. Sound list first
For every animation, ability, pickup, UI action and zone, write a row: event | feel in 3 words | length | 2D or 3D (heard by others?) | how often it plays | layers. Signature sounds (level-up, evolve, bank, rare drop) are fixed; high-repeat sounds (swim, bite, hits) get 3-5 variants.

## 2. Make our own sounds
1. **Fish Audio sound effects** (main source), in the owner's Chrome with Claude in Chrome. Text-to-sound-effects lives in the **web app** (fish.audio/sound-effects); Fish Audio's API and MCP only cover speech, voices, images and video (checked 9 Nov). Commercial rights come with a PAID Fish Audio plan, so confirm the owner's plan before shipping results.
   - One-try prompts: material + action + size + space + length + "single isolated sound, no music, no voice, clean start and end". E.g. "cartoon shark jaw snapping shut, big chunky chomp with a teeth click, underwater, 0.5 s, single hit, no music, no voice".
   - 3-4 takes per sound. Download into the owner's Downloads, copy into the vault with Blender Python (Downloads is not a connected folder), then stage into the workspace.
   - Short kid-voice callouts ("BREACH!") can use Fish Audio text-to-speech.
   - **Check the plan first (30 Nov, GYM ARC):** open fish.audio/plan before generating. The owner's account was on the **Free Tier**, and Free is non-commercial only ("Commercial use" crossed out, same in the terms). On Free, generate nothing that will ship. On a paid plan the FAQ covers "verified voices (that you own)", so make our own voices with Voice Design.
   - **Free voice lines (owner, 30 Nov: "just use free"): Kokoro-82M on this PC** (Apache 2.0, commercial use OK).
     - Installed at `C:\Users\kaung\AppData\Local\Packages\Claude_pzs8sxrjxfjjc\LocalCache\Local\kokoro-tts` (`venv` with `kokoro-onnx`, `models` with `kokoro-v1.0.onnx` and `voices-v1.0.bin`).
     - Template: `GYM ARC/Assets/TrainerVoices/make_voices.py` (one voice per character, pitch shift with pedalboard, 3 takes each a bit faster) and `process_voices.py` (trim, same RMS for every line, keeps the slowest take that fits the slot, never cuts a word).
     - Kokoro speaks about 3 to 4 syllables a second: 1.2 s is 4 to 5 syllables.
     - Check the words with faster-whisper (pass a 16 kHz array, not a file path). Laughs and one-word shouts ("Ha ha ha", "Woo!", "Charge!") get misread: write plain words instead.
     - It reads calmly. Tell the owner shouted lines may sound flat, and give a `listen.html`.
2. **Our own synthesis** in Python (numpy/scipy, sfxr-style) for UI blips, pops, bubbles and whooshes; CC0 recordings (Kenney, Freesound CC0) only with the licence line saved.
   - **Proven template: `scripts/make_ui_sounds.py`** (MM Outfit Catalog, 16 Nov; all 12 sounds Approved).
     - Building blocks: `bell`, `click`, `whoosh` (band sweep), `pop`, `mix`, `finish` (trim, fades, LUFS target, peak guard -1 dBFS).
     - Every note is in **C major pentatonic**, so the UI never clashes with itself or the music.
     - Taps get 3 variants. Signatures (viewer open, purchase success) are arpeggios plus a sparkle tail.
     - It writes `out/*.ogg` plus `listen.html` (with the LUFS/peak table) for the owner to listen.
     - Copy the script, change the `SOUNDS` table per game, and keep the key and the family.
3. **Creator Store audio** (Studio MCP `search_asset`, assetType='Audio', verified creators, free) only as a quick reference or a temporary stand-in, never the final signature sounds.

## 2b. Process (Python: numpy, scipy, soundfile, pyloudnorm, ffmpeg)
- Trim the start silence (< 5 ms), 5-10 ms fade-in, fade the tail; mono for 3D sounds; 44.1/48 kHz OGG or MP3 (Roblox: under 20 MB, 7 min, 48 kHz).
- Remove DC with a 60 Hz high-pass before trimming, never `x - mean`: a voice take with an offset put that offset into the silence and nothing was trimmed (30 Nov).
- Voice lines: -18 dB RMS, peak -1 dB, Sound.Volume 1.2 at most (above that the peaks clip). `PlaybackLoudness` does not include Volume: compare sounds as loudness x Volume x group volume.
- Moderation check without the page: in-page `fetch` of `/assets/user-auth/v1/assets/<id>?readMask=moderationResult` gives `moderationResult.moderationState`.
- Layer by code when one take isn't enough (transient + body + tail, below).
- Measure loudness with pyloudnorm; peak under -1 dBTP.
- Let the owner hear it: render the animation with its sounds into an MP4 (or a listening page with every take) before uploading.

## 2c. Upload our own audio to Roblox
- Upload as the GAME'S GROUP (the group that owns the experience), via Creator Hub in Chrome or the Open Cloud assets endpoint the art pipeline uses (assetType Audio). Check the creator/group switcher first. ID-verified accounts get 2,000 free audio uploads per 30 days.
- Wait for moderation, then write the asset table.
- **Batch upload that worked (16 Nov, 12 files, group 33151111, no paid anything):**
  1. On create.roblox.com in the owner's Chrome, inject a hidden `<input type=file multiple>` and fill it with the Chrome `file_upload` tool (files from a served folder or the vault).
  2. In-page `fetch` POST `https://apis.roblox.com/assets/user-auth/v1/assets` (multipart: `request` JSON with `assetType:"Audio"`, `displayName`, `creationContext.creator.groupId`, plus `fileContent`). The first call returns 403 with an `x-csrf-token` header; retry with it.
  3. Poll `/assets/user-auth/v1/operations/<id>` for the assetId.
  4. Moderation went to Approved within minutes.
- **Wire-up pattern:**
  - a `Sounds` ModuleScript with `Sounds.Play(name)`, pooled (3 Sound objects per id), 2D in SoundService under its own SoundGroup;
  - a per-sound minimum gap (60 ms on taps) so repeats can't stack;
  - pitch jitter on taps only;
  - it honours the game's existing mute setting;
  - `Sounds.Preload()` on join.
  - Replace every stock `rbxasset://sounds/...` ping in the place.

## 3. Design (craft rules from the vault research)
- Layers: transient (0-30 ms click/snap) + body (100-400 ms identity) + tail (0.3-1.5 s sparkle/reverb/bubbles). Put the identity in 1-5 kHz (phone speakers lose < 250 Hz).
- Variation: PlaybackSpeed jitter ±4-8% and ±1-2 dB on repeats; fixed signature sounds (escalate by pitch only on purpose).
- Size = pitch: bigger creatures play the same family slower/deeper (PlaybackSpeed 0.8-0.9), small ones faster.
- Mix: SFX bus over music (music ~0.4, ducks under stingers); UI sounds in the music's key; voice-limit loud layers (no stacking); use silence before big moments.
- Loudness: phones about -16 to -18 LUFS integrated; keep the range narrow.
- 3D sounds on an Attachment (others hear them, with RollOffMaxDistance per size); own-player feedback 2D in SoundService.
- Underwater/ocean games: low-pass + bubbles on world sounds, a bright clean layer for rewards so they cut through.

## 4. Sync with animations
Key sound events to animation frames with AnimationEvents/markers (e.g. Bite: "Gape" at frame 6, "Snap" at frame 9; Dart: "Whoosh" at frame 4). Each clip in the Blender script lists its marker frames; the game plays the sound on `GetMarkerReachedSignal`.

## 5. Deliver
- A `Sounds` ModuleScript in ReplicatedStorage: name -> { ids = {...}, volume, speedJitter, is3D, rolloffMax, group }. One helper `PlaySound(name, parent)` with pooling (no new Sound per event).
- Vault: a sound table note in the game folder (event | asset ID | file | Fish Audio prompt | licence | volume | speed | variants), the processed files in `<Game>\Audio\`, plus a Claude Code prompt for wiring if the build is in another chat.
- Check on a phone speaker (not headphones) before calling it done.
## Lesson (8 Dec 2026, GYM ARC): measure levels in Studio Play, one clip at a time
- `Sound.PlaybackLoudness` sampled every frame while a clip plays alone (preload first, wait IsLoaded) gives a usable peak; level = peak x Volume x SoundGroup volume. Playing 10 clips at once gave zeros and wrong numbers (load delays), so never batch.
- Judge each sound against the median of its kind (big moment / feedback / per-rep / UI / world) and only move outliers (> 4 dB under, > 6 dB over).
- Fish Audio Free tier = non-commercial: for simple mechanical sounds (treadmill belt loop, footfalls) synthesise our own in Python instead (`GYM ARC/Audio/treadmill_2026-12-08/make_treadmill.py`).
## Lesson (14 Dec 2026, GYM ARC hall ambience): room ambience without Chrome or paid tools
- **Upload without Chrome:** Studio MCP `open_cloud_invoke` POST `/assets/v1/assets` with `files: [{name:"fileContent", path}]`, `request.assetType "Audio"`, `creationContext.creator.groupId "33151111"`, then GET `/assets/v1/operations/<id>` for the assetId; moderation check = GET `/assets/v1/assets/<id>?readMask=moderationResult`. The vault folder is approved for uploads. 30 clips Approved within ~20 min.
- **Crowd murmur without third-party audio:** 40 small-talk lines from many Kokoro voices, 11 overlapping streams, low-pass 1.3 kHz (no word readable: Whisper transcribes nothing), circular reverb + wrap-around placement so a 48 s loop has no seam. Calm spotter lines ("Let's go.", "One more.") as separate one-shots. No shouts: the owner hates screaming.
- **libsndfile's Vorbis writer crashes silently on one long write** (a 48 s OGG came out empty): write in 0.5 s chunks through `sf.SoundFile(..., "w", format="OGG", subtype="VORBIS")`.
- **Ambience levels that worked:** one-shots at full volume ~-6 dB under the player's own rep clank (then quieter with InverseTapered distance), bed average ~-8 to -10 dB under the area music, ~45 one-shots a minute across the hall = busy but chill. Template: `GYM ARC/Audio/hall_ambience_2026-12-14/make_ambience.py` + `HallAmbienceClient`.
## Correction (14 Dec 2026, GYM ARC): world sounds come from someone doing something
- Owner rejected phantom ambience: clanks, dumbbell racking, barbell drops, cable stacks and treadmills "are from npcs and players that are lifting and exercising". Never play activity sounds from an empty machine or a random spot on a timer.
- Hook them to real activity: the machine's rep/occupant state (NPC or player), e.g. set end (no rep for ~2.6 s, or the lifter steps off) plays the weight-down sound for that machine type; voices come from an NPC's head near a lifter or another NPC; a crowd bed may scale with the head count. If it still sounds empty, add NPCs, never fake sounds.
## Correction (24 Dec 2026, legends tower defense): no sounds or music made by code
- Owner: "the sound effects sound ai generated, its have some like electronic beat that every ai uses". Cause: every sound and song was numpy synthesis (sine sweeps, plucks). This replaces section 2.2: **code cuts, levels and layers real recordings, it never makes the sound.** Synthesis is at most a placeholder, and say so.
- **Source that works without paying or uploading:** Roblox's licensed libraries. Search in Edit with `AssetService:SearchAudioAsync(AudioSearchParams)`; effects: `Artist = "Pro Sound Effects"` (with spaces), ids 91xxxxxxxx; music: APM catalogue, ids 18xxxxxxxx and 90xxxxxxxx (real folk players by country). Skip user uploads and "AI/sleep/focus" artists. This beats the older "never Creator Store as the final sound" rule for these two libraries only. Licensed for use inside Roblox; not automatically for TikTok or YouTube clips.
- **27 Dec 2026, from the GYM ARC sound audit (131 sounds):** `SearchAudioAsync` looks for music unless `AudioSubType` is SoundEffect; that is why we once believed the library had no barbells (it has over 40 clips). Without Studio: `Games/LegendsTD/art/sound/layers/find.py "words"`. Read the library's own description, not our name for the clip: our "plate slide" was an air cylinder and our "get on" a chain. Keep an off switch, so old and new can be compared in one session. Loudest hit first in a short layer; set levels from measured loudness.
- **Measure before choosing:** an AudioPlayer's `GetWaveformAsync` in Edit gives silence, peaks and where to cut. Table: name = { id, from, to, level }, played with `PlaybackRegion`. Then play each alone in Play and compare PlaybackLoudness x level.
- A looping gust: the same short wind recording twice at two speeds (0.8 and 0.57) never sounds like a loop.
- Win tunes: the last part of a real song, so it ends on its own last chord; the cheer lands on a strong beat found from the onsets.
- When a script starts using another module, check that it loads it: a missing `Art` left a black screen in the boss entrance. Static check in `Games/LegendsTD/tests/order_check.luau`.
- Claude measures sound, it does not hear it: ask the owner to listen before calling it good.

**Listening files (GYM ARC, 29 Dec 2026):** recordings from Studio can drop out every few seconds: check for stretches of exact zeros before sharing or measuring one. Mix listening files from the clips' own waveforms instead (`AudioPlayer:GetWaveformAsync`, print the pieces in Edit, read them from Studio's log file, mix with the game's start, length, fade, pitch and volume).
