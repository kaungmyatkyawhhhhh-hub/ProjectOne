---
tags: [gymarc, data, founder]
created: 2026-12-08
---
# Data, 8 Dec: the live numbers after v2780

Read in Creator Hub on 8 Dec, ~03:30-04:10 UTC (scheduled founder task, account HEINHEIN1922, experience 10769199336). Method: [[Brain/Methods/Data first]].

**Read this first: Roblox analytics is late.** Every page shows "We're experiencing analytics reporting delays".
- Retention, engagement and money pages stop at **5-6 Dec**.
- v2780 went live 6 Dec ~19:45 UTC, so its first full cohort (7 Dec) is **not in yet**. No D1 for v2780 exists today.
- Funnels, custom events and the Error report are fresh (to 8 Dec).
- Since v2780 the live build moved on to v2808, v2859 and v2872, so "after v2780" here means those builds too.

## Ads gate: NOT met

| Gate | Need | Now | Pass? |
|---|---|---|---|
| D1 | >= 10% | 8.74% (5 Dec cohort, 766 players, the newest one readable); 7-day average 6.98% | No. And v2780's own D1 is not readable yet |
| 5-min stay (new players) | >= 45% | 37.5% (6 Dec) | No, 7.5 points short |
| New errors, 3-5 days | 0 | 0 new errors; warnings only (below) | Yes so far (2 days) |

**No ad spend yet.** Read again on 10-11 Dec, when the 7-9 Dec cohorts have a D1.

## The numbers

**D1 by cohort (new players):**

| Cohort | Players | D1 | D2 | D3 |
|---|---|---|---|---|
| 5 Dec (launch day, v2553) | 766 | 8.74% | | |
| 4 Dec | 603 | 6.97% | 2.32% | |
| 3 Dec | 762 | 5.51% | 3.15% | 1.57% |
| 2 Dec | 754 | 7.28% | 3.18% | 2.65% |
| 1 Dec | 689 | 7.26% | 2.61% | 2.47% |

- 56-day averages: D1 6.39%, D7 1.29%, D30 0.26%.
- Benchmark (simulation genre): D1 median 7.59%, top 10% 14.69%. We are a bit under the median.

**Session time and 5-min stay:**

| | 6 Dec | 29 Nov - 5 Dec |
|---|---|---|
| 5-min stay, new players | 37.5% | 36.4% |
| Average session | 7.0 min | 7.1 min |
| New players' session | 6.7 min | 6.2 min |
| Returning players' session | 7.2 min | 8.3 min |
| Playtime per player per day | 9.2 min | 8.9 min |
| DAU | 1,285 | 1,203 |
| New players per day | 781 | 720 |

- First-session curve (28 days): 94% left at 30 s, 85% at 1 min, 64% at 2.5 min, 47% at 5 min, 26% at 10 min, 15% at 15 min, 5% at 30 min.
- The 28-day 5-min figure (47.2%) is higher than the last 8 days (36-37%). The recent weeks are the weak ones.

**Onboarding funnel (last 7 days, 3,429 new players):**

| Step | Players left | Lost at this step |
|---|---|---|
| 03 walked to the Flat Bench | 91.0% | 9.0% |
| 05 8 bench reps | 82.5% | 7.3% |
| 08 3 squats | 77.9% | 4.3% |
| 09 2nd muscle 5 reps | 69.8% | 10.4% |
| 12 Growth Spurt 1 step | 60.8% | 9.0% |
| 15 first Growth Spurt done | 58.2% | 4.3% |
| **16 beat Benny** | **20.2%** | **65.4%** |
| 21-27 Beach lessons | 15.3% | 5-7% each |
| 29 Growth Spurt 2 done | 14.7% | |

**Progression GS1-GS6 (last 7 days, all players, 3,438):**

| Step | Players | Of the step before |
|---|---|---|
| Growth Spurt 1 | 2,005 | 58.3% |
| Growth Spurt 2 | 1,324 | 66.0% |
| Growth Spurt 3 | 380 | **28.7%** |
| Growth Spurt 4 | 139 | 36.6% |
| Growth Spurt 5 | 71 | 51.1% |
| Growth Spurt 6 | 44 | 62.0% |

