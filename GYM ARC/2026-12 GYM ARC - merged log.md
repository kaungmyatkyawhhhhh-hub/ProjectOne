---
tags: [log, merged]
created: 2026-12-23
---
# 2026-12 GYM ARC - merged log

Short notes from 2026-12 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-12-06 GYM ARC - Player experience audit (owner's 16 questions)

### Player experience audit (6 Dec 2026)

Owner asked: what needs rework / changes / removing / adding / polish / improving; what makes players leave, get confused, get overstimulated, keep playing, come back, keep lifting, get bored or not; what players like and want.

**Data gap:** the only real analytics are the 4 Dec snapshot of the old build (V2376, 28 days to about 2 Dec). There are no numbers yet on the Christmas build (live since 5 Dec). The first read is on 8 Dec (scheduled task `gym-arc-8dec-numbers`).

**Baseline (4 Dec):**
- D1 7.06%, D7 1.36%, D30 0.24%
- session 7.4 min; 5-min stay 39.1%
- 15.7% leave in under 60 s, 21.0% at 61-180 s
- payer 0.29%; like ratio 68%; CCU about 11

#### Rework / improve
- **GS2 → GS4 wall:** 59.5% of GS2 players never reach GS3, and 61.1% of GS3 players never reach GS4. Only 32% finish the GS3 bar. [DATA] The fixes (beach reps 70→40, gifts every 2 min) aren't measured yet.
- **First spurt bar:** loses about 30% after the 25% mark. The first spurt comes about 28 h after first join on average. [DATA]
- **Offers:** StarterPackLimited and the AutoRep card get 0.2% taps. Cards at the right moment get 6-15% (SuppPR 14.8%). [DATA]
- **Coins:** spending removes only 46% of the coins earned. [DATA]
- **Alters 2-15:** each one is just a skin + 15% EXP. [GUESS]

#### Remove
- **Repeated tutorials / Dex lines:** the only written player comment is "You always give me tutorials". [DATA n=1]
- **Early "come back tomorrow" line at about 3 min:** reads as a cue to quit. [GUESS]
- **The two 0.2% offer cards.** [DATA]

#### Add
- **A visible come-back present:** a HUD chip with a countdown, 3 rolls + 3,000 coins + x2 EXP. About +1.0 D1 in the sim. [SIM]
- **`notify_key` secret (owner):** about +0.25 D1. [SIM]
- **Play together / player-vs-player:** the main debate-kid vetoes. [SIM]

#### Polish
- **Real-phone check:** 86% of players are on phone or tablet. Check the joystick after STOP, plate FPS, touch scrolling and the GO TO DANTE camera. [TEST]
- **Join roll card:** the picture shows about 8 s late on a cold join. [TEST]

#### Leave / bored
- **First 3 minutes:** 37% leave. Onboarding steps 09 and 12 lose 13.2% and 12.6%. [DATA]
- **Reps feel repetitive:** owner, 4 Dec. [TEST]
- **Ad players:** D7 0.23% vs 1.97% from Home. [DATA]

#### Confused
- **Locked menu tiles tapped every day:** Trainers 232, Crew 121, Emotes 82. [DATA]
- **Old weight card / MAX OUT:** unclear (rebuilt as RECORD LIFT). [TEST]

#### Overstimulated
- **v1914 sim:** 370 s of overload per 10 min. [SIM]
- **Still seen on 6 Dec:** 6 toasts in 19 s after the first GROW; 3 prompts at about 6.5 min (fixed in code only).
- **A high-level join (6 Dec test):** trainer reveal → roll card → BODY ALTER popup → Dex box, back to back before you can sit on a machine. [TEST]

#### Keep playing / keep lifting
- **Trainer rolls:** 10,626 a day. Playtime gifts: 4,786 a day. [DATA]
- **Record lifts:** SuppPR has the best offer tap rate. [DATA]
- **Past the wall:** 57-69% of GS5-6 players convert. [DATA]

#### Come back next day
- **D7/D1 = 0.19** (median 0.16): returners stay; day 1 is the problem. [DATA]
- **The old come-back gift:** claimed by 17%, worth about 2 min of play. [DATA]
- **The favourite prompt:** only at GS2, which 69% never reach. [DATA]

#### Like / want
- **Top sellers:** VIP, Auto Rep and 2x EXP. Players pay for less tapping and faster progress. [DATA]
- **Votes:** 62.7% up (rivals 86-92%). [DATA]

#### Top 5 actions
1. Read the 8 Dec data and re-rank everything by it.
2. Fix the first 3 minutes: fast first GROW, one thing on screen at a time, on a real phone.
3. Build the visible come-back present and set `notify_key` (about +1.25 D1 in the sim).
4. GS2→GS4 wall, if GS3 completion is still under 40%.
5. Cut repeated Dex lines and tours in the first 10 minutes.

## 2026-12-07 GYM ARC - Flat pills audit

### Flat pills audit (7 Dec 2026)

**Owner (7 Dec), on the "SATURDAY DROP · SAT 12 DEC" pill:**
- "these look very bad"
- "same with the other ones that look like that"

**The look:** a flat dark brown fill, a thin gold hairline outline, small thin gold text, no icon, no depth.

**Root cause:** SATURDAY DROP is not hand-built. It is `Kit.Tag`, and `Kit.Tag` paints:
- the fill as `Kit.Tint(color, 0.7)`, so gold turns dark brown;
- the word in the colour itself, in a thin Title font, at 0.66 x the tag height.

`Kit.Badge` (7 Dec) added a lip and an edge, but on a dark tint they barely show. So **the kit piece itself is the bad look**: fixing `Kit.Tag` once fixes every caller.

Scope is everything outside the Christmas scripts. AdventClient and the Christmas UI belong to the great-christmas-event session. The Kit fix still reaches its SATURDAY DROP tag, because that tag is a `Kit.Tag`.

#### Found (code scan, read-only, Edit)

##### A. Through the lever: `Kit.Tag` (about 25 calls)
- StoreClient 3
- ProfileClient 4
- StarterPackClient 2
- MaxOutClient 2
- PlateRack 2
- Kit 2
- 1 each: CrewClient, MirrorClient, ProgressClient, StoryClient, RoadClient, RunCardsClient, StarTrackClient, MachineHud, DumbbellPicker, Tooltip
- AdventClient 1 (SATURDAY DROP)

##### B. Hand-built in the same style
Each of these is a dark fill, a 1 px gold or white hairline, and coloured small text.

| Script | Piece | What it is |
|---|---|---|
| TitlesClient | `Equipped` | EQUIPPED tag on a title tile: #151518, 1 px gold, gold 8 px text |
| AltersPanel | `Worn` | worn tag on an alter tile: same recipe |
| AltersPanel | `Price` | price tag on an alter tile: same recipe |
| AltersPanel | `Lock` chip | 13 px lock chip, #151518 |
| TrainerClient | `PityPill` | pity counter pill on the roll screen: #131316, 1 px flat edge |
| TrainerClient | `Dupe` | dupe pill on a roll result: #0C0C0E, gold 1 px at 0.3 |
| StarterPackClient | `TimerPill` | sticky-offer timer: dark, 1 px gold |
| StarterPackClient | `OneTime` | ONE-TIME tag: white fill, 1.2 px gold |
| HallChoiceClient | `Chip` | `Kit.Tint(GOLD, 0.78)` fill, gold 1 px at 0.55 |
| TrainersPanel | `From` / `To` chips | INK fill, white 1 px at 0.55 |
| TrainerTile | `LvChip` | black fill, white 1 px edge |
| Theme | `Theme.RankTag` | S/A/B grade tag: panel fill + coloured 1.2 px border + coloured letter |

##### C. HUD
- The **top-left TopbarPlus pills** (coins, `352M EXP · 6'3.2"`): a dark glass fill, thin outline and gold text, and the EXP pill has no icon. These come from TopbarPlus in TopBarClient, not the kit.
- These are **not pills, left alone:** tooltips and popovers (TrainerClient Tooltip and AutoDelete: these are windows), Store card inner rings, Leaderboard rows, the GrowthBar track, the TrainerTile pips, the LoadingScreen skip ring.

#### Plan
1. Remake **`Kit.Tag`** as a finished colour plate:
   - a full-colour fill with a lit top and a darker lip (the `Kit.RarityTag` recipe);
   - a near-black edge;
   - a bold white word with a dark stroke in the colour's own shade;
   - an optional icon (`opts.icon`).
2. Route the hand-built B pieces through `Kit.Tag` / `Kit.Badge`.
3. Give the top-left HUD pills depth and an icon in front of EXP.
4. Check at phone 844x390 and 896x414 and at 1920x1080, then make a before | after contact sheet.

#### Status
- [x] Before screenshots (Play)
- [x] Kit.Tag remade (saved v2992): colour plate (lit top, rim, dark lip), stat icon from Icon3D by keyword, big number + small word, reward = yellow face with dark ink, `MaxWidth` self-fit, `Kit.SetTagColor`
- [x] Store auras: perk chips, LIMITED, stock bar text 15; North Star perks go 2 per row when 3 would fall under 76 px each (phone was 9 px)
- [x] Trainer expand: `art = ""` left a blank frame; now falls back to the trainer icon (15 trainers: SolarCoach, PLGus, PLCarla, PLViktor, PLBull, PLGoliath, GEGino, GESunny, GEFrankie, GEMax, GEApollo, HFMarcus, HFReyes, HFTitan, HFHeracles)
- [x] After screenshots: phone 844x390 + 874x402, PC 1920x1080; before|after sheet in the founder notes folder (`flat-pills/store-auras-before-after.jpg`)
- [x] Full-body Starter-style renders for the 15 trainers (saved v3004): staged in FrontDoubleBiceps with the MuscleRig dress, black + white backdrop captures, difference matte; PNGs in `Art/TrainerRenders/`, ids in Config.Trainers Portraits `art`. Check: `Screenshots/2026-12-07 flat-pills/round2-trainer-art-starter-vs-new.jpg`
- [x] B pieces routed (saved v3004): Titles EQUIPPED, Alters WORN + price + lock chip, trainer pity pill + dupe pill, StarterPack timer + ONE-TIME, HallChoice chip, Trainers panel From/To chips, TrainerTile LV chip now Kit.Tag / Kit.Badge plates. `Theme.RankTag` has no callers (dead code), left alone
- [x] HUD pills: the TopbarPlus EXP pill has the biceps Icon3D (`level:setImage`)
- [x] Aura/skin card perk chips (saved v3004): number 17, word 16 (Kit.Tag `minWord`), one short word per perk (ALL, AUTO, STAMINA, BOOSTS, OFFLINE, EXP, COINS, SPURT, PRIZES), every word has an icon. On a narrow card the icon goes first; if it still doesn't fit, the word goes and icon + number stay (`dropWord`). At phone scale 0.925 that is 15.7 / 14.8 px. Check: `round2-perk-chips-phone-scale.jpg`. Not checked: inside the real Store on the phone emulator (the Store wouldn't open from code in this Play session)

## 2026-12-07 GYM ARC - Loading screen study

### GYM ARC - Loading screen study (7 Dec 2026)

Owner, 7 Dec: "we need to fix loading screen and every detail of it. its the first thing players see right before playing the game". The ads (300 USD) start soon, so this is the first impression for every paid click.

Method: [[Brain/Methods/Owner eye]] + [[Brain/Methods/Reference study]]. Sources: the 15-game play study ([[Research/Popular games study 2026-11-29/00 Popular games study - notes]], played in the player on 29 Nov), new YouTube frames for Anime Vanguards and TDS (`Research/loading_study_2026-12-07/`), and our own earlier notes (below).

