---
date: 2026-11-30
tags: [gymarc, cutscene, voice, audio]
status: done (saved v2345, not published)
---
# Trainer cutscene voices: 19 trainers, free voice, saved v2345

Task: give the new trainer roll cutscene (`RollCinematic`) its two voice lines per trainer. The full table (trainer, slot, text, voice, asset id, length, file) is in [[GYM ARC - Trainer cutscene voices]].

## Result
| What | State |
|---|---|
| Trainers with a voice | **19 of 23** (every trainer the cutscene can play for) |
| Lines | 38 (slot a on the hero shot, slot b on the close-up) |
| Voice tool | **Kokoro-82M on this PC** (Apache 2.0, free for commercial use). Not Fish Audio. |
| Roblox | 38 audio files, group Myanmar Builders Club (33151111), all **Approved** |
| Place | **Saved v2345. Not published.** |

## Why not Fish Audio
- The owner signed in (30 Nov). The account is on the **Free Tier**.
- fish.audio/plan: "Commercial use" is crossed out on Free. FAQ: Free plan content is only for "personal, non-commercial projects". The terms say the same.
- GYM ARC sells Robux items, so Fish Audio Free output cannot ship.
- Owner (30 Nov): "just use free". Claude took that as "use a free way", not "break the Free plan's terms", and used the open Kokoro model.
- If the owner later pays for Fish Audio Plus: make our own voices with Voice Design, save takes as `raw/<Id>_<slot>_<take>.mp3`, run `process_voices.py`, upload, swap the ids. Nothing else changes.

## Who has no voice (4)
- Coach Sam (Common) and Coach Nia (Uncommon): the cutscene never plays for them.
- Atlas and Solaris: their own story cutscene (`TrainerStories`) plays instead.

## What changed in Studio
| Script | Change |
|---|---|
| `Shared.Config.RollReveal` | `Cinematic.Voice` filled for 19 trainers. New `voiceVolume = 1.2` and `voiceDelay = 0.1`. |
| `Shared.VFX.RollCinematic` | Both lines are made and preloaded when the cutscene starts. Line a plays 0.1 s after the pose hit. They play in the `AlterFX` sound group, so the player's effects volume applies. A skip cuts the line. |

## How the lines were made
1. `make_voices.py`: one Kokoro voice per trainer, pitch moved per trainer (giants lower), 3 takes per line, each a bit faster.
2. `process_voices.py`: trims silence, sets every line to -18 dB RMS with peaks at -1 dB, keeps the slowest take that fits the slot (a 1.2 s, b 1.0 s). A take that is too long is dropped, never cut.
3. Word check with speech-to-text (faster-whisper) on every file. Lines it misheard were rewritten: laughs and one-word shouts read badly ("Ha ha ha", "Woo!", "Charge!", "Train."), so they became plain words ("Too easy.", "Oh yeah!", "Stampede!", "Begin.").
4. Upload as the group from Creator Hub, moderation checked by the assets API.

## Play test (Studio, TestExisting, TestSpurts 3, TestSkipMenu)
Rolled Coach Rex as a new Epic. Times are from the start of the cutscene.

| Check | Measured | OK when |
|---|---|---|
| Both files loaded | 0.85 s | before 1.78 s |
| Line a starts | 1.78 s (pose hit at 1.67 s) | on the pose |
| Line a ends | 2.60 s (longest a line would end 2.97 s) | before the cut at 3.05 s |
| Line b starts | 3.05 s | on the close-up cut |
| Line b ends | 3.55 s (longest b line would end 3.99 s) | before the flash at 4.22 s |
| Voice level against the sounds playing with it | about 7 dB above the loudest (TitleHit, HofBoom, StoryIntro); music is at 0 in the cutscene | above, no clipping (peak about -0.3 dB) |
| All 38 files load in the game | 38 of 38 in 2.1 s, lengths match the files | all |
| Camera after the cutscene | Custom | back to normal |

Level numbers are `PlaybackLoudness` x Volume x group volume (checked: `PlaybackLoudness` does not include Volume).

## Not done / not checked
- **Nobody has heard them.** Claude cannot hear. Words, lengths and levels are measured. Open `GYM ARC/Assets/TrainerVoices/listen.html` to hear all 38.
- Kokoro reads lines calmly. Shouted lines ("Yeah!") may sound flat. The owner said on 1 Nov that the story voice-overs "sound so ai"; these may get the same verdict. To switch them off: set `Voice = {}` in `RollReveal`.
- Only one cutscene was timed in Play (Coach Rex). The other 18 use the same code and their files are inside the slot lengths.
- Not checked on a phone speaker.
- The first roll in the test (Coach Lou) played before the logger was on, so his lines were not timed.
