# Gun sounds against the real ones (28 Dec 2026)

Owner: "do not replace handpicked sounds. Also if a sound is from real life, then find the real life audio, then get it into the game because ai-produced-audio is inaccurate and bad quality."

**28 Dec, later: written into the scripts (`SoundBank`, `GunData`, `GunsClient`: far shots, reload in steps, shells, misses, empty click). Tests pass offline: guns, money, 59 cars unchanged. Not in Studio, not live, and nobody has listened.** The old rows are kept in `tools/guns/real28/old_bank_events.json`. I measured these sounds; I cannot hear them. They were chosen by the library's own words ("AK-47, single shots, close") and by numbers. No car sound and no handpicked sound was touched.

The rows: `Games/CityLegends/tools/guns/real28/sound_rows.lua` (how to put them in stands at its top; GunData and the code lines at its end).

## The seven layers of every gun (28 Dec, evening)

Owner: "Stack 7 layers: Shot(3): a sharp snap, a body that fits the theme, a sub thump. Hit(4): A big impact, a texture, and a spray and one signature sound". All by ID from Pro Sound Effects, nothing uploaded. **Measured, not heard: nobody has listened yet.** "ms" = the longest take as played.

| Gun | Layer | Recording | IDs | ms | Before |
|---|---|---|---|---|---|
| Kite, shot | **snap** | 9 mm Beretta, live rounds, outside | 9114695742, 9114695711, 9114695708, 9114695874 | 64 | MISSING |
| Kite, shot | **body** | 9 mm, close | 9113028513, 9113029017, 9113028846, 9113028770, 9113028436 | 276 | there |
| Kite, shot | **thump** | 9 mm Beretta, close, most of it under 250 Hz | 9114689054, 9114689605, 9114689310 | 147 | MISSING |
| Kite, shot | **street** | 9 mm Beretta heard from far, only its echo | 9114692962, 9114692719, 9114692761 | 368 | there |
| Kite, hit | **impact** | a dull hit on sheet metal | 9116649209, 9116649016, 9126268045 | 129 | MISSING |
| Kite, hit | **signature** | the ping of a pistol bullet on metal | 9118168612, 9118168610, 9118168962 | 276 | there |
| Kite, hit | **texture** | a stone on steel bars, hard and rough | 9118602165, 9118600998, 9118600420 | 110 | MISSING |
| Kite, hit | **spray** | bits fall | 9116557113, 9116559060, 9116557959 | 322 | there |
| Monsoon, shot | **snap** | 12 gauge, the first crack | 9112912106, 9112910526, 9112910429 | 74 | MISSING |
| Monsoon, shot | **body** | 12 gauge, straight at the microphone | 9112912379, 9112912936, 9112912844 | 460 | there |
| Monsoon, shot | **thump** | a deep boom | 9113551983, 9113551773, 9113551901 | 368 | MISSING |
| Monsoon, shot | **street** | the same gun thrown back by walls, its echo | 9112912621, 9112912848, 9112912731 | 690 | there |
| Monsoon, hit | **impact** | heavy metal | 9116673944, 9116673771, 9116673678 | 368 | there |
| Monsoon, hit | **signature** | many small shot at once, steel nails rain on metal | 9117055791, 9117055998, 9117056001 | 368 | MISSING |
| Monsoon, hit | **texture** | it rings, a board on a car fender | 9126267953, 9126268060, 9126267738, 9126267730 | 322 | there |
| Monsoon, hit | **spray** | bits fall | 9116557113, 9116559060, 9116557959 | 413 | there |
| Cicada, shot | **snap** | 9 mm, live round | 9113029078, 9113029162, 9113029310, 9113029337 | 46 | there |
| Cicada, shot | **body** | M-11, 9 mm machine pistol, last round of a burst | 9116341181, 9116341076, 9116341103 | 92 | there |
| Cicada, shot | **thump** | Mini Uzi, single shot, nearly all of it under 250 Hz | 9114726253, 9114725984, 9114726284, 9114726052 | 69 | MISSING |
| Cicada, hit | **impact** | a dull hit on sheet metal | 9116649209, 9116649016, 9116751108 | 83 | MISSING |
| Cicada, hit | **signature** | a small dry ricochet, ten a second | 9118169272, 9118169263, 9118169504, 9118169505 | 92 | there |
| Cicada, hit | **texture** | a rattle on a table top | 9116787608, 9116787345, 9116792540 | 73 | MISSING |
| Cicada, hit | **spray** | bits fall | 9116557113, 9116559060, 9116557959 | 92 | MISSING |
| Padauk, shot | **snap** | short-barrel rifle, the crack | 9113177553, 9113177537, 9113177561 | 64 | MISSING |
| Padauk, shot | **body** | AK-47, close | 9116337462, 9116337319, 9116337104, 9116337196, 9116343569 | 276 | there |
| Padauk, shot | **thump** | another AK-47, nearly all of it under 250 Hz | 9114727430, 9114727268, 9114727096, 9114726684 | 156 | MISSING |
| Padauk, shot | **street** | short-barrel rifle, only its echo | 9113177553, 9113177537, 9113177561 | 414 | there |
| Padauk, hit | **impact** | an iron plate | 9116750726, 9116751108, 9126267743 | 184 | MISSING |
| Padauk, hit | **signature** | the zing of a rifle bullet | 9113633916, 9113633912, 9113634070, 9113634065 | 368 | there |
| Padauk, hit | **texture** | it rings, a board on a car fender | 9126267953, 9126268060, 9126267738, 9126267730 | 166 | MISSING |
| Padauk, hit | **spray** | bits fall | 9116557113, 9116559060, 9116557959 | 276 | there |
| Stun gun, shot | **snap** | a pop, air stapler | 9113075128, 9113075143, 9113075139 | 129 | there |
| Stun gun, shot | **body** | the current, electric zaps | 9114277338, 9114277402, 9114277623 | 322 | there |
| Stun gun, shot | **thump** | the push of the gas, a small deep boom | 9113551983, 9113551773, 9113551901 | 129 | MISSING |
| Stun gun, hit | **impact** | two darts stick, a staple gun into wood | 9119579178, 9119577909, 9119578188, 9119578642 | 129 | MISSING |
| Stun gun, hit | **signature** | an arc that ticks 20 times a second | 9114237487, 9114237705, 9114237693 | 460 | MISSING |
| Stun gun, hit | **texture** | electric zaps | 9114277235, 9114277239, 9114277528 | 368 | there |
| Stun gun, hit | **spray** | sparks, static | 9114247527, 9114246999, 9114246407 | 258 | MISSING |

