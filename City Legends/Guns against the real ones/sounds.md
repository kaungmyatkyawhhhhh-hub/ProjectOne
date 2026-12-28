# Gun sounds against the real ones (28 Dec 2026)

Owner: "do not replace handpicked sounds. Also if a sound is from real life, then find the real life audio, then get it into the game because ai-produced-audio is inaccurate and bad quality."

**28 Dec, later: written into the scripts (`SoundBank`, `GunData`, `GunsClient`: far shots, reload in steps, shells, misses, empty click). Tests pass offline: guns, money, 59 cars unchanged. Not in Studio, not live, and nobody has listened.** The old rows are kept in `tools/guns/real28/old_bank_events.json`. I measured these sounds; I cannot hear them. They were chosen by the library's own words ("AK-47, single shots, close") and by numbers. No car sound and no handpicked sound was touched.

The rows: `Games/CityLegends/tools/guns/real28/sound_rows.lua` (how to put them in stands at its top; GunData and the code lines at its end).

## Every sound: now, and the real one found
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
- **Pile-up:** one player who empties a magazine and hits every time: Kite 8 sounds at once, Monsoon 6, Cicada 8, Padauk 12. A weak phone may play 12, so nothing is dropped. With two players firing, the last layers drop out first.
- **Files:** 155 recordings, 12.4 MB; a weak phone loads 92, 6.3 MB.
- **Tests:** the rows load in Lua; with the rows put into a copy of the game's code, `test_soundplay.py` passes and all 59 cars sound as before. The code lines at the end of the file have not been run in a Play.

## Still not real, or only close
| Sound | Why |
|---|---|
| Stun gun | The library's "Stun Gun" files are science fiction, so not used. Air stapler, electric zaps and a Tesla coil stand in: real recordings of other things. The coil pulses about 8 times a second; I expect a real stun gun to be faster (not measured) |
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
4. Cicada, Mini Uzi (the same): [9114725672](https://create.roblox.com/store/asset/9114725672), [9114725775](https://create.roblox.com/store/asset/9114725775)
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

Two worries to listen for: the five AK takes differ in bass (10 to 85 % of the sound is under 250 Hz), so one may sound like another gun. And does the Cicada, held down, sound like one gun or like a row of single shots?

## How they were found, without Studio
Scripts: `Games/CityLegends/tools/guns/real28/search/`. `find.py "Pistol Clip (SFX)"` asks Roblox's open store search and keeps Pro Sound Effects only; `meas.py <id>` measures; `recipe.py`, `run.py`, `write.py` make the rows. Its numbers match `tools/sound/measured.json` (checked on 5 files). Short library-like names find most: "Handcuff (SFX)" gave 28 clips, "Handcuffs (SFX)" none.
