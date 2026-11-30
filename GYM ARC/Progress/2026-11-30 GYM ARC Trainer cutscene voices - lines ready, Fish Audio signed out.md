---
date: 2026-11-30
tags: [gymarc, cutscene, voice, fish-audio, blocked]
status: blocked (Fish Audio login)
---
# Trainer cutscene voices: lines ready, Fish Audio is signed out

Task: give the new trainer roll cutscene (`RollCinematic`, v2330) its two voice lines per trainer, made in Fish Audio.

## Where it stands
| Step | State |
|---|---|
| Lines picked (23 trainers, slot a and b) | Done, table below |
| Fish Audio voices | **Blocked.** fish.audio in Chrome shows "Log in to your account". Claude does not type logins. Nothing was generated. |
| Processing script | Done and self-tested: `GYM ARC/Assets/TrainerVoices/process_voices.py` |
| Roblox upload | Ready. Creator Hub is signed in and shows group Myanmar Builders Club (33151111), the game's owner. Nothing uploaded. |
| Wire into `RollReveal.Cinematic.Voice` | Not done (no asset ids yet). `Voice = {}` as before. |
| Studio | Not touched. No Play, no save. Place is still v2330. |

**To unblock (owner):** open fish.audio in Chrome and sign in. Then tell Claude "fish audio is logged in". Also needed: the Fish Audio plan must allow commercial use (a paid plan); Claude will check the plan page and stop if it is the free plan.

## Which trainers the cutscene plays for (read from the code)
- `RollCinematic` plays for every Legendary or better, and the first time for a Rare or Epic.
- Coach Sam (Common) and Coach Nia (Uncommon) never get the cutscene. Their lines are written but would not be heard.
- Atlas and Solaris have their own story cutscene (`TrainerStories`, Roblox narrator voice). `RollCinematic` passes them on, so their lines would not be heard either.
- So **19 of 23** trainers can play a voice with the wiring as it is.

## Slot lengths (from `RollCinematic`)
| Slot | Starts | Must end before | Max length used |
|---|---|---|---|
| a (hero shot) | 1.65 s | the cut at 3.00 s | 1.2 s |
| b (close-up) | 3.00 s | the flash at 4.15 s | 1.0 s |

1.2 s is about 4 to 5 syllables. Most "line 1" texts in the cutscene study are longer than that, so the picks below are the short ones or a shorter cut of the trainer's own line.

## The lines
| Id | Trainer | Rarity | a (hero shot) | b (close-up) | Voice to pick in Fish Audio |
|---|---|---|---|---|---|
| RookieCoach | Coach Sam | Common | First day? Best day! | Let's go! | young, friendly, bright |
| CardioCoach | Coach Nia | Uncommon | Try and keep up! | Move it! | bright, bossy woman |
| MoneyCoach | Coach Lou | Rare | Time is money, kid. | Cha-ching. | dry, flat, middle-aged man |
| PumpCoach | Coach Rex | Epic | Who wants a pump? | Yeah! | huge, loud, happy |
| AtlasCoach | Duke Ironside | Legendary | No excuses. | Lock in. | old, low, slow |
| BlazeCoach | Volta | Legendary | I am the storm! | Zap! | fast, sharp woman |
| ShadeCoach | The Shadow | Mythic | I was watching. | Train. | deep whisper |
| AeonCoach | Atlas | Secret | Strength is forever. | Rise. | calm, huge, echo |
| SolarCoach | Solaris | Celestial | Shine brighter. | Glow! | warm, grand |
| PLGus | Big Gus | Rare | Big weights, big Gus! | Ha ha! | jolly, round, deep |
| PLCarla | Carla Chalk | Epic | Chalk up. Lift heavy. | Easy. | tough, calm woman |
| PLViktor | Viktor Steel | Legendary | Steel never bends. | Lift it. | cold, stern |
| PLBull | The Bull | Mythic | Here comes The Bull! | Charge! | rough, snorting |
| PLGoliath | Goliath | Secret | Nothing's too heavy. | Ha ha ha. | giant, very deep, slow |
| GEGino | Gym Rat Gino | Rare | Pump it up, baby! | Woo! | hyper, fast |
| GESunny | Sunny Marino | Epic | Sun, sand and squats! | Surf's up! | relaxed beach guy |
| GEFrankie | Frankie Bronze | Legendary | Old school rules! | Classic. | gruff old-timer |
| GEMax | Max Olympus | Mythic | Feel the pump! | Bigger! | proud, booming |
| GEApollo | The Golden Apollo | Secret | Be the statue. | Golden. | smooth, noble |
| HFMarcus | Champ Marcus | Epic | Champs never rest. | Number one! | confident champion |
| HFReyes | Olympian Reyes | Legendary | Go for gold! | Gold! | sporty, clear |
| HFTitan | The Bronze Titan | Mythic | Cast in bronze. | Solid. | metal, heavy, slow |
| HFHeracles | Heracles | Secret | One more rep! | Ha! More! | heroic, loud |

Changed from the study: Coach Rex's "Light weight!" is left out. It is a real bodybuilder's famous catchphrase.

## The rest of the plan (after sign-in)
1. Fish Audio: check the plan allows commercial use. Pick one voice per trainer from the table, only voices whose page allows commercial use, and none that copy a real person or a known character.
2. 3 takes per line, saved as `raw/<Id>_<slot>_<take>.mp3`.
3. `python process_voices.py`: trims silence, same loudness for every line (-18 dB RMS, peak under -1 dB), keeps the longest take that fits the slot. A take that is too long is marked RETAKE, never cut.
4. Upload the `out/*.ogg` files as the group 33151111, wait for moderation.
5. Fill `RollReveal.Cinematic.Voice`, preload the lines at the start of the cutscene, test in Play (TestExisting, TestSpurts = 3, TestSkipMenu), fix `say` volume if needed, save (no publish).

## Not done
- No voices exist. 0 of 23 trainers have a voice.
- The lines are not timed by a real voice yet. Slow voices (Duke, Goliath, Titan) may need a shorter line.
