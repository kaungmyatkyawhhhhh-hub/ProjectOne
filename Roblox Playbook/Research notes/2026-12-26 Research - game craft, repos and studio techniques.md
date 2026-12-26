---
tags: [playbook, research, workflow]
created: 2026-12-26
---
> Used in the skill `Brain/Skills/reach-the-reference`. Sister note: [[2026-12-26 Research - make, judge, repair, learn]].

# Craft: repositories and studio techniques for one custom workflow (26 Dec 2026)

Stars and last push: GitHub, 26 Dec. "Tested" = I ran it on our own files today.

## 1. Main finds
1. **Keep the old version in the contest.** [BlenderAlchemy](https://github.com/ianhuang0630/BlenderAlchemyOfficial) makes several versions, compares two at a time with the goal, and lets the last best one compete too. Over four rounds its score rose with this (27.8 to 28.2) and fell without it (27.1 to 25.8) ([paper](https://arxiv.org/html/2404.17672v1)).
2. **An AI judge alone is weak.** The best one agreed with people 66% of the time; people agree with each other 79%; guessing is 50% ([BlenderGym, 2025](https://arxiv.org/html/2504.01786v1)). So: numbers first, then the judge.
3. **Ask the judge twice, pictures swapped.** Change of mind = a tie. With only the order changed, three AI judges stayed consistent in 24 to 65% of near-equal text pairs ([paper](https://arxiv.org/abs/2306.05685), table 2).
4. **The usual "how similar" score (SSIM) fails for photo against game.** Tested on the Myanmar Plaza drone view: the clearly better picture got 0.15, the foggy one 0.16. Simple numbers saw it: contrast 21 to 48 (photo 65), shadow blue -32 to -9 (photo 0).

## 2. Repositories
Worth using: these five. I read a source file of each.

| Repository | The one thing to take | Proof | Not to take | Install? |
|---|---|---|---|---|
| [BlenderAlchemy](https://github.com/ianhuang0630/BlenderAlchemyOfficial): 99 stars, Dec 2024, no licence | The contest (`refinement_process.py`) | Above | The code: no licence, idea only | No |
| [FastChat](https://github.com/lm-sys/FastChat): 39,549, May 2026, Apache-2.0 | Two swapped rounds; disagreement is no win (`common.py`) | Above | The platform | No |
| [scikit-image](https://github.com/scikit-image/scikit-image): 6,668, Dec 2026, BSD-type | `rgb2lab`; `match_histograms` paints our picture in the photo's colours, as a target | First: tested. Second: not tested | SSIM against photos | On this PC already |
| [Matchering](https://github.com/sergree/matchering): 2,793, Dec 2026, GPL-3 | Reference spectrum divided by ours = which tones are missing (`match_frequencies.py`) | Well tested code; no listening test found | Automatic mastering: made for songs | No: scipy does the sum |
| [Nevermore](https://github.com/Quenty/NevermoreEngine): 655, Dec 2026, MIT | `CameraStack`: one owner of the camera; an effect goes on the pile and comes off again | Own test files | The framework: each file pulls in many others | No: write a small one |

**Why Nevermore:** 13 of our client scripts switch the camera type themselves and I found no shared owner. That is how a camera gets stuck. Its `LayeredLoopedSoundPlayer` (loops in time, fading per layer) is the pattern for calm, police and chase music.

**Looked at, not needed now**
- [RbxUtil](https://github.com/Sleitnick/RbxUtil) shake (489): our driving camera already uses the same noise.
- [WindShake](https://github.com/boatbomber/WindShake) (90): "77,750 leaves at 400 FPS" is the author's own PC, not a cheap phone.
- [selene](https://github.com/Kampfkarren/selene) (872), [StyLua](https://github.com/JohnnyMorganz/StyLua) (2,397): programs to install. selene covers more than our `undeclared.py`; first choice if you ever allow one.
- [jest-roblox](https://github.com/Roblox/jest-roblox) (60), Roblox's own: works without a program, but our Lune tests and one-button check do the job.
- [Rojo](https://github.com/rojo-rbx/rojo) (2,019), [Asphalt](https://github.com/jackTabsCode/asphalt) (177): our sync and upload tools do this.
- EgoMoose, evaera's [Cmdr](https://github.com/evaera/Cmdr) (569): no gap here.
- Cutscene, material and frame-time tools for Roblox: nothing found that is proven and better than ours.
- [FLIP](https://github.com/NVlabs/flip) (685): only for two pictures from the same camera. [DreamSim](https://github.com/ssundaram21/dreamsim) (640): big install.

## 3. How professionals work

| Technique | Take | Source | Not to take |
|---|---|---|---|
| Real street first | Street View, plain blocks with right width, floors and pavement, then kit pieces, road marks, shops | [The Division, the artist](https://80.lv/articles/division-pt-1) | Team size |
| Plain blocks | Walk them at real speed; most first ones change after a test | [Level Design Book](https://book.leveldesignbook.com/process/blockout) | Its sizes: ours are 1:1 |
| One finished corner | Small piece at final quality with fixed light and dark ranges. Their regret: into the engine too late | [KILL KNIGHT, the studio](https://unity.com/blog/how-playside-studios-built-kill-knight-visual-identity) | A whole slice of the game |
| Order of light | Lock brightness; sky, sun, bounce, lamps, fog; colour filter last | [Unity](https://learn.unity.com/tutorial/creating-believable-visuals?uv=2019.4&projectId=5c514a74edbc2a00206947de), [senior lighting artist](https://80.lv/articles/how-to-set-up-lighting-for-games-in-unreal-engine-part-1) | Engine settings |
| Material photos | Overcast, colour chart, one kit per area | [DICE](https://www.slideshare.net/slideshow/photogrammetry-and-star-wars-battlefront/60185500) | Scanning: heavy for phones |
| Good notes | Say what is wrong, missing, unclear; specific; early; not an order. The group has no power over the maker | [Catmull](https://review.firstround.com/spark-creativity-with-these-tips-from-pixars-president/); the list of a good note only through others quoting his book | Big meetings |
| Sound makes room | The most important sound leads, the rest steps back; speed = wind, road, pass-bys, not only engine | [Need for Speed](https://80.lv/articles/a-deep-dive-into-need-for-speed-unbound-s-sound-design), [Overwatch](https://pcgamer.com/how-overwatch-uses-sound-to-pinpoint-threats-you-cant-see) | Their engines |
| Small speaker | Listen on the phone three times: rough mix, after bass changes, end | [Sound on Sound](https://www.soundonsound.com/techniques/mixing-mobile) | Mixing only there |
| Loudness | -18 LUFS (±2), peak under -1 for handhelds | [Sony, 2013](https://gameaudiopodcast.com/ASWG-R001.pdf). `listen.py` uses these marks with "no source": here it is | |
| Trailer | Ugly, far too long cut with any clips and temporary music; then cut down | [Derek Lieu](https://derek-lieu-yrd2.squarespace.com/blog/2022/10/24/basic-game-trailer-editing-workflow) | Polishing shots early |

These are shipped games or working professionals, not measured proof. Not found: a first-hand talk on the "beautiful corner", a lighting breakdown from Naughty Dog or Rockstar.

## 4. The 8 techniques, in order
1. **Reference set and saved camera.** At least 5 real photos, same kind of place and hour; one is the target. Save the matching Studio camera; every later picture uses it. *New.*
2. **Rough version.** Grey blocks, ugly cut, stand-in sounds. Judge only size, place, timing. *New as a gate.*
3. **One corner finished to the end,** sound included. *Have it.*
4. **Light before material.** *Partly have it.*
5. **Three versions plus the old one,** in one Studio turn, only for quick changes (light, colour, size, volume). *New.*
6. **Numbers, then a blind judge, both orders.** He sees the target, A and B, never which is new. *New.*
7. **Three notes at most:** what is wrong, where, what the reference has, how we see it is fixed. "Side street: lamp light too orange, 21; photos 5 to 15." Two rounds, as now. *New form.*
8. **Check where it is used:** moving, phone size, phone speaker, full mix. *Mostly have it.*

One compare script and one habit, not more checklists ("Work faster" threw those out).

## 5. Picture judge
Pass = inside the middle 80% of the reference set, not a number we invent.

| Question | Script |
|---|---|
| 1. Same brightness, contrast? | `L = rgb2lab(img)[...,0]`: median; `percentile(L,95) - percentile(L,5)` |
| 2. Same colour of light, shadow? | Mean b* of brightest and darkest quarter (minus blue, plus yellow) |
| 3. Same colour strength? | Mean `hypot(a, b)` |
| 4. Same sky, distance? | Partly: median L, top fifth |
| 5. As much detail? | Same framing only: share of 12-pixel tiles with `std(L) < 1` |
| 6. Right shapes, sizes? | Judge: count floors, lanes, windows |
| 7. What says "game" first? What is missing? | Judge |

**Tested:** the four start-point night views of 26 Dec against 44 real Yangon night pictures, six numbers each. Before: 8 of 24 outside. After: 4 of 24, three in the side street (too orange, too colourful, too little contrast).
**Limits:** hide the HUD; phones change brightness themselves; day needs day photos.

## 6. Sound judge

| Question | Script |
|---|---|
| 1. Eyes closed: what is it? | Judge |
| 2. Same balance of tones? | `scipy.signal.welch`, third-octave bands 250 Hz to 16 kHz in dB, minus their mean; average difference. Tested: our footsteps differ 1.8 to 2.8 from each other, other sounds 6.6 to 22 |
| 3. Same start? (hits) | Milliseconds from 10% to peak of `abs(hilbert(x))` |
| 4. Same tail? | Time to fall 20 dB (not tested) |
| 5. Heard over the game on a phone? | Have it: `listen.py` |
| 6. Right loudness? | Have it |
| 7. Still fine after ten plays? | Judge |

## 7. First test
**Project:** start point at night. **Reference:** clip IMG_0799 (`refs_2026-11-27`), the real drive past Sedona. 
