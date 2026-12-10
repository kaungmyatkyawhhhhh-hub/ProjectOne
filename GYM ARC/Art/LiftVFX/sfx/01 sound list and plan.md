---
tags: [gymarc, sound, liftfx, plan]
---
# Lift VFX sounds: sound list + plan (10 Dec 2026, worker lift-fx)

Study: [[00 study]]. This is for the NEXT update. Status: owner approved ("sure good sound"). North Star + ABSOLUTE ZERO uploaded and wired in v3611 (ids.json); the other 4 kits made offline.

## How it works (Valorant rule: base = today's sound)
- **No limited aura or a normal aura:** today's sounds, unchanged (Clank / PlateKnock / RepTick per rep, BigRep on a CRITICAL, SetComplete every 10 reps).
- **A limited aura with a lift kit (Config.LiftFX):** its own set **on top of** the lift, not instead of it, so a lift still sounds like a lift.
  - **rep hit:** a soft themed layer under the clank, every rep;
  - **sting:** replaces BigRep on a CRITICAL, and plays (at 80%) on the set complete;
  - **equip:** plays when you put the aura on and in the Store preview.

## Made now (the kits we sell)
All notes are in C major pentatonic, like the game's UI sounds. Files are in `out/`: `.wav` + `.ogg`, `listen.html`, `spectrograms.png`.

| Kit | Sound | Feel | Length | Loudness |
|---|---|---|---|---|
| NORTH STAR (live) | rep_1..3 | warm gold bell "ting" (G5 / A5 / C6) + 2 tiny sleigh grains | 0.30 s | -26 LUFS (a layer) |
| | crit | soft thump + star whoosh up + C-E-G-C bell arpeggio + sleigh shimmer | 1.25 s | -16 LUFS |
| | equip | rising whoosh + C major bell chord bloom + sleigh sparkle | 1.15 s | -18 LUFS |
| ABSOLUTE ZERO (19 Dec) | rep_1..3 | soft glass tink, lower than the 8 Dec tink (that one was 2.35 kHz, too high for every rep) | 0.30 s | -26 LUFS |
| | crit | deep frost whomp + freeze crackle + 9-shard glass shatter + cold air | 1.35 s | -16 LUFS |
| | equip | icy wind swirl + crystal chord (A5 E6 A6) | 1.15 s | -18 LUFS |

**Checked by numbers** (`spectrograms.png`):
- The rep hits are soft: their energy centres at 0.85-1.5 kHz, with at most 0.3% of it above 4 kHz.
- The stings are the bright ones.
- Every peak is under -1 dBFS.
- I can't hear them, so the founder/owner listens on a phone speaker.

**Preview clips** (`out/preview_NorthStar.ogg`, `out/preview_AbsoluteZero.ogg`):
- equip, then 10 reps every 0.7 s, with a CRITICAL on rep 6 and the set sting on rep 10;
- then the same sequence as heard from **another player**: -12 dB and dulled by a 2.5 kHz low-pass.

## PARKED (10 Dec, owner: "what is inferno thunder galaxy gold?": not in the game). Files kept; don't upload or wire unless a paid lifting VFX with that theme exists or is scheduled
### Made 10 Dec (offline only)
Same rules: rep -26 LUFS, sting -16 LUFS, equip -18 LUFS; a soft limiter keeps every peak under -1 dBFS.
Previews: `out/preview_<Kit>.ogg`. Every sound: `out/listen.html`.

| Kit | rep hit (x3) | sting | equip |
|---|---|---|---|
| INFERNO | soft "fwump" + ember crackle + a warm tone (G4/C5/D5) | fire roar burst with growl + crackle sizzle + C/G power tone | match strike + flame swell + C-G-C chime |
| THUNDER | soft electric tick (gliding tone + a little buzz, E5/G5/A5) | soft crack + rumble + zap chirp + 2 bells | static charge-up + spark + A/E bells |
| GALAXY | soft synth bloop (pitch-drop, C6/D6/E6) | reverse shimmer sucks in, then a whoosh, a thump and a C pentatonic chord | warp glide up + star twinkles |
| GOLD | coin ting with a soft attack (D5/E5/G5, nothing bright) | gong (C4) + coin shower | treasure chime C-E-G-C + shine |
| FROST / FROST TITAN | use the ABSOLUTE ZERO family | | |

**Checked by numbers:** the reps centre at 0.4-2 kHz, with at most 0.6% of their energy above 4 kHz. The Gold sting was moved up an octave (phones lose < 250 Hz). The Thunder sting's crack was softened (its spike capped the loudness).

**Wiring a new kit:** upload its 5 oggs, add `LiftKit<Kit>Rep/Sting/StingFar/Equip` to Config.Sounds (copy the North Star rows), and add `<Kit> = "LiftKit<Kit>"` to Config.LiftFX.Sfx. No code change.

## Rules (overstimulated-kid and Riot's noise lesson)
- **Your own reps** play 2D at normal volume.
- **Others' kit sounds:**
  - 3D on their HumanoidRootPart, Volume x0.25;
  - RollOffMaxDistance 40 (Inverse roll-off), so they're gone across the gym;
  - only the 4 nearest kits play (the existing `LiftFX.OthersMaxActive = 4`), the rest play the default;
  - others' **rep** hits are skipped (only their sting plays), so there's no wall of ticks in a busy gym.
- **Rep hit gap:** at least 0.35 s per player; a faster tap drops the layer. It rotates through 3 variants with ±5% pitch jitter.
- **The sting only on a CRITICAL or a set complete.** One sting per 1.5 s at most (a CRITICAL rep that also completes the set plays it once).
- **Off with the game's sound/SFX mute.** Reduced Motion doesn't touch sound.
- **Store:** selecting a limited aura with a kit plays its **sting** once (the preview TRY already plays the VFX via `LiftFX.Preview`). It doesn't repeat on every re-tap within 2 s, and it ducks the music under it as the other stingers do.

## Studio plan (one hold, through the lock, after the OK)
1. Upload the 10 `.ogg` files as group audio (Creator Hub batch, see the roblox-game-sounds skill), wait for Approved, and write the ids into `ids.json`.
2. **`Config.LiftFX.Sets.<kit>.sfx`:** `{ rep = {id1, id2, id3}, crit = id, equip = id, vol = {...} }`.
3. **Shared.VFX.LiftFX** gets one `playSfx(kind, character)` with the gap, the variant rotation, mine-or-others volume and range, and the cap. It's called from the existing Rep / Critical / Finish entry points. AbsoluteZeroKit drops its own tink/shatter calls and uses this instead.
4. **MachineClient:** on a CRITICAL with a kit, skip BigRep (the sting replaces it). MachineClient is at 200 locals and ~270k chars, so it needs one `if`, edited via UpdateSourceAsync.
5. **AuraClient equip:** play the equip sound for your own equip.
6. **StoreClient:** play the sting on selecting a kit aura.
7. Compile-check, save, pass the lock. The owner tests on a phone.

## Licence
Our own synthesis (numpy), no samples, no AI tool. Fish Audio is on the Free (non-commercial) plan, so nothing from it can ship.
