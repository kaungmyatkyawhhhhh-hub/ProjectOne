# Layered shots and hits (started 27 Dec 2026, NOT in the game)
Owner's upgrade list, points 1 and 2 (passed on by the GYM ARC session): shot = snap + body + sub thump, hit = impact + texture + spray + one signature sound; random pitch 0.92 to 1.08 for hits, steps and pickups; a limit on sounds at once.

**Audit of today's list (`Art.Sounds`, read from the code):** 37 sounds, all real recordings; the 12 most heard have 2 to 4 versions. Missing: every shot and hit is ONE sound, shots vary 0.94 to 1.06, hits 0.9 to 1.1, and nothing limits the total (only 0.05 s between two of the same name).

**First unit: Llanero** (cowboy with a slingshot; everybody has him). Candidates, all "Pro Sound Effects", found with `find.py` (Roblox's public store search, works without Studio). Titles only: not measured, not heard.
| Layer | Recording | Ids |
|---|---|---|
| Shot: snap | Slingshot Firing Snap (two of them already in the game) | 9119215650, 9119215940, 9119215958, 9119215954 |
| Shot: body | Web Release, snappy, whips | 9120627524 |
| Shot: sub | Body Slam, low end thump / Bass Drum | 9113535176, 9113535217, 9113343286 |
| Hit: impact | Rock Hit Dirt, deep thunk with debris | 9118598279, 9118598469, 9118598729 |
| Hit: texture | Rock Cracks, debris | 9125869504, 9125869495, 9125869138, 9125869107 |
| Hit: spray | Pebbles Movement / Dirt Spray, gravel scatter | 9117268548, 9117268552, 9117267146, 9114116781 |
| Hit: signature | Ricochet Metal | 9118168612, 9118168610, 9118168943, 9118168962 |

**Code:** `Layers.luau`, checked by `layers_check.luau` (6 pass, offline). With 40 units at once about half the shots stay silent: by design, but listen whether it still feels alive.

**Ready to run:** card `Card - Llanero.md`; `measure.luau` = one run in Edit that measures all candidates and the old sounds, changes nothing (syntax checked, never run yet). Studio belongs to GYM ARC for now; opening Match is the owner's decision (1.7 GB memory free was too little for a second Studio).

**Next, needs Studio (our Match place, only when no other session uses it):** 1 measure each clip (`GetWaveformAsync`: silence, peak, where to cut) · 2 put cuts and levels into `Art.Sounds`, call `Layers.play` in World where `def.Say` and `def.Hit` play · 3 record loudness old and new in Play · 4 fresh blind judge on measurements · 5 the owner listens, old and new · 6 only then the other seven units. No publishing without the owner's yes.

**Taken over from GYM ARC's sound study (27 Dec 2026, untested there too, so the method, not the levels):**
- Weak phones: at most 3 layers per moment and 7 layered sounds at once; elsewhere they use 12, we have 14 (`Layers.Most`). Measure both in Play before choosing.
- An off switch that works live (one attribute, old or new), so both can be compared in the same match. Build it together with the first unit.
- Blind test: same moments twice, random order, the key kept away from the judge, both sets loaded first (a gap or click would give the new one away). Six or more moments, and one pair that is secretly the same.
- `measure.luau` loads all clips at once. If Studio is short of memory, load 6 at a time in parts of about 30 s, as theirs does.
- Read the library's own description of a clip, not only its title. In Studio, `SearchAudioAsync` finds music unless `AudioSubType` is SoundEffect.
- The loop picks between versions (measurements and checks); the owner listens once, to the finished Llanero, old against new. Handpicked sounds stay.
