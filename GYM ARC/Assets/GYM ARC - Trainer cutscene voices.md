---
date: 2026-11-30
tags: [gymarc, assets, audio, voice, cutscene]
---
# GYM ARC: trainer cutscene voices (asset table)

Two voice lines per trainer for the roll cutscene (`ReplicatedStorage.Shared.VFX.RollCinematic`). The ids are in `ReplicatedStorage.Shared.Config.RollReveal`, table `RollReveal.Cinematic.Voice`.

- **Made with:** Kokoro-82M (open model, Apache 2.0 licence, free for commercial use), run on this PC. **Not Fish Audio:** the owner's Fish Audio plan is the Free Tier, which does not allow commercial use (owner, 30 Nov: "just use free").
- **Uploaded to:** group Myanmar Builders Club (33151111), the game's owner. All 38 are **Approved** (checked 30 Nov).
- **Slot a** = the hero shot (plays 0.1 s after the pose, 1.2 s at most). **Slot b** = the close-up (1.0 s at most).
- **Loudness:** every file is -18 dB RMS with peaks at -1 dB. In game: `voiceVolume = 1.2`.
- **Files:** `TrainerVoices/raw/` (3 takes per line), `TrainerVoices/out/` (the kept take, processed), `TrainerVoices/listen.html` (every line with a play button), `TrainerVoices/ids.json`.
- **Scripts:** `TrainerVoices/make_voices.py` (generate), `TrainerVoices/process_voices.py` (trim, loudness, slot check).

