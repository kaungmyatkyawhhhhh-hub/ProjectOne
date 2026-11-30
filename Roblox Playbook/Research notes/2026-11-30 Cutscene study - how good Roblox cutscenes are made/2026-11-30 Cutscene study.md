---
date: 2026-11-30
tags: [research, cutscene, gymarc, camera, voice]
status: done
---
# Cutscene study: how the TDS "Mecha Base" trailer is shot, and a build recipe for GYM ARC

Owner (30 Nov): "see how they do those cutscenes, they are very good. we should do that for the trainer cutscenes cuz our cutscenes rn are bad. and also for voice, we can use fish audio".

- Video: https://www.youtube.com/watch?v=rkhpk8m3Yh4
- Watched: 30 Nov 2026 (downloaded with yt-dlp, 720p 60 fps).
- How it was watched: 224 frames at 4 fps over the whole video, 12 fps frames over every cut and move, 16 single frames at 960 px, ffmpeg scene cuts, faster-whisper transcript, loudness and band energy.
- **Sound is measured, not heard.** All sound notes come from loudness, bass / mid / high energy and onsets. I did not listen to it.
- Raw files: `C:\Users\kaung\Downloads\ClipsToStudy\cutscenes_2026-11-30\` (video, `cuts.txt`, `audio_bands.txt`, `loudness.txt`, `letterbox.txt`, sheets, `dense\`, `key\`).

## 1. What the video is

| Fact | Value |
|---|---|
| Title | Mecha Base Trailer, Tower Defense Simulator |
| Channel | Paradoxum Games (297,000 subscribers) |
| Uploaded | 27 Nov 2026 |
| Length | 56 s (55.97 s) |
| Views / likes | 204,595 / 6,981 (on 30 Nov) |
| Category | Film and Animation |

It is **a trailer, not a tutorial**. Nobody names a tool, a plugin or a script. There is no speech at all (whisper found 0 lines). So the "how" below is read from the frames.

Three parts:

| Part | Time | What it is |
|---|---|---|
| A. Cinematic | 0.00 to 25.77 s | The cutscene the owner means. 7 shots. Black bars. No text. No HUD. |
| B. Gameplay montage | 25.77 to 53.35 s | In-game showcase of the tower and its skins. At least 18 shots. Title card at the start. |
| C. End card | 53.35 to 55.97 s | Key art zooms out, logo slams in, fade. |

**Honest note about part A.** It looks rendered outside Roblox (most likely Blender). Reasons: real lens blur with round bokeh, true motion blur on fast parts, volumetric clouds, soft shadows. Roblox cannot do motion blur or real bokeh. I cannot prove the tool from the video. This matters: we copy the **shot design**, and we fake the lens effects with what Roblox has (section 6).

Things the video does **not** show: subtitles, name plates, a skip button, a HUD leaving, control returning. It is a film, not an in-game scene. Those parts of the recipe are our own rules (section 9).

## 2. Shot list, part A (the cinematic, 25.8 s, 7 shots)

Black bars the whole time: **12.2% of the height on top and 12.2% on the bottom** (measured each second). That leaves a 2.35 to 1 picture.

| # | Time | Length | Camera | What happens | Screen and sound |
|---|---|---|---|---|---|
| 1 | 0.00 to 6.10 | 6.1 s | One long take. Whip-pan in from a blurred rock (0.00 to 0.35). Settles on a chest-up shot of a soldier, a bit below eye level. Then a slow orbit down and push in until the camera is under his chin (1.5 to 4.8). Then it pulls back and tilts up (4.9 to 5.3). Long lens feel, background fully blurred. | Soldier turns his head, lifts a hand to his headset, talks (mouth shapes change: closed, teeth, open). At 5.3 the focus jumps from him to a huge ship passing over. He becomes a blur in front. | Rack focus at 5.3 s. High-band energy rises from about 10 to 34 dB at 4.1 to 5.3 s: a whoosh as the ship arrives. Two strong onsets at 4.08 and 5.02 s. |
| 2 | 6.10 to 7.92 | 1.8 s | Front medium shot, eye level, almost still, very slow push. Dark bunker behind. | He shouts into the mic, arms move a little. A calm beat before the action. | Bass is at its highest here (47 to 48 dB), no new hits. |
| 3 | 7.92 to 9.42 | 1.5 s | Low angle looking up at the ship. Camera drifts with the ship. | A tiny dot leaves the ship at 8.2 s. It grows for 1 s. At 9.2 to 9.4 the falling mech fills the whole frame, fully motion blurred. | The blurred mech is used as a **wipe** into the next shot. |
| 4 | 9.42 to 13.68 | 4.3 s | Camera on the ground. **Holds on empty ground for 0.35 s** (9.42 to 9.80). After the feet land it cranes up from the feet to the chest with a small orbit (10.3 to 12.3). Ends as a low three-quarter shot and holds 1.3 s with a slow drift. A spike passes close to the lens. | Feet slam in at 9.8. The mech rises from a crouch. Arms swing open at 11.9 to 12.3. Final pose 12.4 to 13.7. | Onsets at 9.58 and 10.10 s (the landing). Picture goes from very dark (mean luma 7) to bright (54) while the camera rises. White light strips bloom. |
| 5 | 13.68 to 19.65 | 6.0 s | Very close and low. Slides past the gun arm, under the body, up to the cockpit (13.7 to 15.3). Then holds on the cockpit for 2.6 s with a tiny drift. | At 17.93 a second mech drops in behind, out of focus (one blurred frame, landed by 18.02). Its cannon rises until 19.6. | Bass dips to 34 dB at 17.76 then hits 46 dB at 18.00: a short gap, then the hit on the landing. Regular onsets about every 0.33 s from 14.0 to 17.0 (music pulse). |
| 6 | 19.65 to 22.58 | 2.9 s | Wide shot, slightly low, slow push in. A dark fence in the left foreground slides out of frame (parallax). | Two mechs stand. At 20.18 to 20.35 a third, gold one slams down between them (2 blurred frames, 0.17 s). Left mech raises its cannon at 21.8. A lens glint flashes on the gold shoulder at 22.3 to 22.5. | Onsets at 19.96 and 20.40 s (the slam). |
| 7 | 22.58 to 25.77 | 3.2 s | Starts blurred (0.15 s). Close on the gold mech's cockpit, slow push in for 2.4 s. Then a **crash zoom** into the pilot's face, 25.45 to 25.70 (0.25 s), heavy blur. | Pilot looks down at his controls the whole time. He lifts his head at 25.2. Teeth gritted on the zoom. | Strongest onset of the whole video at 25.62 s. Next frame (25.78) is pure white. |

Key frames:

![[cutscene_tds_01_whip_in_0.60s.jpg]]
![[cutscene_tds_02_low_closeup_3.30s.jpg]]
![[cutscene_tds_03_rack_focus_5.50s.jpg]]
![[cutscene_tds_04_drop_from_ship_8.60s.jpg]]
![[cutscene_tds_05_feet_crane_10.75s.jpg]]
![[cutscene_tds_06_hero_shot_12.60s.jpg]]
![[cutscene_tds_07_close_slide_14.90s.jpg]]
![[cutscene_tds_08_third_lands_20.45s.jpg]]
![[cutscene_tds_09_pilot_push_in_23.50s.jpg]]
![[cutscene_tds_10_crash_zoom_25.60s.jpg]]

The feet-to-hero move, 12 frames a second (shot 4):

![[cutscene_tds_12_sheet_feet_to_hero_9.9-12.9s.jpg]]

## 3. The hand-over to gameplay (25.70 to 26.40 s)

This 0.7 s is the best trick in the video.

1. 25.45 to 25.70: crash zoom into the face, blurred.
2. 25.78: one white frame. The new scene is under it, over-exposed.
3. 25.78 to 25.95: the white fades and **the black bars slide away** in about 0.15 s. Full screen now.
4. 25.95 to 26.37: the title types in, top left. "INTRODUCING" starts with wide letter spacing and closes up. "MECHA BASE" appears one letter at a time, 9 letters in 0.42 s, about 0.045 s a letter.
5. Title style: line 1 small, white, bold, with a dark 3D drop. Line 2 about 1.8 times bigger, teal gradient, dark bevel. It takes about 55% of the width and sits in the top left corner.
6. The title stays 2.3 s. On the next cut it shows once more with wide spacing, then it is gone by 28.5 s.

![[cutscene_tds_11_title_card_26.60s.jpg]]

So: text only comes **after** the cinematic. Bars mean "film". No bars means "this is the real game".

## 4. Part B and C in short

- At least 18 shots in 27.6 s (the cut detector can miss soft cuts). Average 1.5 s. That is about 0.65 cuts a second.
- Shot lengths in order: 2.4, 1.7, 1.0, 1.9, 1.3, 1.8, 1.0, 1.0, 3.8, 3.9, 1.2, 0.35, 1.1, 0.8, 0.4, 0.25, 0.4, 3.15 s.
- The fast run is 46.85 to 50.20: 7 cuts in 3.35 s (2.1 a second), each shot one skin. Then one 3.15 s hold to breathe.
- The camera always moves a little (slow orbit or slide). Big units are shot from below.
- Edges have a vignette and colour fringing. That is an editing filter, not Roblox.
- 47.76 to 48.24: the bass drops out (25 to 33 dB, normal is about 40) while a mech raises its cannon. The next shot is that mech alone on a flat dark blue background. Silence, then the fast run. It is a classic "drop".
- Music is one track from start to end. Part A is louder (about -7 to -12 dB mean) than part B (about -14 to -15 dB). Rough tempo: about 90 beats a minute in part A and about 100 in part B. Cuts in part B land within about 0.1 s of a beat most of the time, not always.
- End card: starts as an extreme close-up of the key art (53.33), zooms out in 0.35 s, the logo drops in at 53.75 to 54.0, small print fades in, sound fades from 54.0 to 55.0.

## 5. Why it feels good (measured)

1. **Few cuts.** 7 shots in 25.8 s is 0.27 cuts a second. Average shot 3.7 s. The longest are 6.1 and 6.0 s. Good does not mean fast.
2. **The camera never stops.** Every shot has a push, an orbit, a crane or at least a slow drift. Nothing is a locked tripod.
3. **One event per shot.** Ship passes. Mech drops. Mech stands up. Second lands. Third lands. Pilot looks up. Each shot is built around one thing.
4. **Hold before, hold after.** 0.35 s of empty ground before the feet land. 1.3 s on the pose after. 2.6 s on the cockpit before the second mech lands.
5. **Feet first, face last.** The big thing is shown from the ground up, so it feels huge. 5 of 7 shots are below hip height.
6. **Blur guides the eye.** Only one thing is sharp. The focus moves once (5.3 s) and that is the whole point of shot 1.
7. **Things pass close to the lens.** A spike, a fence, the soldier's own arm. That gives depth.
8. **Hits are cuts.** The falling mech covers the lens and becomes the cut. Landings sit on audio hits.
9. **Dark to bright.** The reveal shot starts almost black and ends bright with glowing strips and a rim light.
10. **Rule of three.** One mech, then a second behind, then a third in the middle. Each landing is quicker than the one before.
11. **One hero shot** (12.4 to 13.7, low three-quarter pose) and **one climax** (crash zoom, white flash, title).
12. **Faces act.** The mouth changes shape and the head moves. A blocky face with 3 or 4 mouth shapes is enough.

## 6. How to fake the look inside Roblox

| In the video | In Roblox |
|---|---|
| Black bars 12.2% | Two black Frames, each 12% of the screen height, in a ScreenGui with IgnoreGuiInset on and a high DisplayOrder. Slide in 0.25 s, slide out 0.15 s. |
| Lens blur, rack focus | DepthOfFieldEffect: FocusDistance = distance to the subject, InFocusRadius 3, FarIntensity 0.75, NearIntensity 0.3. Rack focus = tween FocusDistance in 0.25 s. |
| Motion blur on whips and the crash zoom | No motion blur in Roblox. Use a BlurEffect spike (Size 0 to 18 or 24 for 0.1 to 0.3 s) with a fast FOV change. |
| Long lens feel | FOV 30 to 40 for character shots. FOV 50 for the ground shot. Normal play is 70. |
| Camera moves | CameraType Scriptable. Set Camera.CFrame every frame in a render step from a small shot table (from, to, look-at, FOV, time, easing, using TweenService:GetValue). Do not chain TweenService tweens on the camera: we need to add drift and shake on top, and the subject can move. |
| Hand-held drift | Add noise each frame: about 0.05 studs and 0.3 degrees, slow (math.noise). |
| Landing shake | 0.35 studs and 1.5 degrees, fading out over 0.3 s. |
| Dark to bright | ColorCorrectionEffect Brightness -0.15 to 0 in 0.4 s, or Lighting.ExposureCompensation. |
| Film grade | ColorCorrectionEffect Contrast +0.15, Saturation -0.1 during the scene. Put it back after. |
| Glowing strips | Neon parts plus BloomEffect a bit stronger during the scene. |
| Rim light | A PointLight behind the character in the rarity colour, no shadows. |
| Lens glint | A star image on a BillboardGui at the bright spot, scale 0 to 1 to 0 in 0.25 s. |
| White flash | A white full-screen Frame, in 0.05 s, out 0.30 s. |
| Typed title | TextLabel with MaxVisibleGraphemes, one letter every 0.045 s. |
| Face acting | Swap the face decal or mouth piece between 3 or 4 shapes. Tilt the head with the Neck joint. |

Lens blur and DepthOfField do not draw on low graphics levels. So the scene must still read without them: keep the background dark and plain behind the character.

## 7. Build recipe for GYM ARC

**How to read the camera numbers.** Offsets are (R, U, F) in studs from the trainer's HumanoidRootPart: R = to his right, U = up, F = in front of him.
`pos = root.Position + root.CFrame.RightVector * R + Vector3.yAxis * U + root.CFrame.LookVector * F`
Numbers are for a normal 5 stud tall rig (feet at U -3.0, chest at U +0.5, head at U +1.8). For bigger trainers multiply every offset by `s = root.Size.Y / 2`.

### (a) "Trainer unlocked", 5.0 s

Plays the first time a player gets each trainer. It sits before the roll result card we already have.

| Time | Shot | Camera (R, U, F) and look-at | FOV | Move | Trainer | VFX | Screen | Sound and voice |
|---|---|---|---|---|---|---|---|---|
| 0.00 to 0.35 | 1a Floor hold | (+1.2, -2.6, +4.5), look at the floor spot (0, -3.0, 0) | 50 | Still, tiny drift | Not in view yet. Parked 14 studs above. | None | HUD fades out 0.2 s. Bars slide in 0.25 s (Quad Out). Blur 24 to 0 in 0.3 s. Brightness -0.15. | Music ducks to 30%. Riser 0.35 s. |
| 0.35 | Land | same | 50 | Shake 0.35 studs, 0.3 s | Drops 14 studs in 0.18 s (Quad In) into a crouch | Dust ring, 8 floor chips, crack decal, rarity-colour shockwave | Brightness -0.15 to 0 in 0.4 s | Bass hit on the frame he lands |
| 0.50 to 1.50 | 1b Crane up | to (+2.0, +0.6, +6.0), look at chest (0, +0.5, 0) | 50 to 40 | 1.0 s, Sine InOut | Stands up from the crouch (0.6 to 1.2), shoulders open | Rim light fades in behind him (R -2, U +2, F -3) | DepthOfField on | Low whoosh under the move |
| 1.50 to 3.00 | 2 Hero (cut) | (-2.6, -2.0, +5.0) to (-2.0, -1.9, +4.7), look at head (0, +1.6, 0), roll 5 degrees | 35 | 1.5 s, Linear drift | Hits his own pose at 1.65 and holds | His aura bursts at 1.65 (2 times rate for 0.5 s). One glint on belt or whistle at 2.6. | Bars stay. No text. | **Voice slot A starts at 1.70**, max 1.2 s. Music duck stays. |
| 3.00 to 3.85 | 3 Eyes (cut) | (+0.5, +1.9, +3.4) to (+0.5, +1.9, +3.0), look at head | 30 | 0.85 s, Linear | Head is down 15 degrees. Lifts to look into the lens at 3.60 to 3.80. Face swaps to a grin. | Aura settles | Bars stay | Riser 3.60 to 4.15 |
| 3.85 to 4.15 | 3 Crash zoom | to (+0.3, +1.9, +1.5) | 30 to 22 | 0.30 s, Quint In | Holds the look | None | Blur 0 to 18 | Riser peaks |
| 4.15 | Flash | Camera put back exactly (saved CFrame, FOV, type, subject) under the white | saved | Instant | Walks to his follow spot | Confetti in the rarity colour | White in 0.05 s, out 0.30 s. Bars slide out 0.15 s. Blur and DepthOfField off. | Big hit. Music back to 100% over 0.5 s. |
| 4.15 to 5.00 | 4 Card | Normal gameplay camera | saved | None | Idle beside the player | Existing roll result card effects | Top left: "NEW TRAINER" (wide spacing closes up), then the NAME typed at 0.045 s a letter in the rarity gradient, boost line under it. HUD back at 4.80. | **Voice slot B at 4.30** (Epic and above only), max 0.7 s. |

Notes:
- 3 cuts in 5 s = 0.6 cuts a second. The video's film part is 0.27. We are faster because we only have 5 s. Do not add more cuts.
- A duplicate roll skips shots 1 and 3: play shot 2 only (1.5 s) then the flash.
- Common and Uncommon can use a plainer version: no shake, no crash zoom, flash at 3.0 s.
- Rarer = more layers (owner rule "rarer looks better"): Legendary adds gold embers and a second shockwave, Mythic adds lightning on the landing, Secret starts 0.3 s darker with only the eyes lit, Eternal adds god rays and a slow white bloom.

### (b) Boss intro, 7.0 s

For an arm wrestling boss (Benny, Coral, Dante and so on). Offsets in shot 1 are from the **player's** root. Shots 2 to 4 are from the **boss's** root, times `s`.

| Time | Shot | Camera (R, U, F) and look-at | FOV | Move | Who does what | VFX | Screen | Sound and voice |
|---|---|---|---|---|---|---|---|---|
| 0.00 to 1.60 | 1 Over the shoulder | Player root (+1.2, +1.4, -2.5), look at the boss's head | 40 | Whip-in blur 0.3 s, then slow push 0.4 studs, Sine Out | Player faces the boss. At 1.00 the focus racks from the player's shoulder to the boss (FocusDistance 2.5 to the boss distance, 0.25 s). | None | HUD out 0.2 s. Bars in 0.25 s. | Music swaps to the boss sting. Low drone. |
| 1.60 to 1.90 | 2a Floor hold (cut) | Boss root (+1.5, -2.7, +5.0), look at the floor one step ahead of him | 50 | Still | Boss not in frame | None | Brightness -0.15 | Near silence for 0.3 s |
| 1.90 | Stomp | same | 50 | Shake 0.35 studs, 0.3 s | His foot steps into frame | Dust ring, chips, floor crack | Brightness back in 0.4 s | Bass hit |
| 2.05 to 3.40 | 2b Crane up | to (+2.4, +0.4, +7.0), look at chest | 50 to 40 | 1.35 s, Sine InOut | Cracks his knuckles, rolls his shoulders | Rim light in his colour | DepthOfField on | Rising tone |
| 3.40 to 5.00 | 3 Hero (cut) | (-3.0, -2.2, +5.5) to (-2.4, -2.1, +5.2), look at head, roll -6 degrees | 32 | 1.6 s, Linear drift | Flex or sneer pose at 3.55, held | Aura burst at 3.55. Glint on his belt at 4.6. | Bars stay. Subtitle of the line sits in the bottom bar. | **Voice line 3.60 to 4.90**, max 1.3 s |
| 5.00 to 5.85 | 4 Eyes (cut) | (+0.4, +1.9, +3.6) to (+0.4, +1.9, +3.2), look at head | 30 | 0.85 s, Linear | Head down. Lifts at 5.55 to 5.75. | None | Bars stay | Riser 5.5 to 6.2 |
| 5.85 to 6.20 | 4 Crash zoom | to (+0.3, +1.9, +1.6) | 30 to 22 | 0.35 s, Quint In | Stares | None | Blur 0 to 18 | Riser peaks |
| 6.20 | Flash | Camera put back exactly, or cut to the arm wrestling table camera | saved | Instant | Both at the table | Shockwave ring from the table | White in 0.05 s, out 0.30 s. Bars out 0.15 s. | Big hit |
| 6.20 to 7.00 | 5 Name card | Fight camera | saved | None | Ready poses | None | Top left: "BOSS" small, then the NAME typed big in red, one short line under it. HUD back at 6.80. | Fight music starts at 7.00 |

Example boss lines (Fish Audio, max 1.3 s): "You? Lifting here? Cute." and "Sit down. This won't take long."

### (c) Voice lines for Fish Audio

The video has no voice at all, so this part is our own design. Where the lines play:
- **Slot A** = on the hero pose, 1.70 s into the unlock scene. Lines 1 to 3. Pick one at random so rolls do not repeat. Max 1.2 s.
- **Slot B** = on the name card, 4.30 s. Lines 4 and 5. Epic and above only. Max 0.7 s.
- **Slot C** = duplicate roll (short version), at 0.20 s on the pose. Line 6. Max 0.7 s.

| Trainer (personality) | 1 (A) | 2 (A) | 3 (A) | 4 (B) | 5 (B) | 6 (C) |
|---|---|---|---|---|---|---|
| Coach Sam (friendly rookie, big grin) | "Hey! I'm Sam. Let's get you big!" | "First day? Best day!" | "I brought my whistle!" | "Let's go!" | "You got this!" | "Me again!" |
| Coach Nia (cardio, bright, bossy) | "Shoulders back. Now breathe." | "Water first. Then we work." | "I never get tired. Try me." | "Keep up!" | "Move it!" | "Round two!" |
| Coach Lou (money coach, dry, clipboard) | "Every rep is a coin. Start counting." | "I checked the numbers. You need me." | "Time is money, kid." | "Cha-ching." | "Noted." | "Double pay." |
| Coach Rex (huge, loud, pump) | "REX is here! Light weight!" | "Who wants a PUMP?" | "Bigger. That is the whole plan." | "YEAH!" | "Light weight!" | "MORE!" |
| Duke Ironside (old powerlifter, low, slow) | "Lock in. No excuses." | "Chalk up. We lift heavy today." | "Forty years under the bar." | "Lock in." | "Heavy." | "Again." |
| Volta (strongwoman, fast, electric) | "Faster! Stronger! Again!" | "Blink and you miss the rep!" | "I am the storm. Keep up!" | "Again!" | "Charge!" | "Zap!" |
| The Shadow (silent giant, whisper) | "..." (one deep breath) | "Train." | "I was watching." | "..." | "Train." | "Hm." |
| Atlas (living statue, calm, huge echo) | "Strength is forever." | "I held up the sky. You can hold a bar." | "Stand. Become stone." | "Forever." | "Rise." | "Eternal." |

Duke, Volta, The Shadow and Atlas keep the lines they already have in `Config/Trainers`.

How to make them:
- One Fish Audio voice per trainer. Keep the same voice for all 6 lines.
- Make 3 takes of each line and keep the best. Trim the silence at both ends to under 0.05 s, or the line lands late.
- Make all lines the same loudness. Music ducks to 30% while a line plays.
- A voice line never crosses a cut. If the take is longer than its slot, make it again shorter.
- Show the words as a small subtitle in the bottom black bar, for muted players.
- Upload each as a Sound and preload it before the scene starts.
- The sound skill already uses Fish Audio for effects: `roblox-game-sounds`.

### (d) Rules

1. **Skip.** The first view of each trainer or boss cannot be skipped for the first 1.5 s. After that, and on every later view, a tap or any key skips. Skip jumps straight to the flash step, so the clean-up is the same code.
2. **Camera back exactly.** Save Camera.CFrame, FieldOfView, CameraType and CameraSubject at the start. Put all four back in one clean-up function. Run that function on the normal end, on skip, on death, on respawn and if the trainer model is removed.
3. **HUD hidden.** Remember which ScreenGuis were on, turn them off, and turn back on only those. Do not switch everything on.
4. **Reduced motion setting.** No shake, no crash zoom, no blur spikes, no white flash (use a 0.2 s fade through black). Keep the cuts and the slow drift.
5. **One clock.** Read `os.clock()` at the start and drive every step from elapsed time. Do not chain `task.wait` calls. Timing drifts on slow phones.
6. **Preload.** Animations, sounds and images are loaded before the first frame. If loading takes over 1 s, skip the scene and show the card.
7. **Reward first.** The server gives the trainer before the scene plays. Leaving during the scene loses nothing.
8. **Client only.** Other players see nothing. The player cannot be pushed or hurt during it. Movement keys are sunk until the flash.
9. **Never stack.** Not during the tutorial, not during another cutscene or pop-up. Auto roll plays it for new Epic and above only.
10. **Length caps.** Unlock 5.0 s. Boss 7.0 s. Duplicate 1.5 s.
11. **One event per shot. Voice on a hold. Text only after the flash.**
12. **Low graphics.** The scene must read with blur and DepthOfField off: dark plain background, rim light on.
13. **Bars.** 12% top and bottom. They come off at the flash, never before.
14. **Models.** Any new prop for a scene is a low-tri Blender mesh (owner rule), not Parts.

## 8. Build order for the next session

1. One module `CutsceneCamera`: shot table player, drift, shake, bars, flash, save and restore, skip, reduced motion. Test it with a grey dummy first.
2. Shot table for (a). Check each shot with a screenshot on phone and PC sizes.
3. Landing VFX layer (dust, chips, crack, shockwave) from the `roblox-vfx-reveal` kit.
4. Face and head acting: crouch to stand, pose, head lift.
5. Sound: riser, bass hit, whoosh, big hit. Then the Fish Audio lines.
6. Hook it in front of the roll result card. Test Common, Epic and Eternal, a duplicate, a skip, a death during the scene.
7. Then (b) for one boss, and reuse it for the rest.

## 9. What I did not check

- I did not hear the sound. Hits and whooshes are from energy numbers.
- The tool that made part A is a guess from the look.
- The tempo (90 and 100 beats a minute) is a rough estimate.
- The recipe is not built or tested in Studio yet. The stud offsets are a first pass for a 5 stud rig and need a look in Studio.
- Fish Audio lines are written, not generated.