- Inside GS2 -> GS3 (1,060 players): 75% reach a quarter of the bar, 60% half, 46% three quarters, 31% finish. Players leak the whole way; there is no single wall.
- Inside GS3 -> GS4 (398 players): 73%, 65%, 58%, 48% finish.

**Store, offers, purchases:**
- Store funnel (7 days): 91 opened, 7 tapped an item, 1 tapped buy.
- Plate Shop funnel (7 days): 197 opened, 72 tapped buy, **1 plate bought**.
- Christmas calendar (7 days): 431 opened, 410 claimed a day, 226 opened the rewards shop, 167 bought a reward. This one works.
- Offer cards, 6-8 Dec (shown -> tapped):

| Offer | Shown | Tapped | Rate |
|---|---|---|---|
| HUD slot | 2,268 | 148 | 6.5% |
| Starter sticky | 329 | 25 | 7.6% |
| Out of stamina | 1,081 | 41 | 3.8% |
| Auto Rep chip | 910 | 30 | 3.3% |
| Premium pack | 22 | 2 | (too few) |
| **Invite card** | **817** | **7** | **0.9%** |

- Robux: 6 Dec 14, 7 Dec 489, 8 Dec 250 in the first 2 hours. The 28 days to 5 Dec averaged 1,444 a day.
- Payer rate: 0.29% over 28 days, 0.21% over the last 7 (benchmark median 0.35%).
- Products with a sale 6-8 Dec: Canes 1600, Endless Stamina, VIP pass.

**Errors (new since V2735, 6-8 Dec): 843 rows, 0 errors.**
- 515+ are the NotifyService "user not opted in" warning (already fixed in v2948, saved, not published).
- 9 "Script has run for over 15 seconds" client warnings, one hit each, on V2735 to V2872. It was 1 hit on 7 Dec; it is growing slowly.
- 1 "UnbindFromRenderStep removed different functions with same reference name" warning (V2806).

## What changed vs before

| | Before | Now |
|---|---|---|
| D1 | 7.1% (28 days to 4 Dec) | 8.74% on the launch-day cohort; nothing newer readable |
| 5-min stay | 36.4% (29 Nov - 5 Dec) | 37.5% (6 Dec): flat |
| Tutorial step 09 loss | 14.1% | 10.4%: better (the Crunch Bench camera fix) |
| GS2 -> GS3 loss | 59.5% | 71.3%: worse, or a wider mix of players; re-read with new players only |
| Payer rate | 0.29% | 0.21% (7 days): down |
| Top live error (Mega Gift Pad, 1,676 hits) | there | gone |

## The 3 biggest problems

1. **The first 5 minutes.** Only 37.5% of new players are still there at 5 minutes (gate 45%). 39% leave before the tutorial ends. The worst steps are 03 (9% never walk to the bench), 09 (10.4%) and 12 (9%). This is the gate we fail by the most, and D1 can't rise while two thirds leave in 5 minutes.
2. **After the first Growth Spurt.** 65% of players who finish it never beat Benny in the Onboarding funnel, and 71% of GS2 players never reach GS3. The two funnels disagree (503 new players reach GS2 in Onboarding, 1,324 players in Progression), so check first whether the Benny step is logged right before changing the game.
3. **Nobody shops and nobody invites.** 91 Store opens in a week from ~1,300 players a day; 72 plate buy taps gave 1 plate; the invite card gets 0.9% taps. The Plate Shop gap looks like a bug or a price wall, so test a buy by hand.

## What to do with it
- [[Founder queue]] is re-ranked: the first 5 minutes is on top, GS2 -> GS3 second.
- The unpublished build (v2949 and later) already carries a playtime push and a payer round. None of it can show in these numbers until it is live, and Studio is still hung.
- Next read: 10-11 Dec (D1 of the 7-9 Dec cohorts, 5-min stay per day, the same funnels with "New" players only).