"Street" is an eighth layer, the echo between houses, that Kite, Monsoon and Padauk already had. It is the first to go when a weak phone is full.

- **Signature = what tells the gun when it hits metal:** Kite one ping, Monsoon a rain of small steel (nails stand in for shot), Cicada a small dry tick ten times a second, Padauk a long zing, stun gun an arc that ticks 20 times a second (measured in the recording: a tick every 50 ms). No hit has a wet or body sound.
- **Cicada:** it fires every 0.1 s. No layer lasts longer than 0.1 s, at the lowest pitch too. Before, 0.13 s.
- **Loudness:** each new sound is as loud as the one before it over 250 Hz (what a phone plays, loudest 0.1 s). The thump comes on top, for headphones and big speakers. 
- **In the game the Cicada and Padauk hits get louder:** the code still played them at half volume, from the days of the code-made sounds, and not from the place that was hit. Now like the other guns.
- **Weak phone (12 sounds at once):** the whole magazine, every shot a hit: Kite 10, Monsoon 8, Cicada 9, Padauk 12, stun gun 7. Only the Padauk leaves layers out. Snap, body, thump, impact and signature were never left out. With two players firing, more goes.
- **Files, all gun, stun gun and handcuff sounds:** 204 recordings, 16.3 MB; a weak phone loads 122, 8.5 MB.
- **Not used on purpose:** the library's "Stun Gun Ricochets" (science fiction) and "Pistol .38 Ricochet" (it may have the shot itself in it).

