---
tags: [log, merged]
created: 2026-12-23
---
# 2026-12 GYM ARC Research - merged log

Short notes from 2026-12 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-12-06 Analytics funnels map

### GYM ARC analytics funnels map (6 Dec 2026)

Owner: "setup funnels if needed. u can remove overlapping funnels if there are".

**Roblox's limit:** 10 unique funnels per experience. Events for funnels past 10 are dropped, and the set is counted daily. The onboarding funnel is separate (`LogOnboardingFunnelStepEvent`). Roblox tracks the 10 most recent session ids per user per funnel, and steps 1-100. Sources: [Funnel events](https://create.roblox.com/docs/production/analytics/funnel-events), [AnalyticsService](https://create.roblox.com/docs/reference/engine/classes/AnalyticsService).

All funnel code is in `ServerScriptService.Server.Analytics` unless said otherwise.

#### Before (10 funnels + onboarding = at the limit)
| Funnel | Steps | Fires from |
|---|---|---|
| Onboarding | 01-15: joined, genetics, tutorial steps, tutorial done, goal reached, first Growth Spurt | Analytics.Joined / TutorialStep / GrowthSpurt |
| Loading | 1 joined, 2 menu / loading done, 3 playing (new players) | ActionService LoadStep, MenuClient |
| Intro | 1 intro started, 2 finished, 3 on the Flat Bench | ActionService IntroStart / IntroDone, TutorialStep |
| FirstMinutes | 1 joined, 2 bench, 3 first rep, 4 tutorial done, 5-7 goal 25/50/75%, 8 goal reached, 9 first spurt | Analytics (fmStep) |
| FirstGrowthSpurt | 1 tutorial done, 2-4 goal 25/50/75%, 5 goal reached | Analytics (spurtStep), SpurtMilestoneService |
| GrowthSpurt2 ... GrowthSpurt6 (5 funnels) | 1 previous spurt done, 2-4 goal 25/50/75%, 5 goal reached, 6 this spurt done | Analytics (nextSpurtStep) |
| Progression | 01 joined, 02-07 spurts 1-6, 08-22 alters 1-15, 23-25 Hall of Fame stars | Analytics.Progression |

#### Overlaps found
- **FirstMinutes repeated other funnels' steps.** 6 of its 9 steps are onboarding steps (01, 03, 04, 13, 14, 15). The other 3 (goal 25/50/75%) are FirstGrowthSpurt's. It was made on 29 Oct when onboarding steps 05-12 were dead; the 4 Dec rework fixed those. **Removed** (`fmStep` returns at once; `data.analytics.fm` stays unused in old saves).
- **GrowthSpurt2-6 used 5 of the 10 funnel slots** for the same 6 steps. **Merged** into one repeatable funnel, **NextGrowthSpurt** (session id `<userId>-<spurt>`, same steps, same saved progress `data.analytics.sp`). The Progression funnel still counts each spurt done.
- Fine as they are, because a shared step is an anchor and not a copy: Intro step 3 = onboarding 03; Loading step 1 = joined; FirstGrowthSpurt steps 1 and 5 = onboarding 13 and 14.
- No step fired twice: every step is saved once per player (onboarding, FirstGrowthSpurt, NextGrowthSpurt, Progression, Intro) or once per session (Loading, and the new ones).

