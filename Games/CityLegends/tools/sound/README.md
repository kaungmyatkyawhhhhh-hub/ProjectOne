# Sound tools (26 Dec 2026)

**Car sounds (Engine*, Exhaust*, Shared*, EngineStart) are the owner's own picks: never replaced.** Real things get real recordings (Pro Sound Effects, by id), never code- or AI-made sound. The plan and the ten gaps: `City Legends/2026-12-26 Sound - the plan.md`.

| File | What it does |
|---|---|
| `bank_events.json` | the recipe: event, layers, which recordings, how loud, how long. **Change sounds here** |
| `make_bank.py` | recipe + measurements to `src/shared/SoundBank.lua` (`write`) |
| `measured.json`, `names.json` | 315 library recordings: start, loudest moment, end, loudness, bass / middle / treble |
| `test_soundplay.py` | tests the engine without Studio (pitch rule, voices, cars unchanged) |
| `test_layers.py` | the two rules of 28 Dec: 7 layers a gun, another pitch for every hit, step and pickup; reads `src/` too, plants 15 faults |
| `sound_list.py` | every moment in the game: which sound, silent, missing |
| `blind.py`, `say.ps1` | the blind test: plays 25 old / new pairs, cuts the recording, makes A / B files at equal loudness in both orders, reads the answers. A sound wins only if it wins both ways round. The judge is ChatGPT in the owner's Chrome (5 of 6 known pairs), Gemini (4 of 6) when it is close: one file per message, file input on the page, question from `ask_*.txt` |
| `heard.luau` | in a Play, 25 s: is every sound of the bank really heard, how loud, how late? **Run it before the blind test** |
| `record.py`, `listen.py` | record what the PC plays, measure it |

## A new sound, step by step
1. Find it: `search_asset`, Audio, creator_store, `verifiedCreatorsOnly`, and take it only if `creatorName` is `ProSoundEffects`. **Write the query like the library's own names: `Bus Horn (SFX)`, `Alarm Bell 1 (SFX)`.** Plain words ("city bus horn honk") bring other people's uploads only. Better (28 Dec): the search address with `&userId=7462895450` gives only this library. Not in it: dry footsteps, horns of Japanese makes.
2. Measure it without Studio (below), add the numbers to `measured.json` and the name to `names.json`.
3. Add it to `bank_events.json`, then `python tools/sound/make_bank.py write` and `python tools/sound/test_soundplay.py`.
4. Hear it against the old one, blind (`SoundBank.force("old" / "new")`). Only a winner gets `"on": true`.
5. The owner listens for a minute before it is called good.

## Measuring a library sound without Studio
Open any `https://create.roblox.com/store/asset/<id>` in the built-in browser. In that page POST `[{"requestId":"1","assetId":<id>}]` to `https://assetdelivery.roblox.com/v1/assets/batch`, fetch each `location`, `decodeAudioData`, then measure. Our own group's sounds answer 403: measure those from `imports/`.
**A library name says nothing about loudness.** On 26 Dec a cricket file was 23 dB quieter than the city file, a gust 25 dB: at the planned volume nobody would have heard them. A long file is often silence with one short event in it: give `cut`. A loop with silence at its end needs `PlaybackRegionsEnabled` and `LoopRegion`: the alarm bell had 8 silent seconds in every round.
**Stop a sound by its own place, not by the clock.** `Sound:Play()` begins a few hundredths of a second late: a fade timed by the clock ate the dial's tick (0.08 s) and 17 dB with it.

## Moments with a sound of their own that they never had
The calls are in the game since 27 Dec (`SoundPlay.play(name, 1)`: silent while the event is off). Nothing to test them against, so the owner's ear decides; then `"on": true`.

| Name | Where |
|---|---|
| `Wanted`, `Escaped` | the first star, the stars are gone (`client/Police`; Escaped replaces the chime) |
| `ParcelUp`, `Delivered` | the parcel is taken, handed over (`client/Activities`) |
| `Lost` | second in a duel |
| `Spotted` | a police player gets a report (`client/CrimeClient`) |
| `Shutter` | a robbed building's shutter comes down, at the door (`client/RobClient`) |
| `Keys` | a car is bought, and the very first car (`client/Main`) |
| `GunHitLight`, `GunHitHeavy` | a shot hits something |

**Is the judge listening at all? (27 Dec)** Ask part_1 and swap_1 first, each in a new chat. The same two sounds change places, so his letters must change too. ChatGPT in "Instant" kept the letter in 4 of 5 pairs and told the same story about A and B both times: he guessed. He only hears in Thinking (Plus has a limit on it, the button beside the text box says when it is back). Such answers go in the bin, whole.

## Learned on 27 Dec
- **Hearing test first, for every judge:** the same file twice, the second time with A and B swapped, each in a new chat. Its letters must swap too. ChatGPT (web, Thinking, medium) described "A" with the same words both times: it does not hear the file, it guesses from the question. Thrown away. Gemini does listen.
- **A silent side is a broken test, not a loss.** A fresh copy of `Audio` in a test knows none of our own sound ids until `A.preload()` has run.
- `blind.py` finds its cuts by a marker tone. Check that both sides of each pair can be heard before anybody judges.