### Another pitch every time (0.92 to 1.08)
Owner: "randomize the pitch of every hit, footstep, and pickup between 0.92 and 1.08". The sound bank did it already. These did not, and do now:
- the shield hit and the broken shield; the stand-ins that play while the real files still load (Cicada, Padauk and stun gun hits, full bag); the big title hit
- the chime of cash, a casino chip and a gift; other players' footsteps; every landing after a jump
- the voice of a person hit by a car (it also takes turns now), the kick in the flat
- steps, thuds and punches that come from a list: never the same recording twice running

Left alone: engines and all car sounds, music, buttons, horns, doors. The ATM notes (`RobNote`) and the chime that climbs with a combo change only a fifth: their pitch tells the player something.

**Test:** `python tools/sound/test_layers.py` (15 s). It fails when a gun misses a layer or a hit, step or pickup keeps its pitch; it plants 15 faults in copies and must catch all of them. A new sound name in the code fails until somebody says what it is.
**Blind judge:** `build/guns28/blind_sound/pairs.json` (10 pairs, only numbers and library words; not in git), answers in `key.json`. Weak point: the library words can give the old ones away (kite cloth, thunder, "no library text").

### Last round: quicker starts
**blind judge 28 Dec: new won 10 of 10, by measurements, not heard**. Then its worst faults: slow starts, too much sub bass. The silent start of the recordings is skipped, the thumps are quieter, three slow takes went out. The judge has not seen this round.

| Sound | Loudest at, before | after | Under 80 Hz, before | after |
|---|---|---|---|---|
| Kite shot | 3.5 ms | 6.4 ms | 35.2 % | 33.9 % |
| Kite hit | 11.5 ms | 3.4 ms | 0.9 % | 0.6 % |
| Monsoon shot | 19.0 ms | 12.8 ms | 35.4 % | 15.3 % |
| Monsoon hit | 30.2 ms | 9.5 ms | 1.2 % | 1.3 % |
| Cicada shot | 14.7 ms | 3.5 ms | 27.4 % | 16.9 % |
| Cicada hit | 16.3 ms | 5.6 ms | 3.0 % | 4.0 % |
| Padauk shot | 15.8 ms | 7.6 ms | 45.2 % | 33.8 % |
| Padauk hit | 23.5 ms | 13.6 ms | 3.4 % | 2.6 % |
| Stun gun shot | 19.3 ms | 7.1 ms | 31.1 % | 9.8 % |
| Stun gun hit | 15.8 ms | 3.3 ms | 1.7 % | 1.6 % |

## Every sound: now, and the real one found
The morning list. For the shots, the hits on metal, `StunShot` and `StunHit` the table above counts.

All new ids are Pro Sound Effects recordings on Roblox. "MADE IN CODE" is what `ConfigSounds.lua` plays today.