| Trainer | Id | Slot | Line | Kokoro voice | Asset id | Length | File |
|---|---|---|---|---|---|---|---|
| Coach Lou | `MoneyCoach` | a | Time is money, kid. | am_michael, +0 semitones, speed 1.15 | 92015683339415 | 1.16 s | out/MoneyCoach_a.ogg |
| Coach Lou | `MoneyCoach` | b | Cha-ching. | am_michael, +0 semitones, speed 1.00 | 79160939429576 | 0.80 s | out/MoneyCoach_b.ogg |
| Coach Rex | `PumpCoach` | a | Who wants a pump? | am_fenrir, -1 semitones, speed 1.00 | 118925864036113 | 0.80 s | out/PumpCoach_a.ogg |
| Coach Rex | `PumpCoach` | b | Yeah! | am_fenrir, -1 semitones, speed 1.00 | 114334002383831 | 0.49 s | out/PumpCoach_b.ogg |
| Duke Ironside | `AtlasCoach` | a | No excuses. | bm_george, -3 semitones, speed 1.20 | 137913207601008 | 1.08 s | out/AtlasCoach_a.ogg |
| Duke Ironside | `AtlasCoach` | b | Lock in. | bm_george, -3 semitones, speed 0.90 | 73223737040462 | 0.94 s | out/AtlasCoach_b.ogg |
| Volta | `BlazeCoach` | a | I am the storm! | af_bella, +1 semitones, speed 1.15 | 119765705810653 | 0.80 s | out/BlazeCoach_a.ogg |
| Volta | `BlazeCoach` | b | Zap! | af_bella, +1 semitones, speed 1.15 | 133591431947887 | 0.38 s | out/BlazeCoach_b.ogg |
| The Shadow | `ShadeCoach` | a | I was watching. | am_onyx, -4 semitones, speed 0.90 | 107678856980037 | 1.16 s | out/ShadeCoach_a.ogg |
| The Shadow | `ShadeCoach` | b | Begin. | am_onyx, -4 semitones, speed 0.90 | 102462529443704 | 0.69 s | out/ShadeCoach_b.ogg |
| Big Gus | `PLGus` | a | Big weights, big Gus! | am_santa, -1 semitones, speed 1.30 | 74121206160437 | 1.17 s | out/PLGus_a.ogg |
| Big Gus | `PLGus` | b | Ha ha! | am_santa, -1 semitones, speed 1.00 | 117900411257967 | 0.62 s | out/PLGus_b.ogg |
| Carla Chalk | `PLCarla` | a | Chalk up. Lift heavy. | af_kore, -1 semitones, speed 1.15 | 98191675686729 | 1.04 s | out/PLCarla_a.ogg |
| Carla Chalk | `PLCarla` | b | Easy. | af_kore, -1 semitones, speed 1.00 | 125620829494480 | 0.52 s | out/PLCarla_b.ogg |
| Viktor Steel | `PLViktor` | a | Steel never bends. | bm_daniel, -2 semitones, speed 1.25 | 108950731351782 | 1.14 s | out/PLViktor_a.ogg |
| Viktor Steel | `PLViktor` | b | Now lift. | bm_daniel, -2 semitones, speed 1.10 | 72282276094538 | 0.89 s | out/PLViktor_b.ogg |
| The Bull | `PLBull` | a | Here comes The Bull! | am_eric, -3 semitones, speed 1.00 | 124252779842836 | 1.09 s | out/PLBull_a.ogg |
| The Bull | `PLBull` | b | Stampede! | am_eric, -3 semitones, speed 1.00 | 100926286378151 | 0.79 s | out/PLBull_b.ogg |
| Goliath | `PLGoliath` | a | Nothing's too heavy. | bm_lewis, -5 semitones, speed 1.05 | 93010285826759 | 1.15 s | out/PLGoliath_a.ogg |
| Goliath | `PLGoliath` | b | Too easy. | bm_lewis, -5 semitones, speed 0.90 | 76316113732850 | 0.86 s | out/PLGoliath_b.ogg |
| Gym Rat Gino | `GEGino` | a | Pump it up, baby! | am_puck, +1 semitones, speed 1.00 | 84985856685973 | 0.84 s | out/GEGino_a.ogg |
| Gym Rat Gino | `GEGino` | b | Oh yeah! | am_puck, +1 semitones, speed 1.00 | 120755269125054 | 0.53 s | out/GEGino_b.ogg |
| Sunny Marino | `GESunny` | a | Sun, sand, squats! | am_liam, +0 semitones, speed 1.30 | 88383890179692 | 1.11 s | out/GESunny_a.ogg |
| Sunny Marino | `GESunny` | b | Surf's up! | am_liam, +0 semitones, speed 1.00 | 95930245199414 | 0.80 s | out/GESunny_b.ogg |
| Frankie Bronze | `GEFrankie` | a | Old school rules! | am_adam, -2 semitones, speed 1.00 | 109107525454746 | 1.11 s | out/GEFrankie_a.ogg |
| Frankie Bronze | `GEFrankie` | b | Classic. | am_adam, -2 semitones, speed 1.00 | 70850513753973 | 0.62 s | out/GEFrankie_b.ogg |
| Max Olympus | `GEMax` | a | Feel the pump! | am_echo, -2 semitones, speed 1.00 | 85496240949137 | 1.13 s | out/GEMax_a.ogg |
| Max Olympus | `GEMax` | b | Massive! | am_echo, -2 semitones, speed 1.00 | 123612958514761 | 0.76 s | out/GEMax_b.ogg |
| The Golden Apollo | `GEApollo` | a | Be the statue. | bm_fable, -1 semitones, speed 0.95 | 127566388705092 | 1.01 s | out/GEApollo_a.ogg |
| The Golden Apollo | `GEApollo` | b | Golden. | bm_fable, -1 semitones, speed 1.10 | 70804997514194 | 0.61 s | out/GEApollo_b.ogg |
| Champ Marcus | `HFMarcus` | a | Champs never rest. | am_eric, +0 semitones, speed 1.00 | 83830208147288 | 1.19 s | out/HFMarcus_a.ogg |
| Champ Marcus | `HFMarcus` | b | Number one! | am_eric, +0 semitones, speed 1.00 | 100872413525355 | 0.78 s | out/HFMarcus_b.ogg |
| Olympian Reyes | `HFReyes` | a | Go for gold! | am_michael, +1 semitones, speed 1.05 | 110257245115491 | 0.95 s | out/HFReyes_a.ogg |
| Olympian Reyes | `HFReyes` | b | Gold! | am_michael, +1 semitones, speed 1.05 | 109637752978539 | 0.58 s | out/HFReyes_b.ogg |
| The Bronze Titan | `HFTitan` | a | Cast in bronze. | am_adam, -5 semitones, speed 1.05 | 138332096699151 | 1.07 s | out/HFTitan_a.ogg |
| The Bronze Titan | `HFTitan` | b | Solid. | am_adam, -5 semitones, speed 0.90 | 75597632830519 | 0.72 s | out/HFTitan_b.ogg |
| Heracles | `HFHeracles` | a | One more rep! | am_onyx, -1 semitones, speed 1.00 | 111136887104493 | 0.86 s | out/HFHeracles_a.ogg |
| Heracles | `HFHeracles` | b | More! | am_onyx, -1 semitones, speed 1.00 | 121351063172970 | 0.54 s | out/HFHeracles_b.ogg |

## No voice (4 trainers), and why
| Trainer | Why |
|---|---|
| Coach Sam (Common), Coach Nia (Uncommon) | The cutscene never plays for Common or Uncommon. |
| Atlas, Solaris | They have their own story cutscene (`TrainerStories`) with Roblox's narrator voice. `RollCinematic` passes them on. |

## To change a line
1. Edit the line, voice, pitch or speed in `make_voices.py`.
2. Run `<kokoro venv>\Scripts\python make_voices.py <models folder> <TrainerId>`, then `python process_voices.py`.
3. Upload the new `out/<TrainerId>_<slot>.ogg` as the group and put its id in `RollReveal.Cinematic.Voice`.

Kokoro lives outside the vault: `C:\Users\kaung\AppData\Local\Packages\Claude_pzs8sxrjxfjjc\LocalCache\Local\kokoro-tts` (folders `venv` and `models`).