#### Added
- **Onboarding steps 16-29 (tutorial chapter 1, appended at the end, never renumbered).** The tutorial runs to step 28 (Grow2), but the funnel stopped at the first Growth Spurt, so where players quit in chapter 1 was invisible. The steps are: 16 beat Benny, 17 trainer agency, 18 trainers, 19 to the Beach, 20 met Coral, 21 beach chest, 22 genetics, 23 inventory, 24 stats, 25 beach core, 26 beach legs, 27 beach back, 28 Growth Spurt 2 bar full, 29 Growth Spurt 2 (tutorial done). They count only for players who logged 15.
- **Store** (one session per visit; reopening within 30 s continues the visit):
  1. Store opened (StoreClient open)
  2. Item tapped (a card tapped)
  3. Buy tapped (the Robux prompt)
  4. Bought (MonetizationService's receipt / pass, via `Analytics.ProductBought`, only after step 3 in that visit)
- **PlateShop**:
  1. PLATE SHOP opened (PlateForgeUI)
  2. BUY tapped
  3. Plate tier bought (PumpShopService)
- **Advent** (one session per UTC day):
  1. Calendar opened (AdventClient openWindow)
  2. Day claimed (AdventService claimDay)
  3. Rewards / cane shop tab opened
  4. Reward bought (AdventService buy)

  Steps 2-4 only after the calendar opened that day.

#### After (8 funnels + onboarding)
Loading, Intro, FirstGrowthSpurt, NextGrowthSpurt, Progression, Store, PlateShop, Advent. That leaves 2 free slots for the next update.

#### Custom events (unchanged)
Shop offers (`Offer_Shown_/Tapped_/Bought_<placement>`), `Product_Bought_<key>`, guides, tours, trainers, Hall of Fame, run cards, talents, Xmas (`Xmas_Advent_Claim`, `Xmas_Shop_<id>`), economy (batched per minute) and progression complete events.

#### How to read them
- Creator Dashboard > Analytics > Funnels: add tabs for Store, PlateShop, Advent and NextGrowthSpurt. The old GrowthSpurt2-6 and FirstMinutes tabs stop getting data from this update on.
- Onboarding: the 15 > 16 drop = players who grew once and left before Benny.

#### Checked (6 Dec, Studio Play, temporary data)
- Server test: Store 1-4, PlateShop 1-3 and Advent 1-4 each logged once and in order. A step sent before its funnel's step 1, or sent twice, is ignored.
- Client test (the events sent through the PlayerAction remote): Store 1, 2, 3, PlateShop 1, 2 and Advent 1, 3 logged once and in order, with 0 errors. The hook lines are in StoreClient, PlateForgeUI and AdventClient.
- Not checked: real UI taps; onboarding steps 16-29 (the test player skipped the tutorial). Look at the dashboard after the update.

## 2026-12-06 Exercise animations and lift VFX study

### Exercise animations + lift VFX study (6 Dec)

Owner, 6 Dec: "for animations i meant exercise animations like idle animation in that exercise, lifting animation, repping animation, critical animation, and put some vfx by modelling the vfx in blender with vfx animation. i didnt mean like standing idle / jumping / walking / running animation that overrides the player's avatar animations."

#### How a real lift moves (what kids recognise)
- **Setup:** you don't just start. Bench: hands find the grip, a big breath, unrack, settle over the chest. Squat: brace, small walk-out dip, chest up. Deadlift: bend down, grip, pull the slack out, then stand. Curl / raise: shake out, hands settle.
- **Between reps:** never frozen. A breath (chest up/down), a small grip re-set every few reps, eyes on the weight.
- **Tempo:** controlled down (2-3x slower than up), explosive up, and on a hard rep a **sticking point** near the top where it slows and shakes before lockout. Curls / raises: a squeeze at the top before lowering.
- **A max-effort rep (our CRITICAL):** deeper coil, everything drives at once, head back, a hold + shake at the top, then the lockout "pop".

#### How top gym games show lift + crit feedback (vault studies)
- Gym Star / Gym Monster / Power Lifters (`Research/Gym games study 2026-12-04`): reps are canned avatar animations, the feedback is numbers + a pop sound; crits are a coloured number. None model a crit effect, so a modelled shockwave is a clear step above them.
- Anime-style "power up" clips (K06 trend note): an aura around the body + a ground crack + a shockwave ring is the look kids read as "strong" ("Claude + Blender makes you tuff aura" trend).
- Our rules (K06, Lessons, roblox-vfx-reveal): one grammar = anticipation, white-hot impact, short fade; size matched to importance; frequent effects <= 0.3 s, no flash; never a spiky sunburst; a sound on frame 0; pool frequent effects; Reduced Motion = no shake.

#### Plan (moment | feel | length | who | how often)
| Moment | Feel | Length | Who sees | How often |
|---|---|---|---|---|
| Sit on a machine (setup) | "getting ready", brace | ~1.1 s | everyone near | each time you sit |
| Idle on the machine | alive, breathing, grip re-set | loop | everyone near | between reps |
| Normal rep | fast up, slow down, a short strain near the top | 0.5-1 s | everyone near | every rep |
| Heavy / low-stamina rep | sweat drops flick off + a faint power aura on the drive | <= 0.3 s | self (others: aura only) | heavy tiers |
| CRITICAL rep | explosion of power | ~0.9 s | self full; others ring + crack | ~1 in 10 |
| Set done | exhale steam | 0.6 s | self | every 10 reps |

#### VFX assets (Blender, `Art/VFX/lift_vfx.py`)
Shock ring (crested torus), ground crack (radial jagged mesh, glow core), 3 debris shards, power aura (2 flame shells), speed lines (ring of tapered blades), sweat drop. White meshes tinted in Roblox; the timing is keyframed in Blender and exported as curves the game plays (`Art/VFX/lift_vfx_curves.json` -> `Shared.VFX.LiftFX`).

## 2026-12-06 Realistic exercise form study

### Realistic exercise form study (6 Dec)

Owner, 6 Dec: "make the exercise animations look realistic cuz rn it dont look realistic".

#### How real lifts move (what makes them look right)
| Lift | Bar path | Joints | Notes |
|---|---|---|---|
| **Back squat** (bar on the upper back) | straight up and down **over the mid-foot** | hips and knees break together; hips go **back and down** to parallel or a bit below (hip at or under knee height); the shins lean ~30-35° (knees over the toes); the trunk leans as much as it takes to keep the bar over the mid-foot (high-bar ~30-40°) | feet flat, heels down the whole rep; the trunk and shin stay roughly parallel on the way down (NASM) |
| **Deadlift** (conventional) | straight up **over the mid-foot**, touching the shins | at the floor: shoulders a little in front of the bar, arms straight and vertical, hips above the knees, back ~50-60° from vertical; off the floor the **back angle holds while the knees straighten**; past the knees the hips drive through to stand tall | the bar never swings out in front (Starting Strength: "a straight vertical line over the middle of the foot") |
| **Bench press** | a slight **J**: from over the shoulders down at a diagonal to the **lower chest** (nipple line), back up and toward the face | elbows tucked **45-60° from the torso**, forearms vertical at the bottom | feet planted on the floor, wide |
| **Overhead press** | straight over the mid-foot; the head moves back so the bar passes the chin, then "through the window" to lock out over the ears | trunk leans back a few degrees at the bottom | elbows a little in front of the bar at the start |
| **Barbell row** | the bar hangs over the mid-foot, pulled to the lower ribs | bent ~45°, soft knees, elbows go back past the body | a small chest lift at the top |

**Every lift:**
- **Tempo:** lowering 2-3x slower than the push.
- **Brace:** a breath in and the chest up before the rep.
- **Sticking point:** the bar slows **just out of the bottom**:
  - bench: a hand off the chest;
  - squat: just above parallel;
  - deadlift: at the knees.

  On a hard rep it nearly stops there, then speeds up to the lockout.
- **Eyes:** on a fixed spot (squat and deadlift slightly down and forward; bench on the ceiling over the bar).

#### How Roblox gym games do it
From the vault studies of Gym League, Gym Star, Gym Monster and Power Lifters (`Research/Gym games study 2026-12-04`):
- Their reps are canned avatar clips with no real bar path. The bar is often welded to the hands at a fixed spot.
- They get no tempo change and no sticking point.

Matching the bar path and the planted feet is a clear step above them.

#### What ours did (measured 6 Dec in Edit, R15 rig, joint math run without Play)
- **Squat:**
  - the hips stayed straight over the heels;
  - the shins leaned **62°**, and the thighs only reached 62°, above parallel;
  - the trunk leaned 25°;
  - the **feet sank 0.4 studs** into the floor.
- **Deadlift:** the bar hung **1.65 studs in front of the feet** at the floor, and the hips moved forward, not back.
- **Row:** the bar hung 1.2-1.5 studs in front of the feet.
- **Rep curve:** the slow "strain" part sat right under the lockout, not at the real sticking point.

#### What we built (MachineClient real-form solver + LiftMotion)
Each lift is solved from where the BAR has to be:
- the feet are planted (leg IK to the standing ankle, with the ankle turned so the foot stays flat);
- the hips move to balance the bar;
- the hands follow the bar (arm IK).

Measured after (Edit):

| Lift | Bottom position | Bar | Feet |
|---|---|---|---|
| Squat | thighs 92° (just under parallel), shins 32°, trunk 34° | upper back within 0.1 stud of the mid-foot | 0.00 slide, flat |
| Deadlift | back 58°, hips 0.9 back; back angle held to the knees, then hips through | vertical, ±0.00 drift | 0.00 slide |
| Row | trunk 42-48° | 2.24 -> 1.59 straight over the mid-foot | 0.00 slide |
| Bench | touch 0.73 toward the feet (lower chest), elbows 48-54°, forearms 4-13° from vertical | J back over the shoulders | (floor IK, unchanged) |
| Overhead press | 7° lean back at the bottom | rack in front of the chin -> over the head | 0.01 |

Rep curve (LiftMotion):
- a 14% brace at the start (chest up, breath in), then a controlled descent;
- the drive: explosive out of the hole to 36% of the way up;
- the sticking point slows it (strain shake, head back), longer on a grind;
- then it speeds up to the lockout.
- The biggest change in any 5 ms step is 0.042 depth (no pops).

Sources:
- [NASM: biomechanics of the squat](https://blog.nasm.org/biomechanics-of-the-squat)
- [High-bar vs low-bar back squat review](https://pubmed.ncbi.nlm.nih.gov/28570490/)
- [Stronger By Science: bench bar path](https://www.strongerbyscience.com/bench-press-bar-path/)
- [Powerlifting Technique: best bench bar path](https://powerliftingtechnique.com/best-bench-press-bar-path/)
- [Starting Strength: the deadlift](https://startingstrength.com/training/the-deadlift-pushing-the-floor)
- [Bret Contreras: keys to stronger deadlifts](https://bretcontreras.com/the-keys-to-stronger-deadlifts/)
- [BarBend: deadlift shin angle](https://barbend.com/deadlift-shin-angle/)

#### Checked in Play (6 Dec, phone 705x338, temporary data)
- Pro Flat Bench: bar 2.23 -> 1.08 over the torso, touching 0.9 studs toward the feet from the lockout (the J), elbows 43° at the bottom, feet on the floor (0.000 slide).
- Gym Squat Rack (7'0" lifter): thighs 88°, trunk 36°, back bar 0.05 from the mid-foot at the bottom, feet 0.001 slide.
- Deadlift, row and OHP: Edit only so far.

## 2026-12-07 GYM ARC - Aura look study (v6, real energy not stickers)

### Aura look study (7 Dec 2026): real energy, not stickers

Back to [[00 GYM ARC Home|GYM ARC Home]] · Earlier: [[2026-10-29 GYM ARC Auras rework]], [[2026-11-06 GYM ARC - Aura VFX fix (black boxes + too much)]]

#### Why
The owner looked at the new Candy Cane aura and said "this looks so bad". Then "same with the snowflakes one too", and then "blood moon too, and every thing that look like those".

What he saw was a row of flat peppermint, snowflake and crescent discs floating behind the shoulders.

#### What was wrong (AuraVFX v5)
- **Every aura's main layer was the same thing.** The set's icon (snowflake, crescent, peppermint, star) was drawn as a billboard, spawned on the SURFACE of a box round the body, 0.4 to 0.9 studs across. From the front that reads as a band of stickers, not energy.
- **Only free Legendary and Mythic got real energy** (wisp + flame loop). **The paid Aura Pack auras (Inferno, Blood Moon, Void, Neon, Galaxy) are Epic, so they got stickers only.** The 199 R$ pack looked poorer than a free Golden. This is backwards.
- We judged the auras from still portrait renders, never moving in Play next to each other.

#### How the good ones do it
- **Gym League and the anime "power-up" look:** the energy hugs the body OUTLINE. It is a flickering flame or shell that rises from the feet, and it shows round the silhouette, never as icons in front. Players read the colour first, the motion second, and the theme last.
- **Top Roblox simulator auras (the paid ones):** stacked layers.
  - a soft coloured light on the body;
  - rising streaks or sparks;
  - 1 to 3 ribbons spiralling up round the body (Trails on orbiting attachments);
  - a few small themed bits at different depths, some in front and some behind;
  - on the top ones, small 3D objects orbiting.

  The theme icon is a seasoning, never the main course.
- **Seasonal auras** (Christmas candy, ice): the same energy base in the event colours (red + white, ice blue + white). The theme comes from the ribbon colours and a few small 3D or tiny motes, never from big flat icons.
- **Rule from both:** an aura makes the character look stronger and must never hide it. The face stays clear, and the body shape reads from the front, back and side.

#### Our rules for v6 (one shared builder, every aura)
| Level | Who | Layers |
|---|---|---|
| L1 | Common, Uncommon, Rare (free) | body glow (PointLight in the torso, aura colour) + rising spark streaks (varied depth, volume) + a few tiny theme motes at varied depths |
| L2 | Epic, Legendary (free) | L1 + **energy shell**: the flame-loop flipbook on limb attachments, behind the body, outlining the silhouette |
| L3 | **paid** (Aura Pack, VIP), **limited**, **event** (xmas) and Mythic | L2 + **2-3 spiral ribbons** (Trails on attachments orbiting the body in a helix) + wisps; Mythic keeps its rim and glints |

- **Theme icons:** small (0.15-0.35 studs), sparse, emitted through the VOLUME (in front of and behind the body), never as a surface band.
- **Paid must look clearly richer than free:** ribbons are the visible "paid" layer.
- **Cost:**
  - ribbon motion runs every frame only for your own aura and the nearest at LOD 0;
  - others get half the rates;
  - phones get half again;
  - Reduced Motion: glow only.
- **Judging:** in Play, moving, front + back + 3/4 at the player camera, next to Inferno, plus one contact sheet of every aura (before | after).

## 2026-12-08 Blade Ball aura VFX layers (North Star v5)

### Blade Ball aura/sword VFX layers → North Star v5 LIGHT (8 Dec 2026)

Owner (8 Dec, North Star in the booth): "in bladeball, u see those crazy vfx and stuff like those. but in our gym arc, it just look like parts and not vfx".

Sources: our own Blade Ball frames in `Research/bladeball_limited_2026-12-07/` (`sheet_insane_new_limiteds.jpg`, `winter_chrome_dial_and_princess_fan.jpg`, `swing_*_4fps.jpg`) and [[Study - Blade Ball spider-blade VFX (limited aura bar)]]. A web search found no breakdowns (only asset-store packs), so the frames are the study.

#### The layers they use
1. **Crescent swooshes:** wide arcs with a white-hot leading edge and a colour body that fades to nothing at the tail and the edges. They are gradient-alpha ribbons (Beam/Trail or mesh + texture), never opaque.
2. **Bokeh + glints:** many soft round dots of different sizes plus 4-point star glints that pop and fade (Starlit Halo Wings: a whole cloud of them). They twinkle at different depths.
3. **Hot core, coloured falloff:** every bright thing is white in the middle and the item colour round it (additive). Nothing is a flat colour fill.
4. **Ember/sparks:** small bright particles drifting off (Masked Horror: orange embers along the blade).
5. **Ground rings:** a thin glowing ring at the feet (gold rings round the player on the scythe ability).
6. **Motion everywhere:** the arcs sweep, the glints flicker, the sparks drift. A still frame still reads as light because of the soft edges.
7. **Value contrast in one hue family:** dark/soft body, bright edge, white core.

#### What we had (v4) vs what v5 does
| Layer | v4 (read as parts) | v5 (light) |
|---|---|---|
| Gold North Star | Blender mesh, SmoothPlastic/Neon | sprite stack: warm halo + 8-point flare (`ns5_flare`) + white core, pulsing; the mesh only as a faint ForceField shape inside |
| Red sun | Neon 3D sun mesh | red halo + 8 turning thin rays + pink-white flare + white core |
| Orbit path | opaque green Neon ring + gold star nubs | 16 Beams, scrolling stardust ribbon (`ns5_ribbon`), brightest right behind the pair (comet), thin gold core line |
| Star tails | crystal blade meshes | light Trails (gold→red, pink→red→green) |
| Body shells | ForceField flame shells | 2 light ribbons spiralling up the body + twinkle glints in the volume + red/white sparks rising |
| Sigil | Neon ring mesh with stars | soft ground glow ring (`ns5_ground`) + faint gold sigil on a SurfaceGui, turning |
| Burst | (already v4 soft glow) | kept |
| Hands | comet trails | kept |

Rules kept: not blown out (cards Brightness ≤ 1.4, halos 50-60% transparent, one light at Brightness 1), emitter rates 8-9/s (half for others and phones), one set per player, LOD unchanged.
Files: `Art/NorthStar/NorthStarFX.luau` (v5), `Art/NorthStar/make_v5_textures.py`, ids in `Art/NorthStar/ids.json`. v4 backup: `scratch_v4mesh_NorthStarFX.luau.bak`.

## 2026-12-09 Join GUI flash study

### Join GUI flash (owner live, 9 Dec): "at the start, all the GUI's load for like a second"
Status: **fixed in v3453** (saved, not published). Before/after strip: `Research/join_flash_2026-12-09/before_after_strip.jpg`.

#### What can draw before the hand-off (from the code, v34xx)
1. **Roblox's own player list, toolbar and chat over our loading screen (main suspect).** CoreGui draws above every PlayerGui screen, our cover (DisplayOrder 100) included. The player list is switched off only in `LeaderboardClient` and the toolbar only in `HotbarClient`, *after* each has required Theme / Kit / TopBar / HudBottom (the biggest modules). Until then, on PC, Roblox's player list (top right), toolbar (bottom) and chat (top left) sit on top of the cover. On a phone the chat icon and toolbar show. Nothing switches them off from ReplicatedFirst.
2. **HUD shows, then hides again, when a window opens right after PLAY.** GuiGuard lets the HUD ease in as soon as the cover is gone. Its `windowFirst` hold only applies if `WindowOpen` is already true at that moment. A join window (Christmas news, daily) that opens 0.2-1 s later makes the HUD show, then hide. Check with the probe: `Attr.WindowOpen` turning true after the `Gui.*` lines turn ON.
3. **SKIP (owner detail, the real trigger): the cover leaves before the UI exists.** SKIP shows PLAY at once. PLAY → MenuPlayed → `fadeOut` with no readiness check, while the HUD scripts are still building their screens and the HUD icons are still downloading. GuiGuard releases the hold when the cover goes, so every screen made after that pops on as its script creates it. Fix (same patch): `fadeOut` waits for `uiReady()`: MenuReady, hudIconsLoaded, MainHud + RightColumn + HudBottom present, and no new screen for 0.5 s; max 6 s. Meanwhile only PLAY/SKIP hide, then ONE fade. Player attribute `LoadUiWait` = seconds held. Test with SKIP pressed at 0.5 s / 1 s / 3 s.
4. Already handled, not the cause: windows pre-drawn behind the see-through cover are a 0.01 dot (Kit.PrewarmPass). MenuClient's Heartbeat hide and GuiGuard's RenderStep-First hold cover the HUD screens. GuiGuard holds nothing until Kit loads (`isModal` returns true), but the cover is opaque until MenuReady, so that gap is hidden behind it.

#### Batch 2 plan (founder lock order)
1. Lock. Run `Patches/2026-12-09 Join flash probe (Studio-only logger).luau` (adds ReplicatedFirst.JoinFlashProbe: per-frame change log `[JoinProbe] t=`, covering every ScreenGui, the CoreGui types, the cover, and the join attributes).
2. BEFORE: Play at 844x390 (TestPhoneSize) and at PC size, pressing SKIP + PLAY at 0.5 s, 1 s and 3 s. `video_capture` the first ~6 s, then read the `[JoinProbe]` log. Build a frame strip.
3. Apply `Patches/2026-12-09 Join GUI flash + SKIP cover (applied v3453).luau` (backup ServerStorage.LoadingScreen_Before9DecFlash). If the probe shows #2: GuiGuard waits ~0.6 s after the join before releasing, so a join window gets the screen first.
4. AFTER: same captures, then a before|after strip. Remove the probe, clear Test* attributes, Edit, save, release. The founder publishes.

#### Batch 2 result (9 Dec, v3450 → v3453)
**BEFORE (v3450, SKIP+PLAY at 0.5 s, probe log + video):**
- The cover faded at MenuReady + 0.1 s. Then ~0.2-0.5 s of bare world.
- Then the HUD came on area by area (top bar 0.5 s after the rest), GO TO BENNY jumped down, the Coach Dex icon was a blank blue square, and the boost slots were empty.
- The HUD icons (HudIconsLoaded) arrived ~4 s AFTER the HUD showed.
- SKIP's kit button face stayed as a blank blue rectangle while its word faded (fadeOut didn't fade ImageButtons).
- Studio can't show the CoreGui flash (its first frame comes after all scripts load), but the code shows it for live joins.

**Fix (LoadingScreen + GuiGuard):**
- Player list and toolbar off from frame 1; chat and emotes off under the cover (probe: Chat/Emotes false at the first frame, back at LoadingDone).
- `fadeOut` waits for `uiReady()`, max 6 s, with "GETTING THE GYM READY..." on the step line.
- After a SKIP the picture stays (no separate reveal). `HudUnderCover` lets GuiGuard release the HUD under the picture, and after ~0.65 s ONE fade shows the world and the finished HUD.
- ImageButtons fade with the cover.

**AFTER (v3453):**
| case | cover held after PLAY (LoadUiWait) | result |
|---|---|---|
| SKIP+PLAY at 0.5 s, PC | 4.5 s | picture → one fade → full HUD, icons in |
| SKIP+PLAY at 3 s, phone 844x390 | 3.9 s | "GETTING THE GYM READY..." → one fade |
| normal PLAY after the live map, PC | 1.8 s | unchanged path (MenuClient swoop + ease), icons in; Chat back, PlayerList off, MenuScreen/MenuBackground stay off (post-hof guard kept) |

1 s wasn't run separately: in Studio, 0.5 / 1 / 3 s all land before MenuReady (~5.5 s after the first frame), so they take the same path.
Watch live: the LoadUiWait values (Studio's icon load is slow; a live phone may be faster or slower, capped at 6 s).

## 2026-12-09 Overstimulated-kid check - moment gate (late save)

### Overstimulated-kid check: the shared moment gate (late save, 9 Dec 2026)

Founder asked: every popup that opens by itself goes through the shared moment gate. One at a time, queued, and none while seated at the start of a set unless the player asked for it. Then run the overstimulated-kid check on the first 10 minutes of a late save.

- **Saved:** v3399, by ui-polish. Not published.
- **Shots:** `GYM ARC/Art/UIPolish/moment_gate_9dec/`.
- **Sim code:** `GYM ARC/Calc/overstim_gate_sim_9dec.py`.

#### The gate (ReplicatedStorage.Shared.UI.UIBus, end of the module)

**`UIBus.MomentFree(name, late?)`** is true only when all of these hold:
- No moment is up: `MomentOn`, a Dex tip/arrow (`DexTalking`), a small kit card (`MiniOffer.AnyShowing`), a gated top card holding the top lane (`GatedTop` = Runway, Streak, LiftRankUp, GymBanner), or the RANK UP screen.
- No other popup's 3 s claim is running.
- **1.5 s** have passed since the screen went calm (`UIBus.MomentGap`).
- It isn't the start of a set. That means:
  - seated with no rep yet (an idle sit lets popups through after 20 s);
  - or less than 2 s since rep 1 of a set (the set count comes from `UIBus.TutorialRep`).

**`UIBus.ClaimMoment(name, limit)`** waits for that, then holds the turn for 3 s while its screen comes up. After `limit` (120 s), only the start-of-set rule gives way. It never opens over another popup and never skips the gap.

A popup the player opens with a tap never waits.

**Wired in:**
- CANDY CANES! (AdventClient caneIntro)
- the trainer gifts' roll (TrainerClient Gift + AdminGift)
- BODY ALTER READY (ProgressClient)
- FREE ROLL (RollNowClient)
- the "Open MENU" / "Tap ITEMS" tip arrow (ChapterTipsClient)
- RANK UP (LiftRankClient)
- Dex's guide box (GuideClient)
- THE RUNWAY / streak / gym banner (TopClaim: a first show takes its turn)

Studio only: the player attribute `GateWhy` says why the gate is shut (moment / dex / topcard / card / claim / gap / setstart / free).

#### How it was checked

Real Play on a phone layout (844x390, FreshPlayer + admin: 5T EXP, 6 Growth Spurts, 240 LB plates). A scripted kid:
1. PLAY;
2. flat bench with AUTO;
3. treadmill;
4. dumbbells;
5. incline bench.

Every ScreenGui's on-screen text was logged every 0.3 s. Runs 1-2 used an AFK kid (never taps), which is the worst case. Runs 3-4 used a reading kid, who taps LATER / NOT NOW / CLOSE with keyboard selection + Return. Synthetic mouse clicks don't land in this Studio.

| Run | What was live | What stacked |
|---|---|---|
| 0 | first patch (3 openers) | right after PLAY: BODY ALTER READY + FREE ROLL! + "OPEN MENU" arrow together (shot 01) |
| 1 | + FREE ROLL, tip, MiniOffer/Dex count as busy | THE RUNWAY beside the tip arrow (33 s); RANK UP 0.3 s after the alter; CANDY CANES under RANK UP; **worst at 5:21:** CANDY CANES left open 3 min → the gift's 120 s cap ran out → trainer roll + Benny line + Dex "POSES are open!" + CANDY CANES within 7 s |
| 2 | + top cards gated, guide gated, cap never opens over a popup | everything queued behind the unread alter card (correct); after LATER, RANK UP came 0.4 s later (cap skipped the gap) and CANDY CANES under RANK UP |
| 3-4 | + after the cap only the set rule gives way; RANK UP screen counts as busy | none: FREE ROLL → (Benny story steps in, the card steps aside) → tip arrow → 1.5 s → THE RUNWAY → sit, first rep → gap → CANDY CANES alone (shot 04) |

#### The kid model (2,000 kids per version, ages 6-12)

- **Attention slots:** 2 (age 5-6) / 3 (age 7-9) / 3.5 (age 10-12).
- **Reading speed:** 1.0-3.5 words/s.
- **Closable cards:** stay until the kid has read them and tapped.
- **Weights:** full card 2, centre card 1.5, banner/arrow 1, toast 0.5.
- **When a KEY message counts as missed:**
  - a centre card, or an element in the same region, covers it while the kid is still reading;
  - or it's gone before they've read it.

| | Overload s / kid | KEY missed |
|---|---|---|
| Before (run 1) | 6.2 | CANDY CANES 100%, story Benny 100%, Dex POSES 100%, trainer roll 45%, RANK UP 38% |
| After (run 4 + fixes) | **0.0** | CANDY CANES 0%, BODY ALTER READY 0%, tip+arrow 0%, RANK UP 12% (6-7 y slow readers, 3-3.6 s card), story Benny 15% |

**Left (toast lane, not the moment gate):** two KEY toasts are missed by the slow readers.
- "+750 coins · FILL EVERY MUSCLE GROUP TO GROW" shows 1.2 s.
- "CHAPTER 1 · Beat Benny at arm wrestling to open the Beach…" shows 1.9 s, right after the Benny line.

For a 7-year-old, 9-10 words need 6-7 s. That's a Notify duration / merge job (founder decides).

**Also seen:**
- The SpurtStrip (ALTER NOW) screen switches on and off inside one frame several times a second while lifting. In 75 drawn frames it was never on, so it doesn't flash, but it is wasted work.
- With a reading kid there is no dead time: the longest calm gap in the first 70 s was 2 s.

Honest limits: the weights and reading speeds are estimates; the real check is a kid (or a recording) on a phone.

#### Same hold

- **DUMBBELLS / ARM WRESTLING world sign (MachineSignsClient simple label):** the code-drawn pill (dark rounded frame + gold stroke + gradient text) is gone. It's now plain gold words with the dark outline (like the machine names): 3.4 x 0.62 studs (was 4.4 x 0.8), 2 studs higher (above the body, not across it), and a 0.75 s fade each way (shot 05).
- **Phone plate strip:** on the phone layout, the glass is lighter (background 0.8, image and overlay 0.55 transparent) and 8 px shorter, so the bench and legs show through. The chips stay 62 px. PC is unchanged (shot 06).

## 2026-12-09 Step 1 plan - animations + cameras (rom-scale)

### Step 1 plan: animations + cameras + PLAY glide (rom-scale, 9 Dec 2026)

This is prepared offline. It gets applied in my lock turn after step 0 is published (first in the step-1 chain). The founder sees the plan before anything is applied.
Baseline: v3427 (step 0) and the ROM holds 1-3 (`2026-12-09 Range of motion vs body size study.md`).

| # | Item | Where we are | Plan | Check |
|---|---|---|---|---|
| 1 | Camera glides into the gym after PLAY | The loading-screen session's patch `Patches/2026-12-09 PLAY transition push-in (untested).luau` (c97bc101) is ready | Re-check its 5 source anchors against the live MenuClient, then run it (backup MenuClient_Before9DecSwoop). It does a 1.3 s push-in from a wide spawn view (back 14 / up 5, stopped by a ray), and the HUD fades in at 70%. | PLAY on PC and on a phone (844 / 667). Sample the camera every 0.1 s during the move and cast a ray from the camera to the focus: no wall or ceiling between them at any frame. Frames at 0 / 50 / 100%. |
| 2 | One side 3/4 camera per machine, body ~40% of the screen, never inside geometry | v3412/v3424: cover test + frame boxes, front-first angles, lying lifts at 30 degrees, body-fit zoom (deadlift 38-42%) | A sweep script seats every machine in every gym (Starter, Pro, Powerlifting, Beach, Gem Mine, Golden Era, Members, VIP, Strongman Yard) at 4'0". For each it records: camera angle off the side, body height share of the screen, parts seen of 15, camera inside a part (small overlap box at the lens), and a ray from the lens to the head. A machine that fails gets its own angle or zoom override in CAMERA_VIEW, never a moved machine. | A table of every machine (name, gym, angle, body %, seen, inside?). All rows: body 35-45%, seen ≥ 13/15, never inside. Phone shots of the 5 worst before and after. |
| 3 | Full ROM on every lift | Bench 23-27%, deadlift 27%, row 21-34%, curl 29-32%, leg press 23-24%, squat 25%, OHP 29-31%; pull-up not measured | Measure the pull-up (dead hang to chin over the bar: real ~35-40% of height) and the squat depth (hip below the knee); deepen both if short. Deadlift: measure the HIP drop (target ~40% of height, crouch to stand), not only the bar. Leg press stays at ~24% (the 25% pose put the knees into the chest; kept). | The TestPoseDepth 0 vs 1 table at 4'0" and 7'0", plus a top/bottom shot pair per lift. |
| 4 | Rep time ~0.6-0.8 s, the same pay per MINUTE | ~1.15 s (drive 0.45 + lower ~0.6 + beat) | Tempo ~0.75 s (drive 0.3, lower 0.35, beat 0.1). Pay per rep x(0.75/1.15) through `Gains.TempoScale` (EXP, coins with carry, trainer gains, candy canes). **Stamina per rep goes down by the same factor**, or a minute would drain 1.5x. AUTO REP interval follows the tempo. Rep-count quests and titles are scaled x1.53 (long quests only, like hold 3), tutorial counts stay. Check the server rate limit (Guard 16/24) still allows ~1.4 reps/s plus taps. | Per-minute EXP, coins and stamina before/after on a fresh save and a mid save (Studio, 60 s each, manual + AUTO REP), equal within 3%. plate_pace_sim unchanged. |
| 5 | Squat bar across the shoulders | v3412: front view from the open room, bar across | Verify on every squat copy (each gym, plus the hack squat) in the item 2 sweep: the bar axis is at least 60 degrees off the camera's look direction. | In the sweep table (bar angle column). |
| 6 | One per-rep body signal | Nothing per muscle yet; post-hof owns the "+STR" number | A **glow only, no number** (so post-hof's +STR stays the only number): the worked muscle's body parts get a 0.15 s white-warm flash on the rep's lockout (local Highlight on your own character, fill 0.35 fading to 0, outline off; up to 3 parts). Others' lifters get nothing (the Highlight limit, and noise). Reduced motion: a softer flash. | Close-up shots at lockout on a phone; a 60 s set with no Highlight left over; FPS unchanged. |
| 7 | Grind phase on heavy lifts | None | Ask the plates-too-heavy session first (TOO HEAVY already marks the limit). Heavy = the top usable tier for that muscle, or a PR attempt. On the first rep of a heavy set: **BRACE** (0.25 s dip and hold), **GRIND IT UP!** (the drive slowed to ~1.2 s with a 0.15 shake), **LOCKED OUT!** (a pop at the top). Plain outlined kit text over the body, nothing code-drawn. Later reps in the set stay normal, so it never slows the loop. Pay is unchanged. | Video-capture one heavy set at 4'0" and 7'0"; text readable on a phone; no change when the weight isn't heavy. |
| 8 | Clank pitch climbs per rep | Unknown if live | Find the rep clank in MachineClient/Audio. If it has no climb: PlaybackSpeed = 1 + 0.015 x min(rep in set, 12), reset on leave. | Read the PlaybackSpeed over 10 reps in Play; listen with loopback. |

Order in the hold: 1, 5 + 2 (one sweep), 3, 8, 6, 4, 7 (4 and 7 touch pay and feel, so they go last and get their own checks). If the hold runs long: save after each item, release the lock between big items (CLAUDE.md "keep each hold short").

## 2026-12-10 Loading silhouette study

### Loading silhouette: study (10 Dec)

Owner approved: show the player's own avatar on the loading screen.

#### What I could find
- Two web searches, on 10 Dec, for top Roblox games that show your avatar while loading found no documented example. They only found tutorials and DevForum thumbnail threads. I did not join other games to check, so this is **not** a confirmed study of top games. The next live study should look at this (e.g. Adopt Me!, Brookhaven, Gym League).
- Technical facts (DevForum):
  - `rbxthumb://type=Avatar&id=<UserId>&w=420&h=420` works in ImageLabel.Image and ContentProvider:PreloadAsync.
  - Avatar thumbnails can stay "pending" (blank) for some users.
  - One unverified report says rbxthumb can fail on iOS.
  - So the avatar must only show once `IsLoaded`, never as a blank box.

#### What we built (v3612)
- Your avatar stands on the right, above the %, 200 layout units.
- It starts as a dark navy silhouette (#0E2236). It fills to full colour and grows 0.88 to 1.0 as the bar fills (the game's "lift to grow" hook).
- No text, no new step, and it never waits on the load. It fades in (0.25 s) only once its picture is loaded; until then the screen is unchanged.
- It fades out with the picture when the live map shows, and with everything else in the final fade.

Sources: [New ContentId format for easy thumbnail loading](https://devforum.roblox.com/t/new-contentid-format-for-easy-thumbnail-loading/357335), [Avatar stuck on pending state](https://devforum.roblox.com/t/avatar-is-stuck-on-pending-state-for-avatar-thumbnail/4013636), [Loading screens docs](https://create.roblox.com/docs/players/loading-screens)

## 2026-12-10 New Christmas cosmetics study

### New Christmas cosmetics study (10 Dec 2026)

Founder job: two buy slots need NEW items, because the current ones are also in the Holiday Pass.
- **Saturday 12 Dec drop** (Advent.Saturday, was Candy Cane Aura, 800 canes, Epic): aura or accessory.
- **Climb step 1** (Advent.Climb, was Frost Scarf, 400 canes, Epic).

#### What we already have (a new item must not look like any of these)
| Item | Where | Look |
|---|---|---|
| Santa Hat | cane shop + Pass P10 | red velvet hat, white fur |
| Gingerbread | skin | brown cookie body |
| Frost Titan | skin + armour | ice body, ice pauldrons / bracers / crown |
| Frost Scarf | Climb 1 | puffy ice-blue scarf |
| Blizzard Aura | Climb 2 | ice storm, blue |
| Blizzard Crown | Climb 3 | gold/ice crown |
| Candy Cane Aura | Saturday 12 + Pass P25 | red/white swirl |
| North Star | limited | gold star aura + gauntlets |
| FROST GRIP / CHRISTMAS CROWN | Pass caps | ice grip, crown |

So: **no ice/blue, no crowns, no red-white stripes, no stars.** The free colour space is warm: gold, deep green, red-and-green, warm white light.

#### Top Roblox Christmas cosmetics (what kids buy and chase)
- Avatar shop winter sellers return every year: reindeer antlers, elf hats, ugly/knit sweaters, candy-cane horns (a Dec 2025 limited, Rolimons), snow goggles + winter scarf (Walmart Discovered freebies), jolly hats.
- Event games pay out mostly AURAS as the chase (Sol's RNG Christmas 2025: 10+ new auras, a level-50 aura), and many cosmetics bought with an event currency (Evade 2025: gingerbread currency, 50+ cosmetics).
- What reads at a glance in a crowded server: a big silhouette (antlers, wings, back items) and light (glow, twinkle).
- Sources: Sportskeeda premium UGC Dec 2023, Rolimons "Snowy Candy Cane Horns" (Dec 2025), Sol's RNG Christmas 2025 notes, Evade Christmas event guide (allthings.how). Thin data: no 2025 best-seller ranking found.

#### Pick (before the slot specs)
- **Saturday (800, the showpiece): FAIRY LIGHTS AURA**: a strand of big glowing Christmas bulbs (warm gold, red, green, warm white) spiralling round the body, twinkling in a chase pattern. Blender mesh bulbs + a cable (owner's favourite: mesh VFX), smooth bulbs (worn rule). Warm and multi-colour: nothing else we have looks like it.
- **Climb 1 (400): REINDEER ANTLERS** (head; big silhouette, the #1 classic) **or a GIFT-BOX BACKPACK** (new back slot: never takes off a head item). To be settled by the slot spec.

Rule check: wearables are smooth premium (owner 6 Dec, Santa hat), not low-poly; no SurfaceAppearance on faceted props; Gemini sheet first; icons in the kit style.