| Sound | Plays now | Found |
|---|---|---|
| **Kite**, shot | `GunLight`: whip crack, kite cloth and car door around 0.1 s of a .22 revolver (9113852799) | `GunLight`: 9 mm close 9113028513, 9113029017, 9113028846, 9113028770, 9113028436; street echo 9114692962, 9114692719, 9114692761 |
| far away | MISSING | `GunLightAway`: 9114692962, 9114692719, 9114692761 |
| hit on metal (its target) | `GunHitLight`: real ricochets, but with a violin string and torn paper | `GunHitLight`: 9118168612, 9118168610, 9118168962; bits 9116557113, 9116559060, 9116557959 |
| magazine out / in / slide | one click for all three (9117396156, 9117396530, 9117396164) | `GunReload` 9117396574, 9117396716, 9117396530 / `GunMagIn` 9117396156, 9117396164, 9117396464 / `GunSlide` 9116331540, 9116331362, 9117396464 |
| **Monsoon**, shot | `GunHeavy`: whip, thunder, a water burst. The 12 gauge (9112912106) began at 0.194 s, on its echo: its bang is at 0.010 s | `GunHeavy`: 12 gauge 9112912379, 9112912936, 9112912844; echo 9112912621, 9112912848, 9112912731 |
| far away | MISSING | `GunHeavyAway`: 9112912848, 9112912621, 9112912731 |
| hit on metal | `GunHitHeavy`: heavy metal, with a puddle and a hose | `GunHitHeavy`: metal 9116673944, 9116673771, 9116673678; ring 9118168943, 9118168949, 9118168612; bits |
| shells in | MISSING (the pump sound played instead: 9112913564, 9112913483) | `GunReloadHeavy`, four times: 9112912000, 9112911339, 9112910934, 9112911365 |
| pump | MADE IN CODE, shared with CuffsLock, a vault bolt, a cell door | `GunPump`: 9112913564, 9112913483, 9112913305, 9112913280, 9112913486 |
| **Cicada**, shot | MADE IN CODE, shared with the Kite's old one | `GunFast`: M-11 9116341181, 9116341076, 9116341103; Mini Uzi 9114725672, 9114725775, 9114725780, 9114725778, 9114725964 |
| far away / street after a burst | MISSING | `GunFastAway` 9114690126, 9114690124, 9114690482, 9114689630 / `GunFastTail` 9116341181, 9116341076, 9116341103 |
| hit on metal | MADE IN CODE, shared with StunLoad, a dial tick | `GunHitFast`: 9118169272, 9118169263, 9118169504, 9118169505 |
| magazine out / in / bolt | MADE IN CODE, shared with Kite, Padauk, GunDraw | `GunReloadFast` 9116344663, 9116344985, 9116344869 / `GunMagInFast` 9116344993, 9116344869, 9116345318 / `GunBoltFast` 9116344412, 9116344648, 9116345181 |
| **Padauk**, shot | MADE IN CODE, shared with the Monsoon's old one | `GunFar`: AK-47 9116337462, 9116337319, 9116337104, 9116337196, 9116343569; long tail 9113177553, 9113177537, 9113177561 |
| far away | MISSING | `GunFarAway`: 9116343230, 9114551929, 9114551786, 9114551713 |
| hit on metal | MADE IN CODE, shared with GunPump, CuffsLock | `GunHitFar`: 9113633916, 9113633912, 9113634070, 9113634065; bits |
| magazine out / in / bolt | MADE IN CODE, shared with Kite, Cicada, GunDraw | `GunReloadFar` 9116347612, 9116347793, 9116347641 / `GunMagInFar` 9116348211, 9116347811, 9116348209 / `GunBoltFar` 9116346810, 9116347218, 9116348209 |
| **All guns**: a miss hits metal / glass / wall | MISSING | `GunOnMetal` 9118168943, 9118168949, 9118168610, 9118168962 / `GunOnGlass` 9113631722, 9113631735, 9113631898, 9113631900; pieces 9114592102, 9114592509, 9114592237 / `GunOnWall` 9113632114, 9113632257, 9113632278, 9113632248, 9113632067; grit 9113632523, 9113632522, 9113632506 |
| empty click | MISSING | `GunEmpty`: 9117396968, 9117396777, 9116348217 |
| draw | MADE IN CODE, shared with three reloads | `GunDraw` 9114701864, 9114701872, 9114704545, 9114704546 / big guns `GunDrawLong` 9116362330, 9116362481, 9119115164 |
| shell on the ground | MISSING | `GunShell` 9113631437, 9113631069, 9113630936, 9113631587, 9113631209 / shotgun `GunShellHeavy` 9119117307, 9119116176 |
| **Stun gun**, shot | MADE IN CODE, shared with a popped glass piece | `StunShot`: air 9113075128, 9113075143, 9113075139; current 9114277338, 9114277402, 9114277623 |
| darts hold | MADE IN CODE, shared with cracking glass | `StunHit`: 9114277235, 9114277239, 9114277528 |
| crackle, 2 s | MADE IN CODE, shared with the glass cutter | `StunSparks`: 9119992547, 9119992534, 9119992841 |
| loads / ready / he is safe | MADE IN CODE, shared with dial tick, camera beep | `StunLoad` 9117048518, 9117048600, 9117048602 / `StunReady` 9116341721, 9116342634, 9116341553 / `StunSafe` 9116342509, 9117396777, 9117396968 |
| **Handcuffs**, out | MADE IN CODE, shared with CuffsClick, a snatched bank note | `CuffsDraw`: 9114764854, 9114764317, 9114764307 |
| ratchet | MADE IN CODE, shared with CuffsDraw, a snatched bank note | `CuffsClick`: 9114764696, 9114764571, 9114763707, 9114763714 |
| shut | MADE IN CODE, shared with GunPump, a cell door | `CuffsLock`: 9114764147, 9114763844, 9114764573; last teeth 9114764696, 9114764571, 9114763574 |
| missed | MADE IN CODE, shared with a bundle of cash, a grate | `CuffsSlip`: 9114764148, 9114763994, 9114763696 |

