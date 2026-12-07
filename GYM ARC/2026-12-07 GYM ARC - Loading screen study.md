---
date: 2026-12-07
tags: [gymarc, research, loading, ui]
---
# GYM ARC - Loading screen study (7 Dec 2026)

Owner, 7 Dec: "we need to fix loading screen and every detail of it. its the first thing players see right before playing the game". The ads (300 USD) start soon, so this is the first impression for every paid click.

Method: [[Brain/Methods/Owner eye]] + [[Brain/Methods/Reference study]]. Sources: the 15-game play study ([[Research/Popular games study 2026-11-29/00 Popular games study - notes]], played in the player on 29 Nov), new YouTube frames for Anime Vanguards and TDS (`Research/loading_study_2026-12-07/`), and our own earlier notes (below).

## 1. What we already decided (don't undo)
| Date | Decision | Source |
|---|---|---|
| 28 Oct | Light for phones: **no particles, no blur, just tweens** | owner, [[Features/GYM ARC - Loading Screen and Menu]] |
| 29 Oct | SKIP early, a hard cap, a bar that never slows near the end, the hook shown: tagline "Lift to grow taller!", the bar is a **height ruler 4'0" -> 7'0"** | `Progress/2026-10-29 ... First minutes fixes` |
| 29 Nov | Logo: no red glow ("makes it look worse"); sharp art in 960 px tiles; preload image INSTANCES (bare id strings fail) | `Progress/2026-11-29 ...` |
| 29 Nov | Reviewed to 10/10 (ChatGPT + Gemini): ruler ticks inside the bar, 4'0" gold at 100%, tips 4-7 words | [[Progress/2026-11-29 GYM ARC Loading and menu review to 10]] |
| 30 Nov | **ONE screen**: no slideshow, no separate menu; the picture fades onto the live map; at 100% the bar becomes one red **PLAY**; new players (AutoPlay) get no button | [[Progress/2026-11-30 GYM ARC One-screen loading (no slideshow, no menu)]] |
| 4 Dec | PLAY = the kit's red hero plate with the soft blurred glow image (never strokes) | Decisions 4 Dec |
| 6-7 Dec | HUD icons + Dex portrait + Starter trainer art ride the FIRST preload request | Decisions 6-7 Dec |
| 7 Dec | Size from the gui's AbsoluteSize, never Camera.ViewportSize; per-side notch | Decisions phone-pass |
| 7 Dec | Every bar = Kit.Bar look; "LoadingScreen's cream in-hue gauge was approved and stays" | Decisions progress-bars |

Note on the last two rows: the gauge stays **gold and in its own hue**, but the cream highlight was a 25%-see-through frame laid over the fill: the very "white slab" the owner rejected on 7 Dec. So the gauge keeps its gold, drawn the Kit.Bar way (Kit.Metal two-tone, no overlay).

## 2. Top games (loading -> first control)
| Game | Time | Sees / hears | Art | Logo | Progress | Tips | PLAY moment + transition | Music hit |
|---|---|---|---|---|---|---|---|---|
| Gym League | ~12 s | black, rim-lit 3D silhouette of YOUR avatar | own avatar | none | plain grey bar + % + "Joining game..." | 1 line bottom left | no button: bar ends, you stand in the gym; Daily Rewards pops | none noted |
| Grow a Garden | 5 s + click | the LIVE world, blurred, camera drifting | live world | big, centre | chunky green bar on dark track + real count "1480/2000" | 1 line in brackets, key word coloured, ~7 s each | "[Click Anywhere to Play]" -> logo + bar fade 0.5 s, camera flies to your garden | - |
| Pet Sim 99 | 13 s | pure white, studio logo, 5 dots fill orange | none | studio logo | 5 dots | none | Skip pill after 7 s; no button, you are in the world; Login Bonus then What's New | - |
| Blox Fruits | 27 s | flat sky-blue + faint fruit line-art | pattern | small, bottom right | none: one status line ("Loading The Third Sea.") | none | the choice IS the play button: "Pick A Side" cards over a flyover | - |
| Dress To Impress | 7 s | none of its own; lobby of a live round | live world | - | "Loading... shouldn't take too long!" | - | none: you are already in | round music |
| Anime Vanguards | see §2b | | | | | | | |
| TDS | see §2b | | | | | | | |
| Gym Monster (genre) | 26 s | one branded static screen: logo left, 3 tilted character cards right | key art cards | big left | thin bar + % + "READY! 100%" beat | - | SKIP >> after 12 s; then a story cutscene | - |
| Rivals | 8 s | dark blurred lobby, 3D logo blocks tumble and snap together | live lobby | animated 3D drop | step number 0-6 | mascot joke tip | "Welcome back, <name>!" free crate | - |
| Silver's Gym (genre) | 3 s | black, chrome logo, thin line fills, LOADING -> READY! | none | chrome | thin line | - | walk-in, then ONE word "Play" with a light sweep | - |

