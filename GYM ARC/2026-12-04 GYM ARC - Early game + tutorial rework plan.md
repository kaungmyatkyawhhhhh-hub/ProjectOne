---
date: 2026-12-04
tags: [gymarc, onboarding, tutorial, pacing, sims, plan]
build: Studio (unpublished Christmas build), read-only
---
# GYM ARC: early game + tutorial rework plan (first 15 minutes)

Owner, 4 Dec: "u can rework the entire early game & tutorial too. cuz sometimes it just feel too fast paced or slow paced and gets confused or bugged".

**How this was made**
- Read only, with nothing written in Studio. Code sources:
  - Config: Onboarding, GrowthSpurts, Gains, Muscles, Stamina, Guides.
  - Client: TutorialClient (all of it), TutorialTapsClient, GuideClient, CoachDialog, Notify, UIBus, GuidePath, ProgressClient, StoryClient, OfferClient, StarterPackClient, PlaytimeClient, DailyClient, FavoriteClient, ComeBackClient, ChapterTipsClient.
  - Server: Analytics, PlayerData.GrowthSpurt.
- Rep counts per Growth Spurt were MEASURED in Studio with the real gains code. The method (`execute_luau` in Edit):
  - Gains.PerRep and GrowthSpurts.Progress (with Overflow 1.2);
  - muscles reset to 0 at every spurt;
  - the server picks the heaviest weight allowed;
  - GO TRAIN rule: lowest group first, on its best machine;
  - average genetics, PUMP half the time, BIG REP 1/12.
- New sim `Calc/earlygame_gymarc.py` (results in `Calc/earlygame_gymarc_results.txt`). It is calibrated to the live dashboard (see section 4).

## 0. What the live data really says (read before trusting anything else)
The Onboarding funnel maps old step ids. `Server.Analytics` FUNNEL still names Stamina / Shake / OpenStats / Coach / Skate, which no longer exist, so steps 05, 06, 09, 10 and 12 are never logged ("no name" on the dashboard). Read the drops as stretches:

| Dashboard step | Really covers (today's steps) | Lost |
|---|---|---|
| 03 | join, loading, intro, walk to the bench (the intro itself loses only 2-3%) | 7.5% |
| "05" | first rep → on the Squat Rack: FillBar 8 reps, StopBench, PICK, dash | 7.4% |
| 08 | 5 squats | 4.8% |
| "09" | StopSquat → crunch 5 → pull-up 5 → Goal | **13.2%** |
| "12" | Goal → the first Growth Spurt (GO TRAIN fill + GROW) | **12.6%** |

- 13, 14 and 15 are identical because "13 Tutorial finished" is only logged at Done (after GS2), and logging must go in order. So it is never logged before 14 and 15.
- About 1 in 3 who make their first rep never reach Growth Spurt 1 (4,506 → 3,016).
- 5-minute survival is **39%** (7 days). The 26 Nov sims said 98% at 5 min, which was far too hopeful. This sim is calibrated to the 39%.
- **Caution:** the 28-day data is the old build. "Everything else" names live V2376 from 1 Dec, so up to 3 days of the 7-day window may be the new tutorial. Check Creator Hub > Versions and re-read the funnels by date after 1 Dec.

**Measured reps per spurt (current numbers):**

| Spurt | Reps | Notes |
|---|---|---|
| GS1 | 24 tutorial + 11-18 GO TRAIN | the bar is 62-73% after the 3 starter machines |
| GS2 | 40 forced beach + 43-59 FillSpurt2 | the bar is only 38-48% after the 4 beach groups |
| GS3 | 91-104 | |
| GS4 | 58-75 | with the 2x EXP trial |
| GS5 | 108-119 | |

At about 1 s a tapped rep in the tutorial and about 1.4 s plus stamina waits after it: **GS1 ≈ 1:50-2:45, GS2 ≈ 5:00-6:30, GS3 ≈ 9:00-10:30, GS4 ≈ 12:00-13:30** (from join).

## 1. Timeline of a new player (current Studio build)
### Seconds 0-180
| t (s) | What shows | Player must | Flags |
|---|---|---|---|
| 0-15 | Loading screen, auto-PLAY (new players skip the menu) | nothing | the playtime gift clock starts |
| ~15-27 | Intro cutscene. Config says 15 s, but the old long cut's SHORT version plays (~11-13 s). PLAY (skip) only appears after **3 s** (`IntroCutscene:49 PLAY_AFTER=3`, not CutsceneSkipAfter 1); tapping the screen doesn't skip | watch | |
| ~28 | Dex box at the top: "Welcome! Lift to GROW TALLER!", gold path, FLAT BENCH marker, GO TO | **tap the box** | **DEAD up to 10 s:** autoGo waits for the box to close (`TutorialClient:544 < 10`). A kid who doesn't tap stands still. |
| ~31-40 | 2 s dash to the bench | | |
| +0-4 | Band "Tap REP to lift!" (4 s, then gone) | tap REP | the tap hand waits 3 s idle AND for the band to go: up to ~7 s for a kid who doesn't know |
| +1 | FIRST REP card 2.5 s, coins, sound, REP CARD 0/8, +EXP pops | 8 reps | good |
| ~50 | autoLeave 1.2 s → **PICK YOUR NEXT MUSCLE**: blur, 3 cards, **15 s** countdown | pick | the first pick waits 15 s for an undecided kid |
| ~55-70 | dash → 5 reps → leave → picker 2 (5 s) → dash → 5 reps → leave → band → dash → 5 reps | tap | **too fast:** 3 machines, 5 reps (~5 s) on each. "Great set!" is blocked by the band's 60 s rule, so nothing is said between legs and core |
| ~85 | Goal: screen dims, "TAP IT" on the spurt strip for **2 s**, then gone | nothing | a flash that teaches nothing |
| ~87 | GrowthSpurt1 step: the whole HUD comes back AT ONCE. LVL / weight / 75% toasts get through (the GS1 step is neither tutorial nor chapter: `Notify:306`). GO TRAIN presses itself after 5 s | lift | **4 new things in 3 s** |
| ~90-110 | 11-18 reps across 3-5 machines, "FULL! NEXT" auto-move 3 s each | lift | |
| ~110 | READY TO GROW card | tap GROW (auto after 8 s) | |
| ~112-116 | GROW 4 s → YOU GREW | | |
| ~117-140 | Benny walks in (3 s) → ARM WRESTLE card (0.6 s) → 8 s tap match → **win card 6 s** → cliffhanger 4 s → FREE TRAINER chip | tap | **too fast:** 7 new things in ~30 s |
| ~140-160 | blank steps (3 s), "BEACH GYM is open!" band, **black fade #1**, **black fade #2 to Coral 3.3 s later** (`TutorialClient:496`), Coral scene ~8 s (up to 25) | watch | 2 fades back to back. MeetCoral's 25 s timeout counts during the story (`stepLive` has no storyBusy check), so BeachChest's path can draw over Coral (not seen in Play) |
| ~165-180 | Dex box "CHEST first: 10 reps!" | tap the box | the same up-to-10 s idle as at ~28 s |

### Minutes 3-15
| Minute | What happens | Flags |
|---|---|---|
| 3-4 | Beach chest 10 / core 10 / legs 10 / back 10, dash 2.8 s between. Genetics / Inventory / Stats steps are blank 1-1.5 s beats. Gift 2 (Shake) at 4:00 is **paid silently**: the toast is dropped in chapter 1 (`Notify:306`) and the one-time INVENTORY tip is used up unseen (`ChapterTipsClient:57`). | nothing new for ~70 s; repeats only |
| 4-5:30 | FillSpurt2 "Fill every muscle group": 43-59 reps, 4-6 dashes. GS2 bar milestones are silent, and so is the free roll at 50% (`SpurtMilestoneService`). | **too slow:** a vague goal, ~90 s, nothing new |
| ~5:30 | GS2 READY with Dex box, READY card, spotlight and a self-GROW 8 s later (`Onboarding:142` coach + ProgressClient), all at once → GROW | 3 things say the same thing |
| 5:30-5:45 | gift 3 toast, FREE AUTO REP trial toast (`MachineClient:3477`), MAX OUT NEW pulse, GENETICS tip | 4 new things in 15 s |
| 5:40-7:10 | **Full-screen STARTER PACK** (`StarterPackClient:391`). It ignores `PopupsPerSession=0` AND the calm-offers rule (CalmOffersUntilSpurt 3). | **bug:** a paid popup in the calm period |
| ~6:05 | DAY 1 streak card + Roblox favourite prompt in the SAME slot (`UIBus:255/262`), POSES guide 10 s later | collision |
| ~7:00 | come-back gift promise box (only for players who reach GS2; the server marks it promised at GS1 + 8 s, `RetentionService:82`; client `TourClient:426`) | most players never see it |
| 6-9:30 | GS3 grind, 91-104 reps, 22 reps per stamina bar then ~8 s wait. FULL! NEXT auto-moves, and they don't check a window: they can yank a kid out of the **MAX OUT** try the NEW pulse just invited (`ProgressClient:1146`). | **too slow:** ~3.5 min with only 4 milestone toasts + gift 4 (8:00). The 50% free roll is silent. |
| ~8:35 | "Trial over: keep AUTO REP?" replaces whatever card is on screen (`OfferClient:392-396`: `current=nil`, no tutorial / free check) | bug |
| ~9:30 | GS3 GROW → FREE 2x EXP toast + Coral call-out + Starter Pack side card + TITAN card + CREW guide, all inside ~20 s; AURAS +50 s, PUMP SHOP +110 s | **too fast:** 5-6 new things in 20 s |
| 10:00 | gift 5 (free roll) + COME BACK TOMORROW card (`ComeBackClient:137`; says "A FREE trainer roll" but gives 3, `:75`) | |
| 10-13 | GS4 grind with 2x EXP (58-75 reps). Guides expire unseen while you're on a machine (40 s timeout runs on, `GuideClient:298/375`) | dead stretch |
| ~14:30 | "Trial over: keep 2x EXP?" card | |
| 15:00 | gift 6 | |

## 2. Problems, ranked
**Bugs (can break or stick)**
1. **The tutorial can stick for good.** When every Squat Rack / Crunch / Pull-Up is taken, the arrow leads to another machine (GuidePath:59-61), but reps only count on `done.machine` (`TutorialClient:725`), and a reps step never times out (`:936`, TutorialAutoReps false). The beach steps have the same problem through `done.machines`. A kid who walks off gets GO TO but no dash, and never a timeout.
2. **A blocked auto-dash never retries** (`TutorialClient:537/546`). It is blocked by a story scene, GrowthFX, the picker, the GuidePath 3 s cooldown or a ProgressClient teleport. GoBench and GoBeach have no timeout, so only the GO button is left.
3. **Auto-moves and dashes ignore open windows** (`TutorialClient:546`, `ProgressClient:1146`): the dash runs under Daily, and FULL! NEXT runs during MAX OUT.
4. **Full-screen Starter Pack at GS2** in the calm period (`StarterPackClient:391`).
5. **"Trial over" card** wipes the card on screen and skips every rule (`OfferClient:392-396`).
6. **Lost messages:**
   - playtime gifts at 2:00 / 4:00 and every 50% free roll are paid silently;
   - the INVENTORY tip is used up unseen;
   - the come-back promise is lost for players who stop before GS2;
   - CREW / AURAS / PUMP SHOP guides expire on a machine.
7. **The band's 12 s repeat is dead.** `lineAgain` clears the band, then Notify's once-a-minute rule (`Notify:383`) blocks the same line. A kid who looked away sees no instruction for 60 s.
8. **The Dex box flashes mid-dash** (`TutorialClient:517`, shown while briefly off a machine).
9. **Rejoin mid-lift** resets the step's reps to 0 with no dash (`:255`). Minor.

**Confusing (what do I do now?)**
1. Dex box at ~28 s and ~165 s: nothing moves for up to 10 s unless the kid taps a box he may think is just text.
2. "Tap REP" shows for 4 s; the hand waits for it to go, so up to ~7 s of nothing.
3. The Goal step's 2 s spotlight ("TAP IT", then gone).
4. "Fill every muscle group for GROWTH SPURT 2!" with no number.
5. Three voices at READY (Dex box, READY card, spotlight).

**Too fast (nothing sinks in)**
1. The GS1 → beach chain: ~10 new things in ~45 s, and 2 black fades 3 s apart.
2. GS1 HUD return: 4 new things in 3 s.
3. The GS2 aftermath: 4 things in 15 s, then a paid popup.
4. The GS3 pile-up: 5-6 things in 20 s.

**Too slow (dead time)**
1. The 10 s idle at Dex's box (twice).
2. The first pick waits 15 s.
3. Beach stretch 3:00-5:30: 4 x 10 reps + 43-59 vague reps, nothing new and rewards hidden.
4. GS3 grind (~3.5 min) and GS4 grind (~3 min) with milestones only.

## 3. TOP 15 fixes (simple, safe before Sat 5 Dec 15:00 UTC)
| # | Fix | Exact change |
|---|---|---|
| 1 | **Dex's box goes on by itself after 3 s** (start and beach) | `TutorialClient:544` `< 10` → `< 3` |
| 2 | **The tutorial can never stick** | `TutorialClient:725`: count a rep on `GuidePath.LastMachineId(step.done.machine)` or any machine training the step's group (same at :763 for the REP CARD). `:936`: a reps step times out when the kid has been OFF a counting machine for its timeout. Set the lift timeouts (`Onboarding` SquatLift / CrunchLift / PullUpLift 60 → 45, Beach 150/180 → 60). |
| 3 | **REP hand at 2 s, band or not** | `Onboarding.TapHintDelay 3 → 2`; TutorialTapsClient no longer waits for the band to hide |
| 4 | **Dashes retry and respect windows** | `TutorialClient:546`: when skipped, `autoGoneFor = nil` (retry next tick); add `and not player:GetAttribute("WindowOpen")`. `ProgressClient:1146`: no FULL! NEXT move while `WindowOpen` or the MAX OUT window is open. |
| 5 | **No full-screen Starter Pack before GS3** | `StarterPackClient:391` add `or (PACK.PopupsPerSession or 0) <= 0 or UIBus.CalmOffers()` to the early return |
| 6 | **"Trial over" cards wait their turn** | `OfferClient:392-396`: drop `current = nil`; `task.spawn` a wait while `inTutorial()` or `not free()` (max 180 s), then show |
| 7 | **Benny → beach in one move** | GoBeach skips its own `Gym:Beach` fade and lets MeetCoral's teleport be the only move (`Onboarding` GoBeach: `teleport = "Bully:Coral"`, MeetCoral no teleport); Benny win card 6 → 3 s (`StoryClient:1400-1404`); FREE TRAINER chip only after BeachChest (`NextGoalClient:157`) |
| 8 | **The step's line repeats when needed** | `Notify.SetBand(text, again)`: `again` skips the 60 s rule (`Notify:383`); `TutorialClient:132-135` calls `SetBand(shownText, true)` without the nil first; `BandAgain 12 → 10` |
| 9 | **One voice at READY; no flashes** | remove `coach` from Grow2 (`Onboarding:142`); `TutorialClient:517` add `and not walking`; Goal step `done = { type = "seconds", count = 1 }` with no spotlight |
| 10 | **A quiet GS1 fill** | `Notify:306`: treat the GrowthSpurt1 step as tutorial (UIBus.TutorialRunning / step < ChapterFromStep) so LVL / weight / milestone toasts don't flood the moment the HUD returns |
| 11 | **No silent rewards** | `PlaytimeClient:60`: hold the toast while InTutorial / InTutorialChapter, then show it. `ProgressClient:1038` 50% toast adds "+1 FREE ROLL". `RollChipClient:48` also lights for `trainers.freeRolls > 0`. `ChapterTipsClient:43/57`: wait instead of saving as seen. |
| 12 | **Growth Spurt 2 goal 24 → 20** | `GrowthSpurts.Stages[2].requiredLevel = 20`: FillSpurt2 43-59 → 30-38 reps, the bar 61% after the 4 beach groups. Muscles reset each spurt, so later spurts don't change. |
| 13 | **Spread the GS2 aftermath** | `UIBus:262` `slot = math.max((quietEndedAt or now) + FirstGap + AfterGap, nextSlot)` (Daily and Favourite 20 s apart); the come-back promise is made at GS2 (`RetentionService:76`); `ComeBackClient:75` → "3 FREE trainer rolls" |
| 14 | **Spread GS3** | `Guides.Gap 30 → 45`; GuideClient's 40 s timeout pauses while on a machine (`:298/375`); Starter Pack side card and TITAN card wait 120 s after any GROW (`StarterPackClient:768`, `OfferClient:544-550`) |
| 15 | **Measure it + small polish** | `Server.Analytics` FUNNEL: rename the dead ids, keeping the numbers: 05 FillBar, 06 GoSquat pick, 09 CrunchLift, 10 PullUpLift, 12 Goal. Log 13 at the GrowthSpurt1 step's start so it isn't skipped. Intro `PLAY_AFTER = Onboarding.CutsceneSkipAfter` (`IntroCutscene:49`). |

**Not fixed on purpose**
- SKIP TUTORIAL never shows (`skipPill` nil). That follows the owner's 31 Oct rule (no skip before GS1); the Config comment at Onboarding:22 is out of date.
- The pick-your-muscle picker stays: it is the kid's own choice.
- GS3/GS4 goals stay: they were cut today, and 31 → 28 tested neutral (below).

## 4. Sim, before / after (`Calc/earlygame_gymarc.py`)
**Calibration.** On the LIVE v1914 timeline (the build the 28-day data mostly comes from), the targets were 84% at 60 s, 63% at 3 min, 39% at 5 min, and a mean of about 6 min. The fit:
- patience median 14 s;
- background leave 0.10% a second;
- grind boredom 0.02;
- watch drag 0.25;
- habituation 0.06.

The fit hit only 73% / 58% / 51% / 6.5 min. The model is too kind at 5 min and too harsh at 60 s, so treat the deltas as direction, not forecasts.

| Version (cumulative) | 30 s | 1 m | 3 m | 5 m | 10 m | 15 m | mean |
|---|---|---|---|---|---|---|---|
| LIVE v1914 (calibration) | 92% | 68% | 53% | 47% | 31% | 13% | 6.1 |
| **A CURRENT Studio build** | 86% | 66% | 47% | 41% | 29% | 8% | 5.5 |
| + #2 can't stick (6% of kids find their machine taken) | 86% | 67% | 57% | 49% | 34% | 9% | 6.3 |
| + #4 dashes retry / respect windows | 87% | 68% | 58% | 50% | 36% | 9% | 6.5 |
| + #1 #3 Dex 3 s, hand 2 s, first pick 6 s | 94% | 92% | 81% | 71% | 46% | 10% | 8.5 |
| + #15 intro skip after 1 s | 95% | 92% | 81% | 70% | 47% | 10% | 8.5 |
| + #9 #10 one voice, quiet GS1 | 95% | 92% | 82% | 71% | 49% | 11% | 8.6 |
| + #7 Benny → beach one move | 95% | 92% | 82% | 72% | 47% | 10% | 8.5 |
| + #12 GS2 goal 20 | 95% | 92% | 82% | 71% | 47% | 13% | 8.5 |
| + #5 no Starter Pack popup | 95% | 92% | 82% | 72% | 48% | 11% | 8.6 |
| + #13 spread GS2 | 95% | 92% | 82% | 72% | 50% | 12% | 8.7 |
| + #11 no silent rewards | 95% | 93% | 82% | 71% | 49% | 12% | 8.6 |
| (tested, NOT in the 15) GS3 goal 31 → 28 | 95% | 93% | 82% | 71% | 47% | 14% | 8.6 |
| + #14 spread GS3 (this row still includes the GS3 test above) | 95% | 92% | 82% | 72% | 52% | 14% | 8.8 |

**Each fix alone** (stay at 3 min / 10 min):

| Fix | 3 min | 10 min |
|---|---|---|
| Dex box 3 s | +13 | +5 |
| Can't stick | +10 | +5 |
| REP hand 2 s | +5 | +2 |
| Starter Pack off | +2 | +1 |
| Dashes / windows | +1 | +2 |
| First pick 6 s | +1 | +1 |
| Everything else | -2 to +1 (noise) | |

The overload fixes (#7 #9 #10 #13 #14) don't move stay in this model. They fix missed messages; see the overstimulated-kid method, where KEY lines missed is the measure.

**Busy servers** (share of kids whose tutorial machine is taken; 3-min stay, current → with #2):

| Busy | Current | With #2 |
|---|---|---|
| 2% | 53% | 57% |
| 6% | 47% | 57% |
| 12% | 38% | 57% |

**Patience sensitivity** (all fixes vs current):

| Patience | Current, 3 m | Fixed, 3 m | Current, 10 m | Fixed, 10 m |
|---|---|---|---|---|
| 7 s | 21% | 60% | 7% | 29% |
| 11 s | 37% | 78% | 20% | 48% |
| 16 s | 52% | 83% | 32% | 53% |

**What it says, honestly**
- The biggest early losses are **idle seconds where the kid doesn't know he must tap** (Dex's box, REP) and **a tutorial that can stick on a busy server**. Neither is "too fast" or "too slow" in general; both are moments with no clear next action.
- After 5 minutes the model loses kids to repetition, and no single config value fixes that. The long-session plan (`2026-11-26 Long sessions`) and the retention plan own minutes 10+.
- **The model is not real kids.** Real check, 1 week after the publish:
  - onboarding funnel stretches "05", "09", "12" (with #15 they get names);
  - FirstGrowthSpurt 50/75/100%;
  - Progression GS2 → GS3;
  - "61-180 s" bounce;
  - new users still playing after 5 min (39% now).

## 5. After building: Play checks (phone size)
1. **Fresh player, empty server.** Don't tap Dex's box: it goes on in 3 s. Don't tap REP: the hand shows at 2 s.
2. **Fresh player, second client sitting on every Squat Rack.** Reps on the fallback machine count, or the step moves on in 45 s.
3. **The GS1 → beach chain.** One fade; the win card is 3 s; no box over Coral.
4. **At GS2.** No full-screen pack. DAY 1 and favourite are 20 s apart. Open MAX OUT during a FULL! NEXT: no teleport.
5. **Gifts at 2:00 and 4:00.** They show after the chapter. The 50% toast says FREE ROLL.
6. **0 script errors.** Then the overstimulated-kid logger on GS1, GS2 and GS3.

## Built 4 Dec (Studio, not published, not committed)
Every patch: plain find/replace, `loadstring` before save, ScriptEditorService:UpdateSourceAsync. No new top-level locals in TutorialClient (register limit): the new rep rule lives in `GuidePath.RepCounts`.

| # | What changed | Where |
|---|---|---|
| 1 | Dex's box holds the auto-dash 3 s at most (was 10) | TutorialClient autoGo delay |
| 2 | A rep counts on the step's machine, the machine the arrow led to instead, or any machine of the same muscle group. A reps step now times out, counting only seconds OFF a counting machine. Timeouts: Squat/Crunch/PullUp lift 60 → 45, beach 150/180 → 60 | new `GuidePath.RepCounts`; TutorialClient RepResult, REP CARD, timed loop; Config/Onboarding |
| 3 | `TapHintDelay` 3 → 2; the hand no longer waits for the band | Config/Onboarding, TutorialTapsClient |
| 4 | A blocked auto-dash clears `autoGoneFor` and retries (autoGo steps refresh every 0.5 s); blocked by `WindowOpen` too. FULL! NEXT and the GS1 auto GO TRAIN never move you while a window (MAX OUT included) is open | TutorialClient, ProgressClient |
| 5 | GS2 full-screen Starter Pack returns early when `PopupsPerSession <= 0` or `UIBus.CalmOffers()` | StarterPackClient |
| 6 | "Trial over: keep AUTO REP?" no longer wipes the card on screen: waits (max 180 s) for no tutorial / calm period / other card, else dropped | OfferClient |
| 7 | GoBeach teleports straight to Coral (`teleport = "Bully:Coral"`, no autoGo / Gym:Beach fade); MeetCoral has no teleport; MeetCoral's timeout doesn't count during a story scene; Benny's win card 3 s (others keep 6); FREE TRAINER chip only after BeachChest (`Onboarding.BeachChestStep`) | Config/Onboarding, TutorialClient stepLive, StoryClient, NextGoalClient |
| 8 | `Notify.SetBand(text, again)`: `again` skips the once-a-minute rule; TutorialClient's repeat uses it; `BandAgain` 12 → 10 | Notify, TutorialClient |
| 9 | No Dex box on Grow2; no Dex box flash mid-dash (`and not walking`); Goal step = 1 s beat (`seconds`), no "TAP IT" spotlight | Config/Onboarding, TutorialClient |
| 10 | The GrowthSpurt1 step is quiet like the tutorial (LVL / weight / milestone / plain toasts dropped) | Notify push |
| 11 | Playtime gifts paid during the tutorial are held and shown after it, in order, without the stale "Next in N min". 50% milestone payload carries `rolls`; its toast says "+1 FREE ROLL" and uses key `spurtroll` (shows in the tutorial). ROLL READY chip also lights for free rolls. Chapter tips (INVENTORY, GENETICS) wait while the tutorial or a moment runs instead of being saved unseen | PlaytimeClient, SpurtMilestoneService, ProgressClient, RollChipClient, ChapterTipsClient |
| 12 | GS2 `requiredLevel` 24 → 20 | Config/GrowthSpurts |
| 13 | `UIBus.WaitTurn` non-front slot = quiet end + FirstGap + AfterGap (DAY 1 and favourite 20 s apart); come-back promise at GS2 (was GS1); come-back line says the real roll count ("3 FREE trainer rolls") | UIBus, RetentionService, ComeBackClient |
| 14 | `Guides.Gap` 30 → 45; a guide's timeout counts only while it's on screen (cap 4x); TITAN card 120 s after a GROW (was 6); Starter Pack side card hidden for 120 s after any GROW (`UIBus.LastGrowAt`) | Config/Guides, GuideClient, OfferClient, StarterPackClient |
| 15 | Funnel names: 05 "8 bench reps" (FillBar), 06 "off the bench (pick)" (StopBench), 09 "2nd muscle 5 reps" (CrunchLift), 10 "3rd muscle 5 reps" (PullUpLift), 12 "Growth Spurt 1 step"; 12 + 13 logged at the GrowthSpurt1 step's start. Intro PLAY shows after `Onboarding.CutsceneSkipAfter` (1 s) | Server.Analytics, IntroCutscene |

**Verified in Play (FreshPlayer, PC window; FreshPlayer set back to nil after):**
- Intro: PLAY pill shows early; intro funnel 1-2-3 logged.
- Didn't tap Dex's box: on the Flat Bench 6.1 s after the box appeared (was up to ~13 s).
- Didn't tap REP: the hand was already on REP when checked (≤2 s).
- PICK screen, LEGS, dash to the Squat Rack. Then left the rack with 1/5 reps: the step moved on at 45.8 s (it stuck forever before), next pick, dash, 5 crunches, auto-leave, pull-ups, Goal 1 s, GS1 step: quiet HUD, GROWTH SPURT strip only.
- `GuidePath.RepCounts`: Leg Press counts for the Squat Rack, Flat Bench doesn't; Incline Bench counts for beach CHEST, Lateral Raise doesn't.
- GS1 → Benny (3 s win card) → GoBeach: ONE teleport (264 studs) straight to Coral, MeetCoral → BeachChest 2.5 s later, then dash to Push-Ups.
- Beach 4 x 10 reps: GS2 bar at 85% after them (FillSpurt2 short), GS2 GROW. Chapter 1 done in 4.5 min (`Tutorial_Chapter1_Done`).
- After GS2: held PLAYTIME GIFT toast showed; no full-screen Starter Pack in the 35 s after GS2.
- Funnel log in order: 03, 04, 05, 06, 07, 08, 09, 10, 11, 12, 13, 14, 15.
- Console: 0 script errors.

**Not verified in Play (code only):** a second client on every Squat Rack (covered by the RepCounts check + the 45 s timeout run); MAX OUT open during FULL! NEXT; DAY 1 vs favourite 20 s gap; Trial-over card timing; GS3 pile-up (#14); the 50% "+1 FREE ROLL" toast on screen; phone-size screenshots. The held-gift order fix (shown in arrival order, no stale "Next") was made after the run.

**Skipped on purpose:** first pick 15 s → 6 s (in the sim row, not in the TOP 15; `FirstPickAfter = 15` is an owner choice from 26 Nov). Rejoin mid-lift (minor). A failed `GuidePath.Teleport` inside an auto-dash still doesn't retry (only a blocked one does). The FirstGrowthSpurt funnel logs its step 13 after 13a-c (as before).