"bits" = 9116557113, 9116559060, 9116557959 (small metal debris), the same three for Kite, Monsoon and Padauk.

The echo tail in a street is a layer of its own under the shot of Kite, Monsoon and Padauk. The Cicada gets it once, after the last shot of a burst.

## What was wrong
- Kite and Monsoon already had real recordings, but toy ones on purpose (kite cloth, thunder, water). That was the casting of 26 Dec for made-up guns. It does not fit "real as in a phone video".
- Cicada, Padauk, stun gun and handcuffs play only code-made sounds, most of them robbery clicks.

## What was measured
- **Loudness:** Kite's shot is as loud as today over 250 Hz, what a phone plays (within 0.5 dB). Monsoon's is about 2 dB softer in its loudest 0.1 s. Takes of one layer are equally loud there.
- **Start:** the bang comes 3 to 30 ms after the start of every shot.
- **Pile-up and files:** see the seven layers above.
- **Tests:** the rows load in Lua; with the rows put into a copy of the game's code, `test_soundplay.py` passes and all 59 cars sound as before. The code lines at the end of the file have not been run in a Play.

## Still not real, or only close
| Sound | Why |
|---|---|
| Stun gun | The library's "Stun Gun" files are science fiction, so not used. Air stapler, electric zaps and a Tesla coil stand in: real recordings of other things. The coil pulses about 8 times a second; I expect a real stun gun to be faster (not measured). The hit now has an arc that ticks 20 times a second; the 2 s crackle (`StunSparks`) is still the coil |
| Empty click | No file says "dry fire". Single clicks of a pistol and an AK stand in |
| Kite's slide | A Luger being put together, and a pistol clip |
| Monsoon's shells going in | Short metal clicks of a 12 gauge that throws a shell out |
| Shotgun shell on the ground | Dropped on a wooden table, not on a road |
| Padauk's long tail | The echo of another short-barrel rifle |
| Far-away shots, Cicada | A 9 mm pistol from far away, not a machine pistol |
| A shot close by through a window, in a car or a tunnel | Nothing: always the open street |
| Gun shop (`GunLocker`, `GunRack`) | Still made in code, not part of this job |

