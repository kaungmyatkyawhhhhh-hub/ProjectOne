# Sound: the plan (26 Dec 2026)

Owner, 26 Dec: "Also remember that sound is a crucial part of games too". The same night:
- "Rebuild the sounds in my game using real recordings from the Pro Sound Effects library on roblox. Use them by ID, no uploads."
- "do not replace the custom car sounds since they were was handpicked. Also if a sound is from real life, then find the real life audio, then get it into the game because ai-produced-audio is inaccurate and bad quality."

All of it: [[2026-12-26 Owner's big list - sound, look, living map, trailer]].

## The rule
1. Three levels. **Key**: big moments, short, pushes the rest down. **Feedback**: presses and hits, varies a little. **Bed**: engine, city, music, stays under both.
2. Every moment a player can win, lose or be in danger has its own sound.
3. Nothing important by sound only: many play muted.

No car sound is replaced, re-pitched or mixed again. Never another game's sound or a real car maker's.

## The ten gaps a player notices most
My order from the code, not tested on players. "Own" = one real recording by ID that no other event uses.

| # | Now | Where (src/client) | Smallest repair |
|---|---|---|---|
| 1 | YOU ARE WANTED is silent | Police.lua:367 | Own: a short siren chirp when a star is added |
| 2 | ESCAPED plays the close-pass chime | Police.lua:409 | Own: a siren that drives away |
| 3 | 25 of that chime's 26 uses are no close pass (pay, prizes, races) | `Audio.cutUp` in 11 scripts | One own sound per meaning: pay, prize, goal, win |
| 4 | The city is one built-in wind file; a market sounds like an empty road | Audio.lua:91 | A real night street and the nearest places, quiet near pagodas |
| 5 | Lamps, trees and poles fall silently | Knockables.lua:233 | Metal or wood on the falling part, only nearby |
| 6 | Losing a duel is silent; so is "the loot is gone", 3.6 s after BUSTED | Activities.lua:1090, BankClient.lua:205 | Own: one short sound for a loss |
| 7 | Rain has no sound of its own and gets the wind; no thunder | Audio.lua:425 | A real rain loop, a few thunders |
| 8 | The shutter's clock runs out silently | BankClient.lua:163 | A clock tick each second in the last 10 |
| 9 | Low fuel, worn tyres and the tow are silent | CareClient.lua:464, 473, 476 | Own: a dashboard warning chime |
| 10 | The daily gift is silent | Main.client.lua:535, 538 | Real coins |

The other silent events: `tools/sound/quiet_events.txt`.

**The owner decides:** the car door plays at volume 0.45, our fridge plays the same recording at about 3. A car sound: only with his yes.

## The loading fault
`Audio.preload` (Audio.lua:125) loads every sound at join: **238 different files**, counted from the game's own list. A new player needs about 62: 57 general ones and 5 for his car. The other 176 are other cars' exhausts. Music starts after the last file, and getting into a car waits up to 5 seconds for it (Main.client.lua:889).

Repair, in Audio.lua: take the ids straight from the list, call the sounds ready at once, preload only buttons, crash and tyres, load a car's set when that car appears. The car sounds stay the same files. "Does every id still load" moves into the FULL check. Measure sound memory and the wait before and after: not done yet.

## Real recordings
- 31 code-made sounds get replaced: street 7, guns 3, robbery 13 (they serve 26 names), menu 8.
- **Guns:** a shot has 3 layers (snap, body, low thump), a hit has 4 (impact, texture, spray, the gun's own sound). A fast gun gets a short shot.
- **Pitch:** every hit, footstep and pickup varies between 0.92 and 1.08.
- Library files differ up to 40 dB in loudness (our house doors, 28 Nov): set the volume per file.
- Who chooses: `build/swarm27/cast_guns.json`, `cast_world.json`. Who builds: `SoundBank.lua`, `SoundPlay.lua`, `Audio.lua`. The new ones did not exist yet when I wrote this.

## Measured, and not
- Measured: 171 events, 42 silent, 51 share a sound, 1 name missing (Rain).
- **Nobody has listened** to the game for this plan or tried a phone speaker. The tools can't hear if a sound is nice or real.

## What the lead has to do
1. Check that every chosen id plays in our game and that no car sound's id changed.
2. Put the engine in, then the free gaps: 4, 5, 7, 9 and the duel. The robbery session has Police, BankClient, Main, ConfigSounds, LuxeClient, TruckClient and the guns open: gaps 1, 2, 8, 10 and the loot wait for it.
3. After each gap run `python tools/sound/sound_list.py` and take its line out of `quiet_events.txt`.
4. Blind test: record old and new with `tools/sound/record.py`, make both equally loud (louder seems better), name them A and B at random. A second AI that can hear picks; the winner stays.
5. `python tools/sound/listen.py clip.mp4 12.4:busted` on a drive with a robbery. Key moments 6 dB or more above the second before (our own starting value), also on "phone"; the drive near -18 LUFS; peak under -1.
6. The owner listens on his phone.

Done = ten gaps with their own real sound, car sounds untouched, about 62 files at a first join.