#### 1. What we already decided (don't undo)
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

#### 2. Top games (loading -> first control)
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

##### 2b. Anime Vanguards, TDS, Gym League now (YouTube frames, 7 Dec)
Frames: `Research/loading_study_2026-12-07/` (av_loading, av_play, av_firstjoin_pick, tds_loading, tds_iris_exit, tds_lobby, gl_loading). Every video was edited, so the times are the time on screen in the edit; the creators talk over the joins, so sound could not be judged.
| Game | Time | Art | Logo | Progress | Tips | PLAY + transition | First screen |
|---|---|---|---|---|---|---|---|
| Anime Vanguards | ~4.5 s (edit) | one full-screen anime painting, purple storm | lower left, ~40% wide, crest + glowing wordmark, ONE colour family | ~7 small dots, no bar, no % | none | no button (a pink neon PLAY sign in the lobby); blur cut | 7 DAY LOGIN REWARDS + a global-event countdown; new players pick a starter unit |
| TDS | 2-4.5 s (edit), ~9-10 s uncut | flat orange + faint tower/enemy watermark | centred, ~35% wide, soft white glow | 3 animated dots | none | **iris wipe**: the card shrinks to a circle round the logo and the 3D world shows round it (the best exit seen) | Update Log, then Login Rewards |
| Gym League (Aug 2026) | ~6.5 s to control | dark brick wall + black muscular silhouette | none | thin outlined bar, "Game is loading..." then % | small grey "Tips:" | hard cut into the gym, full HUD | (Daily Rewards, 29 Nov study) |

Takeaways: one brand colour + big key art + the logo carry the screen; the progress element is simple; **the exit is the big moment** (TDS iris). Ours exits over the live map, so the "big moment" for us is PLAY landing + the camera swoop to your character.