## Please listen to these (about 5 minutes, on the phone)
The big ones first. Say the number and "yes", "no" or "too much like ...".
1. Kite, shot: [9113028513](https://create.roblox.com/store/asset/9113028513), [9113029017](https://create.roblox.com/store/asset/9113029017)
2. Monsoon, shot: [9112912379](https://create.roblox.com/store/asset/9112912379), [9112912936](https://create.roblox.com/store/asset/9112912936), [9112912844](https://create.roblox.com/store/asset/9112912844)
3. Cicada, M-11 (a burst; we use only its last round): [9116341181](https://create.roblox.com/store/asset/9116341181), [9116341076](https://create.roblox.com/store/asset/9116341076)
4. Cicada, Mini Uzi (we use only its low thump): [9114726253](https://create.roblox.com/store/asset/9114726253)
5. Padauk, shot: [9116337462](https://create.roblox.com/store/asset/9116337462), [9116337319](https://create.roblox.com/store/asset/9116337319), [9116337104](https://create.roblox.com/store/asset/9116337104), [9116337196](https://create.roblox.com/store/asset/9116337196), [9116343569](https://create.roblox.com/store/asset/9116343569)
6. Padauk, tail (we use only its echo): [9113177553](https://create.roblox.com/store/asset/9113177553)
7. Monsoon, pump: [9112913564](https://create.roblox.com/store/asset/9112913564), [9112913483](https://create.roblox.com/store/asset/9112913483)
8. Padauk, bolt: [9116346810](https://create.roblox.com/store/asset/9116346810), [9116347218](https://create.roblox.com/store/asset/9116347218)
9. Cicada, bolt: [9116344412](https://create.roblox.com/store/asset/9116344412), [9116344648](https://create.roblox.com/store/asset/9116344648)
10. Bullet on metal: [9118168943](https://create.roblox.com/store/asset/9118168943), [9118168949](https://create.roblox.com/store/asset/9118168949)
11. Bullet on glass: [9113631722](https://create.roblox.com/store/asset/9113631722), [9113631735](https://create.roblox.com/store/asset/9113631735)
12. Bullet in a wall: [9113632114](https://create.roblox.com/store/asset/9113632114), [9113632257](https://create.roblox.com/store/asset/9113632257)
13. Stun gun, pop: [9113075128](https://create.roblox.com/store/asset/9113075128)
14. Stun gun, current: [9114277338](https://create.roblox.com/store/asset/9114277338)
15. Stun gun, crackle: [9119992547](https://create.roblox.com/store/asset/9119992547), [9119992534](https://create.roblox.com/store/asset/9119992534)
16. Handcuffs, ratchet: [9114764696](https://create.roblox.com/store/asset/9114764696), [9114764571](https://create.roblox.com/store/asset/9114764571)
17. Empty click: [9117396968](https://create.roblox.com/store/asset/9117396968), [9117396777](https://create.roblox.com/store/asset/9117396777)
18. Brass case on concrete: [9113631437](https://create.roblox.com/store/asset/9113631437), [9113631069](https://create.roblox.com/store/asset/9113631069)
19. New, Cicada snap: [9113029078](https://create.roblox.com/store/asset/9113029078), body: number 3
20. New, Monsoon's thump: [9113551983](https://create.roblox.com/store/asset/9113551983); its rain of steel: [9117055998](https://create.roblox.com/store/asset/9117055998)
21. New, stun gun arc: [9114237487](https://create.roblox.com/store/asset/9114237487)
22. New, hits: sheet metal [9116649209](https://create.roblox.com/store/asset/9116649209), iron plate [9116750726](https://create.roblox.com/store/asset/9116750726), car fender [9126267953](https://create.roblox.com/store/asset/9126267953)

Two worries to listen for: the five AK takes differ in bass (10 to 85 % of the sound is under 250 Hz), so one may sound like another gun. And does the Cicada, held down, sound like one gun or like a row of single shots?

## How they were found, without Studio
Scripts: `Games/CityLegends/tools/guns/real28/search/`. `find.py "Pistol Clip (SFX)"` asks Roblox's open store search and keeps Pro Sound Effects only; `meas.py <id>` measures; `recipe.py`, `run.py`, `write.py` make the rows. Its numbers match `tools/sound/measured.json` (checked on 5 files). Short library-like names find most: "Handcuff (SFX)" gave 28 clips, "Handcuffs (SFX)" none.

## In the game (28 Dec)
All 354 recordings of the sound bank load. In a Play every Padauk shot plays its four layers with one common pitch, another one each shot (0.94 to 1.08 seen). Still to do: the owner listens for a minute.
