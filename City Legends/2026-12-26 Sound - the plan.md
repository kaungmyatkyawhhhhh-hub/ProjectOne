# Sound: the plan (26 Dec 2026)

Owner, 26 Dec: "Also remember that sound is a crucial part of games too". The same night:
- "Rebuild the sounds in my game using real recordings from the Pro Sound Effects library on roblox. Use them by ID, no uploads."
- "do not replace the custom car sounds since they were was handpicked. Also if a sound is from real life, then find the real life audio, then get it into the game because ai-produced-audio is inaccurate and bad quality."

All: [[2026-12-26 Owner's big list - sound, look, living map, trailer]].

## The rule
1. Three levels. **Key**: big moments, short, pushes the rest down. **Feedback**: presses and hits, varies a little. **Bed**: engine, city, music, stays under both.
2. Every moment to win, lose or be in danger has its own sound.
3. Nothing important by sound only: many play muted.

No car sound is replaced, re-pitched or mixed again. Never another game's or a real car maker's sound.

## The ten gaps a player notices most
My order from the code, not tested on players; lines of 26 Dec, 22:45. "Own" = a real recording that no other event uses.

| # | Now | Where (src/client) | Smallest repair |
|---|---|---|---|
| 1 | YOU ARE WANTED is silent | Police.lua:367 | Own: a short siren chirp when a star is added |
| 2 | ESCAPED plays the close-pass chime | Police.lua:409 | Own: a siren that drives away |
| 3 | 25 of that chime's 26 uses are no close pass (pay, prizes, races) | `Audio.cutUp` in 11 scripts | One own sound per meaning: pay, prize, goal, win |
| 4 | The city is one built-in wind file; a market sounds like an empty road | `Audio.init` | A real night street, a real market; quiet near pagodas |
| 5 | Lamps, trees and poles fall silently | `knock` in Knockables.lua:234 | Metal or wood, only nearby (code in, ids not) |
| 6 | Losing a duel is silent; so is "the loot is gone", 3.6 s after BUSTED | Activities.lua:1090, BankClient.lua:205 | Own: one short sound for a loss |
| 7 | Rain has no sound of its own and gets the wind; no thunder | `Audio.rainLoop` | A real rain loop, a few thunders |
| 8 | The shutter's clock runs out silently | BankClient.lua:163 | A clock tick each second in the last 10 |
| 9 | Low fuel, worn tyres and the tow are silent | CareClient.lua:464, 473, 476 | Own: a dashboard warning chime |
| 10 | The daily gift is silent | Main.client.lua:535, 538 | Real coins |

The other silent events: `tools/sound/quiet_events.txt`.

**The owner decides:** the car door plays at volume 0.45, our fridge the same recording at about 3.

## The loading fault
`Audio.preload` loaded every sound at join: **238 different files**, counted from the game's own list. A new player needs about 62: 57 general ones and 5 for his car. The rest are other cars' exhausts. Getting into a car waited up to 5 seconds for them (Main.client.lua:889).

Repair: the general sounds at the start, a car's own set when that car appears, the same files as before. The new Audio.lua (not finished) does this. "Does every id still load" moves into the FULL check. Nobody has measured sound memory or the wait yet.

## Real recordings
- 31 code-made sounds get replaced: street 7, guns 3, robbery 13, menu 8.
- **Guns:** a shot has 3 layers (snap, body, low thump), a hit 4 (impact, texture, spray, the gun's own sound). Fast gun, short shot.
- **Pitch:** every hit, footstep and pickup varies between 0.92 and 1.08.
- Library files differ up to 40 dB in loudness (our house doors, 28 Nov): set the volume per file.
- The chosen ids: `build/swarm27/cast_guns.json` and `cast_world.json` (not there yet). They go into `shared/SoundBank.lua` (still empty); `Audio.play` asks that first.

## Measured, and not
- Counted: 171 events, 42 silent, 51 share a sound, 1 name missing (Rain).
- **Nobody has listened** to the game for this plan or tried a phone speaker.

## What the lead has to do
1. Check that every chosen id plays in our game and that no car sound's id changed. A name that is only in the bank is silent until its file is in (15 seconds after getting in, 60 on foot): load the Key sounds first.
2. Put the engine in, then the free gaps: 4, 5, 7, 9 and the duel. Gaps 1, 2, 8, 10 and the loot wait for the robbery session (Police, BankClient, Main).
3. After each gap run `python tools/sound/sound_list.py` and take its line out of `quiet_events.txt`.
4. Blind test: record old and new with `tools/sound/record.py`, make both equally loud (louder seems better), name them A and B at random. A second AI that can hear picks. The loser gets `on = false`.
5. `python tools/sound/listen.py clip.mp4 12.4:busted` on a drive with a robbery: Key moments 6 dB or more above the second before (our own starting value), also on "phone"; the drive near -18 LUFS; peak under -1.
6. The owner listens on a phone.

Done = ten gaps with their own real sound, car sounds untouched, about 62 files at a first join.

## 27 Dec: what was still code-made, and what is real now
- **Bus horn:** four recordings of a real bus ("Greyhound Bus Horn Honks", Pro Sound Effects). Before: code-made, and the first new one was a car horn played lower.
- **ATM alarm:** a real alarm bell. **All alarm bells** (bank, gem hall, money truck) ring without a gap now: the file ends in 8 seconds of silence.
- **Roar of passing cars:** a steady piece of real highway traffic (was code-made noise).
- **Short sounds were cut off before they were heard:** the fade at the end ran by the clock, a Sound begins a few hundredths later. The dial's tick (0.08 s) came out 17 dB too quiet. It now follows the recording's own place. `tools/sound/heard.luau` shows in a Play what is really heard.
- **A person who is knocked over:** four recordings of somebody landing and sliding on concrete ("Body Fall Concrete" and "Body Fall Master", event `Tumble`). An earlier search had missed them: search the library with its own words, not with ours.
- **Still code-made, real things:** footsteps (the library has no dry ones: a phone recording of 20 steps in slippers would do), the glass cutter, small robbery clicks (`HandGames`). Menu sounds are no real things and may stay.
- Search the library with its own naming: `Bus Horn (SFX)`, `Alarm Bell 1 (SFX)`. Plain words ("city bus horn honk") find other people's uploads only.

Not in Studio yet, nobody has listened yet.
