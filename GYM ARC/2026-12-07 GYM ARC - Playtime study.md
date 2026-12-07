---
tags: [gymarc, retention, session-length, playtime, sims, analytics]
created: 2026-12-07
build: v2874 (Studio), live v2872
---
# GYM ARC: playtime study (why sessions end at ~9 min), 7 Dec 2026

Owner numbers (Creator Hub, 7 Dec): **average playtime 9 min**, typical game 12, top 10% 30 ([[2026-12-07 GYM ARC - Benchmarks vs top games (owner numbers)]]). Method: [[Brain/Methods/Data first]] → study → [[Brain/Methods/Impatient kid simulation]] → play → fix → re-run. Earlier work not redone: [[2026-11-26 GYM ARC - Long sessions even for impatient kids (minutes 10-60)]] (most of its plan is live: gifts every 2-5 min, rolls at 10/20/30/40/60, ROLL READY row, 50% milestone free roll, Blizzard every 10 min).

## 1. What the data already says (4 Dec snapshot, [[Progress/2026-12-04 GYM ARC - Analytics snapshot (system audit)]])
- New users' session 6.9 min, returning 8.1 min; 39% of new users still playing at 5 min.
- Players leave **inside long goal bars, evenly**, not at one wall: GS3's bar loses 24 / 20 / 23 / 31% per quarter, GS4's 27 / 13 / 18 / 23%. 59.5% of GS2 players never reach GS3.
- So the loss is "the same thing for too long", not a bug or a single blocker.

## 2. Study: how top sims hold kids for 30 min (web research 7 Dec)
- **GameAnalytics 2025 Roblox report:** session length P50 6.6 min, P75 14.5, P90 26.4. Games with 19-24 min sessions have D1 11.5% vs 7.9% for 7-12 min games. Linked mechanics: layered progression, co-play, idle progress, timed rewards, **3-7 minute micro-objectives**, live events. https://www.gameanalytics.com/reports/2025-roblox-report
- **Pet Simulator 99:** easy gifts every ~5 min from a present icon; Huge pets possible from gifts (a jackpot inside the timer).
- **Grow a Garden:** seed / gear shops restock every 5 min on a global clock, eggs every 30 min. Leaving = missing the next roll; the wait is never more than 5 min.
- **Bee Swarm:** quest chains always on screen (Brown Bear), field bosses on timers with a visible record.
- **Gym sims (Muscle Legends, Gym League, Arm Wrestle Sim):** rebirth multipliers, trainers/pets as the variable reward, spins and daily streaks, AFK-friendly auto modes.
- **Roblox Engagement Rewards** (official): playtime tiers 10 / 30 / 60 min, the timer resets on leave, so leaving loses progress. Creator Rewards pay per 10+ min user.
- **DevForum warning:** playtime gifts alone hold kids but don't make them return; the beats must also move the core loop.
- **Rule taken:** every 3-5 minutes a NEW thing the kid can feel, inside the core loop; never a "goodbye" before the session is long.