#### 3. What the best ones share
1. **Short.** The winners put you in control in 5-13 s. Long ones (Blox Fruits 27 s, Gym Monster 26 s) get away with it only because the game is huge or a story follows.
2. **One screen, one idea.** Either the live world under the UI (Grow a Garden, Rivals, DTI) or one strong branded picture (Gym Monster). Never a slideshow.
3. **The logo lands, then holds still.** Rivals' 3D drop, Silver's chrome. Nobody breathes / pulses the logo the whole time.
4. **Progress you can read:** a chunky bar on a DARK track with a real number (Grow a Garden), or a "READY!" beat at the end (Gym Monster, Silver's).
5. **The PLAY moment is one clear beat** (GaG "Click Anywhere", Silver's one word) and the transition is fast: 0.5 s fade + a camera move to YOUR character.
6. **Tips are one line**, key word coloured, a few seconds each.

#### 4. Ours, judged against that (before the 7 Dec pass)
See the audit list in [[Decisions]] (7 Dec loading pass) and the before/after grid in `Research/loading_study_2026-12-07/`.

#### 5. The idea for ours (own idea, kit style)
**"The measuring wall":** the screen is about one thing, getting TALLER. The gold gauge is a height ruler (4'0" -> 7'0") and every foot you pass lands like a plate going on a bar: a clank, a shine sweep over the gold, the height plate pops. The logo SLAMS in once and holds still. At 7'0" the ruler gives way to PLAY, which slams down on a deep clank, centred on the real screen. Hard and heavy: steel-dark track, gold metal fill, solid black outlines, small-corner plates, no round bubbles, no breathing logo, no sparkle-bell ding.

## 2026-12-07 GYM ARC - Posing runway study

### Posing runway study (7 Dec 2026)

> **Not built (owner, 7 Dec):** "nvm the one rn is good, just make it so that the camera is at the player when it hasnt start (while its in the 30 seconds cooldown)". Kept as a study only; the show, pacing and show camera stay as they are. Only the cooldown camera changed (Decisions 7 Dec).

Owner played the beach GYM ARC RUNWAY: "the camera dont change too. its just like normal camera not in a position. and also the pacing feels slow and i feel like people will leave of boredom".
Method: Owner eye (study first) + Impatient kid simulation. Scripts read: `PosingCompService` (runRunway, lines ~555-1075), `RunwayClient`, `Config.PosingComp.Runway`.

#### Our show before (v2874-ish), second by second (1 real player + 3 NPC fillers)
Runway: RunwayStart z 236.6 -> RunwayEnd z 191.8 = **45 studs**, walk speed 11 = 4.1 s each way.

| Time | What happens | What the kid does |
|---|---|---|
| -30 .. 0 | Taps I'M IN: teleported to a wait spot at the back, frozen (no walk, no jump) | **nothing, up to 30 s** (avg ~15 s) |
| 0 - 4 | "THE SHOW BEGINS!" banner | nothing |
| 4 - 15 | Model 1 walks out 4 s, 2 poses x 2.5 s, judges' cards, walks back | votes 1-5 stars once (1 tap) |
| 15 - 26 | Model 2 the same | 1 tap |
| 26 - 37 | Model 3 the same | 1 tap |
| 37 - 48 | **My walk**: 4 s walk, POSE button (3 taps), judges | 3 taps |
| 48 - 57 | Podium, winner poses x3 | result card |
| **total** | **57 s show + ~15 s frozen wait = ~72 s** | **~6 taps in 72 s** |

Camera: since 6 Dec (Decision 5, owner then: "let them move the camera") the normal Custom camera on an invisible focus that follows the walker. So it looks exactly like the normal game camera: no shot, no cut, no hero angle. That's the owner's complaint now. The 6 Dec free camera is replaced by staged shots (the show is now short enough that a held camera is not annoying).

#### How top games stage it (from guides + play memory; no exact timers published)
- **Dress To Impress / Fashion Famous** (sources below): theme -> dress -> runway. Each model walks alone, in join order; **everyone sees the same runway camera** (a fixed shot down the runway, not the free camera), the walker has **pose buttons** during the walk, the others rate **1-5 stars** at the bottom while watching. Then a top-3 **podium** with stars. Their runway is the payoff of 5-6 min of dressing, so a long runway is tolerated there. Ours is a side activity between lifts: it must be much shorter.
- Gym League: posing comps are judged, power-ups improve the pose; no public timing detail found.
- What all of them share: (1) a **staged camera**, the same for every viewer; (2) the walker always has **something to press**; (3) watchers **vote** so they're busy; (4) the result is **fast and loud** (podium, stars, confetti).

#### Where kids get bored (impatient kid sim, 3 kids, phone)
- **Kid A (8, impatient):** taps I'M IN, is frozen at the back for 20 s looking at a wall -> leaves on second 12. Fix: no frozen wait; you keep training and get pulled in at the start.
- **Kid B (10):** watches 3 NPC models walk 45 studs slowly, 4 s out + 4 s back each, normal camera -> "it's just people walking". Bored by model 2 (s ~20). Fix: faster walks, no walk-back on screen, a new shot every 2-3 s.
- **Kid C (12, competitive):** his own walk is 11 s with 3 taps, then he waits 9 s on the podium with the normal camera. Wants "did I win?" fast. Fix: podium shot straight away, result in ~6 s.
- Dead seconds (nothing new on screen for 3+ s): ~45 of 72.

#### The new show (target 30-45 s)
Per model **~7.4 s**: walk out 2.5 s (speed 18) -> 3 pose beats of 1.1 s (pose hit + flash + sound + FOV punch) -> judges hold up cards one by one (0.35 s apart, crowd reaction) -> the model is back at the wait spot during the judges' cut (no walk back on screen) -> next model.

| Time | Shot | What happens |
|---|---|---|
| 0 - 2.5 | crane: high wide over the front, sweeping down to the runway | THE RUNWAY title, models lined up |
| 2.5 - 5 | tracking: in front of the walker, backing away, low | model 1 walks out |
| 5 - 8.3 | hero low angles at the end circle, a cut per beat (left, right, centre push) | 3 pose hits |
| 8.3 - 9.9 | judges' reaction: over the walker's shoulder onto the judges' table | 3 cards up one by one + crowd |
| ... | x 4 models | |
| 32 - 38 | podium: low front, slow push in | winner poses, result card |
| **total** | **~38 s** with 4 models (was ~72 s) | the kid acts on 3 beats of his walk + votes on each other walk |

Player action: on your walk, a ring closes on each pose beat; tap POSE when it closes = PERFECT (counts 1), near = GOOD (0.5), max 3 counts as before. Watchers (other models) vote stars as before.
Rewards and coins: unchanged (same places, same 4 models). The POSE bonus is still max 3 x 0.07; only GOOD taps now count half.
Bleacher watchers: their camera is untouched (owner 7 Nov: no show UI for non-models); they see the pose flashes and judge cards in the world... the cards stay model-only (owner 7 Nov).

#### Sources
- [Dress To Impress beginners guide (rblxguide)](https://rblxguide.com/games/dress-to-impress/updates/beginners-guide)
- [How to play Dress to Impress & nail the runway (SteelSeries)](https://steelseries.com/en-ie/blog/how-to-play-dress-to-impress)
- [Fashion Famous guide (earnaldo, treat with caution)](https://earnaldo.com/blog/fashion-famous)
- [Gym League competitions (Pro Game Guides)](https://progameguides.com/roblox/how-to-win-every-competition-in-gym-league/)

## 2026-12-07 GYM ARC - Thumbnail study

### GYM ARC: thumbnail study (7 Dec)

Owner: "i think our thumbnail rn is bad." Studied before making anything.
Sheets (pulled live from thumbnails.roblox.com, 7 Dec): `Research/thumb_study_2026-12-07/` — `ours.jpg` (our 5 live), `genre.jpg` (12 gym games), `top.jpg` (12 front-page games), `phone_mix.jpg` (ours mixed in at phone size, 170 px wide). Scripts: `fetch.py`, `sheet.py`.

#### What the gym games show now (first thumbnail)
| Game (CCU 7 Dec) | Picture | Why it works / not |
|---|---|---|
| Gym Monster (5.2k, new hit, [🎄X2]) | ginger Roblox avatar, huge, carrying two red **100 KG** kettlebells in a bright real gym; a girl with hearts reacts | one big character, gritted-teeth strain face, ONE readable number, tiny story (impress her), bright clean real gym |
| Gym Monster #2 | same avatar deadlifting giant blue/yellow plates, purple glow | face + plates fill the frame, one glow, nothing else |
| Gym Star (6.2k) | close-up giant body, sweating, mid-workout in a bright gym | the body IS the frame; real gym behind |
| Power Lifters (5.2k) | logo top-left, orange muscle avatar, two huge **500 KG** plates | 3 shapes only: logo, man, plates |
| Untitled Lifting | LVL 1 → LVL 99 → LVL ∞ with arrows, grass/sky | the promise as a before→after; cheap but readable |
| Muscle Transform | LV.1 → LV.1000 with an arrow, TRANSFORM! | same promise, very readable |
| Muscle Legends | yellow glowing silhouette on black | logo-brand only, works because it's famous |

Front page (Adopt Me, PS99, Steal An Egg, Grow a Garden, Throw an Egg, Ragdoll): one huge subject, bright (mean lum 0.6-0.76), 1-2 colours, max one line of text, almost no clutter.

#### What makes theirs win at small size
1. **One focal character, big face, big emotion** (strain, shock, grin). The face reads at 170 px.
2. **One readable promise**: a weight number (100 KG / 500 KG) or a before→after (LVL 1 → ∞). Never two pieces of text.
3. **Few elements**: 2-3 shapes total. Background is a simple real gym or a flat colour.
4. **Bright or one-colour-dark**: the top gym hits are bright (lum 0.52-0.66) or dark with ONE glow colour. Our dark ones mix 3+ colours.
5. **The character is doing something** (lifting, carrying), mid-strain.
6. **Christmas is a light touch** (a 🎄 in the name, a hat), not the whole picture.

#### Ours next to theirs at phone size: honest
- **xmas B (1000 LB, first in our list):** the frame is split in three equal parts (logo / plate / man) so nothing wins. The man stands still with a smug "man face" decal (tiny features, no emotion). Night gym + coloured lights + snow = noise; at 170 px it's a dark busy box. Lum 0.26, 55% black.
- **xmas A (7'0"):** the hook is right (tiny → giant) but the giant's head is ~6% of the width on a balloon body; his face disappears. The white shirt reads as a blob. Two characters + big text + 20 snowflakes + snow = too many things. The small one's pose looks odd.
- **Elements red/blue + 1,735 LB:** red+blue+black chaos, the GYM ARC logo is a different (Japanese-style) logo from the others, faces small.
- **No template:** our 5 thumbnails are 4 different art styles, 3 different avatars, 2 logos. A player can't learn "that's GYM ARC".
- **None shows our real game:** no brick Christmas gym, no blue/yellow GYM-ARC plates, which are what players actually see in-game (Winter gym: brick walls, green garlands, red bows, string lights).
- Data agrees: qPTR 2.0-2.1% (28 Nov-5 Dec); fine but below a 3%+ hit.

#### Rules for the remake
- ONE template for all three: the same avatar (brown hair, Santa hat, tan skin, black shorts), the same Christmas brick gym from the game, our blue/yellow GYM-ARC plates, a small logo top-left, bottom 15% clear. Change one thing per thumbnail.
- Face ≥ 12% of the width, a strong emotion, mid-lift.
- One number or no text.
- Bright, warm gym; Christmas = lights, garlands, a Santa hat, a little snow. Not a snowstorm.

## 2026-12-09 Step 1 start-of-game plan

### STEP 1 "Start of the game": plan (dup-systems, 9 Dec)
MASTER list STEP 1, items 2 and 3. This is a plan only, sent to the founder before any build.

#### What we already have (checked in the scripts)
- **"Why" intro: mostly built already.**
  - FutureYouIntro (built today): you at the max build, a crowd, TAP TO LIFT, "THIS IS YOU... IN A FEW HOURS".
  - It snap-cuts to Benny's short intro (IntroCutscene.PlayShort): the skinny you at the Starter Gym, Benny's taunt "Go home, twig!".
  - Both play once per save and PLAY skips both.
- **Coach:** Coach Dex's box (CoachDialog, top centre, portrait + line + "+750 AT THE END") plus the band line and the SKIP pill.
- **Floor guide:** GuidePath already draws glowing **gold** chevrons on the floor to the target, with the gold marker and the GO button. At the start the camera goes high to show them.
- **Step bar for reps:** the REP CARD ("3 / 5 REPS") on a machine.
- **Missing:**
  - a sense of "how far through the first workout am I" (the whole-tutorial step bar Power Lifters has);
  - the bully -> gym "why" at the moment the player gets control (Benny's taunt ends, then a busy HUD);
  - the arrows don't read as "walk here" at step 03, where 9% are lost.

#### Plan
##### A. The "why", no new cutscene (small)
1. Keep FutureYouIntro -> Benny's taunt as they are.
2. Add **one closing line** to Benny's short scene: after "Go home, twig!", the player's own caption "I'll show him. I'll get BIG." (kit caption style, 1.5 s, inside the scene, so it's still skipped by PLAY).
3. Coach Dex's first line picks this up: "Want to beat Benny? Lift to GROW TALLER!" (Onboarding GoBench text/coach), so the story and the tutorial are one thread.
- Not doing: a Gym League-style home / rain / pizza film. We already have two intro scenes, and a third costs the first minute.

##### B. Coach step bar (inside Dex's box, not a second tutorial)
1. A thin **step bar under Dex's line**, kit Bar style (Kit.Bar, as in the REP CARD): "FIRST WORKOUT · 2 / 6". It covers the first-session milestones only:
   1. Bench
   2. Pick + muscle 2
   3. Muscle 3
   4. Muscle 4
   5. Shake / Growth Spurt bar
   6. GROWTH SPURT 1
   - Each milestone covers several Onboarding steps, so the number moves every 1-2 minutes, not every rep.
2. It shows in two places:
   - in Dex's box (CoachDialog);
   - on the band line while his box is hidden. Off a machine it's on the band; on a machine the REP CARD already does the job, so the bar hides.
3. When a milestone fills: a short gold fill + tick sound (Kit.Bar fill), with no popup. The overstimulated-kid rule holds: nothing stacks on the rep juice.
4. The SKIP pill stays; skip hides the bar with the tutorial.

##### C. Floor chevrons for the first steps (GuidePath, no new system)
1. The chevrons stay **gold** (our colour; green would clash with the green EXP numbers). For steps 01-03 only, they become bigger and brighter and run toward the target (a chase animation along the path), so they read as "walk here". This fixes the step 03 drop.
2. The GO button stays (it moves you only on a tap, per B4).
3. The chevrons hide once you're within 6 studs of the target, so they never lie under the machine prompt.

##### D. Dex in the world (optional, only if A-C test well)
Dex stands at his shop desk now. For steps 01-03, an **arrow-sign bubble** above the real Dex NPC ("This way, champ!") faces the bench path. That's no walking NPC and no second guide: it's the same voice as the box.

#### Build order (Studio, ~1 short hold, 6th in the step-1 chain)
1. B (step bar).
2. C (chevrons for steps 01-03).
3. A (one caption + Dex line).
4. D only if asked.

Tests:
- FreshPlayer: phone and PC shots of the box with the bar at steps 1, 3 and 6.
- Walk the path with the chevrons; the console stays clean.
- SKIP still skips everything.

#### Questions for the founder
1. Is A's single caption enough for the "why", or do you want a separate story scene? I recommend the caption.
2. Is it OK to keep gold chevrons instead of green (the brand colour)?

#### Founder answers (9 Dec)
- A-D are approved; D is included.
- The caption + Dex's line is enough for the why. Benny's scene stays skippable as it is.
- Gold chevrons are OK (gold is our guide colour).
- The step bar must use kit art only (no code-drawn bar) and hide after GS1.
- Tick the two "Start of the game" items in the MASTER list when built. Build in the step-1 lock turn.
- **Step bar art (prep):** 6 segments, each an ImageLabel of kit `bar5_body` (77405234312948, 9-slice 300,127,724,129). Done segments are tinted gold, todo segments dark ink. The current segment is gold with `bar5v2_bands` (114997840255635) over it. A "FIRST WORKOUT 2/6" kit Text sits beside it. No Frame+UIGradient bar (Kit.Bar is code-drawn, so it's not used here).

## 2026-12-09 Step plan (full)

### GYM ARC step plan
Superseded the same day: the full plan is [[2026-12-09 MASTER step list (everything)]]. Tick items there.

## 2026-12-10 GYM ARC - Daily quests + day 7 trainer (fix 5)

> status: applied, saved v3575 (batch 2), not published

### Daily quests + day 7 trainer (Boredom study fix #5)

Source: [[2026-12-10 Boredom + 1k CCU study]] fix #5.

#### What already existed (so no second system)
- **3 daily quests** a UTC day (`Config.DailyQuests`, `DailyService`, `DailyClient` Daily tab):
  - an ALL 3 bonus;
  - 1 free reroll a day, then R$ 19;
  - a right-column tracker card on the HUD.
- **7-day login streak** (`Economy.Login`, `DailyClient` Streak tab):
  - day 7 = 5,000 coins + a DNA token + a Titan Serum;
  - a one-tap streak card on join.
- **Kid goals** are already short ("Do 50 back reps", "Win an arm wrestle", "Do 90 reps").

#### The patch (6 scripts)
File: `Research/daily_quests_2026-12-10/patch_daily_quests_v1.lua`. Set `DRY = true` to check the anchors and compile without writing.

| Script | Change |
|---|---|
| `Config.DailyQuests` | New quest **"Lift N LB total"** (type `liftLb`: the weight of every rep added up). The target follows the Ranks TOTAL × 13, 2 significant digits, at least **500 LB**, about 40-80 reps at any stage. Saved per entry (`entry.target`). Helpers `TargetFor`, `CountOf`, `TextOf`. |
| `Config.Economy` | `Economy.WeekTrainers` = the 4 Epics (Coach Rex, Carla Chalk, Sunny Marino, Champ Marcus), in turn by `stats.loginWeeks`, so each week brings a new one. |
| `DailyService` | Counts `liftLb` from Rep `info.weight`. Puts the target on pick and reroll. **Day 7 gives the week's trainer** through `TrainerService.Gift(..., "Streak")`, read before loginWeeks goes up. |
| `TrainerService` | `Gift` takes an optional `source`. |
| `TrainerClient` | A Streak gift shows "DAY 7 TRAINER!", not "WELCOME, CREW MEMBER!". |
| `DailyClient` | Rows and the tracker use the per-entry target. The day 7 tile shows the week's trainer portrait. The rules line reads "DAY 7: A NEW EPIC TRAINER EVERY WEEK!". The tomorrow line names the trainer. |

**Owner UI rule** (no code-drawn pills or badges), also in `DailyClient`:
- the DNA "+1" pill becomes outlined gold text;
- the TODAY plate becomes outlined text;
- the green check circle becomes the check icon alone.

**Checked offline (10 Dec, Studio read-only):**
- Every anchor matches exactly once on the live sources.
- All 6 scripts compile after the patch.
- No Play test, per the owner rule.

#### Not in this patch (left on purpose)
- A HUD countdown chip: the right-column quest tracker card already shows the next quest and its progress.
- The red "!" chip on the DAILY REWARD card is still code-drawn. It should get a kit piece in a later UI pass.

## 2026-12-10 GYM ARC - Set summary (study + plan)

> type: study + plan
> game: GYM ARC
> status: built, saved v3613 (not published)

### SET SUMMARY: study + the smallest version

Owner-approved (via the founder): a small card after each finished set with the reps, the gains, and a NEW PR line only if there was one.
- Kit only, at most 3 lines, about 2 s then a fade.
- Through the moment gate: never on a PR attempt, flex, Growth Spurt or popup.
- Off in the tutorial. Under Auto Train, a tiny version.

#### 1. Study: how other gym games show the end of a set
These come from our own play sessions (`Research/2026-12-09 Gym games played - HUD, reps, bodies, store, rebirth.md`, `2026-11-30 GYM ARC - Rivals study`).

| Game | End of set | What to take |
|---|---|---|
| Power Lifters | a set summary **when you leave the machine**: "+2.0 Strength · 4 reps · Biceps +2.0"; the PR has its own "NEW PR REACHED! Incline Bench · 20KG" toast | gains first, reps second, the PR apart from it |
| Silver's Gym | red "OUT OF STAMINA · 2 REPS", then a green "PUMPED · TRICEPS · CHEST · SHOULDERS"; the worked muscles flash on the body | one short line, the body shows the rest |
| Winter Arc | "LATS GROWING +0.69 cm" per rep, the PR attempt with a mash bar | real units (cm) read as growth |
| Gym Star / Gym League | nothing at set end: the numbers live on the HUD | a summary is optional juice, not a must |
| **GYM ARC (live)** | every 10 reps: the line "+12 CHEST · +1 CM TALLER" beside REP, rising and fading in 1.5 s, + a sting (80%), chalk + steam puff, sometimes the trainer's "Great set!" | already the right content, but too quick to read |

**Takeaway:** no game puts a big card in the middle at the end of a set. They use one short line or a small corner summary, with gains first. So we keep our spot and upgrade the line we already have, rather than adding a new piece.

#### 2. The kid sim on the set flow (`Calc/setsummary_kidsim.py`, 20,000 set ends)
It models everything that can fire at a set end:
- the set line, the sting, steam and chalk, the trainer's cheer;
- the PR banner and the NEW PR word, a perfect-rep pop;
- a PR attempt, a grow or roll card.

| Version | Overload s per 100 set ends | Kids who read the gains | PR shown twice per 100 sets | Piece on top of a moment per 100 sets |
|---|---|---|---|---|
| V0 live line (1.5 s) | 4.3 | **14%** | 0 | 8 |
| V1 naive card: "SET DONE · 10 REPS" first, 3 lines, 2 s, always | **12.3** | 0% | **12.8** | 8 |
| **V2 smallest** (below) | **3.6** | **89%** | 0.4 | **0** |

**Why V1 fails:**
- A title line read first eats the 2 s.
- The PR line repeats the PR banner's value.
- It stacks on moments.

**Why V2 works:**
- The gains line comes first, big, and is 2 words.
- It shows 2.4 s plus a fade.
- It appears only when the gate is free, and it holds the gate while it shows.

The PR line shows on only 29% of PR sets: the banner already said it the other times.

#### 3. What's built (patch `Research/daily_quests_2026-12-10/patch_setsummary_v1.lua`, MachineClient only)
- **Same spot as the old line:** left of REP, never on a button.
- **The card:** the kit's `hud_box` panel (Theme.Panel, like the daily streak card), 176 px wide.
  - "+12 CHEST": Chunky 18.
  - "10 REPS · +1 CM TALLER": Strong 11, muted.
  - "NEW PR! 135 LB": gold kit text, only when this set had a PR and the PR banner is NOT on screen.
  - No pills, no code-drawn plates.
- **Timing:**
  - it shows 0.35 s after the set's last rep, so the last rep's PR answer from the server can arrive;
  - it holds 2.4 s, then fades in 0.7 s;
  - a new set's card replaces the old one.
- **The gate:**
  - it shows only if `UIBus.MomentFree("SetSummary", true)`, then holds the gate with `UIBus.TakeMoment("SetSummary")`;
  - otherwise nothing is added: the moment that blocks it is the bigger news.
- **Tutorial and Auto Train (AutoLiftOn or the trial):** the old one line, unchanged.
- **No new top-level local:** MachineClient is at 199 of 200. It uses `POPUP.SetSummary`, `current.setPR`, and a reset in the new-set block.

Not Play-tested (owner rule). **Owner should test:**
- finish a set of 10 on a bench: the small card with "+N CHEST" and "10 REPS" for about 2 s, beside REP;
- a PR set while the PR banner is up: no PR line on the card;
- Auto Train: still the one line.

## 2026-12-10 Tutorial audit vs 9-10 Dec changes

### Tutorial audit against the 9-10 Dec changes (read only)

**Asked by the founder:** owner "do we need to change the early game or tutorial with these changes".

**How it was checked:**
- Studio (Edit) sources, read only: `Config.Onboarding`, `TutorialClient`, `MachineClient`, `MachineService`, `ProgressClient`, `Config.Muscles`, `Config.Story`, `FutureYouIntro`, `NextGoalClient`, `Guides`.
- No edits and no Play.
- Step numbers are left alone (they are saved).

**Short answer:** yes, small text fixes only, no step changes.
- The step texts were already moved to "Tap anywhere" and "Jump to leave". But **"Jump to leave" is wrong on phones**: a phone leaves only with the red STOP (MachineClient 10 Dec).
- The new slower muscle look makes three "is growing" lines and the "future you" promise untrue.
- Nothing in the tutorial sends players through the Store, Coach Dex or the Pump Shop.
- Nothing in the tutorial says EXP resets.
- The auto-leave still works: it fires the same `Leave` as STOP and does not depend on the button.

**Note on reading the steps in Studio:** `require(Config.Onboarding)` in Edit still returns a cached old copy ("Tap REP to lift!"). Read `.Source` or require a clone.

#### Step table

| # | Step (saved number) | Says / does now | Stale? | Fix (exact new text) |
|---|---|---|---|---|
| 1 | GoBench | "Welcome! Lift to GROW TALLER!"; on another machine: "Jump to leave, then walk to the Flat Bench." | Phone: yes | PC: "Press SPACE to leave, then walk to the Flat Bench." Phone: "Tap STOP, then walk to the Flat Bench." |
| 2 | FirstLift | "Tap anywhere to lift!" (+ MachineClient: "Tap/Click anywhere to lift. When PUMP is full, tap again for x2!") | No | |
| 2→3 | first-rep card | "FIRST REP! YOU GOT STRONGER" / "+N coins! Every rep gives EXP." | No | |
| 3 | FillBar (8 reps) | "Every rep fills your GROWTH SPURT bar. Keep lifting!"; plate beat "Add a PLATE: heavier = bigger gains!" | Check | The plate beat shows only if a heavier plate unlocks during these 8 reps (MachineService `plateBeat`). With plates gated by total EXP it may never show (harmless). Owner to check in play. |
| 4 | StopBench (auto-leave) | "Great set! Pick your next muscle." Auto-leave after 1.2 s, repeated each second up to 4 times | No | |
| picker | (no step) | "Pick your next muscle: walk to a glowing machine, or tap <PICK>." | No | |
| 5 / 8 / 11 | GoSquat / GoCrunch / GoPullUp | "Next: LEGS! Tap GO TO SQUAT RACK." etc.; on another machine: "Jump to leave, then head to the …" | Phone: yes | PC: "Press SPACE to leave, then head to the Squat Rack." (Crunch Bench / Pull-Up Bar). Phone: "Tap STOP, then head to the Squat Rack." |
| 6 | SquatLift (3 reps) | "Legs are growing too! Do 3 reps." | Yes (slower look) | "Stronger LEGS! Do 3 reps." |
| 7 / 10 | StopSquat / StopCrunch (auto-leave) | "Strong legs! Now let's train your CORE." / "Nice abs! Now let's train your BACK." | No | |
| 9 | CrunchLift | "Your CORE is growing! Do 3 reps." | Yes | "Stronger CORE! Do 3 reps." |
| 12 | PullUpLift | "Your BACK is growing! Do 3 reps." | Yes | "Stronger BACK! Do 3 reps." |
| 13 | Goal (1 s beat) | "Your GROWTH SPURT bar is almost full!" | No | |
| 14 | GrowthSpurt1 | "Fill your GROWTH SPURT bar to GROW TALLER!" + GO TRAIN; REP card "Fill it to 100% for your GROWTH SPURT!"; milestone toast "You're growing. Keep going!" | No (height still grows) | |
| 15 | BeatBenny | "Beat BENNY at arm wrestling to open the Beach Gym!"; coach "… Tap fast!" | No | |
| 16 / 17 | GoAgency / Trainers | auto-finished, no text | No | |
| 18 | GoBeach | "The BEACH GYM is open! Tap GO TO BEACH GYM."; on a machine: "… Jump to leave, then GO TO BEACH GYM." | Phone: yes | PC: "The BEACH GYM is open! Press SPACE to leave, then GO TO BEACH GYM." Phone: "The BEACH GYM is open! Tap STOP, then GO TO BEACH GYM." |
| 19-28 | Coral, beach lessons, FillSpurt2, Grow2 | "Train your CHEST: do 10 reps!" … "That group is full! Tap GO for the next one." | No | (Separate from this audit: the data check suggests auto-finishing CORE/LEGS/BACK, [[2026-12-09 Growth levers - data check]].) |
| end | FinishedText | "Fill every muscle group to GROW. Jump to leave, then GO TRAIN for the next one!" | Phone: yes | PC: "Fill every muscle group to GROW. Press SPACE to leave, then GO TRAIN for the next one!" Phone: "… Tap STOP, then GO TRAIN for the next one!" |
| intro | FutureYouIntro (saved v3323, unpublished) | "THIS IS YOU..." / "...IN A FEW HOURS" with the max-build body | **Yes** | The full look is now only reached at Alter 25 (`Muscles.LookCurve` x = 31). Use "...IF YOU KEEP LIFTING". |

**How to do the device text (one place):**
- In `Config.Onboarding`, write the leave part as `{LEAVE}`, e.g. `"{LEAVE}, then head to the Squat Rack."`.
- In TutorialClient `setLine` (and where `FinishedText` is shown), replace `{LEAVE}`:
  - touch without a keyboard: "Tap STOP";
  - gamepad: "Press A to leave";
  - otherwise: "Press SPACE to leave".
- No step changes number.

#### Muscle look (v3535): how much a new player sees change

Simulated with the live `Muscles.DrawLooksFromLevels` (a fresh clone of the module, every muscle at the same level). FastFirst goal = level 9. g = share of the full look, where 0 = the skinny base body.

| Moment | Drawn g now | Before v3535 |
|---|---|---|
| Join | 0.000 | 0.000 |
| Level 1 (end of step 2-3) | 0.008 | 0.079 |
| Level 3 | 0.026 | 0.262 |
| Level 5 (~half of GS1) | 0.048 | 0.476 |
| Level 9 = GS1 goal | **0.100** | **1.000** |
| Right after GS1 (goal now 20) | 0.108 (no drop) | 0.323 (it used to shrink here) |
| Level 20 = GS2 goal | 0.125 | 1.000 |

- In the first 5 minutes the body grows 0 → 0.10 of the full look. Before, it reached the full aesthetic look by the first Growth Spurt.
- Per tutorial set (3-8 reps) the change is about 0.01 g: invisible.
- So **no line may promise visible muscle growth in the tutorial.** That means steps 6, 9 and 12 and the intro's "IN A FEW HOURS".
- The good side: the old shrink right after Growth Spurt 1 (1.0 → 0.32) is gone.

#### Other checks
- **Record Lift removed:** no tutorial step uses it. Stale texts outside the tutorial:
  - OfferClient:684 "+10% RECORD LIFT power";
  - AlterPopup:321 "% RECORD LIFT";
  - MaxOutClient "RECORD LIFT" (the event's own name: check whether the event still exists).

  FutureYouIntro "NEW RECORD!" is a cinematic word and can stay.
- **Machine cameras removed:** the tutorial doesn't use them. ProgressClient's lift camera only runs with the `LiftCamera` attribute. Benny's camera focus is the cutscene.
- **EXP never drops (v3534):** no tutorial text says reset, start over or KEEP/RESET. The GeneticsClient "Tap KEEP." is the genetics reroll, unrelated. Outside the tutorial: HallOfFameClient:189 "Your height, Growth Spurts, muscles and alters start over. You can't undo this." Check that this old confirm can't show any more.
- **Plates / Store:** no tutorial step targets the Store, Coach Dex or the Pump Shop. Plate tips appear later ("Get them at Coach Dex's PLATE SHOP", NextGoalClient); plates are still bought at Dex.
- **Top bar always on / Auto Train above the stamina card:** the REP card sits at the top centre and reserves its height (`Notify.Reserve`). Check on a phone that the always-on top bar doesn't cover it, and that GO TRAIN and Auto Train don't stack during step 14. Not played (owner tests).

#### What feels worse in the first 5 minutes now
1. **The first Growth Spurt's GROW moment shows almost no muscle** (g 0.10): only the height (+4 in) sells it. If the funnel's 12 → 15 stretch drops on the next read, the cheapest lever is a bigger first point on the curve (`LookCurve {1, 0.10}` → 0.15). That is the founder's call, as the owner asked for slower.
2. **Phone players are told to "Jump"** when only STOP works: a dead instruction in steps 1, 5, 8, 11, 18 and the end text.
3. **The "future you" promise is now false** ("in a few hours" vs Alter 25).

## 2026-12-14 GYM ARC - Aura tier ladder + lift VFX cleanup

### Aura tier ladder + lift VFX cleanup (14 Dec 2026)

Owner: "our lifting vfx and aura vfx look like an abomination, it must be clean, cool looking, great to flex if harder to get, impressive, not weak in looks, reduce auras because rn theres soo sooo much auras in the game".

Part 2 of [[2026-12-14 GYM ARC - Lift presentation (Silver's Gym study)]]. Saved **v3862** (not published). Backups of the three scripts as they were: `ServerStorage.AuraLift_Before14Dec` (AuraVFX, LiftFX, MachineClient).

#### Why it looked like a mess
- **Auras.** Every aura stacked 6-8 emitter layers: sparks, soft dots, theme-icon "mote" stickers, flame shell, wisp haze, ribbons and charms. The level came from rarity or unlock type (pass/xmas = full show), not from how hard it is to get. So a cheap Aura Pack aura looked as busy as a Mythic, and every aura looked like every other one.
- **Lifts.** One heavy rep fired all of these at once:
  - two stacked ForceField shells (the blue "wings");
  - a critical with two shock rings, a crater, a 3-layer crack and 5 shards;
  - three muscle flashes: `FEEL.MuscleFlash`, `MuscleRig.Flash` and the LiftVibe glow;
  - a set-done chalk puff of 20, plus steam.

#### The tier ladder (`Shared.VFX.AuraVFX` v7)
The tier comes from `aura.tier` in Config.Auras, found through `Auras.ByLook[equipped look]`. The aura-roll session sets it to the roll tier; exclusives keep their own. `opts.tier` overrides it. Each step adds ONE clear thing:

| Tier | Roll | Adds | Particle rate × |
|---|---|---|---|
| 1 | Common | soft body glow (PointLight 1.2) + rising sparks. Nothing else | 0.55 |
| 2 | Rare | + a thin, faint flame shell behind the body (size 0.7) | 0.70 |
| 3 | Epic | + the full flame shell (0.9); dark smoke for Shadow / Blood Moon / Void; charms for the Christmas auras | 0.85 |
| 4 | Legendary | + 2 spiral ribbons + a soft rim outline (Highlight 0.5) | 1.00 |
| 5 | Mythic | + 3 ribbons + a bright rim (0.2) + star glints on the body | 1.10 |

- Cut for good: the soft "dot" layer, the theme-icon "mote" stickers and the wisp haze. These were most of the noise.
- Glow brightness rises each tier (1.2 → 2.8), and so does its range.
- Other players' auras get one ribbon fewer and half the rate. Phones and low graphics stay at half.
- The flare burst (star + pillar on equip or level-up) is unchanged.
- NorthStar still uses its own NorthStarFX mesh aura.

Preview (Edit, temp rigs, Common → Mythic left to right). Particles don't simulate in an Edit viewport, so only the rims and a ribbon show. Layer counts were checked by script: t1 = 1 layer, t2 = 2, t3 = 2-3, t4 = 2 + 2 ribbons + rim, t5 = 3 + 3 ribbons + rim.
![[refs_2026-12-14_aura_ladder/edit_preview_10_rollables.jpg]]

#### Lift VFX changes
- `LiftFX.Drive`: heavy (non-crit) reps get no shell at all, so the blue wings are gone. A CRITICAL keeps one shell (was two), plus speed lines.
- `LiftFX.Critical` (no lift-kit set): one clean ring + the crack. The inner hot core ring and the crater are dropped, and there are 3 shards (was 5). A lift kit's own Critical is unchanged.
- `LiftFX.Steam`: 2 puffs (was 3).
- `MachineClient`:
  - `FEEL.MuscleFlash` on your lockout removed. The muscle now lights once, through MuscleRig's rep flash and the LiftVibe glow.
  - Set-done chalk puff is 8 (was 20).
- Unchanged: the rep pop for lift kits, sweat, sounds, the hype words and the pump bar (part 1).
- No camera kicks: `LiftCamera` stays off.

#### Aura audit: 26 auras today and how they're got
Per the aura-roll session, the 10 **rollable** auras, in 5 tiers:

| Roll tier | Auras | Look | Got today (before the roll) |
|---|---|---|---|
| Common 60% | Ember, Frost | ember, frost | 10M / 50M EXP |
| Rare 26% | Storm, Toxic | storm, toxic | 300M EXP / 250K coins |
| Epic 11% | Shadow, Golden | shadow, golden | 750K coins / 1B EXP |
| Legendary 2.5% | Forged (AlterMetal), Gemstone (AlterGem) | forged, gemstone | Alter 15 / Alter 20 |
| Mythic 0.5% | Elemental (AlterElements), Living Legend (AlterLegend) | elemental, living_legend | Alter 25 / Alter 30 |

**Exclusive** (keep their own tier):
- NorthStar: limited, max 100.
- Royal: VIP.
- Inferno, BloodMoon, Void, Neon, Galaxy: Aura Pack.
- BlizzardAura (1,500 Candy Canes), CandyCaneAura (Xmas Pass level 25), FairyLightsAura (800 Candy Canes): Christmas.
- Titan: all Coach quests.
- StarDiamond: 10 Hall of Fame stars.

**Legacy** (hidden unless owned): AlterHuman (Alter 5), AlterStone (Alter 10), StarSilver (2 stars), StarGold (5 stars).

The listed count goes from 26 to 10 rollable + 12 exclusive. Config.Auras is owned by the aura-roll session; I didn't edit it.

**Tier values in Config today that don't match the roll yet** (for the aura-roll session): Shadow t2 should be t3, and AlterGem t5 should be t4.

#### Not done / follow-ups
- **Not checked in Play.** Particles can't be seen in Edit, so the live look of the ladder and the trimmed lift hits still needs one Play check, PC + phone.
- **Bench bar dip** (from the body session): on FlatBench, at the bottom of a rep the bar sinks about 0.03-0.06 studs into the UpperTorso at the abs. Fix: raise the Press bottom about 0.08 and move it toward the chest in `LiftMotion`. This is out of my scope, so it's left as a follow-up.
- Event auras with charms at tier 3+ (Candy Cane, Fairy Lights) and Blizzard at tier 4: check that the charms don't crowd the ribbons.

## 2026-12-14 Hall ambience - the gym feels alive

### Hall ambience: the gym feels alive (14 Dec 2026)

Owner, after a Silver's Gym video: "their sounds are so great too but not the screaming sounds, i like how the gym dont feel empty cuz of the sounds making the gym feel alive". Nobody could download that video's audio, so this is designed from the owner's words, not measured.

#### What plays (main hall = Starter + Pro, one room)
| Layer | Config.Sounds | Where | How often | Source |
|---|---|---|---|---|
| Murmur bed (many calm voices blurred into the room + air/light hum) | AmbHallBed (137906976748700), loop 48 s | 2 emitters, (8,9,-55) and (112,9,-50), range 55/170 | always while in the hall | our own: 40 Kokoro-82M small-talk lines over 11 streams, low-passed 1.3 kHz so no word reads (Whisper reads nothing), circular reverb so the loop has no seam |
| Plate clanks while loading | AmbPlateClank x5 | squat racks, deadlifts, rows, presses, benches, hip thrust | every 2.5-6 s | our own synth (modal plate partials + transient, 2-3 hits) |
| Dumbbell racking | AmbDumbbellRack x4 | dumbbell spots/racks | every 3-8 s | our own synth (rubber-head thud + steel cradle clack) |
| Barbell set down on rubber | AmbBarbellDrop x4 | deadlifts, squat racks, rows | every 9-20 s | our own synth (deep thud, 2 bounces, sleeve ring) |
| Cable / pin-stack clinks | AmbCableStack x4 | tricep, woodchop, raises, curls, leg press, hack squat, shrugs, calf, pull-up | every 4-9 s | our own synth (pulley whir + stack clink-clink-thunk) |
| Spotter chatter | AmbChatter x12 | any machine | every 9-20 s | Kokoro-82M (Apache 2.0), calm: "Let's go.", "One more.", "Nice set, bro.", "You got it.", "That's all you, man.", "Easy, nice and easy.", "Good rep.", "Two more, come on.", "That moved clean.", "Can I work in?", "How many sets left?", "Spot me real quick?" |

No screaming, no grunts, no yells anywhere in the set.

#### Rules in the code
- `Config.HallAmbience` (area, bed spots, kinds with gap ranges and machine-name patterns) and `StarterPlayerScripts.HallAmbienceClient`.
- One-shots pick a real machine by name (Gym.Machines, ProGym.ProMachines, ProGym.Machines), so they follow any layout change; a machine within 9 studs of any player is skipped (no phantom sounds on your own machine).
- Runs only while the camera is inside the hall box (-45..160, -95..2); loops fade in/out over 2 / 1.5 s.
- Everything is in the **Ambience** SoundGroup (Audio GROUP_VOLUME 0.75, follows the effects slider). Audio.Duck and Audio.Muffle now include Ambience, so cutscenes / Body Alter quiet it with the gym sounds.
- Backup: ServerStorage.SoundBackups.HallAmbience_Before14Dec (Config.Sounds + Audio before).

#### Files
`GYM ARC/Audio/hall_ambience_2026-12-14/`: make_ambience.py (run with the Kokoro venv python + models folder), out/*.ogg, listen.html (every take with LUFS/peak), ids.json, HallAmbience.luau, HallAmbienceClient.luau.
Uploads: Studio MCP open_cloud_invoke POST /assets/v1/assets as group 33151111 (no Chrome needed; the vault folder is approved).

#### Levels (measured in Studio Play, each clip alone; peak x Volume x group)
| Sound | Measured peak | First volume -> level | Final volume -> level |
|---|---|---|---|
| Clank (player's own rep, reference) | 434 | 0.22 x 0.9 = 86 | - |
| AmbPlateClank | 272 | 0.45 -> 92 (too loud) | 0.2 -> 41 |
| AmbDumbbellRack | 260 | 0.5 -> 98 | 0.19 -> 37 |
| AmbBarbellDrop | 417 | 0.5 -> 157 | 0.16 -> 50 |
| AmbCableStack | 182 | 0.5 -> 68 | 0.26 -> 35 |
| AmbChatter | 160 | 0.6 -> 72 | 0.25 -> 30 |
| AmbHallBed (average, not peak) | 45 | 0.6 -> 20 | 0.7 -> 24 (hall music now ~61) |
| AmbTreadmill (average) | 98 | 0.16 -> 12 | same |

One-shots are ~6-9 dB under your own rep clank at their nearest, then fade with distance. In 40 s of Play: 30 one-shots (11 plate, 8 dumbbell, 5 cable, 3 drop, 3 chatter), 11-93 studs from the camera: a busy gym at a chill level.


#### v2 (14 Dec, owner correction): sounds come from people training
Owner: the plate clanks, dumbbells, barbell drops, cable stacks and treadmill "are from npcs and players that are lifting and exercising". v1 played them at random empty machines and ran a fake treadmill: **removed**.
- **Set end** (HallAmbienceClient watches every hall machine's `Reps` attribute, which MachineService bumps for NPC regulars and players alike): a lifter with 3+ reps and no rep for 2.6 s, or who steps off, puts the weight down. The sound depends on the machine: deadlift/row = AmbBarbellDrop; squat, bench, incline, overhead press, hip thrust, shrugs, hack squat, leg press = AmbPlateClank; dumbbell spots = AmbDumbbellRack; stack/cable machines = AmbCableStack. Pull-up, dip, leg raise, crunch and treadmill = nothing new. Your own machine keeps MachineClient's sounds.
- Every rep's clank (and the treadmill belt and steps) was already played for every lifter by MachineClient; unchanged.
- **Chatter** comes from an NPC regular's head, only when he stands within 14 studs of someone lifting or within 6 of another regular (talking), every 9-20 s. Never from a player.
- **Murmur bed** volume = 0.7 x (0.3 + 0.07 x people in the hall), so an empty hall is quiet and a full one buzzes.
- Config.Sounds AmbTreadmill removed. Backup of v1: ServerStorage.SoundBackups.HallAmbience_v1.
- Studio Play (v3866), 60 s with 5 NPCs on machines: 8 set-end plate clanks at the bench, squat rack and hack squat they were using; 2 chatter lines from Onyx beside a lifter; bed at 0.65 (12 people). No errors from these scripts.
- How busy it sounds now depends on how many regulars are training. If the hall still feels empty, add NPC regulars or shorten their rests; don't add fake sounds.

#### Status
- Saved v3853 (install) and v3855 (levels). Studio Play checked: all 30 ids load, the loops start in the hall, one-shots fire at machines, no errors. Not published.
- All 30 uploads Approved: 3 checked by id, first and last included (moderationResult).
- **Not heard by a person yet:** the owner should walk the hall in Studio Play with sound on (phone speaker too). Easy knobs: Config.Sounds Amb* `volume`, Config.HallAmbience `gap` (more or fewer one-shots), Audio GROUP_VOLUME.Ambience (all at once).
- Separate from this job: the place still has `ScreamClient` + "screams" in Audio's others-sounds comment. The owner disliked Silver's Gym's screaming, so check whether GYM ARC's own lift screams should go.

## 2026-12-15 GYM ARC - Chrome bars

### GYM ARC: Silver's-style chrome bars (v4052)

Owner: "make the bars look like silvers gym chrome bars". Checked in Edit with the hall's Play lighting (A: Ambient #362E26, exp -0.03, envSpec 0.5, warm grade) and the phone values (Ambient 188,174,154, exp +0.25). Not Play-tested, not published.

#### Why the bars glowed
- In Play every barbell is drawn by PlateClient from the template `GymAssets.BarMeshes.T1` (GYM BAR); the plain `Bar` part is hidden.
- T1 had metalness 1 and a near-white tint (#E2E6EA sleeve).
- Roblox metal indoors mirrors the hazy sky, so it renders flat cream-white at ANY tint. Even #4E545E metal came out near-white.
- **Dielectric + baked reflection bands is what reads as chrome here.** Lowering EnvironmentSpecularScale did not fix it.

#### What changed
- **T1 template** (all player barbells; bought bars T2-T6 untouched):
  - colour map = baked chrome bands (`Art/Bars/chrome/build_chrome_bands.py`: per quarter turn a dark floor reflection, mid band, one hot streak, a thin second streak; the lathe UVs wrap 4x);
  - metalness off; roughness 0.20 polish / 0.32 on the knurl bands (the knurl normal map stays);
  - sleeve and end cap a step brighter, thin dark seams at the collar joint and end cap.
- **50 plain bars** (barbells in Edit, pull-up, dips, leg raise, hip thrust, cable handles) are now chrome MeshParts (clones of T1.Shaft with the same name, size, CFrame and attributes). The old Parts are in `ServerStorage.Backup_ChromeBars15Dec`.
- **Rack and bench chrome** (rack rails, J-hooks, safety arms, horns, crunch-bench loads, chrome dumbbell heads/handles in the hall) moved from GA_Chrome to the new `GA_ChromeGloss`, #464B53, satin steel. Lockers, dumbbell-rack handles and decor were not touched. GA_Chrome itself is unchanged.
- **Undo:** `Art/Bars/chrome/ChromeApply.luau` (MODE "UNDO"). Old values are in `PreChrome*` attributes.

Screenshots: `Screenshots/chrome_bars_2026-12-15/` (before_bench_glowing, after_bench_chrome, after_rack, after_rack_phone_values, after_pullup).

#### Not done
- Not checked in Play or on a real phone at graphics 1. The phone values were previewed in Edit only.
- The rack-mesh `Chrome` part (one mesh for all rails) can't take a SurfaceAppearance, so it is satin steel, not banded chrome.
- No EZ bar exists in the hall.
- VIP black chrome is the lifting session's job.

## 2026-12-15 GYM ARC - Hall relayout by zone

### GYM ARC: main hall re-laid by zone, 2 bugs fixed (v4042)

Owner (after v4030/v4034): "there is a bug. and also the machines are still so random". Checked in Edit only, not Play-tested, not published. Plan: `Screenshots/relayout_2026-12-15/plan_top.png`.

#### Bug 1: black shadow blobs on the floor
- **Cause:** the lighting session's baked contact-shadow decals (`Gym.BakedLighting.StationPools`: Contact_/Foot_/Pool_ parts) were placed once at the machines' old positions.
  - When machines were cut (v4030) or moved, the decals stayed behind as dark rectangles on the empty floor.
  - 71 pieces were orphans: the squat rack x71, pro squat rack x139, pro treadmills x102/112, and an old ProDumbbellRack (x79-93 at the mirror wall).
- **Fix:**
  - The orphans moved to `ServerStorage.Backup_Relayout15Dec.OrphanPools`.
  - Every remaining pool is bound to its machine and moves with it.
  - The 16 copies from v4030 got their own pools (62 pieces).

#### Bug 2: bars render as flat glowing white tubes
- **Cause:** the bars are Metal parts (GA_Knurl / GA_BrushedMetal). In this hall's lighting, Metal reflects the bright environment and renders near-white whatever its colour; even a #6A7078 Metal bar came out white.
- **Fix:** the 50 hall bars are now SmoothPlastic #484C53, satin steel-grey. Old values are in the `PreBarMat` / `PreBarMV` / `PreBarColor` attributes.
- **Handed to the lighting session:** the environment-specular blow-out, since other Metal parts are affected too.

#### New layout (2 per exercise kept; starter + Pro of the same exercise sit side by side)

| Zone | Where | Rows |
|---|---|---|
| Body-weight | west front, x -94..-58 | pull-ups x4 (z 12, facing the glass); dips x2 + hanging leg raise x2 (z -1); crunch x4 (z -14, all facing the same way; the Pro crunch was turned to match) |
| Chest | west, x -77..-50 | incline x4 (z -24); flat x4 (z -46); equal 9-stud spacing |
| Back / shoulders | FreeWeights mat, x -13/-25/-37 | one column per exercise: deadlift x4, barbell row x4, overhead press x4 (z -39..-75) |
| Arms / cables | Power mat, x 15/28/41/54 | z -30 bicep x2 + tricep x2; z -44 lateral raise x2 + reverse fly x2; z -58 woodchop x2 + shrugs x2 |
| Legs | Power back + Machines mat | squat racks x4 on the old oak-platform spots (z -71; the oak slabs are hidden because the rack mesh has its own oak platform); plate trees behind; leg press x4 (z -31); hack squat x4 (z -51); leg curl x2, calf raise x2, hip thrust x2 (z -70) |
| Cardio | cardio mat | treadmills x4 together (x 72-103.5); bikes and rowers unchanged |
| Dumbbells | west wing | unchanged |

- **Big overhead press:** the odd 11x9 one was replaced by a clone of the standard one, so both overhead presses are the same size. The original is in the backup.
- **Plate tree:** the west one moved 4 studs to clear the overhead-press column.
- **Undo:**
  - `ServerStorage.Backup_Relayout15Dec` has copies of all machine folders, Cardio, StationPools and Zones from before the move.
  - Each moved machine keeps its old pivot in `RL15From`.
  - The oak slabs keep their old transparency in `PreRelayT`.
- **Not done:**
  - Plates leaning on rack pegs are part of the machine models (used for load visuals). I left them alone.
  - The NPC Marcus still stands at the hack squat (x92); he was already there before this change.

## 2026-12-15 GYM ARC - Item 15 map depth (alley door, ALL SERVERS boards, posters)

### Item 15: cheap map depth (15 Dec 2026, saved v4096)
Replan asked for this (Silver's study, section 11 item 15; screenshots s74, s82). It was built in Edit only: no playtest, not published.
Files: `GYM ARC/Art/Item15/`. The kit script is `build_item15.py`, the placement script is `Item15Build.luau`, and the posters are made by `make_posters.py`.

#### What was built
- **Fire exit with a view-only alley** in the wing's west wall, in the bay between the pilasters at z -54 and -65, under "NEVER SKIP LEG DAY".
  - Steel double doors stand open outward, with push bars and a small EXIT sign.
  - Beyond the doors is a 3D foreground: a step, cones, trash bags, puddles, a drainpipe and three chore-litter meshes (decor only, not cleanable).
  - Behind that is the Gemini night-alley painting (`src/alley.jpg`, no people): a self-lit SurfaceGui 23 x 23 studs, with its horizon at eye height.
  - The whole alley sits in a closed brick box outside the wall, which reads as a brick annex from the park.
  - An invisible blocker stands in the doorway, so the alley is view-only.
- **"// ALL SERVERS" boards** sit on the wall pilasters: Strongest and Biggest flank the door, and Tallest is on the pilaster at z -14.
  - Each board is a carbon frame with one clipped corner, an ember line and an LED light bar.
  - The panels are clones of the Starter Gym's LeaderboardPanel, so WorldBoardsClient fills them with the existing all-server data.
  - Rows 1-3 have gold, silver and bronze rank chips.
- **Posters:** 5 BOSSES, FARMER'S WALK and BOULDER DRAG hang on the back of the arm room's marble wall, which faces the dumbbell floor.
  - The art is Gemini product shots with no people, in the LOADLINE layout.
  - A fourth poster (arm hall, "TOP 10 DAILY", 78347313277817) is uploaded but not hung yet.
- **Litter (item 4):** already exists. ChoreService spawns cans, cups, wrappers and puddles, so nothing new was added.
- **Fix:** hall table 07 stood in front of the arm leaderboards. It moved to (-116.5, 12.5), and `ArmTable/ArmHallBuild.luau` was updated to match.

#### Ids
| Asset | Id |
|---|---|
| Kit (r1) | 73438188295422 |
| Atlas: board | 98866495919226 |
| Atlas: poster | 110605572716507 |
| Atlas: door | 107670659522690 |
| Atlas: alley | 113720002066867 |
| Alley painting | 137603561635058 |
| Poster: boulder | 129502568390132 |
| Poster: farmers | 112857775503257 |
| Poster: bosses | 80793751517563 |
| Poster: arm hall | 78347313277817 |

#### Changes and undo
- **Cut wall pieces:** LeftWall, Wainscot, WainscotCap, Skirting and WestPlinth were cut. The originals and the exterior pilaster at z -57 are kept in `ServerStorage.Item15_Before15Dec`.
- **Moved:** the park lamp moved 3.5 studs west.

#### Not checked
- Play mode, the boards filled with live data, and phone.
- The existing "WE'RE ALL GONNA MAKE IT" poster in the wing shows a shirtless figure. That is a moderation risk under the 15 Dec rule. It was not touched; it needs a decision.

## 2026-12-15 GYM ARC - Machines equalized per exercise

### GYM ARC: machines equalized per exercise (v4030)

Asked by the Replan session for the owner: every exercise in the main hall now has **2 stations**. Checked in Edit only, not Play-tested, not published.

The Replan session's counts included the separate Town gyms (MembersGym, VipGym), which keep 1 of each and were left alone. The real main-hall counts were already 2 for most starter lifts.

| Change | Exercises | Count |
|---|---|---|
| Cut | SquatRack (middle, x71), Treadmill (x70) | 3 -> 2 |
| Cut | ProSquatRack (x139) | 3 -> 2 |
| Cut | ProTreadmill (x102, x112) | 4 -> 2 |
| Added | BicepCurl, CableWoodchop, LateralRaise, ReverseFly, TricepPushdown (new row behind, z -67) | 1 -> 2 |
| Added | Shrugs, HipThrust, LegCurl, CalfRaise (new row in front, z -17; CalfRaise at x82 because the NPC Onyx stands at x52) | 1 -> 2 |
| Added | Dips, HangingLegRaise, ProPullUpBar, ProCrunchBench (new body-weight row, z -11) | 1 -> 2 |
| Added | ProInclineBench (bench row, x -41), ProOverheadPress (-25,-40), ProBarbellRow (-13,-39), filling the barbell grid | 1 -> 2 |

- **Unchanged:** the dumbbell spots (DBCurl 14 spots, ProDBCurl 8). They are a rack line, not machines.
- **Copies:** clones of the live models with all their attributes, marked `Eq15Added`.
- **Cuts:** moved to `ServerStorage.Backup_Equalize15Dec`, with their old parent in `Eq15From`.
- **Undo:** move the backups back and destroy the `Eq15Added` models.
- **Placement:** checked against every machine's bounds (3-stud clearance), the walkways and solid parts.

## 2026-12-15 GYM ARC - Material pass (main gym)

### GYM ARC: material pass (main gym), 15 Dec

Part of the late-night premium look (see [[2026-12-14 Progression replan]], "The look of World 1"). Skill: roblox-custom-textures. Saved as v4006. Not published.

#### Study
- MaterialService already has about 60 of our variants (`GA_*`).
- The big surfaces of the main gym already carry them: TrainingRubber floor, CeilingMatte, RoofMembrane, StandingSeam cladding, CharcoalBrick / DarkBrick walls, PowderCoat / PaintedSteel beams.
- The machines are fully PBR: PaintedSteel frames, BrushedMetal, Vinyl pads, RubberGrain, TreadPlate, Knurl.
- So no new texture maps were needed. The gaps were smaller untextured parts, broken variant pairings, the flat zone mats and the walkway spine.

#### Changes
Scope: `Gym`, `Town.MembersGym`, `Town.VipGym`, `ProGym`.

1. **Rule sweep: 1,098 parts.** Every part was skipped if it already had a variant, transparency, reflectance (glossy plates), a texture, a SurfaceAppearance, a gui or a decal, or sat in Xmas / sign / poster folders.

   | From | To | Parts |
   |---|---|---|
   | Dark Metal | GA_PowderCoat | 538 |
   | Light Metal | GA_BrushedMetal | 64 |
   | DiamondPlate | Metal + GA_TreadPlate | 74 |
   | DiamondPlate, near-black | Metal + GA_PowderCoat | 64 |
   | Small Rubber | GA_RubberGrain | 247 |
   | Wood | GA_Walnut | 78 |
   | Concrete | GA_CastConcrete | 14 |
   | Leather | GA_Vinyl | 11 |
   | Fabric | GA_Canvas | 3 |
   | WoodPlanks | GA_PlatformOak | 1 |
   | Slate | GA_CharcoalStone | 2 |
   | Brick | GA_DarkBrick | 2 |

   A dark SmoothPlastic → powder-coat rule was tried and reverted: it hit bench holes, plant pots and marker parts.
2. **Base mismatch fix: 63 parts.** They were SmoothPlastic with GA_BrushedMetal (a Metal variant), so the variant never rendered: cable tower selector rods, the DB curl edges, the hack squat toe lips. They are now Metal.
3. **Zone mats (4, colour #34322f kept): plain Rubber → GA_TrainingRubber.** GA_GymRubberTile turned them near-black (`zonemat_gymrubbertile_black.jpg`). TrainingRubber reads as warm dark rubber tiles next to the floor.
4. **Walkway spine → GA_PolishedConcrete** (queued item).

#### Undo
- `require(ServerStorage.Tools.MatPass15Dec).Undo()` puts every part back.
- The old material and variant are in the attributes `MP15_Mat` / `MP15_MV`: 1,166 parts.

#### Checked / not checked
- Checked: Edit shots of the bench area, platforms, leg presses, zone mat and spine (`Screenshots/matpass_2026-12-15/`).
- Not checked: graphics level 1 in Play (the zone mats use the floor's own variant, which was fine at g1 before), and a phone screenshot.
- Not in scope:
  - colours: grey machine frames vs "matte black" and the gold floor lines are the power-rack / gold-cut step;
  - Town streets, backdrops and Christmas decor.

## 2026-12-15 GYM ARC - Mesh text fix and Arm Wrestling Hall

### GYM ARC: mesh-text fix (v4054) + Arm Wrestling Hall (v4060)

Checked in Edit only. Not published.

#### Mesh text broke into shards at low graphics
- **Cause:** RenderFidelity Automatic decimates small text meshes at low quality, so the text broke into floating triangles.
- **Swapped to SurfaceGui text:**
  - CoachDexShop weight-rail labels (25 / 10 / 35 / 5 LB);
  - COLD DRINKS;
  - the GYM ARC logo plate;
  - the ARM WRESTLING gantry sign (Montserrat).
  - The old meshes are hidden (`PreTxtT` attribute), with copies in `ServerStorage.Backup_MeshText15Dec`.
- **Precise on logos:** 115 logo/label meshes are set to RenderFidelity Precise, about 19k tris in total (`PreRF` attribute holds the old value).

#### Arm Wrestling Hall
- **Table kit:** `Art/ArmTable/` holds the Gemini sheet + spec, `build_armtable.py`, and `ArmTable.glb` (asset 102616388128493, stored as `ServerStorage.GymAssets.ArmHallKit`).
  - The sheet wins over the spec: the table is 5.14 x 2.96 with the top at 3.2.
  - Silhouette IoU against the sheet: end 0.92, long side 0.87, stool 0.76 (the sheet draws the stool in perspective).
  - Tris: table ~5.7k, stool ~2.1k. The backface check is clean apart from the thin closed stitch tubes.
- **Review:** a blind Gemini review gave the Blender render 6.5/10. The shape fixes are done; the material notes are handled by the Studio variants. There is no Studio-shot re-review yet, so the 8/10 loop is still open.
- **Placement:** `Art/ArmTable/ArmHallBuild.luau` builds `Gym.Facility.ArmRoom.Hall15Dec`:
  - 7 tables, each with 2 stools, a mat, a warm pendant lamp with a SpotLight, and "01-07" number plates as SurfaceGui text;
  - a wood floor extension for the south row;
  - crowd rails on both long edges of the stage, 2 stage lamps, and a MAIN STAGE riser sign.
- **Arm-ladder contract:** every table is a copy of `Workspace.ArmWrestleTable` (Top, Stool1/Stool2 + ArmWrestlePrompt, tag ArmWrestleTable) with ArmTable / HallTable / TableId and the ArmHallTable tag. The stage table has `Stage = true`.
- **Undo:** destroy `Hall15Dec` and remove `Stage` from `Workspace.ArmWrestleTable`.
- **Space:** the ArmRoom is small, so aisles are about 2-3 studs. A bigger room would allow 8-12 tables.

#### Arm table 8/10 loop (15 Dec, saved v4088)
Owner: "we need 8/10 target for table". Each round was a blind Gemini review in a fresh temporary chat, rating in-Studio shots only (`Art/ArmTable/gate/studio_r*_hero/close.jpg`).

| Round | Change | Score |
|---|---|---|
| r1-r4 | geometry passes (sheet shape, rings not hulls, darker amber) | 5.5 / 4.5 / 5.5 / 5.5 |
| r5 | rounded 2-segment bevels, thin piping; tiled PBR SurfaceAppearance failed (camo, TexturePack 429), so plain materials | 4.5 |
| r6 | slimmer legs and braces, hourglass knurled grips, thicker dished stool seat, dark seams, lamp 1.6 -> 0.9 | 5.5 |
| r7 | Gemini paintover (`gate/gemini_paintover_r6.png`) colours: black satin pads, gunmetal frame | 5 |
| r8 | baked colour + AO atlas per group (`tex/atlas_table/stool/mat.png`), one SurfaceAppearance each | 5.5 |
| r9 | NEW APPROACH (Replan): ChatGPT recipe (WAF ratios, palette, roughness) + paintover (gate/chatgpt_paintover_r9 in chat "Design Guide"); inflated bulging pads with seam welt, touch pads 2x elbow pad height, straight rubber pegs + silver collars, thin silver mount plates, triangular gussets, square rubber feet; baked colour+normal+roughness+metal atlases; colour x0.5 | 5.5 (owner: "thats good enough") |

- **Result:** NOT at 8. Blind scores plateaued at 4.5-5.5. r8 is clearly the best and is saved (v4088).
- **Asset ids:**
  - kit r7: 75031922391401
  - atlases: table 138047693569263, stool 97519263095130, mat 113944017607860
- **Contract re-checked:** 7 hall tables OK; the stage table has Stage=true and no BullyTable tag. 0 MainBase.
- **Pre-save:** RestoreTemplates returned false ("StageMeshBackup is not a valid member of ReplicatedStorage.Shared.Config"). Reported, not fixed.
- **Not done:** a baked normal atlas (bevels, stitches, leather grain), and judging in Play at max graphics. Lessons are in the skill.

#### 15 Dec, r9 accepted
- Owner accepted r9 ("thats good enough") after blind Gemini 5.5. Saved v4100. Kit asset 118821867318722 (ServerStorage.GymAssets.ArmHallKit), hall rebuilt by `Art/ArmTable/ArmHallBuild.luau`.
- Gemini r9 top asks: grained matte top + recessed brass perimeter trim; firmer tailored pad walls with twin stitch, bolted mount plates; stools read detached and low-effort.
- Lesson: the recipe palette (#30-#41) rendered light beige under the warm hall lamps; the colour atlas needed x0.5 (silver parts too) to read as the paintover. Judge colours in the target room, not from hex.

#### 16 Dec - Table z-fighting fixed (saved v4172)
- Owner: "the arm wrestling tables have overlapping /flickering parts".
- Cause: faces within 0.004-0.016 studs of the tabletop:
  - mount plates 0.016 above the top;
  - peg flanges 0.004-0.012;
  - the grey centre line 0.004;
  - the side badge 0.005 proud of its plate.
- Fix on all 7 hall tables (`Hall15Dec.ArmTable_0x.Visual`) and on `GymAssets.ArmHallKit`:
  - Mount grows 0.04 upward (now 0.056 proud);
  - Pad/Piping/Stitch/Collar/Grip/Bolt +0.04;
  - the centre line is a 0.03 raised strip;
  - Plate narrowed 0.03 so the Badge stands 0.02 proud.
- `build_armtable.py` carries the same offsets for the next rebuild.
- Unchanged: the HallTable/Top contract parts, TopMesh and the gantry.
- Backups: `Backup_Levels15Dec.ArmHallKit_preZfix16Dec` and `Hall15Dec_preZfix16Dec`.
- The BullyTable story tables are not r9 meshes and were not touched.

## 2026-12-15 GYM ARC - North Star lift VFX v2 (3 layers)

### North Star lift VFX v2: 3 layers, quality over quantity (15 Dec 2026)

Owner: "we need to redo the north star aura lifting vfx, theyre overstimulating and dont feel satisfying and it looks like we overdid it in a bad quality way". Saved **v4045**, not published. Backup: `ServerStorage.NorthStarLift_Before15Dec` (LiftKits.NorthStar, LiftFX, NorthStarFX, NorthStarBig as they were).

#### Before (v1, 8 Dec), per rep
star flash card + flare sprite + floor ring + 6 spark streaks + wings burst (Big.Burst / FireRep) + serpent surge + Polaris compass UNLEASH every 2.5 s while lifting; crits added crack + spikes + bits + roar; set end an emblem pop; idle auto-burst every 9 s. Kid sim: **5 flashes in 1 s (photosensitivity FAIL)**, 2.5 s overload per set (median kid), 7.6 s worst (age 5-6).

#### After (v2): 3 layers
| Layer | When | What | Time |
|---|---|---|---|
| 1 IDLE | always | NorthStarFX alone: glints 14->6/s, feet embers 8->3/s, idle red floor ring 40% quieter, no hand trails, **no 9 s auto-burst**. Compass + serpent stay resting (nothing fires Big.OnRep any more). | continuous |
| 2 REP | each lockout (yours) | small white-gold impact at the feet (0.1 s), then ONE champagne-gold floor ring, 70%->120% with a fast ease-out, fades. Builds over the set: 7 -> 8.4 studs (~20%) and brighter from rep 1 to rep 8. Body light ticks up. | 0.25 s |
| 3 RELEASE | set end (LiftFX.Steam -> Kit.Finish) + crit (Kit.Critical) | white-gold impact flash (0.14 s), gold shockwave ring, the ice North Star sigil unfolds (~0.18 s) and turns 25 deg then dissolves, 8 gold sparks arc out low and fall, warm floor bloom, body light flash. No crack/spikes/emblem/flare card/camera kick. | 0.7 s |
PR / pump 100% / equip still fire `handle:Burst()` (the compass unleash) = the rare big moment.

All on the floor or below the waist (never face, bar or HUD). Own textures only (NorthStarFX ground ring, sigil, bloom); no flipbooks. Colours: gold #FFD078, ice #B5E8FF, red stays in the idle. Perks unchanged (VFX only).

#### Code
- `LiftKits.NorthStar` rewritten (v2 header in the module). Exposes Kit.Rep / Kit.Critical / **Kit.Finish**; returns true so LiftFX's default rep pop, setCritical and setFinish never stack under it.
- `LiftFX.Steam`: a kit's `Finish` may own the set end (falls back to setFinish).
- `NorthStarFX`: rig attribute `Owner` (kit finds the body light), rates, no auto-burst, hand trails off, quieter floor ring.
- Gotchas: a UIStroke vanishes on a Frame with BackgroundTransparency 1 (used an image ring instead); a SurfaceGui ZOffset hid the plate under NorthStarFX's floor glow; in Edit, new parts don't render until nudged (Play is fine).

#### Checks
- Overstim kid sim (`Calc/northstar_lift_overstim.py`): v2 = 2 flashes/s max (pass), 0 s overload median, 0.8 s worst. Estimated weights: a model, not a kid.
- Blind fresh-chat ChatGPT reviews: v2a **6/10** (clean 8.5, not overstimulating 9, "generic glowing circles"), v2b with the sigil release **6.5/10** (cleanliness 8.5, rep 7). Its last fixes (timing, sizes, quieter idle ring) are in v4045, not re-rated (one-pass rule). **Target 8 not reached.**
- Not checked: Play-test in the dark gym, phone size, graphics 1 (Edit only, daylight).

#### Next (to reach 8+)
A dedicated North Star 8-point star texture (white-hot core, ice edges, thin gold trim) for the release centrepiece, replacing the busy sigil; a tapered champagne ribbon with 2-3 ice glints per orbit for the idle.

## 2026-12-15 GYM ARC - Plates satin rubber

### GYM ARC: plates in satin dark-grey rubber (v4034)

Owner note (via Replan): Silver's Gym plates are dark-dark grey, not pure black, with a matte-satin rubber finish, grainy roughness, lighter wear on the rim and lettering, and coloured plates deepened, not glossy.

Script: `Art/Plates/free/free_tex_satin.py` (derived from `free_tex.py`). Output: `Art/Plates/free/tex_satin/`. Meshes unchanged, no LOD. Only the colour and roughness maps of the 5 bumpers (45/35/25/10/100) changed; normal and metal maps unchanged. The steel 5 is unchanged.

| | Before | After |
|---|---|---|
| Rubber base | #212327 (33,35,39) | #2A2B2F; face measures RGB 38-43 |
| Rubber roughness | 0.82, faint variation | 0.74 mean, grain std 0.04 (crumb 0.30 + grain 0.16 + blot 0.12) |
| Rim / edge | +10% lighter, roughness -0.18 | +10% plus up to +18% blotchy wear; roughness -0.22 (the soft highlight) |
| Raised "GYM ARC" letters | flat #BFC3C8 | #BFC3C8 x (0.86 + crumb), so they read as worn |
| Colour code ring / label | code x0.85 (ring), x1 (label); ring roughness 0.6 | x0.72 / x0.8 (deeper); ring roughness 0.7 |

- **New image ids:**

  | Plate | Colour | Roughness |
  |---|---|---|
  | 45 | 129502842102609 | 127615106285752 |
  | 35 | 91154598424832 | 127027248799543 |
  | 25 | 86486306093709 | 109326186415519 |
  | 10 | 106592181689073 | 93314896208138 |
  | 100 | 125739736787627 | 88426550814720 |

- **Applied:** to 165 SurfaceAppearances across the game, including the templates. The old ids are in the `PreSatC` / `PreSatR` attributes for undo.
- **Checked:** Edit close-ups of a plate tree and a bench (`Screenshots/plates_satin_2026-12-15/`).
- **Not checked:** Play, phone, and outside review.

## 2026-12-15 GYM ARC - Rack, gold cut, ducts, skirting, landmark

### GYM ARC: power rack, gold cut, zones/ducts/skirting, landmark (15 Dec)

Map restyle steps 1-3 toward the late-night premium look ([[2026-12-14 Progression replan]]). Saved as v4014. Not published, not Play-tested. Shots: `Screenshots/restyle_2026-12-15/`.

#### 1. Power rack + gold cut
- **Power rack** (`Art/PowerRack/build_rack.py`, mesh 98942449809438, 9.2k tris), on all 9 SquatRack / ProSquatRack machines.
  - Rack: 3x3 uprights with hole ladders, top crossmembers, a chrome pull-up bar, J-hooks with UHMW, pipe safeties with pins, two plate pegs, bolted joints, gusseted floor runners with rubber feet, and a GYM ARC badge.
  - Platform: oak centre boards and rubber side mats in a steel edge frame.
  - Kit: `GymAssets.PowerRack`; each machine has a `RackMesh`.
  - The live Bar, plates, NumberFace and SpotPoints are untouched. The old parts are hidden (attribute `PreRackT`), including the Platform model's Base and the old remodel mesh with its yellow caps.
  - Not reviewed: Chrome kept disconnecting, so there is no ChatGPT sheet and no review. Built to a commercial 3x3 rack spec.
- **Gold cut: 505 parts** (old colour in `MP15G_Color`).

  | Parts | New colour |
  |---|---|
  | Machine brass hardware (J-hooks, rails, selector rods, handles, caps) | steel #6B7078 |
  | Overhead-press gold holes | black |
  | Caps and keys | charcoal #1C1E21 |
  | Stitches | #7A7D83 |
  | Zone and dumbbell-spot floor edges (the gold lines) | #4A4F56 |
  | Mirror, print and mural frames, panel trims, inlays, LED strip casings | charcoal #2A2C30 |

  - Kept as the one warm accent or as content: sign lettering and lips, the record board, Coach Dex's sign, the PR bell, the title belt and goal plinth, the champion emblem and crown, VIP marble veins, yellow weight plates, and Christmas decor (gone 27 Dec).
- **Matte black frames:** 633 machine frame parts went from grey (#34363b etc.) to #26282C.

#### 2. Zones, ducts, skirting
- **Zones:** mats on GA_TrainingRubber (material pass), and gold edges now calm grey.
- **Ducts:** the 6 box ducts became 42 round spiral-duct segments (`Art/Ducts/build_duct.py`, mesh 91227938124590).
  - Each segment has seams, joint flanges and a hanger band with threaded rods; a drop diffuser sits on every other segment.
  - Matte black. Folder `Gym.Ducts15Dec`; the old box ducts are hidden (`PreDuctT`).
- **Skirting:** a black rubber cove base, 0.45 tall, 18 runs, about 500 studs, on wall faces found by raycasts from inside (`Gym.Skirting15Dec`).

#### 3. Landmark: "The ARC"
- A suspended halo over the spine at (0,16,-40), the first thing seen from spawn (`Art/Landmark/build_halo.py`, mesh 88397041109898, 3.4k tris).
- A 16-stud black-steel ring with a white LED channel underneath and a thin brass inner band.
- A double-sided black crest with a brass rim and "GYM ARC" in brass (SurfaceGui), hung from the ceiling by cables. Folder `Gym.ArcHalo`.

#### Undo
`require(ServerStorage.Tools.MatPass15Dec)` gives `.UndoRack()`, `.UndoGold()`, `.UndoDucts()`, `.UndoSkirting()`, `.UndoHalo()` and `.Undo()` (materials).

#### Not done / not checked
- No outside review of the rack and halo (Chrome kept disconnecting).
- No graphics-1 check in Play, and no phone check.
- The white barbell (the live Bar) was left to the lifting-visuals session.

#### Phone colour lift (v4016, lighting session request)
- The lighting session saw near-black silhouettes on phones at graphics 1.
- The benches have no SurfaceAppearance (MaterialVariant meshes coloured by the part), so I lifted the part colours to the phone-safe targets:
  - frames #34373C: bench + rack `Frame`, and the 633 machine frames from the gold-cut step (were #26282C);
  - pads #2A2C30.
- 678 parts plus the kits.

#### Floor tone (lighting session: a blind review flagged brown in the wide floor shots)
- The 4 ZoneMats and the dumbbell-zone RubberMat went from warm brown #34322f to neutral #313338 on GA_TrainingRubber (old values are in `MP15G_Color` / `MP15_*`).
- The oak floors (arm room, showroom, rack platforms) stay brown on purpose.

#### Floor warm shift (lighting session, v4033)
- The lighting session warmed 111 hall floor parts to match Silver's lighting, including the ZoneMats and RubberMat I neutralised: red +5.5%, blue -9%, same brightness. Old values are in `S1_Color` / `S1_PhoneMidtone`.
- **Rule:** any later floor recolour gets the same small warm shift, so the floors don't drift back to cool grey.