### 2b. Anime Vanguards, TDS, Gym League now (YouTube frames, 7 Dec)
Frames: `Research/loading_study_2026-12-07/` (av_loading, av_play, av_firstjoin_pick, tds_loading, tds_iris_exit, tds_lobby, gl_loading). Every video was edited, so the times are the time on screen in the edit; the creators talk over the joins, so sound could not be judged.
| Game | Time | Art | Logo | Progress | Tips | PLAY + transition | First screen |
|---|---|---|---|---|---|---|---|
| Anime Vanguards | ~4.5 s (edit) | one full-screen anime painting, purple storm | lower left, ~40% wide, crest + glowing wordmark, ONE colour family | ~7 small dots, no bar, no % | none | no button (a pink neon PLAY sign in the lobby); blur cut | 7 DAY LOGIN REWARDS + a global-event countdown; new players pick a starter unit |
| TDS | 2-4.5 s (edit), ~9-10 s uncut | flat orange + faint tower/enemy watermark | centred, ~35% wide, soft white glow | 3 animated dots | none | **iris wipe**: the card shrinks to a circle round the logo and the 3D world shows round it (the best exit seen) | Update Log, then Login Rewards |
| Gym League (Aug 2026) | ~6.5 s to control | dark brick wall + black muscular silhouette | none | thin outlined bar, "Game is loading..." then % | small grey "Tips:" | hard cut into the gym, full HUD | (Daily Rewards, 29 Nov study) |

Takeaways: one brand colour + big key art + the logo carry the screen; the progress element is simple; **the exit is the big moment** (TDS iris). Ours exits over the live map, so the "big moment" for us is PLAY landing + the camera swoop to your character.

## 3. What the best ones share
1. **Short.** The winners put you in control in 5-13 s. Long ones (Blox Fruits 27 s, Gym Monster 26 s) get away with it only because the game is huge or a story follows.
2. **One screen, one idea.** Either the live world under the UI (Grow a Garden, Rivals, DTI) or one strong branded picture (Gym Monster). Never a slideshow.
3. **The logo lands, then holds still.** Rivals' 3D drop, Silver's chrome. Nobody breathes / pulses the logo the whole time.
4. **Progress you can read:** a chunky bar on a DARK track with a real number (Grow a Garden), or a "READY!" beat at the end (Gym Monster, Silver's).
5. **The PLAY moment is one clear beat** (GaG "Click Anywhere", Silver's one word) and the transition is fast: 0.5 s fade + a camera move to YOUR character.
6. **Tips are one line**, key word coloured, a few seconds each.

## 4. Ours, judged against that (before the 7 Dec pass)
See the audit list in [[Decisions]] (7 Dec loading pass) and the before/after grid in `Research/loading_study_2026-12-07/`.

## 5. The idea for ours (own idea, kit style)
**"The measuring wall":** the screen is about one thing, getting TALLER. The gold gauge is a height ruler (4'0" -> 7'0") and every foot you pass lands like a plate going on a bar: a clank, a shine sweep over the gold, the height plate pops. The logo SLAMS in once and holds still. At 7'0" the ruler gives way to PLAY, which slams down on a deep clank, centred on the real screen. Hard and heavy: steel-dark track, gold metal fill, solid black outlines, small-corner plates, no round bubbles, no breathing logo, no sparkle-bell ding.