## 3. Play: fresh save in Studio (7 Dec, 22:17-22:28 UTC, FreshPlayer, fast tapper ~2.5 taps/s, PC window 1354x801)
| Min | What happened | Problem |
|---|---|---|
| 0-2 | Intro, Flat Bench, pick LEGS/ABS/BACK, GS1 87% at 1:30, GROW at 1:50 | fine (well tuned by earlier shifts) |
| 2-2:30 | Benny arm wrestle, won, BEACH GYM open +900 | fine |
| 2:40-4:50 | Beach Chapter 1: CHEST / CORE / LEGS / BACK sets of 10, GS2 GROW at 4:50 (NEW: Agency, Items, Genetics, Gear, Regional Show) | fine; a big see-through yellow coach silhouette fills the view on arrival |
| 5:00-6:30 | **Menu tour pile-up:** "TAP INVENTORY" arrow → Genetics screen (KEEP / REROLL didn't take my clicks by position, did by element), then at once: Dex "POSES are open! Tap one to flex", a "TAP GENETICS" arrow, SKIP, and a "RONG IS LIFTING · JOIN" friend card. 4 things, 2 contradicting instructions | the "You always give me tutorials" feeling, 90 s of chores right after the GROW high |
| 6:30-7:30 | Blizzard (60 s, 3x canes, golden cane, Candy Canes intro) | good beat, but only 60 s, next one 9 min later |
| 7:00 | GS3 goal card replaced by **FREE TRAINER · GO TO AGENCY**; the bottom GO TRAIN button wins; the free roll is never used | a ready reward the kid never meets |
| 7:30-11 | GS3 bar 0 → 61% on push-ups / L-sit: "NEW WEIGHT UNLOCKED: 80 LB", "QUEST DONE: Do 100 reps", "MUSCLE OF THE DAY". Coins 4,800 → 6,300 with nothing to spend them on where you stand | **the long same-loop stretch** (the GS3 bar): small notes only, no NEW thing |
| 8:15 | GS3 25% / 50% milestone: +300 / +600 coins toast (and the 50% free roll, silently stored) | coins mean nothing at 6K; the roll is 2 menus away |
| 9:00 | **"COME BACK TOMORROW!" card** (ComeBackClient, "once a day after ~10 minutes") | a goodbye cue at exactly the average session length |
| 10:00 | push-up camera under a wooden bench | lift view inside geometry (Beach push-ups) |
| 11:00 | GS3 61%, next gift in 3:54 (gifts go 10 → 15) | gift gap grows just when the bar is longest |

A slower kid (phone, ~1 tap/s) takes about twice as long on each bar: GS3 runs from ~minute 8 to ~20, the stretch where the live funnel loses most players.

**Returning mid-level player (GS3-GS4) at minutes 5-15:** the same bar, no tutorial; their data (NextGrowthSpurt funnel) loses 20-30% per quarter too. What they meet in a bar: the Blizzard every 10 min, gifts 2-5 min apart, weight unlocks. Nothing new for 8-15 min unless they walk to the Agency.

## 4. Kid sim on the live numbers (`Calc/playtime_gymarc.py`)
- Model: impatient-kid boredom meter, 3,000 kids, minutes 0-60; patience lognormal; tap speed lognormal (median 0.55 of my fast run); live Config gift times, Blizzard every 10 min (random phase), spurt bar times from the play, the 10-min come-back card as a quit chance (15%), the post-GS2 tour as a chore.
- Calibrated so LIVE averages 9.1 min (the owner's number). Note: the model keeps more kids past 5 min (82%) than real new users (39-47%): it is right on the mean, too kind early. Read the table relatively.

| Version (cumulative) | Mean | Median | >10 min | >15 | >20 |
|---|---|---|---|---|---|
| A live v2874 | 9.1 | 9.0 | 39% | 7% | 1% |
| B − come-back card at 10 min | 9.2 | 9.1 | 39% | 8% | 1% |
| C B + rolls where you stand (gift + coin rolls) | 9.6 | 9.1 | 40% | 11% | 3% |
| D C + every spurt step (25/50/75%) pays a real NEW thing | **13.3** | 12.5 | 75% | 29% | 8% |
| E D + no menu-tour pile-up after GS2 | 13.6 | 12.8 | 78% | 32% | 9% |
| H A + shorter GS3/GS4 bars only | 9.2 | 9.1 | 40% | 9% | 2% |
| **BUILT v2902** (come-back at 30 min, ROLL NOW tapped 55%, gift rolls taken 65%, tours spread) | **12.7** | 12.3 | 72% | 25% | 7% |

BUILT depends on the tap rate: ROLL NOW tapped 30% → mean 11.3; tapped 80% → 13.9. That tap rate is the number to read first.

Sensitivity: patience x0.7 → A 6.7 / E 10.9; x1.4 → A 11.6 / E 16.9. Quit-cue strength 5-30% changes A by 0.4 min.
- **What it says:** the biggest lever is a NEW thing at each quarter of every bar (the steps exist but pay coins). The roll is that thing: it is variable, collectible and already earned (50% milestone = a free roll) but kids never reach it. The come-back card and the tour are small by themselves but cost nothing to fix.

## 5. Top 3 fixes (built, saved v2902, NOT published: see [[Decisions]] 7 Dec "Playtime push")
1. **ROLL NOW at every spurt step:** when a 25/50/75% step pays (or any free roll arrives: 50% step, playtime gift, come-back gift), a card where you stand: FREE ROLL / ROLL A TRAINER, one tap = the Agency roll card on the spot. Turns each quarter of a bar into a reveal.
2. **No goodbye at minute 10:** the daily COME BACK TOMORROW card moves from 10 to 30 minutes.
3. **Menu tours spaced out:** guides 120 s apart (was 45), big ones 150 (was 60): after GS2 the kid gets back to lifting, not 4 boxes at once.
4. **Analytics to read it:** see section 6.

Tested in Play (v2902): the card shows at a 25% step only once the Agency window is closed (waited, then showed); ROLL NOW opens the Agency roll screen on the spot; Offer_Shown_RollNow and Offer_Tapped_RollNow log; the Session funnel prints "1. Joined" and the stage reads "Alter 5" on a late save. Not tested: a full fresh-save replay GS2→GS3 (the card at the real 25/50% steps) and phone size of this card (the MiniOffer kit card is already phone-checked).

## 6. What to read after 3 days (from the publish)
- Creator Hub > Engagement: average session time (7.4 min last read; target 12+ first), new users' session, "still playing after 5 min".
- Funnel **Session** (new): share of visits reaching 3 / 5 / 10 / 15 / 20 / 30 / 45 / 60 min. The biggest drop = where to look next.
- Custom event **Session_End** (value = minutes; fields: length bucket, the stage "GS3 50-75%" or "tutorial:<step>", what they were doing). Sort the 5-15 min bucket by stage: where kids leave.
- Custom events **Offer_Shown_RollNow / Offer_Tapped_RollNow** (tap rate; under 30% = the card is missed or not wanted; 55% is what the sim assumes).
- NextGrowthSpurt funnel: GS3 quarter losses (24/20/23/31% before).
